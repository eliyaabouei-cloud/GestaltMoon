import SwiftUI
import PartyUI

private extension mg_tweak.InfoType {
    var party_info_type: ToggleInfoType {
        switch self {
            case .info: return .info
            case .warning, .error: return .warning
        }
    }
}

/// Wraps a binding so its setter plays a tap sound — used for
/// TweakToggle so flipping a switch gives audible feedback
/// without breaking the underlying binding.
private func sounding<T>(_ binding: Binding<T>) -> Binding<T> {
    Binding(
        get: { binding.wrappedValue },
        set: { newValue in
            SoundEffects.playTap()
            binding.wrappedValue = newValue
        }
    )
}

struct TweakToggle: View {
    let title: String

    var body: some View {
        if let tweak = tweak(title) {
            PlainToggle(
                text: tweak.title,
                infoType: tweak.info_t?.party_info_type ?? .none,
                infoMessage: tweak.info_msg ?? "",
                minSupportedVersion: tweak.minv ?? 0.0,
                isOn: sounding(mg_tweak_binding(tweak))
            )
        }
    }
}

fileprivate func mg_ui_state() -> (String, Bool, String, String) {
    (selected_st, enable_device_name, mg_device_name, product_type)
}

fileprivate func mg_apply_ui_state(_ selected: String, _ enableName: Bool, _ deviceName: String, _ product: String) {
    selected_st = selected
    enable_device_name = enableName
    mg_device_name = deviceName
    product_type = product
}

struct GestaltView: View {
    @EnvironmentObject var state: AppState

    @State private var selected_st: String = "og"
    @State private var enable_device_name: Bool = false
    @State private var mg_device_name: String = ""
    @State private var product_type: String = ""
    @State private var tweak_version: Int = 0

    var body: some View {
        NavigationStack {
            List {
                if !is_valid || is_empty {
                    Section {
                        if is_empty {
                            PlainAlert(title: "Do not reboot!", icon: "exclamationmark.triangle.fill", text: "Your MobileGestalt.plist seems to be empty.", color: Color.yellow)
                        }

                        if !is_valid {
                            PlainAlert(title: "Do not reboot!", icon: "exclamationmark.triangle.fill", text: "Your MobileGestalt.plist seems to be invalid.", color: Color.yellow)
                        }
                    } header: {
                        Label("Warning", systemImage: "exclamationmark.triangle")
                    } footer: {
                        Text("Rebooting now might cause a bootloop. Try pressing 'Revert Tweaks'. If the warnings dont go away after that, you're fucked.")
                    }
                }

                Section {
                    Button {
                        SoundEffects.playTap()
                        mg_apply_ui_state(selected_st, enable_device_name, mg_device_name, product_type)
                        mg_apply()
                        tweak_version += 1
                    } label: {
                        Text("Apply Tweaks")
                    }
                    .wtCardCornerFriends(variant: 0)

                    Button {
                        SoundEffects.playTap()
                        mg_revert()
                        tweak_version += 1
                    } label: {
                        Text("Revert Tweaks")
                    }
                    .wtCardCornerFriends(variant: 1)

                    Button {
                        SoundEffects.playTap()
                        state.respring()
                    } label: {
                        Text("Respring")
                    }
                    .wtCardCornerFriends(variant: 2)
                } footer: {
                    Text("**WARNING:** These tweaks have the capability to break features on your device or softbrick it if misused!")
                }

                Section {
                    Picker(selection: $selected_st) {
                        Text("Original (\(og_st))").tag("og")

                        if is_device_good() {
                            Text("Disable Dynamic Island").tag("no_dynamic_island")
                        }

                        Text("iPhone 14 Pro").tag("14p")
                        Text("iPhone 14 Pro Max").tag("14pm")
                        Text("iPhone 15 Pro Max").tag("15pm")

                        if doubleSystemVersion() >= 18.0 {
                            Text("iPhone 16 Pro").tag("16p")
                            Text("iPhone 16 Pro Max").tag("16pm")
                        }

                        if doubleSystemVersion() >= 26.0 {
                            Text("iPhone Air").tag("air")
                        }

                        if doubleSystemVersion() >= 27.0 {
                            Text("iPhone Duo").tag("duo")
                        }

                        if has_home_button() {
                            Text("iPhone X Gestures").tag("x")
                        }
                    } label: {
                        HStack {
                            Text("Subtype")
                            Spacer()
                        }
                    }
                    .onChange(of: selected_st) { _, _ in
                        SoundEffects.playTap()
                    }
                    .wtCardCornerFriends(variant: 3)

                    Toggle("Custom Device Name", isOn: $enable_device_name)
                        .onChange(of: enable_device_name) { _, _ in
                            SoundEffects.playTap()
                        }
                        .wtCardCornerFriends(variant: 4)

                    if enable_device_name {
                        TextField("Device Name", text: $mg_device_name)
                    }
                } header: {
                    Label("Device Artwork", systemImage: "paintbrush.pointed")
                }

                Section {
                    TweakToggle(title: "Enable Dynamic Island Capability")
                    ConditionalFixButton(
                        tweakTitle: "Enable Dynamic Island Capability",
                        label: "Fix Status Bar!",
                        alertTitle: "Fix Status Bar",
                        alertMessage: "1. Use the iPhone 16 Pro subtype.\n2. Settings > Appearance > Display Zoom > Large Text, then go Back and set Text Size to Small (optional)."
                    )
                    TweakToggle(title: "Always-On Display")
                    TweakToggle(title: "AOD Vibrancy")
                    TweakToggle(title: "Disable Wallpaper Parallax")
                    TweakToggle(title: "Charge Limit Menu")
                    TweakToggle(title: "Boot & Shutdown Chime")
                    TweakToggle(title: "Enable Liquid Glass Low-Performance Mode")
                    TweakToggle(title: "Disable Liquid Glass Low-Performance Mode")
                } header: {
                    Label("Software-Oriented Features", systemImage: "gearshape")
                }

                Section {
                    TweakToggle(title: "iPhone 16 Camera Control Settings")
                    TweakToggle(title: "Action Button Settings")
                    TweakToggle(title: "Collision SOS")
                    if has_home_button() {
                        TweakToggle(title: "Tap to Wake")
                    }
                    TweakToggle(title: "Pulse Width Modulation")
                } header: {
                    Label("Hardware-Oriented Features", systemImage: "iphone")
                }

                Section {
                    TweakToggle(title: "Security Research Device Mode")
                    TweakToggle(title: "Disable Region Restrictions")
                    TweakToggle(title: "Apple Intelligence")
                    ConditionalFixButton(
                        tweakTitle: "Apple Intelligence",
                        label: "Fix Apple Intelligence Here!",
                        alertTitle: "Fix Apple Intelligence",
                        alertMessage: "1. Open the Translate app, delete the downloaded English (US) language, then download it again.\n2. Go to Settings > General > Language & Region, change the region from United States to another country, then change it back to United States.\n3. Turn off Low Power Mode (Settings > Battery).\n4. Connect to Wi-Fi (and keep your iPhone charging) while Apple Intelligence finishes downloading."
                    )

                    HStack(spacing: 10) {
                        Picker("Spoofing", selection: $product_type) {
                            Text("Default").tag(machine_name())
                            if UIDevice.current.userInterfaceIdiom == .pad {
                                if doubleSystemVersion() >= 17.4 {
                                    Text("iPad Pro 11-inch (M4)").tag("iPad16,3")
                                    Text("iPad Pro 11-inch (M4, Cellular)").tag("iPad16,4")
                                }
                                Text("iPad Pro 11-inch (4th Gen)").tag("iPad14,3")
                                Text("iPad Pro 11-inch (4th Gen, Cellular)").tag("iPad14,4")
                            } else {
                                Text("iPhone 15 Pro").tag("iPhone16,1")
                                Text("iPhone 15 Pro Max").tag("iPhone16,2")
                                if doubleSystemVersion() >= 18.0 {
                                    Text("iPhone 16").tag("iPhone17,3")
                                    Text("iPhone 16 Plus").tag("iPhone17,4")
                                    Text("iPhone 16 Pro").tag("iPhone17,1")
                                    Text("iPhone 16 Pro Max").tag("iPhone17,2")
                                }
                                if doubleSystemVersion() >= 19.0 {
                                    Text("iPhone 17").tag("iPhone18,3")
                                    Text("iPhone 17 Pro").tag("iPhone18,1")
                                    Text("iPhone 17 Pro Max").tag("iPhone18,2")
                                    Text("iPhone Air").tag("iPhone18,4")
                                }
                                if doubleSystemVersion() >= 27.0 {
                                    Text("iPhone 18 Pro").tag("iPhone19,2")
                                    Text("iPhone 18 Pro Max").tag("iPhone19,7")
                                    Text("iPhone Duo").tag("iPhone19,4")
                                }
                            }
                        }
                        .onChange(of: product_type) { _, _ in
                            SoundEffects.playTap()
                        }

                        Button {
                            SoundEffects.playTap()
                            Alertinator.shared.alert(
                                title: "Device Spoofing Info",
                                body: "Only spoof your device model if you want to download Apple Intelligence. This may break Face ID. If you decide to unspoof and want to keep Apple Intelligence, do NOT re-enter the Apple Intelligence & Siri menu in Settings."
                            )
                        } label: {
                            Image(systemName: "info.circle")
                                .frame(width: 24, height: 22)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Label("Eligibility", systemImage: "checklist")
                }

                Section {
                    TweakToggle(title: "Allow iPad Apps")
                    TweakToggle(title: "Apple Pencil Settings")

                    if UIDevice.current.userInterfaceIdiom == .pad {
                        TweakToggle(title: "Stage Manager Support")
                    }

                    TweakToggle(title: "Enable iPadOS Mode")
                        .disabled({
                            let cache_extra = mg_dict_now["CacheExtra"] as? [String: Any]
                            return cache_extra?["+3Uf0Pm5F8Xy7Onyvko0vA"] as? String != "iPhone"
                        }())
                } header: {
                    Label("iPadOS Features", systemImage: "ipad")
                }

                Section {
                    TweakToggle(title: "Internal Storage View")
                    TweakToggle(title: "Internal Features")
                    TweakToggle(title: "Apple Internal Install")
                } header: {
                    Label("Internal", systemImage: "ant")
                }
            }
            .navigationTitle("MobileGestalt")
            .tint(Color("AccentColor"))
            .onAppear { SoundEffects.playTap() }
            .task {
                mg_load()
                while is_loading {
                    try? await Task.sleep(for: .milliseconds(50))
                }
                let s = mg_ui_state()
                selected_st = s.0
                enable_device_name = s.1
                mg_device_name = s.2
                product_type = s.3
            }
        }
    }
}

// MARK: - Conditional Fix Button
//
// Appears only when the given tweak is on. Uses TimelineView to poll
// because mg_dict_now isn't SwiftUI-observed — flipping the toggle
// wouldn't otherwise update this row until the next full body render.
private struct ConditionalFixButton: View {
    let tweakTitle: String
    let label: String
    let alertTitle: String
    let alertMessage: String

    @State private var showAlert = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.75)) { _ in
            if let t = tweak(tweakTitle),
               mg_tweak_binding(t).wrappedValue {                Button {
                    SoundEffects.playTap()
                    showAlert = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .foregroundStyle(.orange)
                            .frame(width: 22)
                        Text(label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.accentColor)
                        Spacer()
                        Image(systemName: "info.circle")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK") { SoundEffects.playTap() }
        } message: {
            Text(alertMessage)
        }
    }
}
