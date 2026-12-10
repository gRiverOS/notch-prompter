import XCTest
@testable import NotchPrompter

/// The first-launch decision is pure so it can be checked without a window or
/// a UserDefaults: given what is stored, what should the app do?
final class FirstRunTests: XCTestCase {
    func testAFreshInstallGetsTheWelcomeAndTheExample() {
        XCTAssertEqual(
            FirstRun.decide(hasSeenWelcome: false, storedScript: ""),
            FirstRun.Outcome(showsWelcome: true, loadsExampleScript: true, marksWelcomeSeen: true)
        )
    }

    func testAnExistingUserIsMarkedSeenAndLeftAlone() {
        XCTAssertEqual(
            FirstRun.decide(hasSeenWelcome: false, storedScript: "my script"),
            FirstRun.Outcome(showsWelcome: false, loadsExampleScript: false, marksWelcomeSeen: true)
        )
    }

    func testOnceSeenNothingHappensAgain() {
        XCTAssertEqual(
            FirstRun.decide(hasSeenWelcome: true, storedScript: ""),
            FirstRun.Outcome(showsWelcome: false, loadsExampleScript: false, marksWelcomeSeen: false)
        )
    }

    func testAScriptOfOnlyWhitespaceCountsAsEmpty() {
        XCTAssertEqual(
            FirstRun.decide(hasSeenWelcome: false, storedScript: "  \n\t "),
            FirstRun.decide(hasSeenWelcome: false, storedScript: "")
        )
    }
}
