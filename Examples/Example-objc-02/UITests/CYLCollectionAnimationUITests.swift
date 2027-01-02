import XCTest

final class CYLCollectionAnimationUITests: XCTestCase {
    /// Waits until `state` holds, for at most `timeout` seconds (XCTest's clock); returns whether it did.
    @discardableResult
    @MainActor
    private func waitForState(timeout: TimeInterval = 10, _ state: @escaping () -> Bool) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in state() }, object: nil)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Waits until the element's top edge stops moving: the same value on three reads in a row.
    @MainActor
    private func waitUntilSettled(_ element: XCUIElement, timeout: TimeInterval = 10) {
        var last: CGFloat?
        var sameReads = 0
        waitForState(timeout: timeout) {
            let minY = element.frame.minY
            sameReads = minY == last ? sameReads + 1 : 0
            last = minY
            return sameReads >= 2
        }
    }

    @MainActor
    func testHeaderAndFooterRefreshComplete() {
        let app = XCUIApplication()
        app.launch()
        let collection = app.collectionViews["issue1523Collection"]
        XCTAssertTrue(collection.waitForExistence(timeout: 10))
        let top = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
        let bottom = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
        top.press(forDuration: 0.1, thenDragTo: bottom)
        XCTAssertTrue(app.navigationBars["Header completed 1"].waitForExistence(timeout: 8))
        for _ in 0..<4 {
            collection.swipeUp()
        }
        bottom.press(forDuration: 0.1, thenDragTo: top)
        XCTAssertTrue(app.navigationBars["Footer completed"].waitForExistence(timeout: 8))
    }

    @MainActor
    func testRepeatedHeaderRefreshKeepsFirstItemPosition() {
        let app = XCUIApplication()
        app.launch()
        let collection = app.collectionViews["issue1523Collection"]
        XCTAssertTrue(collection.waitForExistence(timeout: 10))
        let first = app.cells["item-0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        let initialY = first.frame.minY
        let top = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
        let bottom = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
        for index in 1...4 {
            top.press(forDuration: 0.1, thenDragTo: bottom)
            XCTAssertTrue(app.navigationBars["Header completed \(index)"].waitForExistence(timeout: 8))
            waitForState { abs(first.frame.minY - initialY) <= 2 }
            XCTAssertTrue(first.exists)
            XCTAssertEqual(first.frame.minY, initialY, accuracy: 2)
        }
    }

    // MJRefresh #1483: drag the collection again, down and up, while the header refreshes (`-slowLoad`: 20 s), three
    // refreshes in a row; after each one the first item is back at its launch position, not moved up.
    @MainActor
    func testDraggingDuringHeaderRefreshKeepsFirstItemPosition() {
        let app = XCUIApplication()
        app.launchArguments = ["-slowLoad"]
        app.launch()
        let collection = app.collectionViews["issue1523Collection"]
        XCTAssertTrue(collection.waitForExistence(timeout: 10))
        let first = app.cells["item-0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        waitUntilSettled(first)
        let initialY = first.frame.minY
        let top = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
        let bottom = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
        let middle = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let lower = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
        for index in 1...3 {
            // A slow runner's drag may not reach the trigger distance (c4fb1cb8, and again in run 49452442851, where
            // two pulls in a row failed): pull up to three times before asserting.
            var refreshStarted = false
            for _ in 0..<3 where !refreshStarted {
                top.press(forDuration: 0.1, thenDragTo: bottom)
                refreshStarted = app.navigationBars["Header refreshing"].waitForExistence(timeout: 5)
            }
            XCTAssertTrue(refreshStarted, "refresh \(index): the header refresh started")
            let headerStarted = Date()
            // Pull further while refreshing, push the content up, and pull again before the load ends.
            middle.press(forDuration: 0.1, thenDragTo: lower)
            lower.press(forDuration: 0.1, thenDragTo: top)
            top.press(forDuration: 0.1, thenDragTo: middle)
            // The push up may reach the end and start the footer too (title "Footer refreshing"), as a user's would.
            // On a slow runner the four drags take longer than the 20 s load (run 49057408933: 90 s), so "Header
            // completed N" is already replaced by a footer title when it is looked for, and no wait helps (30 s and 60
            // s both failed). What counts is that no refresh is running any more: neither "Header refreshing" nor
            // "Footer refreshing". The title is no proof that the header load is over: the footer start and end (0.8 s,
            // "Footer completed") replace the header's title, so on a fast runner neither refreshing title shows at t =
            // 22 s although the 20 s header load is still running (run 49452442851, attempt 3). Wait for the load
            // itself: its length plus a margin.
            while Date() < headerStarted.addingTimeInterval(25) {
                RunLoop.current.run(until: Date().addingTimeInterval(0.5))
            }
            waitForState(timeout: 90) {
                !app.navigationBars["Header refreshing"].exists && !app.navigationBars["Footer refreshing"].exists
            }
            XCTAssertFalse(app.navigationBars["Header refreshing"].exists, "refresh \(index): the header refresh ended")
            XCTAssertFalse(app.navigationBars["Footer refreshing"].exists, "refresh \(index): the footer refresh ended")
            // The dragged content may rest below the top; scroll back with the status bar like a user.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.01)).tap()
            waitForState { abs(first.frame.minY - initialY) <= 2 }
            waitUntilSettled(first)
            XCTAssertTrue(first.exists)
            XCTAssertEqual(first.frame.minY, initialY, accuracy: 2, "refresh \(index): the first item did not move up")
        }
        saveScreenshot("1483-after-dragging-during-refresh")
    }

    // Reported with #1523: after scrolling to the end and loading more (nothing new arrives), the header must return to
    // where it was at launch, laid out from the navigation bar's origin like the content, not lower.
    @MainActor
    func testHeaderReturnsAfterFooterLoad() {
        headerReturnsAfterFooterLoad(arguments: [], name: "footer")
    }

    @MainActor
    func testHeaderReturnsAfterFooterLoadWithNoMoreData() {
        headerReturnsAfterFooterLoad(arguments: ["-noMoreData"], name: "nomoredata")
    }

    @MainActor
    private func headerReturnsAfterFooterLoad(arguments: [String], name: String) {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        let collection = app.collectionViews["issue1523Collection"]
        XCTAssertTrue(collection.waitForExistence(timeout: 10))
        let first = app.cells["item-0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        waitUntilSettled(first)
        let initialFirstY = first.frame.minY
        let header = app.staticTexts["Pull down to refresh"]
        let initialHeaderY: CGFloat? = header.exists ? header.frame.minY : nil
        saveScreenshot("\(name)-1-launch")
        assertRestingLayout(app: app, collection: collection, first: first, header: header, step: "launch")

        let top = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
        let bottom = collection.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
        for _ in 0..<4 {
            collection.swipeUp()
        }
        bottom.press(forDuration: 0.1, thenDragTo: top)
        XCTAssertTrue(app.navigationBars["Footer completed"].waitForExistence(timeout: 8))
        waitUntilSettled(first)
        saveScreenshot("\(name)-2-after-footer")

        // Tapping the status bar scrolls to the top without pulling the header. Wait for the scroll to finish (up to
        // 10 s) instead of a fixed 2 s: on a slow runner (e984868, the test took 75 s) the first item was still 91 pt
        // below its launch position after 2 s. A content that never returns still fails the assertion below.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.01)).tap()
        waitForState { abs(first.frame.minY - initialFirstY) <= 2 }
        waitUntilSettled(first)
        saveScreenshot("\(name)-3-back-at-top")
        XCTAssertTrue(app.navigationBars["Footer completed"].exists, "scrolling back must not start a header refresh")
        XCTAssertEqual(first.frame.minY, initialFirstY, accuracy: 2, "the content returns to its launch position")
        if let initialHeaderY {
            XCTAssertTrue(header.exists)
            XCTAssertEqual(header.frame.minY, initialHeaderY, accuracy: 2, "the header returns to its launch position")
        }
        assertRestingLayout(app: app, collection: collection, first: first, header: header, step: "back at top")
    }

    /// The resting layout the issue reporter expects, in absolute terms (not only "same as launch"): the content is
    /// laid out from the navigation bar's origin, so the first item sits just below the bar (bar bottom + the 20 pt
    /// section inset), and the idle header stays behind the bar instead of showing below it.
    @MainActor
    private func assertRestingLayout(app: XCUIApplication, collection: XCUIElement, first: XCUIElement,
                                     header: XCUIElement, step: String) {
        let bar = app.navigationBars.firstMatch
        XCTAssertTrue(bar.exists, "\(step): navigation bar")
        XCTAssertLessThanOrEqual(collection.frame.minY, bar.frame.minY,
                                 "\(step): the collection view shares the navigation bar's y origin, not below it")
        XCTAssertEqual(first.frame.minY, bar.frame.maxY + 20, accuracy: 2,
                       "\(step): the first item sits right below the navigation bar")
        if header.exists {
            XCTAssertLessThanOrEqual(header.frame.maxY, bar.frame.maxY + 1,
                                     "\(step): the idle header must not show below the navigation bar")
        }
    }

    /// Saves a screenshot to CYL_SCREENSHOT_DIR (set by scripts/ci-build-example.sh through TEST_RUNNER_) and attaches
    /// it.
    private func saveScreenshot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        guard let directory = ProcessInfo.processInfo.environment["CYL_SCREENSHOT_DIR"], !directory.isEmpty else {
            return
        }
        let url = URL(fileURLWithPath: directory).appendingPathComponent("ExampleObjC02-\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
    }
}
