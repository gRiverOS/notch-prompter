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

    /// Walks the path one component at a time against each directory's real
    /// listing, so the comparison is case-sensitive even though the filesystem
    /// underneath is not.
    private func existsCaseSensitively(_ relativePath: String) -> Bool {
        var current = root!
        for component in relativePath.split(separator: "/").map(String.init) {
            let entries = (try? FileManager.default.contentsOfDirectory(atPath: current.path)) ?? []
            guard entries.contains(component) else { return false }
            current = current.appending(path: component)
        }
        return true
    }

    func testEveryImageTheReadmeReferencesExists() throws {
        let local = try imageTargets().filter { !$0.hasPrefix("http") }
        XCTAssertFalse(local.isEmpty, "the README references no local images at all")

        let missing = local.filter { !existsCaseSensitively($0) }
        XCTAssertTrue(missing.isEmpty, "README points at files that do not exist: \(missing)")
    }

    /// `FileManager.fileExists` is case-insensitive on macOS, and so is the CI
    /// runner's filesystem, but GitHub serves paths case-sensitively. Without
    /// this, `docs/Demo.gif` would pass everywhere we check and still render as
    /// a broken image on the web.
    func testTheExistenceCheckIsCaseSensitive() {
        XCTAssertTrue(existsCaseSensitively(Self.demoPath))
        XCTAssertFalse(
            existsCaseSensitively("DOCS/Demo.GIF"),
            "a wrong-case path must be rejected: it resolves on macOS but breaks on GitHub"
        )
    }

    func testTheDemoStaysSmallEnoughToLoadQuickly() throws {
        let path = root.appending(path: Self.demoPath).path
        let size = try XCTUnwrap(
            FileManager.default.attributesOfItem(atPath: path)[.size] as? Int
        )
        XCTAssertLessThan(
            size, 2_000_000,
            "the demo is the first thing a visitor loads; re-record at a smaller scale"
        )
    }

    func testTheReadmeShowsTheDemo() throws {
        XCTAssertTrue(
            try imageTargets().contains(Self.demoPath),
            "the README must lead with \(Self.demoPath) so visitors see what the app does"
        )
    }
}
