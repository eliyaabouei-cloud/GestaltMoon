import SwiftUI
import PartyUI

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @AppStorage("ignore_failure") private var ignore_failure = false
    
    @State private var is_valid: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                } header: {
                }
                
                Section {
                    NavigationLink {
                        GestaltView()
                    } label: {
                        HStack {
                            Text("MobileGestalt")
                            if state.granting_mg {
                                Spacer()
                                ProgressView()
                                    .tint(Color.primary)
                            }
                        }
                    }
                    .disabled((state.mg_granted != true) && !ignore_failure)
                    
                    NavigationLink {
                        PosterView()
                    } label: {
                        HStack {
                            Text("PosterBoard")
                            if state.granting_pb {
                                Spacer()
                                ProgressView()
                                    .tint(Color.primary)
                            }
                        }
                    }
                    .disabled((state.pb_granted != true) && !ignore_failure)
                    
                    NavigationLink {
                        SantanderView()
                    } label: {
                        HStack {
                            Text("HouseArrest")
                            if state.granting_apps {
                                Spacer()
                                ProgressView()
                                    .tint(Color.primary)
                            }
                        }
                    }
                    .disabled((state.apps_granted != true) && !ignore_failure)
                } header: {
                    Label("Tweaks", systemImage: "paintbrush")
                }
                
                Section {
                    NavigationLink {
                        CEView()
                    } label: {
                        Text("CacheExtra Fields")
                    }
                } header: {
                    Label("Advanced", systemImage: "wrench.and.screwdriver")
                } footer: {
                    Text("Only Use These Tweaks If You Know What You're Doing.\nYou Could Break SSomething Irreversibly.")
                }
            }
            .navigationTitle("GestaltMoon")
            .tint(Color("AccentColor"))
                        }
                    }
                }
