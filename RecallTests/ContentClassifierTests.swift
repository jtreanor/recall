import XCTest
@testable import Recall

final class ContentClassifierTests: XCTestCase {

    // MARK: - looksLikeMarkdown

    func testDetectsHeadingsAndList() {
        let md = """
        # Title

        Some intro paragraph.

        - first
        - second
        """
        XCTAssertTrue(looksLikeMarkdown(md))
    }

    func testDetectsLinkAndEmphasis() {
        let md = "See the **important** [guide](https://example.com) before starting."
        XCTAssertTrue(looksLikeMarkdown(md))
    }

    func testDetectsFencedCodeAndHeading() {
        let md = """
        ## Example

        ```swift
        let x = 1
        ```
        """
        XCTAssertTrue(looksLikeMarkdown(md))
    }

    func testDetectsNumberedListAndBlockquote() {
        let md = """
        1. step one
        2. step two

        > a note
        """
        XCTAssertTrue(looksLikeMarkdown(md))
    }

    func testPlainProseIsNotMarkdown() {
        XCTAssertFalse(looksLikeMarkdown("Just a normal sentence about nothing in particular."))
    }

    func testSingleBulletIsNotMarkdown() {
        // One weak signal is not enough.
        XCTAssertFalse(looksLikeMarkdown("- buy milk and eggs from the store later today"))
    }

    func testShortTextIsNotMarkdown() {
        XCTAssertFalse(looksLikeMarkdown("# hi"))
    }

    func testNilIsNotMarkdown() {
        XCTAssertFalse(looksLikeMarkdown(nil))
    }

    // MARK: - looksLikeCode

    func testDetectsSwiftCode() {
        let code = """
        func greet(name: String) -> String {
            return "Hello, \\(name)"
        }
        """
        XCTAssertTrue(looksLikeCode(code))
    }

    func testPlainProseIsNotCode() {
        XCTAssertFalse(looksLikeCode("This is a perfectly ordinary English sentence with no code."))
    }

    // MARK: - Precedence

    func testMarkdownWithCodeFenceIsMarkdownNotCode() {
        // A markdown doc embedding code should classify as markdown first.
        let md = """
        # How to

        Run the function:

        ```swift
        func main() { return }
        ```

        - note one
        - note two
        """
        XCTAssertTrue(looksLikeMarkdown(md))
    }
}
