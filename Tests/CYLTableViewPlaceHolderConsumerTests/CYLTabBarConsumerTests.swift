// Regression guard of the SwiftPM graph: this package and the CYLTabBarController product link into one test bundle, so
// both resolve to one CYLTabBarController and one CYLDeallocBlockExecutor revision (no duplicate package identity, no
// duplicate Objective-C class). Runs under `scripts/ci-spm-package-tests.sh`.
import XCTest
import UIKit
import CYLTabBarController
import CYLTableViewPlaceHolder

final class CYLTabBarConsumerTests: XCTestCase {
    /// The tab bar controller and a placeholder live in one graph: a tab bar hosts a view controller whose view shows a
    /// placeholder.
    @MainActor
    func testTabBarAndPlaceholderShareOneGraph() throws {
        CYLPlaceholderLocalization.language = "en"
        defer { CYLPlaceholderLocalization.language = nil }
        let tabBarController = CYLTabBarController()
        XCTAssertTrue((tabBarController as AnyObject) is UITabBarController,
                      "CYLTabBarController is a UITabBarController")
        let page = UIViewController()
        let placeholder = CYLPlaceholderStackView(scenario: .networkUnavailable, actions: nil)
        page.view.addSubview(placeholder)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 520))
        window.rootViewController = page
        window.makeKeyAndVisible()
        placeholder.frame = page.view.bounds
        placeholder.layoutIfNeeded()
        XCTAssertNotNil(placeholder.window, "the placeholder is on screen")
        XCTAssertGreaterThan(placeholder.bounds.height, 0)
        window.isHidden = true
    }
}
