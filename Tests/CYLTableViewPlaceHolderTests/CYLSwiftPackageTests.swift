// Runs only under Swift Package Manager (`xcodebuild test -scheme CYLTableViewPlaceHolder -destination ...` at the
// repository root through a package consumer, or `swift test` on a destination that has UIKit). The CocoaPods build has
// its own unit tests.
import XCTest
import UIKit
import CYLTableViewPlaceHolder

final class CYLSwiftPackageTests: XCTestCase {
    override func tearDown() {
        CYLPlaceholderLocalization.language = nil
        super.tearDown()
    }

    /// The core bundle resolves through `Bundle.module`, and its .lproj folders stay inside it.
    func testBundleKeepsLanguageFolders() throws {
        let bundle = try XCTUnwrap(CYLPlaceholderResourceBundle())
        for language in ["en", "zh-Hans", "ja"] {
            XCTAssertNotNil(bundle.path(forResource: language, ofType: "lproj"),
                            "\(language).lproj missing in the bundle")
        }
        CYLPlaceholderLocalization.language = "zh-Hans"
        XCTAssertEqual(CYLPlaceholderLocalization.localizedString(forKey: "CYLPlaceholderEmptyText",
            fallback: "FALLBACK"), "暂无内容")
    }

    /// A placeholder shows its image and its text (the image and the strings come from the bundle).
    @MainActor
    func testPlaceholderRendersImageAndText() throws {
        CYLPlaceholderLocalization.language = "en"
        let placeholder = CYLPlaceholderStackView(scenario: .networkUnavailable, actions: nil)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 520))
        window.backgroundColor = .systemBackground
        let host = UIViewController()
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.addSubview(placeholder)
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholder.centerXAnchor.constraint(equalTo: host.view.centerXAnchor),
            placeholder.centerYAnchor.constraint(equalTo: host.view.centerYAnchor),
            placeholder.widthAnchor.constraint(lessThanOrEqualTo: host.view.widthAnchor, constant: -32)
        ])
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
        host.view.layoutIfNeeded()

        var images: [UIImageView] = []
        var labels: [UILabel] = []
        var animations: [UIView] = []
        func walk(_ view: UIView) {
            if let image = view as? UIImageView, let picture = image.image, picture.size.width > 8,
                image.bounds.width > 8, !image.isHidden { images.append(image) }
            // With an animation engine linked (the CYLTabBarController product) the icon is the animation view, and the
            // base class hides the image.
            if String(describing: type(of: view)).hasSuffix("AnimationView"), !view.isHidden, view.bounds.width > 8,
               !(view.superview.map { String(describing: type(of: $0)).hasSuffix("AnimationView") }
                 ?? false) { animations.append(view) }
            if let label = view as? UILabel, let text = label.text, !text.isEmpty { labels.append(label) }
            view.subviews.forEach(walk)
        }
        walk(placeholder)
        XCTAssertFalse(images.isEmpty && animations.isEmpty, "the placeholder shows no image and no animation")
        XCTAssertFalse(labels.isEmpty, "the placeholder shows no text")
        let texts = labels.compactMap(\.text)
        XCTAssertFalse(texts.contains { $0.hasPrefix("CYLPlaceholder") }, "a key was shown instead of a text: \(texts)")
    }
}
