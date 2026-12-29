// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

struct StudioHomeView: View {
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var presetColumns: [GridItem] {
        interfaceSize.tileColumns(minimum: 152, textSize: dynamicTypeSize)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                GestaltMoonTabHero(icon: "wand.and.stars", tint: .purple,
                             title: L("GestaltMoon Studio"), detail: L("Create depth, morph & video wallpapers"))

                VStack(spacing: 10) {
                    NavigationLink {
                        MorphEditorView()
                    } label: {
                        creationRow(icon: "rectangle.on.rectangle.angled", tint: .purple,
                                    title: L("Morph & Depth"), detail: L("Create a transition between two photos."))
                    }
                    NavigationLink {
                        VideoEditorView()
                    } label: {
                        creationRow(icon: "film", tint: .cyan,
                                    title: L("Video Wallpaper"), detail: L("Turn a short clip into a moving Lock Screen."))
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 12) {
                    Text(L("Landscape Presets"))
                        .font(.title3.bold())
                        .accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: presetColumns, alignment: .leading, spacing: 12) {
                        ForEach(SampleArtGenerator.allDemos) { demo in
                            NavigationLink {
                                MorphEditorView(initialDemo: demo)
                            } label: {
                                StudioPresetTile(demo: demo)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .frame(maxWidth: 700)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
        }
        .gestaltmoonScreen()
        .navigationTitle(L("GestaltMoon Studio"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func creationRow(icon: String, tint: Color, title: String, detail: String) -> some View {
        HStack(spacing: 8) {
            ToolRow(icon: icon, tint: tint, title: title, detail: detail)
            Image(systemName: "chevron.forward")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .gestaltmoonPanel()
        .contentShape(RoundedRectangle(cornerRadius: 18))
    }
}

private struct StudioPresetTile: View {
    let demo: BuiltInDemoPack
    @State private var lock: UIImage?
    @State private var unlock: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 2) {
                thumbnail(lock, label: L("Lock"))
                thumbnail(unlock, label: L("Unlock"))
            }
            .clipShape(RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(demo.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(demo.recommendedPreset.title)
                    .font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(8)
        .gestaltmoonPanel()
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
        .task(id: demo.id) {
            let id = demo.id
            let images = await Task.detached(priority: .userInitiated) {
                (SampleArtGenerator.loadThumbnailImage(named: "\(id)_thumb_lock.jpg"),
                 SampleArtGenerator.loadThumbnailImage(named: "\(id)_thumb_unlock.jpg"))
            }.value
            guard !Task.isCancelled else { return }
            (lock, unlock) = images
        }
    }

    private func thumbnail(_ image: UIImage?, label: String) -> some View {
        VStack(spacing: 4) {
            Rectangle()
                .fill(.secondary.opacity(0.12))
                .aspectRatio(0.64, contentMode: .fit)
                .overlay {
                    if let image { Image(uiImage: image).resizable().scaledToFill() }
                }
                .clipped()
            Text(label)
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}
