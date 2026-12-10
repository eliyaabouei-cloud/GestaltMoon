import SwiftUI
import UniformTypeIdentifiers
import SafariServices
import PartyUI

struct PosterView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var state: AppState

    @State private var show_importer: Bool = false
    @State private var show_explorer: Bool = false
    @State private var busy = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        SoundEffects.playTap()
                        apply()
                    } label: {
                        HStack {
                            if busy {
                                ProgressView()
                            }

                            Text("Apply")
                        }
                    }
                    .disabled(state.poster_files.isEmpty || busy)
                    .wtCardCornerFriends(variant: 0)

                    if false {
                        Button {
                            SoundEffects.playTap()
                            reset()
                        } label: {
                            Text("Reset")
                        }
                        .disabled(busy)
                        .wtCardCornerFriends(variant: 1)
                    }
                }

                Section {
                    Button {
                        SoundEffects.playTap()
                        show_importer = true
                    } label: {
                        Text("Import Tendies")
                    }
                    .disabled(busy)
                    .wtCardCornerFriends(variant: 2)

                    Button {
                        SoundEffects.playTap()
                        show_explorer = true
                    } label: {
                        Text("Explore Tendies")
                    }
                    .disabled(busy)
                    .wtCardCornerFriends(variant: 3)
                } footer: {
                    Text("Import up to 5 wallpaper packs.\n**NOTE:** Importing more than 5 tendies at once is not a good idea and importing more than 15 is a TERRIBLE idea. Dont say I didnt warn you.")
                }

                if !state.poster_files.isEmpty {
                    Section {
                        ForEach(Array(state.poster_files.enumerated()), id: \.element) { index, url in
                            Text(url.lastPathComponent)
                                .wtCardCornerFriends(variant: index)
                        }
                        .onDelete { offsets in
                            SoundEffects.playTap()
                            state.remove_poster_files(at: offsets)
                        }
                    } header: {
                        Label("Imported", systemImage: "document.on.document")
                    }
                }
            }
            .navigationTitle("PosterBoard")
            .onAppear { SoundEffects.playTap() }
            .sheet(isPresented: $show_explorer) {
                TendiesView()
            }
            .fileImporter(isPresented: $show_importer, allowedContentTypes: [.data], allowsMultipleSelection: true) { result in
                switch result {
                case .success(let urls):
                    urls.forEach { state.append_poster_file($0) }
                case .failure(let error):
                    print("(pb) import failed: \(error)")
                }
            }
        }
    }

    private func apply() {
        busy = true
        do {
            let count = try pb.apply(at: state.poster_files)
            print("(pb) applied \(count) descriptor(s).")
            busy = false
            Alertinator.shared.alert(
                title: "Successfully applied PosterBoard!",
                body: "For changes to take effect:\n1. Click 'Open' to launch Posterboard\n2. Close it from the App Switcher",
                actionLabel: "Open",
                action: {

                    let cls = objc_getClass("LSApplicationWorkspace") as? NSObject
                    let ws = cls?.perform(Selector(("defaultWorkspace"))).takeUnretainedValue()
                    _ = ws?.perform(Selector(("openApplicationWithBundleID:")), with: "com.apple.PosterBoard")
                }
            )
        } catch {
            print("(pb) failed: \(error.localizedDescription)\n")
            busy = false
            Alertinator.shared.alert(
                title: "Failed To Apply PosterBoard!",
                body: "Restart The App And Try Again"
            )
        }
    }

    private func reset() {
        busy = true
        do {
            try pb.reset()
            print("(pb) reset done.")
            busy = false
            Alertinator.shared.alert(
                title: "Successfully reverted PosterBoard!",
                body: "Respring your device for changes to take effect.",
                actionLabel: "Respring",
                action: {
                    state.respring()
                }
            )
        } catch {
            print("(pb) failed: \(error.localizedDescription)")
            busy = false
            Alertinator.shared.alert(
                title: "Failed To Revert PosterBoard!",
                body: "Restart The App And Try Again"
            )
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
