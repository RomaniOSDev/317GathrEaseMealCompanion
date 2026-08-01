import UIKit
import AudioToolbox

enum Feedback {
    private enum Keys {
        static let soundEnabled = "soundEnabled"
        static let hapticsEnabled = "hapticsEnabled"
    }

    static var soundEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: Keys.soundEnabled) == nil { return true }
            return UserDefaults.standard.bool(forKey: Keys.soundEnabled)
        }
        set { UserDefaults.standard.set(newValue, forKey: Keys.soundEnabled) }
    }

    static var hapticsEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: Keys.hapticsEnabled) == nil { return true }
            return UserDefaults.standard.bool(forKey: Keys.hapticsEnabled)
        }
        set { UserDefaults.standard.set(newValue, forKey: Keys.hapticsEnabled) }
    }

    static func lightHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    static func mediumHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }

    static func playFavoriteSound() {
        guard soundEnabled else { return }
        AudioServicesPlaySystemSound(1104)
    }

    static func playTimerFinishSound() {
        guard soundEnabled else { return }
        AudioServicesPlaySystemSound(1005)
    }
}
