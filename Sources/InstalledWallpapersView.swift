//
//  InstalledWallpapersView.swift
//  GestaltMoon
//
//  Visual system Lock Screen wallpaper manager backed by SystemPosterStore.
//

import SwiftUI
import UIKit

struct InstalledWallpapersView: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize
    @Environment(\.dynamicTypeSize) private var typeSize
    @ObservedObject private var store = SystemPosterStore.shared

    @State private var selectedSlot: GestaltMoonPosterSlot = .lockSwitcher
    @State private var onlyGestaltMoonInjected = false
    @State private var isSelecting = false
    @State private var openedPosterID: String?
    @State private var selectedIDs: Set<String> = []
    @State private var pendingDeleteTargets: [SystemPosterRecord] = []
    @State private var showDeleteConfirm = false
    @State private var showRespringAlert = false
    @State private var lastDeletedCount = 0
    @State private var errorAlertMessage: String?

    private var slotItems: [SystemPosterRecord] {
        store.records.filter { $0.slot == selectedSlot }
    }

    private var filteredItems: [SystemPosterRecord] {
        onlyGestaltMoonInjected ? slotItems.filter(\.isGestaltMoonOrigin) : slotItems
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    filters
                        .id("wallpaper-filters")
                    installedContent
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: selectedSlot) {
                proxy.scrollTo("wallpaper-filters", anchor: .top)
            }
        }
        .navigationDestination(item: $openedPosterID) { id in
            if let poster = store.records.first(where: { $0.id == id }) {
                WallpaperSnapshotView(poster: poster)
            } else {
                ContentUnavailableView(L("Wallpaper unavailable"), systemImage: "photo.stack")
            }
        }
        .themedScreenBackground(themeID)
        .navigationTitle(L("Installed Wallpapers"))
        .refreshable { await store.refresh() }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    Task { await store.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .accessibilityLabel(L("Refresh"))
                .disabled(store.isScanning || store.isRemoving)

                Button(isSelecting ? L("Done") : L("Select")) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isSelecting.toggle()
                        if !isSelecting {
                            selectedIDs.removeAll()
                        }
                    }
                }
                .disabled((!isSelecting && filteredItems.isEmpty) || store.isRemoving)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isSelecting {
                batchSelectionBar
            }
        }
        .overlay {
            if store.isRemoving {
                ZStack {
                    Color.black.opacity(0.28).ignoresSafeArea()
                    VStack(spacing: 12) {
                        ProgressView()
                            .controlSize(.large)
                        Text(L("Removing wallpapers…"))
                            .font(.subheadline.weight(.semibold))
                    }
                    .padding(24)
                    .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
        }
        .confirmationDialog(
            L("Remove selected wallpapers?"),
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(
                L("Remove (\(pendingDeleteTargets.count))"),
                role: .destructive
            ) {
                let targets = pendingDeleteTargets
                pendingDeleteTargets = []
                Task { await executeDelete(targets) }
            }
            Button(L("Cancel"), role: .cancel) {
                pendingDeleteTargets = []
            }
        } message: {
            Text(L("Removes the selected wallpapers from this device."))
        }
        .alert(L("Removed"), isPresented: $showRespringAlert) {
            Button(L("Respring Now")) {
                PosterBoardBridge.shared.triggerRespring()
            }
            Button(L("Open PosterBoard")) {
                GestaltMoonShare.openPosterBoardApp()
            }
            Button(L("Later"), role: .cancel) {}
        } message: {
            Text(String(format: L("Removed %d wallpapers. Refresh SpringBoard to update the gallery."), lastDeletedCount))
        }
        .alert(L("Action Failed"), isPresented: Binding(
            get: { errorAlertMessage != nil },
            set: { if !$0 { errorAlertMessage = nil } }
        )) {
            Button(L("OK"), role: .cancel) {}
        } message: {
            Text(errorAlertMessage ?? "")
        }
        .task {
            if store.records.isEmpty {
                await store.refresh()
            }
        }
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker(L("Collection"), selection: $selectedSlot) {
                ForEach(GestaltMoonPosterSlot.allCases) { slot in
                    Text(slot.shortLabel).tag(slot)
                }
            }
            .pickerStyle(.menu)
            Divider()
            Toggle(L("GestaltMoon wallpapers only"), isOn: $onlyGestaltMoonInjected)
            if isSelecting && !filteredItems.isEmpty {
                let visibleIDs = Set(filteredItems.map(\.id))
                let allSelected = visibleIDs.isSubset(of: selectedIDs)
                Button(allSelected ? L("Deselect Visible") : L("Select All Visible")) {
                    if allSelected {
                        selectedIDs.subtract(visibleIDs)
                    } else {
                        selectedIDs.formUnion(visibleIDs)
                    }
                    GestaltMoonHaptics.selection()
                }
            }
        }
        .padding(16)
        .gestaltmoonPanel()
    }

    @ViewBuilder
    private var installedContent: some View {
        if store.isScanning && store.records.isEmpty {
            ProgressView(L("Scanning installed wallpapers…"))
                .frame(maxWidth: .infinity)
        } else if let err = store.lastError, filteredItems.isEmpty {
            ContentUnavailableView {
                Label(L("Couldn’t Load Installed Wallpapers"), systemImage: "exclamationmark.shield")
            } description: {
                Text(err)
            } actions: {
                Button(L("Retry Scan"), systemImage: "arrow.clockwise") {
                    Task { await store.refresh() }
                }
                .buttonStyle(GestaltMoonActionStyle())
            }
        } else if store.records.isEmpty {
            ContentUnavailableView(L("No Installed Wallpapers"), systemImage: "photo.stack",
                                   description: Text(L("Pull down to refresh.")))
        } else if filteredItems.isEmpty {
            ContentUnavailableView(L("No Wallpapers Match Filter"), systemImage: "photo.stack",
                                   description: Text(L("Choose a different collection or turn off the GestaltMoon filter.")))
        } else {
            if let error = store.lastError {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
            let visible = filteredItems
            collectionSummaryLayout {
                Text(selectedSlot.shortLabel)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Text(String(format: L("%d wallpapers"), visible.count))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            LazyVGrid(columns: interfaceSize.tileColumns(minimum: 148, textSize: typeSize),
                      alignment: .leading, spacing: 12) {
                ForEach(visible) { poster in
                    posterCard(poster)
                }
            }
        }
    }

    private func posterCard(_ poster: SystemPosterRecord) -> some View {
        let selected = isSelecting && selectedIDs.contains(poster.id)
        return Button {
            if isSelecting {
                GestaltMoonHaptics.selection()
                if selected {
                    selectedIDs.remove(poster.id)
                } else {
                    selectedIDs.insert(poster.id)
                }
            } else {
                openedPosterID = poster.id
            }
        } label: {
            posterTile(poster, selected: selected)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("wallpaper-card-" + poster.id)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .contextMenu {
            if !isSelecting {
                Button(L("Copy UUID"), systemImage: "doc.on.doc") {
                    UIPasteboard.general.string = poster.uuid
                    GestaltMoonHaptics.notify(.success)
                }
                Button(L("Delete from System"), systemImage: "trash", role: .destructive) {
                    requestDelete([poster])
                }
            }
        }
    }

    private func posterTile(_ poster: SystemPosterRecord, selected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay {
                    InstalledPosterThumbnail(poster: poster, contentMode: .fill)
                }
                .clipped()
                .overlay(alignment: .topTrailing) {
                    if isSelecting {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(selected ? Color.accentColor : Color.primary)
                            .frame(width: 34, height: 34)
                            .background(.regularMaterial, in: Circle())
                            .padding(8)
                    }
                }
                .accessibilityHidden(true)

            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(poster.title)
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    if poster.isGestaltMoonOrigin || poster.sectionTitle != poster.title {
                        Text(poster.isGestaltMoonOrigin ? Brand.name : poster.sectionTitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                if !isSelecting {
                    Image(systemName: "chevron.forward")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .gestaltmoonPanel(20)
        .clipShape(.rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(selected ? Color.accentColor : Color.primary.opacity(0.08),
                              lineWidth: selected ? 2 : 1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .combine)
        .contentShape(.rect(cornerRadius: 20))
    }

    private var collectionSummaryLayout: AnyLayout {
        if interfaceSize == .large || typeSize >= .xLarge {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
        }
        return AnyLayout(HStackLayout(spacing: 8))
    }

    private var batchSelectionBar: some View {
        let targets = filteredItems.filter { selectedIDs.contains($0.id) }
        return collectionSummaryLayout {
            Text(L("\(targets.count) Selected"))
                .font(.subheadline.weight(.semibold))
            Button(role: .destructive) {
                requestDelete(targets)
            } label: {
                Label(L("Delete Selected"), systemImage: "trash.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(targets.isEmpty ? Color.gray.opacity(0.3) : Color.red, in: Capsule())
                    .foregroundStyle(.white)
            }
            .disabled(targets.isEmpty || store.isRemoving)
            .buttonStyle(GestaltMoonTapButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
    }

    private func requestDelete(_ targets: [SystemPosterRecord]) {
        guard !targets.isEmpty else { return }
        GestaltMoonHaptics.impact(.medium)
        pendingDeleteTargets = targets
        showDeleteConfirm = true
    }

    private func executeDelete(_ targets: [SystemPosterRecord]) async {
        do {
            let deleted = try await store.remove(targets)
            GestaltMoonHaptics.notify(.success)
            let deletedSet = Set(targets.map(\.id))
            selectedIDs.subtract(deletedSet)
            if selectedIDs.isEmpty {
                isSelecting = false
            }
            lastDeletedCount = deleted
            showRespringAlert = true
        } catch {
            GestaltMoonHaptics.notify(.error)
            errorAlertMessage = error.localizedDescription
        }
    }
}

struct InstalledPosterThumbnail: View {
    let poster: SystemPosterRecord
    let contentMode: ContentMode
    @State private var image: UIImage?
    @State private var loadedPoster: SystemPosterRecord?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(colors: [.accentColor.opacity(0.32), .indigo.opacity(0.15)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                } else {
                    Image(systemName: poster.symbolName)
                        .font(.largeTitle.weight(.light))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .task(id: poster) {
            guard loadedPoster != poster else { return }
            image = nil
            let data = await InstalledPosterThumbnails.shared.data(for: poster)
            guard !Task.isCancelled else { return }
            image = data.flatMap { UIImage(data: $0) }
            loadedPoster = poster
        }
    }
}
