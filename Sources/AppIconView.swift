// SPDX-License-Identifier: GPL-3.0-only
//
//  AppIconView.swift
//  App icons by bundle ID: the system icon API first where appropriate, then
//  the public App Store API with App Group/extension parent fallback, cached
//  on disk. Apps with no usable icon fall back to a letter avatar.
//

import SwiftUI
import UIKit

enum IconStore {
    private static let missKey = "gestaltmoonIconMisses"
    private static let retryAfter: TimeInterval = 3 * 24 * 3600

    static let directory: URL = {
        let url = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AppIcons", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    private static func file(_ id: String) -> URL {
        directory.appendingPathComponent(id.replacingOccurrences(of: "/", with: "_") + ".png")
    }

    static func cached(_ id: String) -> UIImage? {
        UIImage(contentsOfFile: file(id).path)
    }

    static func recentlyMissed(_ id: String) -> Bool {
        guard let misses = UserDefaults.standard.dictionary(forKey: missKey) as? [String: Double],
              let when = misses[id] else { return false }
        return Date().timeIntervalSince1970 - when < retryAfter
    }

    static func markMissed(_ id: String) {
        var misses = UserDefaults.standard.dictionary(forKey: missKey) as? [String: Double] ?? [:]
        misses[id] = Date().timeIntervalSince1970
        UserDefaults.standard.set(misses, forKey: missKey)
    }

    private static func save(_ image: UIImage, for id: String) {
        guard let png = image.pngData() else { return }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? png.write(to: file(id), options: .atomic)
    }

    /// Bundle ids to try for an icon, closest first. App Groups and extension
    /// ids are not App Store apps: WQ Files strips a group prefix and climbs
    /// to the parent app. This keeps the real app icon on those rows instead
    /// of a letter avatar.
    private static func candidates(for id: String) -> [String] {
        var base = id
        for prefix in ["group.", "systemgroup."] where base.hasPrefix(prefix) {
            base = String(base.dropFirst(prefix.count))
            break
        }
        var out = [base]
        var parts = base.split(separator: ".")
        while parts.count > 3 {
            parts.removeLast()
            let parent = parts.joined(separator: ".")
            if !out.contains(parent) { out.append(parent) }
        }
        return out
    }

    /// The system's own icon API used by GestaltMoon's System Apps screen. It can
    /// answer for installed and built-in apps even when the bundle container
    /// is outside hotd0g's reach; the App Store remains the fallback.
    private static func localIcon(for id: String) -> UIImage? {
        guard id.contains(".") else { return nil }
        guard let image = GestaltMoonSystemAppIcon(id), image.size.width >= 20, image.size.height >= 20 else {
            return nil
        }
        save(image, for: id)
        return image
    }

    private static func localIconChain(_ ids: [String]) -> UIImage? {
        for id in ids {
            if let hit = cached(id) { return hit }
            if let image = localIcon(for: id) { return image }
        }
        return nil
    }

    private static func storeIconChain(_ ids: [String], requested: String) async -> UIImage? {
        for id in ids {
            if let hit = cached(id) { return hit }
            if recentlyMissed(id) { continue }
            if let image = await fetch(id) {
                if id != requested { save(image, for: requested) }
                return image
            }
        }
        return nil
    }

    // MARK: - Bundle icons (broad file access only)

    private static let bundleLock = NSLock()
    private static var bundleDirs: [String: String]?

    /// Whether GestaltMoon currently has broad file access — the Terminus route on
    /// iOS 27.0–27.2.1, a broad imported token, or an unsandboxed build. Only
    /// then are other apps' bundles under /var/containers readable.
    private static var canReadBundles: Bool {
        TerminusAccess.isActive || Hotd0g.hasBroadToken
    }

    private static func bundleDirMap() -> [String: String] {
        bundleLock.lock(); defer { bundleLock.unlock() }
        if let map = bundleDirs { return map }
        var map: [String: String] = [:]
        let fm = FileManager.default
        func scan(_ appDir: String) {
            let infoPath = appDir + "/Info.plist"
            try? Hotd0g.grant(appDir)
            let data = ((try? Hotd0g.readOptional(infoPath)) ?? nil) ?? (try? Data(contentsOf: URL(fileURLWithPath: infoPath)))
            guard let data,
                  let info = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
                  let bid = info["CFBundleIdentifier"] as? String, map[bid] == nil
            else { return }
            map[bid] = appDir
        }
        for root in ["/Applications", "/private/var/containers/Bundle/Application"] {
            try? Hotd0g.grant(root)
            guard let entries = try? fm.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries {
                let base = root + "/" + entry
                if entry.hasSuffix(".app") { scan(base); continue }
                try? Hotd0g.grant(base)
                if let inner = try? fm.contentsOfDirectory(atPath: base) {
                    for i in inner where i.hasSuffix(".app") { scan(base + "/" + i) }
                }
            }
        }
        bundleDirs = map
        return map
    }

    /// The real on-device icon PNG straight from an app's bundle. Covers
    /// sideloaded apps that are not on the App Store. Broad access only.
    private static func bundleIcon(for id: String) -> UIImage? {
        guard canReadBundles, id.contains("."), let dir = bundleDirMap()[id] else { return nil }
        let infoPath = dir + "/Info.plist"
        try? Hotd0g.grant(dir)
        let data = ((try? Hotd0g.readOptional(infoPath)) ?? nil) ?? (try? Data(contentsOf: URL(fileURLWithPath: infoPath)))
        guard let data,
              let info = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        else { return nil }
        var bases: [String] = []
        for key in ["CFBundleIcons", "CFBundleIcons~ipad"] {
            if let icons = info[key] as? [String: Any],
               let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
               let files = primary["CFBundleIconFiles"] as? [String] { bases += files }
        }
        if let files = info["CFBundleIconFiles"] as? [String] { bases += files }
        if let file = info["CFBundleIconFile"] as? String { bases.append(file) }
        var candidates: [String] = []
        for base in bases {
            if base.hasSuffix(".png") { candidates.append(base) }
            for suffix in ["@3x.png", "@2x.png", ".png", "@2x~ipad.png", "~ipad.png"] { candidates.append(base + suffix) }
        }
        for base in ["AppIcon60x60", "AppIcon", "Icon-60", "Icon"] {
            for suffix in ["@3x.png", "@2x.png", ".png"] { candidates.append(base + suffix) }
        }
        var seen = Set<String>()
        let fm = FileManager.default
        for name in candidates where seen.insert(name).inserted {
            let path = dir + "/" + name
            let bytes = ((try? Hotd0g.readOptional(path)) ?? nil) ?? fm.contents(atPath: path)
            if let bytes, let img = UIImage(data: bytes) { save(img, for: id); return img }
        }
        return nil
    }

    static func icon(for id: String) async -> UIImage? {
        guard id.contains(".") else { return nil }
        if let hit = cached(id) { return hit }
        if canReadBundles, let image = await Task.detached(priority: .utility, operation: { bundleIcon(for: id) }).value {
            return image
        }
        let ids = candidates(for: id)
        let preferLocal = id.hasPrefix("group.") || id.hasPrefix("systemgroup.")
            || (ids.first?.hasPrefix("com.apple.") ?? false)
        if preferLocal {
            if let image = localIconChain(ids) { return image }
        }
        if !recentlyMissed(id) {
            if let image = await storeIconChain(ids, requested: id) { return image }
            markMissed(id)
        }
        if !preferLocal {
            if let image = localIconChain(ids) { return image }
        }
        return nil
    }

    private struct Lookup: Decodable {
        struct Item: Decodable {
            let bundleId: String?
            let artworkUrl512: String?
            let artworkUrl100: String?
            let artworkUrl60: String?
        }
        let results: [Item]
    }

    private static var storefronts: [String] {
        var list: [String] = []
        if let region = Locale.current.region?.identifier.lowercased() { list.append(region) }
        if !list.contains("us") { list.append("us") }
        return list
    }

    /// Looks the bundle ID up in the App Store and downloads a 180 px icon.
    static func fetch(_ id: String) async -> UIImage? {
        let session = URLSession.shared
        for country in storefronts {
            var components = URLComponents(string: "https://itunes.apple.com/lookup")!
            components.queryItems = [
                URLQueryItem(name: "bundleId", value: id),
                URLQueryItem(name: "country", value: country),
                URLQueryItem(name: "entity", value: "software"),
            ]
            guard let url = components.url,
                  let (data, _) = try? await session.data(from: url),
                  let item = (try? JSONDecoder().decode(Lookup.self, from: data))?.results
                    .first(where: { $0.bundleId == nil || $0.bundleId?.caseInsensitiveCompare(id) == .orderedSame }),
                  var artwork = item.artworkUrl512 ?? item.artworkUrl100 ?? item.artworkUrl60
            else { continue }
            if let range = artwork.range(of: #"\d+x\d+bb\.(jpg|png)$"#, options: .regularExpression) {
                artwork.replaceSubrange(range, with: "180x180bb.png")
            }
            guard let imageURL = URL(string: artwork),
                  let (imageData, _) = try? await session.data(from: imageURL),
                  let image = UIImage(data: imageData) else { continue }
            if let png = image.pngData() {
                try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                try? png.write(to: file(id), options: .atomic)
            }
            return image
        }
        return nil
    }
}

/// Square app icon for a bundle ID, with a colored letter avatar while/if the
/// store lookup has no match.
struct AppIconView: View {
    let bundleID: String
    let name: String
    var size: CGFloat = 36
    var scalesWithInterface = true

    @State private var image: UIImage?
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize

    private var letter: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.first ?? bundleID.first ?? "?").uppercased()
    }

    private var tint: Color {
        let palette: [Color] = [.blue, .teal, .indigo, .purple, .pink, .orange, .green, .cyan]
        var hash = 5381
        for b in bundleID.utf8 { hash = (hash &* 33) ^ Int(b) }
        return palette[Int(hash.magnitude % UInt(palette.count))]
    }

    private var iconSize: CGFloat { scalesWithInterface ? interfaceSize.points(size) : size }
    private var corner: CGFloat { iconSize * 0.225 }

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(tint.gradient)
                    .overlay(
                        Text(letter)
                            .font(.system(size: iconSize * 0.46, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    )
            }
        }
        .frame(width: iconSize, height: iconSize)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
        )
        .task(id: bundleID) {
            image = nil
            if let hit = IconStore.cached(bundleID) { image = hit; return }
            if let fetched = await IconStore.icon(for: bundleID) { image = fetched }
        }
    }
}

struct GestaltMoonAppRow<Icon: View, Accessory: View>: View {
    static var iconSize: CGFloat { 42 }

    let name: String
    let detail: String
    @ViewBuilder var icon: () -> Icon
    @ViewBuilder var accessory: () -> Accessory

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.gestaltmoonInterfaceSize) private var interfaceSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: interfaceSize.points(12)))
        layout {
            HStack(spacing: interfaceSize.points(12)) {
                icon().accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(name).font(.headline).foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    if !detail.isEmpty {
                        Text(detail).font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            accessory()
        }
        .frame(maxWidth: .infinity, minHeight: max(44, interfaceSize.points(52)), alignment: .leading)
        .padding(.vertical, interfaceSize.points(4))
        .contentShape(Rectangle())
    }
}

extension GestaltMoonAppRow where Icon == AppIconView {
    init(name: String, bundleID: String, @ViewBuilder accessory: @escaping () -> Accessory) {
        self.init(name: name, detail: bundleID, icon: {
            AppIconView(bundleID: bundleID, name: name, size: Self.iconSize)
        }, accessory: accessory)
    }
}

extension GestaltMoonAppRow where Icon == AppIconView, Accessory == EmptyView {
    init(name: String, bundleID: String) {
        self.init(name: name, bundleID: bundleID) { EmptyView() }
    }
}
