import XCTest
@testable import NotchPrompter

/// Guards the README's images. A Markdown image pointing at a path that does
/// not exist renders as a broken image on GitHub, which is the repository's
/// first impression, and nothing else in the build would catch it.
final class ReadmeAssetsTests: XCTestCase {
    static let demoPath = "docs/demo.gif"

    private var root: URL!
    private var readme: String!

    override func setUpWithError() throws {
        root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        readme = try String(contentsOf: root.appending(path: "README.md"), encoding: .utf8)
    }

    /// Markdown image targets, i.e. the `target` of every `![alt](target)`.
    private func imageTargets() throws -> [String] {
        let pattern = #"!\[[^\]]*\]\(([^)\s]+)"#
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(readme.startIndex..., in: readme)
        return regex.matches(in: readme, range: range).compactMap { match in
            Range(match.range(at: 1), in: readme).map { String(readme[$0]) }
        }
    }

    func testEveryImageTheReadmeReferencesExists() throws {
        let local = try imageTargets().filter { !$0.hasPrefix("http") }
        XCTAssertFalse(local.isEmpty, "the README references no local images at all")

        let missing = local.filter {
            !FileManager.default.fileExists(atPath: root.appending(path: $0).path)
        }
        XCTAssertTrue(missing.isEmpty, "README points at files that do not exist: \(missing)")
    }

    func testTheReadmeShowsTheDemo() throws {
        XCTAssertTrue(
            try imageTargets().contains(Self.demoPath),
            "the README must lead with \(Self.demoPath) so visitors see what the app does"
        )
    }
}
