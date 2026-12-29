// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

@MainActor
final class SystemCacheModel: ObservableObject {
    enum Activity: Equatable {
        case preparing, scanning, cleaning

        var title: String {
            switch self {
            case .preparing: return L("Preparing access…")
            case .scanning: return L("Scanning system caches…")
            case .cleaning: return L("Clearing cached files…")
            }
        }
    }

    @Published private(set) var items: [SystemCacheItem] = []
    @Published private(set) var selected: Set<String> = []
    @Published private(set) var activity: Activity?
    @Published private(set) var completed = 0
    @Published private(set) var total = 0
    @Published private(set) var currentFolder: String?
    @Published private(set) var loaded = false
    @Published private(set) var scanError: String?
    @Published private(set) var unreadableCount = 0
    @Published private(set) var completedAt: Date?
    @Published var alertMessage: String?

    private var scanID = UUID()

    var selectedItems: [SystemCacheItem] { items.filter { selected.contains($0.id) } }
    var busy: Bool { activity != nil }

    func scan(ensureReady: () async -> Bool) async {
        guard !busy else { return }
        let id = UUID()
        scanID = id
        begin(.preparing)
        scanError = nil
        defer { activity = nil }

        let ready = await ensureReady()
        guard !Task.isCancelled else { return }
        activity = .scanning
        let worker = Task.detached(priority: .userInitiated) { [weak self] in
            try CleanerStore.scanSystemCaches { completed, total, folder in
                Task { @MainActor [weak self] in
                    guard let self, self.scanID == id, self.activity == .scanning,
                          completed >= self.completed else { return }
                    self.completed = completed
                    self.total = total
                    self.currentFolder = folder
                }
            }
        }
        let result = await withTaskCancellationHandler {
            await worker.result
        } onCancel: {
            worker.cancel()
        }
        guard !Task.isCancelled else { return }
        switch result {
        case .success(let scan):
            items = scan.items
            unreadableCount = scan.unreadableCount
            if loaded {
                selected.formIntersection(Set(items.map(\.id)))
            } else {
                selectRecommended()
            }
            loaded = true
            completedAt = .now
        case .failure(let error):
            scanError = ready ? error.localizedDescription
                : L("Couldn't read the system caches yet — access is still starting. Pull down to refresh, or run Test Access in Settings.")
        }
    }

    func toggle(_ id: String) {
        guard !busy, items.contains(where: { $0.id == id }) else { return }
        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
    }

    func selectAll() {
        selected = Set(items.map(\.id))
    }

    func selectRecommended() {
        selected = Set(items.filter(\.safe).map(\.id))
    }

    func clearSelection() {
        selected.removeAll()
    }

    func cleanSelected() async {
        guard !busy else { return }
        let targets = selectedItems
        guard !targets.isEmpty else { return }
        begin(.cleaning)
        total = targets.count
        defer { activity = nil }

        var removedBytes: Int64 = 0
        var cleared = Set<String>()
        var remaining: [String: SystemCacheItem] = [:]
        var failed = 0
        for item in targets {
            currentFolder = item.name
            let outcome = await Task.detached(priority: .userInitiated) {
                Result { try CleanerStore.cleanSystemCache(item) }
            }.value
            switch outcome {
            case .success(let result):
                removedBytes += result.removedBytes
                if let folder = result.remaining { remaining[item.id] = folder }
                if result.fullyCleared { cleared.insert(item.id) } else { failed += 1 }
            case .failure:
                failed += 1
            }
            completed += 1
        }
        items = items.compactMap { cleared.contains($0.id) ? nil : (remaining[$0.id] ?? $0) }
            .sorted {
                if $0.bytes != $1.bytes { return $0.bytes > $1.bytes }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
        selected.subtract(cleared)

        let summary = String(format: L("Estimated cache data removed: %@."), systemCacheSize(removedBytes))
        alertMessage = failed == 0 ? summary : summary + "\n\n" +
            String(format: L("%d folders could not be fully cleared."), failed)
    }

    private func begin(_ phase: Activity) {
        activity = phase
        completed = 0
        total = 0
        currentFolder = nil
    }
}

private func systemCacheSize(_ bytes: Int64) -> String {
    ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
}

struct SystemCachesView: View {
    @StateObject private var model = SystemCacheModel()
    @EnvironmentObject private var app: AppModel
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var query = ""
    @State private var showsConfirmation = false
    @State private var folderDetails: SystemCacheItem?

    private var term: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var visibleItems: [SystemCacheItem] {
        guard !term.isEmpty else { return model.items }
        return model.items.filter { $0.name.localizedCaseInsensitiveContains(term) || $0.path.localizedCaseInsensitiveContains(term) }
    }

    private var selectedItems: [SystemCacheItem] { model.selectedItems }
    private var selectedBytes: Int64 { selectedItems.reduce(0) { $0 + $1.bytes } }

    var body: some View {
        List {
            if term.isEmpty {
                Section {
                    GestaltMoonTabHero(icon: "externaldrive", tint: .teal, title: L("System Caches"),
                                 detail: L("Review folder sizes and choose what to clear."))
                }
                .gestaltmoonBannerRow()
            }

            if let phase = model.activity {
                Section(L(phase == .cleaning ? "Cleaning" : "Scan progress")) {
                    progressCard(phase)
                }
                .themedCard()
            }

            if model.loaded && !model.items.isEmpty {
                overview
            }

            if let error = model.scanError {
                Section {
                    ToolRow(icon: "exclamationmark.triangle", tint: .orange,
                            title: L("Couldn’t Scan System Caches"), detail: error)
                    Button(L("Refresh"), systemImage: "arrow.clockwise") { Task { await refresh() } }
                        .disabled(model.busy)
                }
                .themedCard()
            } else if model.loaded && !model.busy && model.items.isEmpty {
                ContentUnavailableView {
                    Label(model.unreadableCount > 0 ? L("Scan incomplete") : L("No cleanable system caches found."),
                          systemImage: model.unreadableCount > 0 ? "exclamationmark.triangle" : "externaldrive")
                } description: {
                    if model.unreadableCount > 0 {
                        Text(String(format: L("%d folders could not be read."), model.unreadableCount))
                    }
                } actions: {
                    Button(L("Refresh")) { Task { await refresh() } }
                        .buttonStyle(GestaltMoonActionStyle())
                }
                .listRowBackground(Color.clear)
            }

            if model.loaded && !model.items.isEmpty {
                if visibleItems.isEmpty {
                    ContentUnavailableView.search(text: term)
                        .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(visibleItems) { item in folderRow(item) }
                    } header: {
                        Text(L("Cache Folders"))
                    } footer: {
                        Text(L("These caches are rebuilt by the system as needed. Highlighted items may re-download or re-index after cleaning."))
                    }
                    .themedCard()
                }
            }
        }
        .navigationTitle(L("System Caches"))
        .navigationBarTitleDisplayMode(.inline)
        .gestaltmoonScreen()
        .gestaltmoonSearch(text: $query, prompt: "Search folders")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Refresh"), systemImage: "arrow.clockwise") { Task { await refresh() } }
                    .labelStyle(.iconOnly)
                    .disabled(model.busy)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !selectedItems.isEmpty && !model.busy {
                cleanBar
            }
        }
        .task { if !model.loaded { await refresh() } }
        .refreshable { await refresh() }
        .confirmationDialog(L("Clean cached files?"), isPresented: $showsConfirmation, titleVisibility: .visible) {
            Button(L("Clean Selected"), role: .destructive) { Task { await model.cleanSelected() } }
            Button(L("Cancel"), role: .cancel) {}
        } message: {
            if selectedItems.contains(where: { !$0.safe }) {
                Text(L("This clears the selected cache folders. Some may re-download or re-index."))
            } else {
                Text(L("This clears cached files in the selected folders."))
            }
        }
        .sheet(item: $folderDetails) { item in
            SystemCacheFolderDetails(item: item)
        }
        .alert(L("System Caches"), isPresented: Binding(
            get: { model.alertMessage != nil },
            set: { if !$0 { model.alertMessage = nil } }
        )) {
            Button(L("OK")) { model.alertMessage = nil }
        } message: {
            Text(model.alertMessage ?? "")
        }
    }

    private var overview: some View {
        Section {
            LabeledContent(L("Total cached data"), value: systemCacheSize(model.items.reduce(0) { $0 + $1.bytes }))
                .monospacedDigit()
            LabeledContent(L("Cache Folders"), value: model.items.count.formatted())
                .monospacedDigit()
            let allSelected = selectedItems.count == model.items.count
            Button(allSelected ? L("Deselect All") : L("Select All"),
                   systemImage: allSelected ? "circle" : "checkmark.circle") {
                if allSelected { model.clearSelection() } else { model.selectAll() }
            }
            .disabled(model.busy)
            Button(L("Select Recommended"), systemImage: "checkmark.shield") {
                model.selectRecommended()
            }
            .disabled(model.busy)
        } footer: {
            if model.unreadableCount > 0 {
                Text(String(format: L("%d folders could not be read."), model.unreadableCount))
            }
            if let stamp = model.completedAt {
                Text(String(format: L("Last scan: %@"), stamp.formatted(date: .omitted, time: .shortened)))
            }
        }
        .themedCard()
    }

    private func progressCard(_ phase: SystemCacheModel.Activity) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ToolRow(icon: phase == .cleaning ? "trash" : "magnifyingglass", tint: .teal,
                    title: phase.title, detail: model.currentFolder ?? "")
            if model.total > 0 {
                ProgressView(value: Double(model.completed), total: Double(model.total)) {
                    Text(String(format: L("%d of %d folders"), model.completed, model.total))
                        .font(.caption)
                }
            } else {
                ProgressView()
            }
        }
        .padding(.vertical, 4)
    }

    private func folderRow(_ item: SystemCacheItem) -> some View {
        let selected = model.selected.contains(item.id)
        return Button {
            model.toggle(item.id)
        } label: {
            HStack(alignment: .center, spacing: interfaceSize.points(10)) {
                GestaltMoonIconBadge(icon: "folder", tint: item.safe ? .teal : .orange, size: 36)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(systemCacheSize(item.bytes))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                    if !item.safe {
                        Text(L("May re-download or re-index"))
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Color.accentColor : .secondary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(model.busy)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .contextMenu {
            Button(L("Folder Details"), systemImage: "info.circle") { folderDetails = item }
        }
    }

    private var cleanBar: some View {
        let layout = interfaceSize == .large || textSize >= .xLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            VStack(alignment: .leading, spacing: 3) {
                Text(String(format: L("%d folders selected"), selectedItems.count))
                    .font(.subheadline.weight(.semibold))
                Text(systemCacheSize(selectedBytes))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(role: .destructive) {
                showsConfirmation = true
            } label: {
                Label(L("Clean Selected"), systemImage: "trash")
            }
            .buttonStyle(GestaltMoonActionStyle(prominent: true))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial)
    }

    private func refresh() async {
        await model.scan { await app.ensureAccessReady() }
    }
}

private struct SystemCacheFolderDetails: View {
    let item: SystemCacheItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ToolRow(icon: "folder", tint: .teal, title: item.name, detail: systemCacheSize(item.bytes))
                    Text(item.path)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                } footer: {
                    if !item.safe { Text(L("May re-download or re-index")) }
                }
                .themedCard()
            }
            .gestaltmoonScreen()
            .navigationTitle(L("Folder Details"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("Done")) { dismiss() }
                }
            }
        }
    }
}
