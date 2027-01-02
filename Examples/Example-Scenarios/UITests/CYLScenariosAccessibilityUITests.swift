//
//  CYLScenariosAccessibilityUITests.swift
//  ExampleScenariosUITests
//
//  The accessibility audit of the scenarios example: the first screen, then every tab of its tab bar when the
//  accessibility tree exposes one, so an issue names its screen. Runs on iOS 17 and later (the audit's API).
//

import XCTest

final class CYLScenariosAccessibilityUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testAccessibilityAuditOfTheFirstScreenAndEveryTab() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 30), "the scenarios example opens a window")
        auditCurrentScreen(app, name: "first screen")

        // The library's tab bar is not always a UITabBar in the accessibility tree; without one the first screen is all.
        let tabBar = app.tabBars.firstMatch
        guard tabBar.waitForExistence(timeout: 10) else { return }
        for index in 1..<max(1, tabBar.buttons.count) {
            let tab = tabBar.buttons.element(boundBy: index)
            tab.tap()
            let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == YES"), object: tab)
            XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 10), .completed, "tab \(index + 1) is selected")
            auditCurrentScreen(app, name: "tab \(index + 1)")
        }
    }

    /// Every reported issue fails. An audit that errors out without reporting an issue is a tool failure: retry it
    /// (the same rule as the accessibility tests of the library).
    @MainActor
    private func auditCurrentScreen(_ app: XCUIApplication, name: String) {
        guard #available(iOS 17.0, *) else { return }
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
