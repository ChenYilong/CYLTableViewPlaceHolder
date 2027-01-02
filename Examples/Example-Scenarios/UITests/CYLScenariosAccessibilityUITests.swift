//
//  CYLScenariosAccessibilityUITests.swift
//  ExampleScenariosUITests
//
//  The accessibility audit of the scenarios example: the first screen, then every tab of its tab bar, so an issue names
//  its screen. Runs on iOS 17 and later (the audit's API); below iOS 17 the test is skipped, and the skip says so.
//

import XCTest

final class CYLScenariosAccessibilityUITests: XCTestCase {

    override func setUp() {
        // Every screen and every tab is audited, even when an earlier one reports issues.
        continueAfterFailure = true
    }

    @MainActor
    func testAccessibilityAuditOfTheFirstScreenAndEveryTab() throws {
        guard #available(iOS 17.0, *) else {
            throw XCTSkip("Skipped: performAccessibilityAudit needs iOS 17 or later; this run is "
                + "\(ProcessInfo.processInfo.operatingSystemVersionString), so no screen was audited.")
        }
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 30), "the scenarios example opens a window")
        auditCurrentScreen(app, name: "first screen")

        // The tab bar and its tabs are required: a missing one fails the test, and so does fewer than four tabs, so it
        // never passes with only the first screen audited. The plus button (identifier `plusButton`) is a button of the
        // tab bar too, but it opens a page of its own, so it is not one of the tabs.
        let tabBar = app.tabBars.firstMatch
        guard tabBar.waitForExistence(timeout: 10) else {
            return XCTFail("the scenarios example shows its tab bar")
        }
        let tabs = tabBar.buttons.allElementsBoundByIndex.filter { $0.identifier != "plusButton" }
        guard tabs.count >= 4 else {
            return XCTFail("the tab bar shows at least four tabs besides the plus button: found \(tabs.count)")
        }
        for (offset, tab) in tabs.enumerated() where offset > 0 {
            tab.tap()
            let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == YES"), object: tab)
            XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 10), .completed, "tab \(offset + 1) is selected")
            auditCurrentScreen(app, name: "tab \(offset + 1)")
        }
    }

    /// Every reported issue fails. An audit that errors out without reporting an issue is a tool failure: retry it
    /// (the same rule as the accessibility tests of the library).
    @available(iOS 17.0, *)
    @MainActor
    private func auditCurrentScreen(_ app: XCUIApplication, name: String) {
        for attempt in 1...3 {
            var issues = 0
            do {
                try app.performAccessibilityAudit(for: .all) { issue in
                    issues += 1
                    NSLog("CYLScenariosAudit: %@ | %@ | %@", name, issue.compactDescription, issue.detailedDescription)
                    return false
                }
                return
            } catch {
                if issues > 0 || attempt == 3 {
                    XCTFail("Accessibility audit of the \(name) failed (\(issues) issues): \(error)")
                    return
                }
                NSLog("CYLScenariosAudit: %@ audit error without issues, retrying (%@)", name, String(describing: error))
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 2))
            }
        }
    }
}
