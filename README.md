<p align="center">
  <img src="docs/icon-rounded.png" alt="GestaltMoon" width="112" height="112">
</p>

<h1 align="center">GestaltMoon</h1>

<p align="center"><b>Your iPhone. Your look. No jailbreak required.</b></p>

<p align="center">
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/version-9.0-blue" alt="Version 9.0"></a>
  <a href="#install"><img src="https://img.shields.io/badge/iOS-26.0%20%E2%80%93%2027.4%20beta%201-black?logo=apple" alt="Supports iOS 26.0 through 27.4 beta 1"></a>
  <a href="#install"><img src="https://img.shields.io/badge/jailbreak-not%20required-success" alt="No jailbreak required"></a>
  <a href="https://github.com/eliyaabouei-cloud/GestaltMoon"><img src="https://img.shields.io/badge/Swift-SwiftUI-orange?logo=swift" alt="SwiftUI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPLv3-blue" alt="License"></a>
</p>

**GestaltMoon is a no-jailbreak customization toolbox for your iPhone.** It brings wallpaper creation, app icons and themes, hidden system preference editors, per-app artwork and sounds, cache cleanup, status bar controls, and backups together in one SwiftUI app.

Version **3.0** rebuilds the wallpaper suite, makes access automatic on more iOS versions, and adds native search and a set of new app tools. Source version **3.0.2** keeps those changes and automatically falls back from Terminus to hotd0g/Splork if Terminus cannot open on iOS 27.0–27.2.1. GestaltMoon supports **iOS 26.0 through 27.4 beta 1**, with automatic Terminus file access on iOS 27.0–27.2.1 and an automatic carrier setup on iOS 27.3+.

See [the changelog](CHANGELOG.md) for every source change. In the app, open **Settings → What’s New** for highlights, the full release notes, and earlier releases.

[Install](#install) · [What’s new](#whats-new-in-302) · [Screenshots](#screenshots) · [Features](#feature-tour) · [Access](#access-modes) · [Releases](#releases) · [Troubleshooting](#troubleshooting)

## What’s new in 3.0.2

- **Automatic Terminus fallback.** On **iOS 27.0–27.2.1 (24A/24B)**, if Terminus fails to open, GestaltMoon automatically switches to **hotd0g/blobswap file access** and **Splork’s legacy MobileGestalt cache token** in the same process. No relaunch or reinstall is needed, and a fresh launch tries Terminus again.
- **One effective route everywhere.** File grants, direct I/O, UIKit/CSStore, MobileGestalt, TwitterGlass, Settings, and Test Access now all follow the active route. If the Terminus fallback also cannot discover a carrier, Settings → Access falls back to the **On My iPhone** folder picker instead of showing Terminus-only guidance.
- **Better diagnostics.** A failed Terminus run is recorded in Session Log with the automatic switch to hotd0g/Splork. **Settings → Access → Test Access** retries Terminus, then probes the hotd0g carrier, XPC connection, Splork token, and representative system paths. The report has a **Share Logs** button that exports the report, saved Terminus state, and the full Session Log in one file.
- **Faster rebuilds.** The new [build-ipa.sh](scripts/build-ipa.sh) keeps a reusable DerivedData path, defaults to incremental Swift compilation, disables the index store, and skips dSYM generation. It also ad-hoc signs the widget and app with their entitlements before packaging. GitHub Actions uses the same script and caches its DerivedData plus Xcode's shared module caches between runs; the first cold build still compiles everything.

## What’s new in 3.0

- **Automatic access on iOS 27.** On **iOS 27.0–27.2.1 (24A/24B)**, Terminus runs automatically and issues sandbox tokens for `/` and `/private/var`, covering full file access and the MobileGestalt cache with no carrier folder. On **iOS 27.3–27.4 beta 1**, hotd0g creates its FileProvider carrier from a file in GestaltMoon’s own Documents, so there is no *On My iPhone* folder to pick. iOS 26 keeps hotd0g/blobswap and Splork.
- **A rebuilt wallpaper suite.** **GestaltMoon Studio** gets a new layout for **Morph & Depth**, **Video Wallpaper**, and **Landscape Presets**. The Cloud gallery carries **Camlo Official, CAPlayground, and Nugget** channels plus built-in landscapes. Import accepts video and custom feeds, Vault previews and shares packs, and **Installed Wallpapers** shows the device’s actual Lock Screen and Home Screen snapshots and original HEIC artwork.
- **Native search where you need it.** The iOS navigation-bar search field now appears in **Tools, MobileGestalt, System Tweaks, UIKit, resolution presets, profile switches, and the wallpaper catalogue**, as well as the app pickers and per-app tools. It uses the system keyboard and clear control.
- **Better app data tools.** **App Caches** resolves real app names and icons from LaunchServices, scans with inline progress, groups results by app data, shared App Groups, and extensions, and lets you inspect or clean a category. App icons also fall back through App Group and extension parents before asking the App Store.
- **More editing tools.** **UIKit** shows readable option names and descriptions, with per-app and global editing, app search, and a custom bundle ID field. The **Wallet artwork editor** crops photos, adds multiline text, and exports a PNG. Passcode and Dialer themes share a new glass keypad editor.
- **A more personal GestaltMoon.** The **Appearance & Themes** screen supports custom card and banner colors, opacity, a background photo, button styles, and glass tool icons. Settings has a new layout with **What’s New**, manual update checks under **App Source & Updates**, clearer backups, and a choice of reset options.
- **13 languages.** English, العربية, 简体中文, 繁體中文, 日本語, Русский, Français, Deutsch, Español, हिन्दी, 한국어, Filipino, and Հայերեն.

**3.0.1** resolves the newest installed `versions/<N>` PosterBoard snapshot, can save and share the original HEICs, shows real app names and icons in App Caches, restores the **Camlo Official** cloud channel, fully translates the new Wallpapers, Studio, Cloud, and Settings screens, and removes the Siri entitlement requirement from the hotd0g path.

## Screenshots

<p align="center"><sub>Captured from GestaltMoon 3.0 in the light appearance.</sub></p>

<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/01-tools.jpg" alt="GestaltMoon Tools tab with native search and grouped system tools" width="220"><br><b>Tools</b></td>
    <td align="center"><img src="docs/screenshots/02-studio.jpg" alt="GestaltMoon Studio with Morph and Depth, Video Wallpaper, and Landscape Presets" width="220"><br><b>GestaltMoon Studio</b></td>
    <td align="center"><img src="docs/screenshots/03-wallpapers.jpg" alt="Wallpapers tab with Studio, Cloud, Import, Vault, Installed Wallpapers, CarPlay, and System" width="220"><br><b>Wallpapers</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-import.jpg" alt="Import wallpaper packs and videos from Files or a catalogue" width="220"><br><b>Import</b></td>
    <td align="center"><img src="docs/screenshots/05-vault.jpg" alt="Vault for saved wallpaper packs" width="220"><br><b>Vault</b></td>
    <td align="center"><img src="docs/screenshots/06-settings.jpg" alt="GestaltMoon 3.0 Settings with personalization, access, language, and maintenance" width="220"><br><b>Settings</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/07-appearance.jpg" alt="Appearance and Themes with color themes, light and dark modes, cards, and banners" width="220"><br><b>Appearance &amp; Themes</b></td>
    <td align="center"><img src="docs/screenshots/08-system-tweaks.jpg" alt="System Tweaks categories in GestaltMoon 3.0" width="220"><br><b>System Tweaks</b></td>
    <td align="center"><img src="docs/screenshots/09-uikit.jpg" alt="UIKit editor with readable option names and descriptions" width="220"><br><b>UIKit</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/10-mobilegestalt.jpg" alt="MobileGestalt capability editor with native search and automatic backups" width="220"><br><b>MobileGestalt</b></td>
    <td align="center"><img src="docs/screenshots/11-wallet-card-face.jpg" alt="Wallet Card Face artwork controls" width="220"><br><b>Wallet Card Face</b></td>
    <td align="center"><img src="docs/screenshots/12-wallet-artwork.jpg" alt="Wallet artwork editor with crop, text, and export controls" width="220"><br><b>Wallet Artwork</b></td>
  </tr>
</table>

## Feature tour

### Wallpapers & GestaltMoon Studio

| Feature | What it does |
| --- | --- |
| **GestaltMoon Studio** | Create a **Morph & Depth** transition from two photos, turn a short clip into a moving **Video Wallpaper** for the Lock Screen, or start from a built-in **Landscape Preset**. The 3.0 layout puts creation tools and presets together. Save the result as a pack. |
| **Cloud gallery** | Browse **Camlo Official**, **CAPlayground**, **Nugget Custom**, and **Apple Collections**, plus built-in landscapes. Search the wallpaper catalogue and download packs to Vault. |
| **Import** | Add local `.tendies` and ZIP wallpaper packs, or videos, from Files. Queue files or save packs to Vault. The video loop setting and custom feeds live here. |
| **Vault** | Preview and share saved packs, load landscape presets, and delete selected packs together. |
| **Installed Wallpapers** | Browse the wallpapers installed on the device in a gallery. Open one to preview its Lock Screen and Home Screen snapshots, the newest installed `versions/<N>` copy of `Original.heic`, and `portrait-layer_background.HEIC`. Save images to Photos, or download and share the snapshots and HEIC originals. |
| **CarPlay** | Replace the Light and Dark CarPlay wallpapers from a photo. Crop and position the image for each slot; every slot keeps a backup that can be restored. Reconnect CarPlay to see the change. |
| **PosterBoard & System** | Check PosterBoard status and run **PosterBoard App Data Backup**, which scans the configured container and restores saved data after confirmation. |

### Apps & local data

| Feature | What it does |
| --- | --- |
| **App Badges** | Set a custom number or text badge on an app, or clear all red Home Screen badges at once. |
| **Settings & Phone** | Open hidden option lists for the Settings and Phone apps. |
| **App Launch Images** | Replace per-app launch artwork. GestaltMoon scans readable folders first, lists matching installed apps, and lets you scan again. |
| **App Sound Files** | Replace bundled sounds for individual apps. Scans list the matching apps and can be run again. |
| **App Caches** | Scan app caches with inline progress. Results are grouped into app data, shared App Groups, and extensions, with real names and icons from LaunchServices. Select a category to see its total or clean it. GestaltMoon skips its own container. |
| **System Apps** | Open hidden system apps or add them to the Home Screen. |

### System & interface

| Feature | What it does |
| --- | --- |
| **Change Resolution** | Set a custom render resolution from searchable device and pixel-dimension presets, or enter dimensions manually. The original plist is backed up first, the write is verified, and **Restore original resolution** is available. |
| **Status Bar** | Customize the carrier name (including dual-SIM), signal bars, clock text, battery percentage, Wi-Fi, and hidden system icons. Save and switch status bar presets, with one-tap restore. |
| **Liquid Glass** | Dedicated switches for Liquid Glass behavior across the system, including glass dock, buttons, and Lock Screen appearance. |
| **System Tweaks** | A large set of hidden preference toggles grouped across animations, display, Safari, clipboard, accessibility, writing direction, AirDrop, Dynamic Island, Lock Screen, power, date and time, and more. Search the full list. |
| **Experimental** | Diagnostic profile keys and experimental toggles, including iOS 27.3 keys that can be tried on other versions. |
| **UIKit** | Edit private UIKit keys per app or globally. Options now show readable names and descriptions; the app chooser has search, a global entry, and a custom bundle ID field. |
| **MobileGestalt** | Enable or disable device capability flags across built-in, experimental, and saved custom entries. Search the list; an automatic backup is created before the first change, and changes require a full restart. |
| **Shortcut Options** | Hide the Shortcuts banner by removing `ShortcutIdentifier` from app-linked web clips, and turn Shortcuts into App Clips. |
| **Camera** | Toggle hidden native Camera features, including histogram, zoom picture-in-picture, shutter speed and white balance, and dual video. |
| **Software Updates** | Software update and beta controls with grouped options and clearer fields. |
| **OTA Update** | Block or restore iOS software updates. |
| **System Actions** | Maintenance actions for Screen Time and watchOS compatibility. |
| **Configuration Profiles** | Edit device restriction and supervision switches stored in configuration profiles and user settings. Search the switches, back up originals before the first edit, and restore them later. **UserSettings** changes apply after a reboot. |
| **Call Recording Tones** | Silence the call-recording start and stop beeps, with backup and restore. |

### Themes & personalization

| Feature | What it does |
| --- | --- |
| **Icon Themes** | Set custom icons per app or apply full themes from a grid/list browser. Use online repositories (including your own JSON), saved themes, or a theme folder named by bundle ID. Only installed apps are themed, and Clock and Calendar can be left untouched so their live icons keep animating. Auto-hide originals, check progress, and restore icons and layout from backup. |
| **Home Screen Presets** | Save the whole Home Screen layout together with the applied theme, then restore that look later. |
| **Passcode Theme** | Replace the Lock Screen passcode key artwork from a ZIP/`.passthm` set or an online theme repository. The new glass keypad editor lets you tap a key, choose its image, and preview it before applying. Original artwork is backed up. |
| **Dialer Theme** | Replace the Phone dialpad key artwork using the shared glass keypad editor and matching artwork controls. |
| **Wallet Card Face** | Replace artwork for supported Wallet passes and card faces, with backup history so the original can be restored. |
| **Wallet artwork editor** | Crop a photo, add multiline text, adjust its size, color, and position, then export the artwork as a PNG. |
| **Appearance & Themes** | Choose from built-in color themes and automatic, light, or dark appearance. Override card and banner colors and opacity, set a background photo, style buttons, and switch tool icons between glass and solid styles. |

### Search, settings & maintenance

| Feature | What it does |
| --- | --- |
| **Search** | Use the native search field in the navigation bar in Tools, MobileGestalt, System Tweaks, UIKit, resolution presets, profile switches, and the custom wallpaper catalogue. Existing app pickers and per-app tools use the same field. |
| **Backups** | Snapshot and restore settings, with a confirmation before deleting saved originals. **Transfer settings** imports or exports settings and presets. |
| **Language** | Switch between 13 languages in **Settings → Language**. Quit and reopen GestaltMoon to apply the new language. |
| **What’s New** | Read the current release highlights, the full release notes, and earlier releases from **Settings → What’s New**. |
| **App Source & Updates** | Open the app source details for signing tools, and run manual update checks from **Settings → App Source & Updates**. |
| **Access & diagnostics** | **Settings → Access** shows the connected method, **Test Access**, and **Sandbox Token**. **Diagnostics** and **Credits & Licenses** live in the same area. |
| **Session Log** | View diagnostic logs, and run the system-log scan and cleanup controls. |
| **Reset App Data** | Schedule a local reset when GestaltMoon next opens. Choose to keep backups or remove everything; changes already applied to iOS remain in effect. |
| **Accessibility** | Adds Reduce Transparency and Dynamic Type support across the interface, including adaptive layouts and pickers. |

## Install

1. Download the IPA from [Releases](https://github.com/eliyaabouei-cloud/GestaltMoon/releases), or build it with the [Build IPA workflow](#releases), and sideload it with SideStore, AltStore, LiveContainer, or your own signing service. No pairing file is needed.
2. Launch GestaltMoon. It chooses the access route for your iOS version automatically. On iOS 27.0–27.2.1, Terminus starts without a folder and automatically switches to hotd0g/Splork if it fails. On iOS 27.3–27.4 beta 1, hotd0g creates the carrier automatically. If a folder is requested, pick any folder under **On My iPhone**; its contents are never read.
3. Open **Settings → Access → Test Access** to confirm which route is active and which system locations GestaltMoon can read. Read **Settings → What’s New** for the current release highlights.

> When self-signing, make sure the app’s bundle ID matches your provisioning profile, or use a wildcard profile. A signed `application-identifier` for a different app can make the helper refuse the connection with error 4097.

## Access modes

GestaltMoon picks its access route from the iOS version at launch. All routes are no-jailbreak, need no pairing file, and leave Unix permissions in place.

| iOS version | Access route | Carrier / folder | Notes |
| --- | --- | --- | --- |
| **27.0–27.2.1** (24A/24B) | **Terminus, with automatic hotd0g/Splork fallback** | None while Terminus works; automatic carrier on fallback | Terminus runs automatically and issues sandbox tokens for `/` and `/private/var`, giving full file access and covering the MobileGestalt cache. If Terminus fails to open, the same process switches to hotd0g/blobswap file access and Splork’s legacy MobileGestalt cache token. A fresh launch tries Terminus again. |
| **27.3–27.4 beta 1** | **hotd0g + automatic carrier** | Automatic, no folder picker | A visible file in GestaltMoon’s own Documents supplies the FileProvider identifier. Splork and its App Group race are used only for the MobileGestalt cache. |
| **iOS 26** | **hotd0g/blobswap + Splork** | Automatic when available; folder fallback | Same automatic carrier discovery, with the legacy Splork MobileGestalt cache route. Pick a folder under **On My iPhone** only if automatic setup fails. |

- **Bundled Terminus:** Terminus now uses Cyanide's integration of the upstream Terminus ANE engine. Only exact machine/build pairs in Cyanide's iOS 27 target table are admitted. The first run downloads and caches the exact kernelcache, recovers KASLR, and then establishes the ANE persistent carrier. A13 targets use the 39-bit Legacy RemoteCall; newer targets use the 42-bit session path. See [Terminus device support](docs/terminus-device-support.md). The kernel backend, account bridge, sandbox-token issuance, and automatic hotd0g fallback all live under `Sources/Access/Terminus`.
- **Automatic fallback:** A failed Terminus run—whether the target is unsupported, the kernelcache is unavailable, initialization fails, or the unfinished-attempt limit is reached—latches hotd0g/blobswap and Splork as the process route. iOS 27.3 and builds without a Terminus target never start the ANE chain. File and MobileGestalt code check that effective route instead of retrying Terminus on every operation. The launch path retries Terminus once automatically before using the fallback. **Test Access** is also the explicit retry path: it clears the unfinished-run guard and tries Terminus again.
- **Automatic full access at launch:** GestaltMoon starts the route for the current iOS version immediately, then performs the old Test Access setup in the background: open the hotd0g carrier and XPC connection, grant Library, FrontBoard, Caches, SplashBoard, CallServices, app data/bundle containers and shared app groups, and warm the Terminus kernel backend when Terminus is active. System Caches, App Launch Images, App Sounds and Call Recording Tones wait for that setup instead of requiring a manual Test Access press.
- **Terminus notes:** The first run for a new machine/build may need network access to download the exact kernelcache. Sandbox tokens are cached privately per boot. If two Terminus starts in the same app build do not finish, automatic starts pause until the next app update or an explicit **Test Access** retry; the old manual `Documents/.terminus_attempts` lockout is retired. Terminus provides sandbox file access, **not** uid 0/root, so root-owned paths can still be denied by Unix permissions.
- **Terminus RemoteCall tools:** While Terminus is the active route, the Tools tab adds Terminus-only **SpringBoard Tweaks** (5 App Dock, Hide Labels, Terminus Remote Tweaks, Terminus Extras) and **App Tweaks** (3 App Bypass, Font Overwrite, SnowBoard Lite). The SpringBoard actions use Terminus's RemoteCall session and reset after SpringBoard restarts. Font Overwrite uses kernel access to write the read-only font file and keeps a backup of the original; 3 App Bypass removes the free-profile xattr and uses the kernel ownership fallback when needed. SnowBoard Lite imports `.theme` ZIPs or folders, applies their IconBundles icons through GestaltMoon's icon engine, and honors `HideLabels` from `IconOptions.plist`. Terminus Extras adds Cyanide's SBCustomizer, App Switcher Grid, iPad Dock, Locked App Previews, StatBar, NSBar, NiceBar Lite, Hide Home Bar and JIT Enabler. These sections disappear if Terminus falls back to hotd0g/Splork.
- **Storage-class folders:** `Library/WebClips` (custom icons) is guarded by a sandbox storage class that Terminus tokens do not open. GestaltMoon requests it through the hotd0g helper service even while Terminus is active, so Icon Themes may set up the automatic carrier, or ask for an **On My iPhone** folder, on iOS 27.0–27.2.1 as well. See `docs/webclips-storage-class.md`.
- **MobileGestalt and the App Group:** On the Splork path, MobileGestalt tools need `com.apple.security.application-groups` with `group.com.startech.gestaltmoon` in the signed entitlements and the provisioning profile must grant that group. The App Group-free MobileGestalt write routes tested on iOS 27.3 (legacy class-13 and class-2 container queries, direct LocalStorage `fid`, and the MobileHouseArrest code-signing identity) are patched or denied. If no safe App Group is available, MobileGestalt access stays blocked rather than risking app data. See [the iOS 27.3 App Group test notes](docs/27.3-app-group-test-notes.md).
- **Faster Splork launches:** On iOS 27.3–27.4 beta 1 the App Group race for the MobileGestalt cache no longer blocks app launch. It warms in the background after the UI appears and is still acquired on demand when a MobileGestalt tool opens.
- **Siri is no longer required:** iOS 27.3 tests confirmed that the hotd0g connection and the App Group parent grant do not need `com.apple.developer.siri` or the VoiceShortcuts mach-lookup exception. `GestaltMoon.entitlements` declares neither. The App Group still is required for the MobileGestalt tools.
- **Scope:** The Splork token covers the MobileGestalt cache; it does not grant arbitrary raw paths such as `/private/var/mobile/Library`. Those paths still need a signature whose `application-identifier` matches the bundle ID (or a wildcard profile), or the Terminus route. On iOS 27.3+, `Test Access` checks `/Applications` in addition to the protected data paths.
- **LiveContainer:** On iOS 27.0–27.2.1, access comes from Terminus, not Splork. On iOS 27.3+, Splork needs an additional empty, non-active App Group; the active, non-empty, or certificate-holding LiveContainer container is refused. With only one App Group under LiveContainer, MobileGestalt access is blocked on iOS 27.3+ by design. Add a second empty App Group to the entitlements and profile, import a MobileGestalt scope token through **Settings → Sandbox Token**, or install GestaltMoon standalone. On iOS 26, LiveContainer’s active App Group is used only for the Caches-only swap.

## Releases

GitHub Actions builds GestaltMoon with **Xcode 27.1** on the `xcode-27` runner. It uses [build-ipa.sh](scripts/build-ipa.sh) with incremental Release compilation, caches DerivedData and the shared Xcode module caches between runs, and ad-hoc signs the widget and app with their entitlements. No Apple Developer certificate is needed for the ad-hoc IPA; a sideloading tool still signs it with your own certificate and profile.

1. Open **Actions → Build IPA → Run workflow**.
2. Pick the branch, tag, or commit to build.
3. Enter a **Version** such as `3.1.0` (blank uses `project.yml`).
4. Check **Create or update GitHub Release** to create the `<version>` tag and release for the checked-out commit, generate release notes, and upload `GestaltMoon_<version>.ipa`. Leave it unchecked to build only the workflow artifact **GestaltMoon-<version>**.

Pushing a version tag such as `3.1.0` or `v3.1.0` does the same automatically and takes the app version from the tag. Manual release runs use the version number as the tag, matching existing releases such as `2.7.1`; `v`-prefixed tags are supported too.

Builds are available from the repository’s [Actions tab](https://github.com/eliyaabouei-cloud/GestaltMoon/actions/workflows/build.yml), and published IPAs from [Releases](https://github.com/eliyaabouei-cloud/GestaltMoon/releases).

### Local build

Run the same builder from the repository root:

```sh
./scripts/build-ipa.sh
```

This produces **`GestaltMoon.ipa`** and reuses **`build/`** as DerivedData, so the first build is cold and later builds only redo what changed. The script ad-hoc signs the embedded widget and the app with their respective entitlements and verifies the result before zipping.

Useful overrides:

| Variable | Default | Purpose |
| --- | --- | --- |
| `MARKETING_VERSION` | `project.yml` | Set the app version. |
| `DERIVED_DATA_PATH` | `build` | Choose the reusable build cache/output path. |
| `IPA_PATH` | `GestaltMoon.ipa` | Choose the output IPA. |
| `SWIFT_COMPILATION_MODE` | `incremental` | Use `wholemodule` for maximum optimization, at the cost of slower rebuilds. |
| `DEBUG_INFORMATION_FORMAT` | `dwarf` | Use `dwarf-with-dsym` if you need crash symbols. |

For example, to produce a whole-module build with dSYMs at a custom path:

```sh
SWIFT_COMPILATION_MODE=wholemodule DEBUG_INFORMATION_FORMAT=dwarf-with-dsym \
DERIVED_DATA_PATH=/tmp/GestaltMoonDD IPA_PATH=/tmp/GestaltMoon.ipa ./scripts/build-ipa.sh
```

## Troubleshooting

| Problem | Try this |
| --- | --- |
| A System Tweak didn’t take effect | Apply it, open **Settings → Accessibility → Motion**, turn **Reduce Motion** on and then off, and **reboot** the device. |
| The folder picker rejects a folder, or “Set Up Access” keeps appearing | On iOS 27.3+ GestaltMoon normally creates its carrier from Documents automatically, so no folder is needed. On iOS 26 or if setup falls back to the picker, choose a folder under **On My iPhone** in Files — not iCloud Drive or a third-party provider. On iOS 27.0–27.2.1, Terminus normally replaces the folder route; if Terminus fails, the automatic hotd0g fallback uses the same carrier setup. |
| Helper service refuses the connection (4097) / “Could not obtain access” | Check **Settings → Access**. The signed `application-identifier` may not match the bundle ID. Re-sign with a provisioning profile whose App ID matches `com.startech.gestaltmoon`, or a wildcard profile. `com.apple.developer.siri` and the VoiceShortcuts mach-lookup exception are no longer required. |
| MobileGestalt access fails on iOS 27.3+ | The Splork race needs a signed, usable App Group and a matching application-identifier. Check **Settings → Access**. Under LiveContainer, add an empty extra App Group, import a MobileGestalt scope token, or install standalone. |
| Terminus access fails on iOS 27.0–27.2.1 | GestaltMoon automatically switches to hotd0g/Splork when Terminus cannot open. Open **Settings → Access → Test Access** to retry Terminus and see both route results. Test Access also clears the unfinished-run guard if two Terminus starts in the same app build were interrupted. The first run for a new machine/build may need network access for the signed profile. If the fallback asks for a carrier, pick any folder under **On My iPhone**. Terminus grants file access, not root; Unix permissions still apply to root-owned paths. |
| A custom icon shows up next to the original | Keep **Auto-hide original** on, then **Refresh SpringBoard** or reboot. Only installed apps are themed. |
| I want my original icons back | Open **Themes → Icon Themes → Restore All & Original Layout**, or use **Restore icon layout from backup**. |
| The app is stuck in the wrong language | Go to **Settings → Language**, choose a language, quit GestaltMoon, and reopen it. |
| A change didn’t stick after Apply | Reboot the device. Some keys are only read on a fresh boot. |
| A Configuration Profiles switch didn’t change anything | **UserSettings** changes only apply after a full reboot. Use **Restore original** in that editor to undo a change. |
| A wallpaper preview won’t animate, or the page feels heavy | Turn off **Animate previews** from the **⋯** menu. |
| Installed Wallpapers is empty or misses an original | Apply or install a wallpaper, then reopen **Wallpapers → Installed Wallpapers** to rescan. GestaltMoon selects the newest `versions/<N>` snapshot rather than assuming `versions/0`. |
| Anything else | [Open an issue on GitHub](https://github.com/eliyaabouei-cloud/GestaltMoon/issues). |

## Credits

- [eliyaabouei-cloud — Facet (base project)](https://github.com/eliyaabouei-cloud/Facet)
- [eliyaabouei-cloud — hotd0g](https://github.com/eliyaabouei-cloud/hotd0g)
- Splork — hotd0g fork; unified MobileGestalt cache token/App Group race
- [eliyaabouei-cloud — GestaltX](https://github.com/eliyaabouei-cloud/GestaltX) — unified MobileGestalt token route and capability key mappings
- [eliyaabouei-cloud/worse_query](https://github.com/eliyaabouei-cloud/worse_query) — App Group container query / legacy symlink technique
- [eliyaabouei-cloud — WQ Files](https://github.com/eliyaabouei-cloud/WQFiles) — LaunchServices container/name lookup and cache-cleaner reference
- Terminus — 0xjohnny, ecc521, forcequitOS, and the Terminus team; ANE kernel read/write, KASLR/patchfinder, sandbox tokens, and the SpringBoard RemoteCall demo
- FilzaJailed27 — Terminus bridge and sandbox-escape reference
- libgrabkernel2 — Alfie CG (MIT); partial — Dhinak G (MIT), bundled with Terminus
- [eliyaabouei-cloud — blobswap](https://github.com/eliyaabouei-cloud/blobswap)
- [eliyaabouei-cloud — NeoSpring](https://github.com/eliyaabouei-cloud/Respringer)
- [eliyaabouei-cloud — Lara](https://github.com/eliyaabouei-cloud/lara) — 5 App Dock, 3 App Bypass, Font Overwrite, and Hide Labels reference
- [eliyaabouei-cloud — lara-f2](https://github.com/eliyaabouei-cloud/lara-f2) — the SpringBoard clock-format, grid, rotation, debug-overlay and HUD tweak behaviour retained in GestaltMoon
- [Terminus — eliyaabouei-cloud](https://github.com/eliyaabouei-cloud/Terminus) — the ANE kernel read/write core, KASLR resolver, sockets, RemoteCall and sealed templates
- [eliyaabouei-cloud — Cyanide](https://github.com/eliyaabouei-cloud/Cyanide-terminus) — Terminus integration, exact-build target table, RemoteCall orchestration, sandbox-token path, SBCustomizer, StatBar, NSBar, NiceBar Lite, Locked App Previews, iPad Dock and Hide Home Bar
- [eliyaabouei-cloud — cyanide-ios](https://github.com/eliyaabouei-cloud/cyanide-ios) — SBCustomizer, StatBar, NSBar, NiceBar Lite and SnowBoard Lite sources adapted by Cyanide
- [eliyaabouei-cloud — AirBeep](https://github.com/eliyaabouei-cloud/AirBeep)
- [eliyaabouei-cloud — Nugget](https://github.com/eliyaabouei-cloud/Nugget)

## License

Released under the **GNU GPL v3**. See [LICENSE](LICENSE).

The Terminus kernel core in `Sources/Access/Terminus/Engine` is GPL-3.0
with its own notices. The adapted Cyanide and lara-f2 tweak sources under
`Sources/Access/Terminus` are **AGPL-3.0-only**; any distribution that includes
them must also comply with the AGPL-3.0. See the upstream repositories for the
full license texts.
