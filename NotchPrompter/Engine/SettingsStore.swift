import Foundation

/// Persists the script text, scroll speed and whether the welcome was shown. Injectable for tests.
protocol SettingsStore: AnyObject {
    var text: String { get set }
    var speed: Double { get set }
    var hasSeenWelcome: Bool { get set }
}

final class UserDefaultsStore: SettingsStore {
    private let defaults: UserDefaults
    private enum Key {
        static let text = "script.text"
        static let speed = "prompter.speed"
        static let welcomeSeen = "welcome.seen"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var text: String {
        get { defaults.string(forKey: Key.text) ?? "" }
        set { defaults.set(newValue, forKey: Key.text) }
    }

    var speed: Double {
        get {
            let stored = defaults.double(forKey: Key.speed)
            return stored == 0 ? PrompterEngine.defaultSpeed : stored
        }
        set { defaults.set(newValue, forKey: Key.speed) }
    }

    var hasSeenWelcome: Bool {
        get { defaults.bool(forKey: Key.welcomeSeen) }
        set { defaults.set(newValue, forKey: Key.welcomeSeen) }
    }
}
