//
//  CYLScenarioStyle.swift
//  Example-Scenarios
//
//  The demo's one place for its look (docs/instructions/examples.md, "Liquid Glass first, a flat switch, and the page
//  gradient"): Liquid Glass or flat for the tag lists and the tab bar together, switched at the top of the first tab, and
//  the two-color gradient behind the tab pages.
//

import UIKit
import CYLTabBarController
import CollectionViewClassifyMenu

enum CYLScenarioStyle {

    /// Kept in memory only, so every launch starts in Liquid Glass; it survives the rebuild of the root.
    private(set) static var isFlat = false

    static var tagBackgroundStyle: CYLTagBackgroundStyle { isFlat ? .flat : .liquidGlass }

    /// The value of the tab bar configuration key `CYLTabBarControllerStyleType`.
    static var tabBarStyle: String { isFlat ? "flatDesign" : "liquidGlass" }

    /// The gradient's two colors, read on 2026-11-30 from the profile the iTerm2 running on macOS uses (only a macOS session
    /// reads them): its Background Color, #00033F.
    static let gradientStartColor = UIColor(red: 0x00 / 255.0, green: 0x03 / 255.0, blue: 0x3F / 255.0, alpha: 1)
    /// The same profile's Foreground Color, #00FFBC.
    static let gradientEndColor = UIColor(red: 0x00 / 255.0, green: 0xFF / 255.0, blue: 0xBC / 255.0, alpha: 1)

    /// The look of a page with the gradient. The gradient is the same in light and dark appearance and starts dark, so
    /// the page's content and its navigation bar use light colors in both.
    static func applyPageLook(to page: UIViewController) {
        page.overrideUserInterfaceStyle = .dark
        let atEdge = UINavigationBarAppearance()
        atEdge.configureWithTransparentBackground()
        let scrolled = UINavigationBarAppearance()
        scrolled.configureWithTransparentBackground()
        scrolled.backgroundEffect = UIBlurEffect(style: .systemThinMaterialDark)
        for appearance in [atEdge, scrolled] {
            appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        }
        page.navigationItem.scrollEdgeAppearance = atEdge
        page.navigationItem.standardAppearance = scrolled
    }

    /// "Liquid Glass" with a switch: on at launch; off shows the tag lists and the tab bar flat.
    static func barButtonItem() -> UIBarButtonItem {
        let title = CYLScenarioLocalizedString(.liquidGlass)
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .footnote)
        label.textColor = .white
        label.isAccessibilityElement = false
        let toggle = UISwitch()
        toggle.isOn = !isFlat
        toggle.accessibilityLabel = title
        toggle.accessibilityIdentifier = "styleSwitch"
        toggle.addAction(UIAction { action in
            guard let toggle = action.sender as? UISwitch, let window = toggle.window else { return }
            isFlat = !toggle.isOn
            // After the switch has moved: the whole interface is rebuilt, as after a language change.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                window.cyl_setRootViewControllerProvider { CYLScenarioTabBarController.makeForDemo() }
            }
        }, for: .valueChanged)
        let stack = UIStackView(arrangedSubviews: [label, toggle])
        stack.spacing = 6
        stack.alignment = .center
        return UIBarButtonItem(customView: stack)
    }
}

/// The page background of the tab pages: the two-color diagonal gradient over the whole screen, behind everything, so the
/// glass section cards, tags and tail fold control have something to refract.
final class CYLScenarioBackdropView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        let gradient = layer as! CAGradientLayer
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.colors = [CYLScenarioStyle.gradientStartColor.cgColor, CYLScenarioStyle.gradientEndColor.cgColor]
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Behind the content of `view`, filling it.
    static func install(in view: UIView) {
        let backdrop = CYLScenarioBackdropView(frame: view.bounds)
        backdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(backdrop, at: 0)
    }
}
