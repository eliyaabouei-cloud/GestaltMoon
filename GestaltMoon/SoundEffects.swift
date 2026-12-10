import AVFoundation
import Foundation

/// Short UI sounds: a soft tap for menus and features, a soft
/// swipe for tab switches. Bundled WAVs, played through
/// AVAudioPlayer on the .playback session — plays even when the
/// ring/silent switch is on, and mixes with the user's music.
/// One master switch (wt.soundEffectsEnabled, on by default) lives
/// in ContentView's Settings section.
enum SoundEffects {
    private static let enabledKey = "wt.soundEffectsEnabled"

    static var enabled: Bool {
        UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true
    }

    private static var tapPlayer: AVAudioPlayer?
    private static var swipePlayer: AVAudioPlayer?
    private static var sessionPrepared = false

    static func playTap() { play(named: "tap", player: &tapPlayer) }
    static func playSwipe() { play(named: "swipe", player: &swipePlayer) }

    private static func play(named: String, player: inout AVAudioPlayer?) {
        guard enabled else { return }
        prepareSession()
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav") else {
            print("[Sound] missing bundled sound: \(named).wav — add it to Copy Bundle Resources")
            return
        }
        if player == nil {
            do {
                player = try AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
            } catch {
                print("[Sound] AVAudioPlayer init failed for \(named).wav: \(error.localizedDescription)")
                return
            }
        }
        guard let player else { return }
        player.currentTime = 0
        player.play()
    }

    private static func prepareSession() {
        guard !sessionPrepared else { return }
        sessionPrepared = true
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }
}
