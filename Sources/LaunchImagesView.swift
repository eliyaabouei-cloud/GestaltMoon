// SPDX-License-Identifier: GPL-3.0-only
//
//  LaunchImagesView.swift
//  Lists apps that have launch snapshots, then shows its launch snapshots and lets
//  the user replace one with a photo from their library.
//

import SwiftUI
import PhotosUI

struct LaunchImagesView: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @EnvironmentObject private var app: AppModel
    @State private var scanError: String?
    @State private var scanResult: LaunchImagesStore.ScanResult?
    @State private var query = ""
    @State private var scanning = false
    @State private var checked = 0
    @State private var total = 0
    @State private var scanID = UUID()
    @State private var coverVersion = UUID()

    private var term: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var filtered: [LaunchImagesStore.Match] {
        let matches = scanResult?.matches ?? []
        guard !term.isEmpty else { return matches }
        return matches.filter {
            $0.app.name.localizedCaseInsensitiveContains(term)
                || $0.app.bundleID.localizedCaseInsensitiveContains(term)
        }
    }

    var body: some View {
        List {
            if scanning || (scanResult == nil && scanError == nil) {
                Section {
                    ToolRow(icon: "photo.stack", tint: .pink, title: L("Scanning launch snapshots"),
                            detail: total == 0 ? L("Finding installed apps…")
                                : String(format: L("Checked %d of %d apps"), checked, total))
                    if total > 0 {
                        ProgressView(value: Double(checked), total: Double(total))
                            .accessibilityLabel(L("Snapshot scan progress"))
                    } else {
                        ProgressView()
                    }
                }
                .themedCard()
            } else if let scanError, scanResult == nil {
                ContentUnavailableView {
                    Label(L("No launch snapshots found"), systemImage: "photo.on.rectangle")
                } description: {
                    Text(scanError)
                } actions: {
                    Button(L("Scan Again")) { Task { await reload() } }
                }
                .listRowBackground(Color.clear)
            } else if let result = scanResult, result.matches.isEmpty {
                ContentUnavailableView(
                    L("No launch snapshots found"),
                    systemImage: "photo.on.rectangle",
                    description: Text(result.unavailableCount > 0
                                      ? L("Some app locations could not be checked with the current access.")
                                      : L("Open an app to let iOS create a launch snapshot, then scan again."))
                )
                .listRowBackground(Color.clear)
            } else if filtered.isEmpty {
                ContentUnavailableView.search(text: term)
                    .listRowBackground(Color.clear)
            } else {
                snapshotSection(L("Apps with snapshots"), matches: filtered.filter { !$0.slots.contains(where: \.isSystemSnapshot) })
                snapshotSection(L("System apps"), matches: filtered.filter { $0.slots.contains(where: \.isSystemSnapshot) })
                if let result = scanResult, result.unavailableCount > 0 {
                    Text(L("Some app locations could not be checked with the current access."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if let scanError {
                    Text(scanError).font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(L("App Launch Images"))
        .themedScreenBackground(themeID)
        .gestaltmoonSearch(text: $query, prompt: "Search apps")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(L("Scan Again"), systemImage: "arrow.clockwise") {
                    Task { await reload() }
                }
                .disabled(scanning)
            }
        }
        .task { if scanResult == nil { await reload() } }
        .refreshable { await reload() }
    }

    @ViewBuilder
    private func snapshotSection(_ title: String, matches: [LaunchImagesStore.Match]) -> some View {
        if !matches.isEmpty {
            Section(title) {
                ForEach(matches) { match in
                    NavigationLink {
                        LaunchImagesDetailView(app: match.app, slots: match.slots) {
                            coverVersion = UUID()
                        }
                    } label: {
                        GestaltMoonAppRow(name: match.app.name, bundleID: match.app.bundleID) {
                            VStack(spacing: 4) {
                                if let slot = match.slots.first(where: \.canReplace) ?? match.slots.first {
                                    LaunchSnapshotThumbnail(slot: slot)
                                        .id(coverVersion)
                                }
                                Text(String(format: L("%d snapshots"), match.slots.count))
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            }
            .themedCard()
        }
    }

    @MainActor
    private func reload() async {
        guard !scanning else { return }
        scanning = true
        scanError = nil
        checked = 0
        total = 0
        let id = UUID()
        scanID = id
        defer { scanning = false }

        // Launch snapshots live under SplashBoard and app data containers.
        // Wait for the launch-time route setup, including its path grants.
        _ = await app.ensureAccessReady()

        let worker = Task.detached(priority: .userInitiated) {
            try LaunchImagesStore.scanInstalled { done, count in
                let interval = max(1, count / 100)
                guard done % interval == 0 || done == count else { return }
                Task { @MainActor in
                    guard scanning, scanID == id, done >= checked else { return }
                    total = count
                    checked = done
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
        case .success(let value):
            scanResult = value
            coverVersion = UUID()
        case .failure(let error): scanError = error.localizedDescription
        }
    }
}

// MARK: - Detail

struct LaunchImagesDetailView: View {
    let app: LaunchImageApp
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @State private var slots: [LaunchImageSlot]
    @State private var thumbnailVersion = UUID()
    @State private var loading = false
    @State private var loadError: String?
    @State private var busySlot: String?
    @State private var toast: String?
    @State private var selectedSlot: LaunchImageSlot?
    @State private var confirmDeleteAll = false

    let onSnapshotsChanged: () -> Void

    init(app: LaunchImageApp, slots: [LaunchImageSlot], onSnapshotsChanged: @escaping () -> Void) {
        self.app = app
        self.onSnapshotsChanged = onSnapshotsChanged
        _slots = State(initialValue: slots)
    }

    var body: some View {
        List {
            if loading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(L("Scanning launch snapshots…"))
                }
                .themedCard()
            } else if slots.isEmpty {
                Section {
                    Text(L("No launch snapshots found. Open the app once, then come back here."))
                        .foregroundStyle(.secondary)
                        .themedCard()
                }
            } else {
                Section {
                    ForEach(slots) { slot in
                        slotRow(slot)
                            .themedCard()
                    }
                } header: {
                    Text(L("Snapshots"))
                } footer: {
                    Text(L("Tap a snapshot to preview it or choose a replacement. Swipe left to delete or restore it."))
                }

                Section {
                    Button(role: .destructive) {
                        confirmDeleteAll = true
                    } label: {
                        Label(L("Delete all snapshots"), systemImage: "trash")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GestaltMoonActionStyle())
                    .controlSize(.large)
                    .tint(.red)
                    .disabled(busySlot != nil)
                    .opacity(busySlot != nil ? 0.5 : 1)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                } footer: {
                    Text(L("Deletes this app's launch snapshot files. iOS recreates them the next time you open the app."))
                }
            }

            if let loadError {
                Section { Text(loadError).foregroundStyle(.red).themedCard() }
            }
        }
        .navigationTitle(app.name)
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
        .refreshable { await reload() }
        .sheet(item: $selectedSlot) { slot in
            LaunchSnapshotPreview(slot: slot) { photo in
                try await replace(photo, in: slot)
            }
        }
        .alert(L("Delete all snapshots"), isPresented: $confirmDeleteAll) {
            Button(L("Cancel"), role: .cancel) { }
            Button(L("Delete"), role: .destructive) { Task { await deleteAllSnapshots() } }
        } message: {
            Text(L("Deletes this app's launch snapshot files. iOS recreates them the next time you open the app."))
        }
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(.footnote)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
                    .padding(.bottom, 20)
                    .transition(.opacity)
            }
        }
    }

    @ViewBuilder private func slotRow(_ slot: LaunchImageSlot) -> some View {
        Button {
            selectedSlot = slot
        } label: {
            HStack(spacing: 12) {
                LaunchSnapshotThumbnail(slot: slot)
                    .id(thumbnailVersion)
                VStack(alignment: .leading, spacing: 4) {
                    if !slot.groupName.isEmpty {
                        Text(slot.groupName == app.bundleID + " - {DEFAULT GROUP}" ? L("Default") : slot.groupName)
                            .font(.subheadline.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(slot.fileName)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .truncationMode(.middle)
                    Text(slot.canReplace ? "\(slot.width)×\(slot.height) · \(sizeString(slot.bytes))" : sizeString(slot.bytes))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if slot.isDownscaled {
                        Text(L("Downscaled snapshot"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                if busySlot == slot.id {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.forward")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(busySlot != nil)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                Task { await deleteSnapshot(slot) }
            } label: { Label(L("Delete"), systemImage: "trash") }
            if LaunchImagesStore.hasBackup(for: slot, in: app) {
                Button {
                    Task { await restore(slot) }
                } label: { Label(L("Restore"), systemImage: "arrow.uturn.backward") }
                .tint(.blue)
            }
        }
    }

    private func reload() async {
        loading = true
        defer { loading = false }
        do {
            let previous = slots
            let found = try await Task.detached(priority: .userInitiated) {
                try LaunchImagesStore.slots(for: app, previouslyFound: previous)
            }.value
            slots = found
            thumbnailVersion = UUID()
            loadError = nil
        } catch {
            loadError = error.localizedDescription
        }
    }

    private func replace(_ photo: Data, in slot: LaunchImageSlot) async throws {
        busySlot = slot.id
        defer { busySlot = nil }
        let app = app
        try await Task.detached(priority: .userInitiated) {
            try LaunchImagesStore.apply(photo, to: slot, in: app)
        }.value
        await reload()
        onSnapshotsChanged()
    }

    private func deleteSnapshot(_ slot: LaunchImageSlot) async {
        busySlot = slot.id
        defer { busySlot = nil }
        do {
            try await Task.detached(priority: .userInitiated) {
                try LaunchImagesStore.delete(slot, in: app)
            }.value
            showToast(L("Deleted."))
            await reload()
            onSnapshotsChanged()
        } catch {
            showToast(error.localizedDescription)
        }
    }

    private func deleteAllSnapshots() async {
        busySlot = "all"
        defer { busySlot = nil }
        do {
            let previous = slots
            let n = try await Task.detached(priority: .userInitiated) {
                try LaunchImagesStore.deleteAll(for: app, previouslyFound: previous)
            }.value
            showToast(String(format: L("Deleted %d snapshots."), n))
            await reload()
            onSnapshotsChanged()
        } catch {
            showToast(error.localizedDescription)
        }
    }

    private func restore(_ slot: LaunchImageSlot) async {
        busySlot = slot.id
        defer { busySlot = nil }
        do {
            try await Task.detached(priority: .userInitiated) {
                try LaunchImagesStore.restore(slot, in: app)
            }.value
            showToast(L("Restored."))
            await reload()
            onSnapshotsChanged()
        } catch {
            showToast(error.localizedDescription)
        }
    }

    private func showToast(_ text: String) {
        withAnimation(.easeOut(duration: 0.2)) { toast = text }
        Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            withAnimation(.easeIn(duration: 0.2)) { toast = nil }
        }
    }

    private func sizeString(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

private struct LaunchSnapshotPreview: View {
    let slot: LaunchImageSlot
    let replace: (Data) async throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var image: UIImage?
    @State private var loading = true
    @State private var replacing = false
    @State private var errorMessage: String?
    @State private var replaced = false
    @State private var photoItem: PhotosPickerItem?
    @State private var revision = UUID()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 520, maxHeight: 500)
                            .clipShape(.rect(cornerRadius: 18))
                            .accessibilityLabel(Text(L("Launch snapshot")))
                    } else if loading {
                        ProgressView(L("Loading…"))
                            .frame(minHeight: 180)
                    } else {
                        ContentUnavailableView(L("Preview unavailable"), systemImage: "photo")
                    }

                    Text(slot.fileName)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                    if slot.canReplace {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(L("Replace"), systemImage: "photo.on.rectangle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GestaltMoonActionStyle(prominent: true))
                        .disabled(replacing)
                    }
                    if replacing {
                        ProgressView()
                    } else if let errorMessage {
                        Text(errorMessage).font(.footnote).foregroundStyle(.red)
                    } else if replaced {
                        Label(L("Replaced."), systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.green)
                    }
                }
                .padding(16)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .gestaltmoonScreen()
            .navigationTitle(L("Preview"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("Done")) { dismiss() }
                        .disabled(replacing)
                }
            }
            .task(id: revision) {
                loading = true
                let preview = await LaunchSnapshotPreviews.shared.image(for: slot, maximumSize: 1200)
                if !Task.isCancelled {
                    image = preview
                    loading = false
                }
            }
            .onChange(of: photoItem) { _, item in
                guard let item, !replacing else { return }
                replacing = true
                Task { await importPhoto(item) }
            }
        }
        .interactiveDismissDisabled(replacing)
    }

    @MainActor
    private func importPhoto(_ item: PhotosPickerItem) async {
        defer {
            photoItem = nil
            replacing = false
        }
        errorMessage = nil
        replaced = false
        do {
            guard let photo = try await item.loadTransferable(type: Data.self) else {
                errorMessage = L("Could not read that photo.")
                return
            }
            try await replace(photo)
            replaced = true
            revision = UUID()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private actor LaunchSnapshotPreviews {
    static let shared = LaunchSnapshotPreviews()

    func image(for slot: LaunchImageSlot, maximumSize: Int = 280) -> UIImage? {
        LaunchImagesStore.previewImage(for: slot, maximumSize: maximumSize)
    }
}

private struct LaunchSnapshotThumbnail: View {
    let slot: LaunchImageSlot
    @State private var image: UIImage?
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize

    var body: some View {
        let size = interfaceSize.points(56)
        RoundedRectangle(cornerRadius: 8)
            .fill(.quaternary)
            .frame(width: size, height: size)
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "photo").foregroundStyle(.secondary)
                }
            }
            .clipShape(.rect(cornerRadius: 8))
            .accessibilityHidden(true)
            .task(id: slot) {
                let preview = await LaunchSnapshotPreviews.shared.image(for: slot)
                if !Task.isCancelled { image = preview }
            }
    }
}
