import XCTest

final class CYLExampleSwiftUIUITests: XCTestCase {
    @MainActor
    func testOriginalConfigurationLosesRefreshAfterDataUpdate() {
        let app = XCUIApplication()
        app.launchArguments.append("-reproduce-1628")
        app.launch()
        let button = app.buttons["Start refresh"]
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        button.tap()
        // Appears when the refreshing header is replaced; the 5 s "Finished" write still overwrites it.
        XCTAssertTrue(app.staticTexts["Lost refresh"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testRefreshSurvivesSwiftUIDataUpdate() {
        let app = XCUIApplication()
        app.launch()
        let button = app.buttons["Start refresh"]
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        button.tap()
        XCTAssertTrue(app.staticTexts["Refreshing"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Finished"].waitForExistence(timeout: 8))
    }

    @MainActor
    func testPullGestureSurvivesSwiftUIDataUpdate() {
        let app = XCUIApplication()
        app.launch()
        let list = app.scrollViews["songList"]
        XCTAssertTrue(list.waitForExistence(timeout: 10))
        let start = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        let end = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        start.press(forDuration: 0.1, thenDragTo: end)
        XCTAssertTrue(app.staticTexts["Refreshing"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.staticTexts["Finished"].waitForExistence(timeout: 8))
    }

    @MainActor
    func testRepresentedFooterSurvivesRepeatedNavigationTeardown() {
        let app = XCUIApplication()
        app.launch()
        let open = app.buttons["Open footer lifecycle"]
        XCTAssertTrue(open.waitForExistence(timeout: 10))
        let destination = app.staticTexts["Footer lifecycle"]
        for _ in 0..<5 {
            XCTAssertTrue(push(open, until: destination))
            let back = app.navigationBars.buttons.element(boundBy: 0)
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            XCTAssertTrue(destination.waitForExistence(timeout: 5))
            back.tap()
            XCTAssertTrue(open.waitForExistence(timeout: 5))
        }
    }

    /// Taps `link` once it is hittable, and once more only when no push started: `destination` is missing and `link` is
    /// still on screen. On a slow runner the first tap after launch can land before SwiftUI's navigation link takes
    /// taps, and the navigation bar stays on the first screen (run 48388687370, 2026-12-09).
    @MainActor
    private func push(_ link: XCUIElement, until destination: XCUIElement) -> Bool {
        let hittable = NSPredicate(format: "hittable == true")
        for _ in 0..<2 {
            let ready = XCTNSPredicateExpectation(predicate: hittable, object: link)
            guard XCTWaiter().wait(for: [ready], timeout: 5) == .completed else { return destination.exists }
            link.tap()
            if destination.waitForExistence(timeout: 5) { return true }
            if !link.exists { return false }
        }
        return false
    }

    /// The core placeholder shows its text (and its icon) when the library comes through Swift Package Manager. With
    /// `CYL_SCREENSHOT_DIR` set (a `TEST_RUNNER_` variable) the screen is also saved there.
    @MainActor
    func testPlaceholderShowsTextFromTheCoreBundle() throws {
        let app = XCUIApplication()
        app.launch()
        let open = app.buttons["Open placeholder"]
        XCTAssertTrue(open.waitForExistence(timeout: 10))
        open.tap()
        XCTAssertTrue(app.staticTexts["Placeholder"].waitForExistence(timeout: 5))
        let text = app.staticTexts.containing(NSPredicate(format: "label CONTAINS[c] 'network'")).firstMatch
        XCTAssertTrue(text.waitForExistence(timeout: 5), "the placeholder text from the core bundle is missing")
        XCTAssertFalse(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'CYLPlaceholder'")).firstMatch.exists,
                       "a localization key was shown instead of a text")
        Thread.sleep(forTimeInterval: 1)
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.lifetime = .keepAlways
        add(attachment)
        if let directory = ProcessInfo.processInfo.environment["CYL_SCREENSHOT_DIR"] {
            let name = ProcessInfo.processInfo.environment["CYL_SCREENSHOT_NAME"] ?? "ExampleSwiftUI-placeholder.png"
            try shot.pngRepresentation.write(to: URL(fileURLWithPath: directory).appendingPathComponent(name))
        }
    }
}
