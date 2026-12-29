// SPDX-License-Identifier: GPL-3.0-only
//
//  ThemesView.swift
//  Themes tab: icon, passcode and dialer artwork.
//

import SwiftUI

struct ThemesView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        GestaltMoonCategoryList(
            titleKey: "Themes",
            heroIcon: "paintpalette.fill",
            heroTint: .pink,
            heroSubtitleKey: "Icon, passcode & dialer artwork",
            entries: [
                GestaltMoonToolEntry(icon: "app.badge.checkmark", tint: .pink,
                    title: L("Icon Themes"), detail: L("Theme your app icons & auto-hide originals"),
                    destination: AnyView(IconThemeTool())),
                GestaltMoonToolEntry(icon: "circle.grid.3x3.fill", tint: .purple,
                    title: L("Passcode Theme"), detail: L("Customize system passcode key artwork"),
                    destination: AnyView(LockScreenTool(refreshSpringBoard: { model.respring() }))),
                GestaltMoonToolEntry(icon: "circle.grid.cross.fill", tint: .green,
                    title: L("Dialer Theme"), detail: L("Replace the Phone dialpad key artwork"),
                    destination: AnyView(DialerThemeTool())),
                GestaltMoonToolEntry(icon: "creditcard.fill", tint: .green,
                    title: L("Wallet Card Face"), detail: L("Replace Wallet pass artwork"),
                    destination: AnyView(WalletCardTool())),
            ])
    }
}
