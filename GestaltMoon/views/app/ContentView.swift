import SwiftUI
import PartyUI

struct BundledPackage: Identifiable {
    let fileName: String
    let url: URL
    let size: Int64
    var id: String { fileName }

    var displayName: String {
        fileName
            .replacingOccurrences(of: "3105-", with: "")
            .split(separator: "-")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }
}

enum BundledPackagesStore {
    static let fileNames: [String] = [
        "3105-capcut-pro", "3105-dazz-cam-pro", "3105-fimo", "3105-hangrong",
        "3105-iscreen", "3105-iscreen-appgroup", "3105-locket", "3105-pvz",
        "3105-subway-surf", "3105-wbf", "3105-widgy",
        "3105-pubg-46-owen-basic-global", "3105-pubg-46-owen-basic-kr",
        "3105-pubg-46-owen-basic-vng", "3105-pubg-46-owen-basic-imobile",
        "3105-pubg-46-owen-basic-rekoo",
        "3105-pubg-free-v1-46-global", "3105-pubg-free-v1-46-kr", "3105-pubg-free-v1-46-vng",
        "3105-pubg-free-v2-global", "3105-pubg-free-v2-kr", "3105-pubg-free-v2-vng",
        "3105-mod-skin-lq-6-9", "3105-mod-skin-lq-14-9",
    ]

    static func loadAll() -> [BundledPackage] {
        var out: [BundledPackage] = []
        for name in fileNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "zip") else {
                print("[Repository] missing bundled zip: \(name).zip")
                continue
            }
            let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
            out.append(BundledPackage(fileName: name, url: url, size: size))
        }
        return out
    }
}

private func bundledSizeString(_ bytes: Int64) -> String {
    let f = ByteCountFormatter()
    f.countStyle = .file
    return f.string(fromByteCount: bytes)
}

struct RepositoryView: View {
    @State private var packages: [BundledPackage] = []
    @State private var search = ""

    private var filtered: [BundledPackage] {
        guard !search.isEmpty else { return packages }
        return packages.filter {
            $0.displayName.localizedCaseInsensitiveContains(search) ||
            $0.fileName.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        List {
            if packages.isEmpty {
                ContentUnavailableView(
                    "No packages bundled",
                    systemImage: "shippingbox",
                    description: Text("Add the 3105-*.zip files to the app target's Copy Bundle Resources.")
                )
            } else if filtered.isEmpty {
                ContentUnavailableView.search(text: search)
            } else {
                Section {
                    ForEach(filtered) { package in
                        ShareLink(item: package.url) {
                            HStack(spacing: 12) {
                                Image(systemName: "shippingbox.fill")
                                    .foregroundStyle(.tint)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(package.displayName)
                                        .foregroundStyle(.primary)
                                    Text(bundledSizeString(package.size))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .simultaneousGesture(TapGesture().onEnded { _ in SoundEffects.playTap() })
                    }
                } footer: {
                    Text("Tap a package to save it to Files or share it to another app.")
                }
            }
        }
        .searchable(text: $search, prompt: "Search packages")
        .navigationTitle("Adnan.120hz Repository")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            SoundEffects.playTap()
            if packages.isEmpty {
                packages = BundledPackagesStore.loadAll()
            }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var state: AppState

    @AppStorage("ignore_failure") private var ignore_failure = false
    @AppStorage("wt.soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("wt.mascotsEnabled") private var mascotsEnabled = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { GestaltView() } label: {
                        Text("MobileGestalt")
                    }
                    .wtCardCornerFriends(variant: 0)

                    NavigationLink { PosterView() } label: {
                        Text("PosterBoard")
                    }
                    .wtCardCornerFriends(variant: 1)

                    NavigationLink { SantanderView() } label: {
                        Text("HouseArrest")
                    }
                    .wtCardCornerFriends(variant: 2)

                    NavigationLink { CEView() } label: {
                        Text("CacheExtra")
                    }
                    .wtCardCornerFriends(variant: 3)
                } header: {
                    Label("Tweaks", systemImage: "paintbrush")
                }

                Section {
                    NavigationLink { AirliftView() } label: {
                        HStack {
                            Image(systemName: "paperplane.fill")
                                .foregroundStyle(.tint)
                                .frame(width: 22)
                            Text("AirLift")
                        }
                    }
                    .wtCardCornerFriends(variant: 4)

                    NavigationLink { AirliftWalletView() } label: {
                        HStack {
                            Image(systemName: "creditcard.fill")
                                .foregroundStyle(.tint)
                                .frame(width: 22)
                            Text("AirLift Wallet")
                        }
                    }
                    .wtCardCornerFriends(variant: 5)

                    NavigationLink { AirliftPasscodeView() } label: {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.tint)
                                .frame(width: 22)
                            Text("AirLift Passcode")
                        }
                    }
                    .wtCardCornerFriends(variant: 6)

                    NavigationLink { PairingView() } label: {
                        HStack {
                            Image(systemName: "link.circle.fill")
                                .foregroundStyle(.tint)
                                .frame(width: 22)
                            Text("Pairing")
                        }
                    }
                    .wtCardCornerFriends(variant: 7)
                } header: {
                    Label("AirLift", systemImage: "paperplane")
                }

                Section {
                    NavigationLink { RepositoryView() } label: {
                        HStack {
                            Text("Adnan.120hz Repository")
                            Spacer()
                            Image(systemName: "shippingbox")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .wtCardCornerFriends(variant: 8)
                } header: {
                    Label("Packages", systemImage: "shippingbox")
                }

                Section {
                    Toggle(isOn: $soundEffectsEnabled) {
                        HStack {
                            Image(systemName: soundEffectsEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                .foregroundStyle(.secondary)
                                .frame(width: 22)
                            Text("Sound Effect")
                        }
                    }
                    .onChange(of: soundEffectsEnabled) { _, newValue in
                        if newValue { SoundEffects.playTap() }
                    }
                    .wtCardCornerFriends(variant: 9)

                    Toggle(isOn: $mascotsEnabled) {
                        HStack {
                            Image(systemName: mascotsEnabled ? "face.smiling.fill" : "face.smiling")
                                .foregroundStyle(.secondary)
                                .frame(width: 22)
                            Text("Show Mascots")
                        }
                    }
                    .wtCardCornerFriends(variant: 10)
                } header: {
                    Label("Settings", systemImage: "slider.horizontal.3")
                }
            }
            .navigationTitle("GestaltMoon")
            .tint(Color("AccentColor"))
        }
    }
}
