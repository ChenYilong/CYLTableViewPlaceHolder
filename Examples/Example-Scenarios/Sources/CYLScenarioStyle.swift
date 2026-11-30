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

/// The page background of the tab pages: the two-color diagonal gradient over the whole screen, behind everything, with
/// two waves moving across its lower part, so the glass section cards, tags and tail fold control have something to
/// refract. Core Animation runs the waves (no timer); with Reduce Motion the gradient is still, without waves.
final class CYLScenarioBackdropView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    private struct Wave {
        let layer = CAShapeLayer()
        let color: UIColor
        /// Where the wave's middle line is, as a part of the height. Kept low: the title and status bar stay on the dark end.
        let level: CGFloat
        let amplitude: CGFloat
        /// The wavelength as a part of the width.
        let length: CGFloat
        /// Seconds to move by one wavelength.
        let period: CFTimeInterval
        let movesRight: Bool
    }

    /// The gradient's two colors again, thin: the light one rising over the darker middle, the dark one over the light end.
    private let waves = [
        Wave(color: CYLScenarioStyle.gradientEndColor.withAlphaComponent(0.22), level: 0.60, amplitude: 28, length: 1.0,
             period: 9, movesRight: false),
        Wave(color: CYLScenarioStyle.gradientStartColor.withAlphaComponent(0.24), level: 0.76, amplitude: 22, length: 0.75,
             period: 7, movesRight: true),
    ]
    private static let animationKey = "wave"
    private var wavePathSize = CGSize.zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityElementsHidden = true
        clipsToBounds = true
        let gradient = layer as! CAGradientLayer
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.colors = [CYLScenarioStyle.gradientStartColor.cgColor, CYLScenarioStyle.gradientEndColor.cgColor]
        for wave in waves {
            wave.layer.fillColor = wave.color.cgColor
            gradient.addSublayer(wave.layer)
        }
        // Core Animation drops a repeating animation while the app is in the background, so it is added again.
        for name in [UIApplication.willEnterForegroundNotification, UIAccessibility.reduceMotionStatusDidChangeNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(restartWaves), name: name, object: nil)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Behind the content of `view`, filling it.
    static func install(in view: UIView) {
        let backdrop = CYLScenarioBackdropView(frame: view.bounds)
        backdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(backdrop, at: 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != wavePathSize else { return }
        wavePathSize = bounds.size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for wave in waves {
            wave.layer.frame = bounds
            wave.layer.path = Self.path(for: wave, in: bounds.size)
        }
        CATransaction.commit()
        restartWaves()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        restartWaves()
    }

    /// A sine line one wavelength wider than the view, filled down to the bottom, so that moving it by one wavelength
    /// loops without a seam.
    private static func path(for wave: Wave, in size: CGSize) -> CGPath {
        let wavelength = size.width * wave.length
        let path = UIBezierPath()
        guard wavelength > 0 else { return path.cgPath }
        let middle = size.height * wave.level
        path.move(to: CGPoint(x: 0, y: size.height))
        for x in stride(from: CGFloat(0), through: size.width + wavelength + 4, by: 4) {
            path.addLine(to: CGPoint(x: x, y: middle + wave.amplitude * sin(2 * .pi * x / wavelength)))
        }
        path.addLine(to: CGPoint(x: size.width + wavelength + 4, y: size.height))
        path.close()
        return path.cgPath
    }

    /// Adds the animations while the view is in a window, so a hidden page costs nothing.
    @objc private func restartWaves() {
        let still = UIAccessibility.isReduceMotionEnabled
        for wave in waves {
            wave.layer.removeAnimation(forKey: Self.animationKey)
            wave.layer.isHidden = still
            let wavelength = bounds.width * wave.length
            guard !still, window != nil, wavelength > 0 else { continue }
            let move = CABasicAnimation(keyPath: "transform.translation.x")
            move.fromValue = wave.movesRight ? -wavelength : 0
            move.toValue = wave.movesRight ? 0 : -wavelength
            move.duration = wave.period
            move.repeatCount = .infinity
            wave.layer.add(move, forKey: Self.animationKey)
        }
    }
}
