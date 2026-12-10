import Foundation

/// Decides what the very first launch should do, apart from doing it.
enum FirstRun {
    struct Outcome: Equatable {
        let showsWelcome: Bool
        let loadsExampleScript: Bool
        let marksWelcomeSeen: Bool
    }

    /// A fresh install gets the welcome and the example script. Someone who
    /// already has a script (an upgrade from before the welcome existed) is
    /// marked as seen and left alone. Once seen, nothing happens again.
    static func decide(hasSeenWelcome: Bool, storedScript: String) -> Outcome {
        if hasSeenWelcome {
            return Outcome(showsWelcome: false, loadsExampleScript: false, marksWelcomeSeen: false)
        }
        let isFresh = storedScript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return Outcome(showsWelcome: isFresh, loadsExampleScript: isFresh, marksWelcomeSeen: true)
    }
}
