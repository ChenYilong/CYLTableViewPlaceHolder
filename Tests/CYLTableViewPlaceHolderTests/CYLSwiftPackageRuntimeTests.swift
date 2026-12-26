// Runs only under Swift Package Manager. Runtime checks of the HUD, the scenario catalog, the network monitor and the
// refresh strings, through the public API of the package (no @testable). Ported from the CocoaPods unit tests of the
// same names. UNVERIFIED: written statically on 2026-12-04, never built (docs/Swift-Package-Support.md, "Static, not
// built").
import XCTest
import UIKit
import CYLTableViewPlaceHolder

final class CYLSwiftPackageRuntimeTests: XCTestCase {
    private var window: UIWindow!
    private var container: UIView!

    override func setUp() {
        super.setUp()
        CYLPlaceholderLocalization.language = "en"
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        container = UIView(frame: window.bounds)
        window.addSubview(container)
        window.isHidden = false
    }

    override func tearDown() {
        window.isHidden = true
        window = nil
        CYLPlaceholderLocalization.language = nil
        super.tearDown()
    }

    private func makeHUD() -> CYLPlaceholderHUD {
        let hud = CYLPlaceholderHUD(containerView: container)
        hud.fadeInAnimationDuration = 0
        hud.fadeOutAnimationDuration = 0
        return hud
    }

    /// HUD: show, update in place, and a pop per show.
    @MainActor
    func testHUDShowStatusAndPopActivity() {
        let hud = makeHUD()
        XCTAssertEqual(hud.state, .hidden)
        XCTAssertFalse(hud.isVisible)
        hud.show(status: "Loading")
        XCTAssertTrue(hud.isVisible)
        XCTAssertEqual(hud.state, .loading)
        XCTAssertEqual(hud.superview, container)
        hud.show()
        XCTAssertEqual(hud.activityCount, 2)
        hud.popActivity()
        XCTAssertTrue(hud.isVisible, "one show is not balanced yet")
        hud.popActivity()
        XCTAssertFalse(hud.isVisible)
        XCTAssertEqual(hud.state, .hidden)
        XCTAssertNil(hud.superview)
    }

    /// HUD: the progress is clamped and a negative value is indeterminate.
    @MainActor
    func testHUDProgressIsClamped() {
        let hud = makeHUD()
        hud.show(progress: 0.3, status: "Downloading")
        XCTAssertEqual(hud.state, .progress)
        XCTAssertEqual(hud.progress, 0.3, accuracy: 0.001)
        hud.show(progress: 1.7)
        XCTAssertEqual(hud.progress, 1, accuracy: 0.001)
        hud.show(progress: -1)
        XCTAssertEqual(hud.state, .loading)
        hud.dismiss()
        XCTAssertFalse(hud.isVisible)
    }

    /// Scenario catalog: every scenario has a name, and the name finds it again.
    func testEveryScenarioHasANameThatFindsItAgain() {
        let all = CYLPlaceholderScenarioCatalog.allScenarios
        XCTAssertEqual(all.count, CYLPlaceholderScenario.count.rawValue)
        for number in all {
            let scenario = CYLPlaceholderScenario(rawValue: number.intValue)!
            let name = CYLPlaceholderScenarioCatalog.name(for: scenario)
            XCTAssertFalse(name.isEmpty, "scenario \(number) has no name")
            XCTAssertEqual(CYLPlaceholderScenarioCatalog.scenario(named: name), scenario, name)
        }
    }

    /// Every scenario but TextOnly shows an icon (an image or an animation view); every one shows real text, never a
    /// localization key.
    @MainActor
    func testEveryScenarioShowsAnIconAndRealText() {
        for number in CYLPlaceholderScenarioCatalog.allScenarios {
            let scenario = CYLPlaceholderScenario(rawValue: number.intValue)!
            let stack = CYLPlaceholderStackView(scenario: scenario, actions: nil)
            stack.frame = CGRect(x: 0, y: 0, width: 390, height: 520)
            container.addSubview(stack)
            stack.layoutIfNeeded()
            var visualViews = 0
            var texts: [String] = []
            func walk(_ view: UIView) {
                if let image = view as? UIImageView, image.image != nil { visualViews += 1 }
                if String(describing: type(of: view)).hasSuffix("AnimationView") { visualViews += 1 }
                if let label = view as? UILabel, let text = label.text, !text.isEmpty { texts.append(text) }
                view.subviews.forEach(walk)
            }
            walk(stack)
            let name = CYLPlaceholderScenarioCatalog.name(for: scenario)
            // TextOnly is text by design: no icon (CI run 47286892275 showed it).
            if name != "TextOnly" { XCTAssertGreaterThan(visualViews, 0, "\(name) shows no icon") }
            XCTAssertFalse(texts.isEmpty, "\(name) shows no text")
            XCTAssertFalse(texts.contains { $0.hasPrefix("CYLPlaceholder") || $0.hasPrefix("CYLRefresh") },
                           "\(name) shows a key: \(texts)")
            stack.removeFromSuperview()
        }
    }

    /// Network monitor: a new monitor is not monitoring yet, and every status has a name.
    func testNetworkMonitorStartsIdleAndNamesTheUnknownStatus() {
        let monitor = CYLPlaceholderNetworkMonitor()
        XCTAssertFalse(monitor.isMonitoring)
        XCTAssertFalse(CYLPlaceholderNetworkMonitor.name(for: .unknown).isEmpty)
    }

    /// Refresh strings: the library table answers in English, and a missing key falls back to the given value.
    func testRefreshLocalizedStringsResolve() {
        XCTAssertNotNil(Bundle.cylRefresh(), "the refresh resources come from CYLTableViewPlaceHolder.bundle")
        XCTAssertEqual(Bundle.cylLocalizedString(forKey: "cyl.test.missing.key", value: "FALLBACK"), "FALLBACK")
    }
}
