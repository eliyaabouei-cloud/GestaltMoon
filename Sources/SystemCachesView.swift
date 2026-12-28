// SPDX-License-Identifier: GPL-3.0-only
//
//  SystemCachesView.swift
//  Frees space by emptying regenerable system cache folders under
//  /var/mobile/Library/Caches. Safe folders are selected by default; folders
//  that re-download or re-index (CloudKit, Spotlight, Photos assets…) are
//  listed but left unselected.
//
import SwiftUI

@MainActor
final class SystemCacheModel: ObservableObject {
    @Published var items: [SystemCacheItem] = []
    @Published var selected: Set<String> = []
    @Published var busy = false
    @Published var busyTitle = ""
    @Published var alertMessage: String?
    @Published var loaded = false

    func scan() async {
        guard !busy else { return }
        busy = true; busyTitle = L("Scanning system caches…")
        let result = await Task.detached(priority: .userInitiated) { CleanerStore.scanSystemCaches() }.value
        items = result
        selected = Set(result.filter { $0.safe }.map { $0.id })
        loaded = true
        busy = false
    }

    func toggle(_ id: String) {
        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
    }

    func cleanSelected() async {
        guard !busy else { return }
        let targets = items.filter { selected.contains($0.id) }
        guard !targets.isEmpty else { return }
        busy = true; busyTitle = L("Cleaning…")
        let freed = await Task.detached(priority: .userInitiated) { () -> Int64 in
            targets.reduce(Int64(0)) { $0 + CleanerStore.cleanSystemCache($1) }
        }.value
        let cleanedIDs = Set(targets.map(\.id))
        items.removeAll { cleanedIDs.contains($0.id) }
        selected.subtract(cleanedIDs)
        busy = false
        alertMessage = String(format: L("Freed %@."),
                              ByteCountFormatter.string(fromByteCount: freed, countStyle: .file))
    }
}

struct SystemCachesView: View {
    @StateObject private var model = SystemCacheModel()
    @AppStorage(AppThemeStore.key) private var themeID = "default"

    var body: some View {
        List {
            if model.loaded && model.items.isEmpty {
                Section {
                    Text(L("No cleanable system caches found."))
                        .foregroundStyle(.secondary)
                }
                .themedCard()
            }

            if !model.items.isEmpty {
                Section {
                    ForEach(model.items) { item in
                        Button { model.toggle(item.id) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: model.selected.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(model.selected.contains(item.id) ? Color.accentColor : .secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(.subheadline).lineLimit(1).truncationMode(.middle)
                                    if !item.safe {
                                        Text(L("May re-download or re-index"))
                                            .font(.caption2).foregroundStyle(.orange)
                                    }
                                }
                                Spacer()
                                Text(ByteCountFormatter.string(fromByteCount: item.bytes, countStyle: .file))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text(L("System Caches"))
                } footer: {
                    Text(L("These caches are rebuilt by the system as needed. Highlighted items may re-download or re-index after cleaning."))
                }
                .themedCard()
            }
        }
        .navigationTitle(L("System Caches"))
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Clean"), role: .destructive) { Task { await model.cleanSelected() } }
                    .fontWeight(.semibold)
                    .disabled(model.busy || model.selected.isEmpty)
            }
        }
        .task { if !model.loaded { await model.scan() } }
        .overlay { if model.busy { BusyOverlay(title: model.busyTitle, log: []) } }
        .animation(.easeInOut(duration: 0.18), value: model.busy)
        .alert(Brand.name, isPresented: Binding(
            get: { model.alertMessage != nil },
            set: { if !$0 { model.alertMessage = nil } }
        )) {
            Button(L("OK")) { model.alertMessage = nil }
        } message: {
            Text(model.alertMessage ?? "")
        }
    }
}
