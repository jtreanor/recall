import XCTest
@testable import Recall

final class URLDetectionTests: XCTestCase {

    // MARK: - detectURL accuracy
    //
    // An item counts as a URL only when the whole trimmed content *is* a single
    // link (e.g. a URL copied from the address bar). Text that merely contains a
    // link — a sentence, a markdown block, a code snippet — is not a URL.

    func testDetectsPlainHTTPSURL() {
        XCTAssertNotNil(detectURL(in: "https://github.com/jtreanor/recall"))
    }

    func testDetectsHTTPURL() {
        XCTAssertNotNil(detectURL(in: "http://example.com"))
    }

    func testDetectsURLWithSurroundingWhitespace() {
        XCTAssertNotNil(detectURL(in: "  https://apple.com\n"))
    }

    func testDoesNotDetectURLMidSentence() {
        XCTAssertNil(detectURL(in: "Check out https://apple.com for more info."))
    }

    func testDoesNotDetectURLAtEndOfSentence() {
        XCTAssertNil(detectURL(in: "Visit https://swift.org."))
    }

    func testDoesNotDetectPlainText() {
        XCTAssertNil(detectURL(in: "This is just plain text with no URL"))
    }

    func testDoesNotDetectCodeWithoutURL() {
        XCTAssertNil(detectURL(in: "func hello() -> String { return \"world\" }"))
    }

    func testDoesNotDetectMarkdownBlockContainingURL() {
        let markdown = """
        # Release notes

        See the [docs](https://example.com/docs) for details, and visit
        https://example.com for the download.

        - item one
        - item two
        """
        XCTAssertNil(detectURL(in: markdown))
    }

    func testDoesNotDetectURLEmbeddedInToken() {
        XCTAssertNil(detectURL(in: "source=https://apple.com&ref=x y"))
    }

    func testExtractsCorrectHost() {
        let url = detectURL(in: "https://github.com/jtreanor")
        XCTAssertEqual(url?.host, "github.com")
    }

    // MARK: - HistoryItem.detectedURL via HistoryStore

    func testInsertedURLItemHasDetectedURL() throws {
        let store = makeStore()
        let item = try XCTUnwrap(store.insert(item: .text("https://apple.com", rtf: nil)))
        XCTAssertNotNil(item.detectedURL)
        XCTAssertEqual(item.detectedURL?.host, "apple.com")
    }

    func testInsertedPlainTextHasNoDetectedURL() throws {
        let store = makeStore()
        let item = try XCTUnwrap(store.insert(item: .text("just plain text", rtf: nil)))
        XCTAssertNil(item.detectedURL)
    }

    func testInsertedURLMidSentenceHasNoDetectedURL() throws {
        let store = makeStore()
        let item = try XCTUnwrap(store.insert(item: .text("Check https://swift.org for details", rtf: nil)))
        XCTAssertNil(item.detectedURL)
    }

    func testFetchedURLItemPreservesDetectedURL() throws {
        let store = makeStore()
        try store.insert(item: .text("https://swift.org", rtf: nil))
        let fetched = try XCTUnwrap(store.fetchAll().first)
        XCTAssertNotNil(fetched.detectedURL)
        XCTAssertEqual(fetched.detectedURL?.host, "swift.org")
    }

    func testFetchedPlainTextItemHasNoDetectedURL() throws {
        let store = makeStore()
        try store.insert(item: .text("no URL here", rtf: nil))
        let fetched = try XCTUnwrap(store.fetchAll().first)
        XCTAssertNil(fetched.detectedURL)
    }

    // MARK: - Helpers

    private func makeStore() -> HistoryStore {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let imagesDir = tempDir.appendingPathComponent("images")
        try! FileManager.default.createDirectory(at: imagesDir, withIntermediateDirectories: true)
        let db = try! Database(path: tempDir.appendingPathComponent("test.db").path)
        let defaults = UserDefaults(suiteName: "URLDetectionTests.\(UUID().uuidString)")!
        defaults.set(500, forKey: "historyLimit")
        return HistoryStore(db: db, imagesDir: imagesDir, settings: SettingsManager(defaults: defaults))
    }
}
