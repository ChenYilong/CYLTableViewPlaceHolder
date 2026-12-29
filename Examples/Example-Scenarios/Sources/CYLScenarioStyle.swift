//
//  CYLScenarioStyle.swift
//  Example-Scenarios
//
//  The demo's one place for its look (docs/instructions/examples.md, "Liquid Glass first, a flat switch, and the page
//  gradient"): Liquid Glass or flat for the tag lists and the tab bar together, switched at the top of the first tab,
//  and the two-color gradient behind the tab pages, pale in light mode and deep in dark mode.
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

    /// A color of `source` blended into `base` by `fraction` (0 is `source`, 1 is `base`).
    private static func blend(_ source: UIColor, toward base: UIColor, _ fraction: CGFloat) -> UIColor {
        var (r1, g1, b1, a1, r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat,
                                               CGFloat) = (0, 0, 0, 0, 0, 0, 0, 0)
        source.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        base.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return UIColor(red: r1 + (r2 - r1) * fraction, green: g1 + (g2 - g1) * fraction,
                       blue: b1 + (b2 - b1) * fraction, alpha: 1)
    }

    private static func rgb(_ hex: Int) -> UIColor {
        UIColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    /// Dark mode's sources, read on 2026-11-30 from the profile the iTerm2 running on macOS uses (only a macOS session
    /// reads them): its Background Color and Foreground Color.
    private static let terminalBackground = rgb(0x00033F)
    private static let terminalForeground = rgb(0x00FFBC)
    /// Dark mode must be a deep base: the gradient ends a third of the way from the background to the foreground color.
    private static let darkEndForegroundPart: CGFloat = 1.0 / 3.0

    /// Light mode's two colors, a pale base: measured on 2026-11-30 from the owner's reference screenshot (mint at the
    /// top left; the gray-lavender end is extrapolated to the corner from the lowest point the screenshot shows).
    private static let lightStart = rgb(0xA6FEE7)
    private static let lightEnd = rgb(0xB8B8CA)

    /// The page gradient of one appearance, with its two waves.
    struct Palette {
        let start: UIColor
        let end: UIColor
        let upperWave: UIColor
        let lowerWave: UIColor
    }

    static func palette(for style: UIUserInterfaceStyle) -> Palette {
        if style == .dark {
            return Palette(start: terminalBackground,
                           end: blend(terminalBackground, toward: terminalForeground, darkEndForegroundPart),
                           upperWave: terminalForeground.withAlphaComponent(0.16),
                           lowerWave: terminalBackground.withAlphaComponent(0.35))
        }
        return Palette(start: lightStart, end: lightEnd,
                       upperWave: lightStart.withAlphaComponent(0.55),
                       lowerWave: lightEnd.withAlphaComponent(0.45))
    }

    /// Dark content over the pale light-mode gradient, light content over the deep dark-mode one.
    static func statusBarStyle(for traits: UITraitCollection) -> UIStatusBarStyle {
        traits.userInterfaceStyle == .dark ? .lightContent : .darkContent
    }

    /// The navigation bar of a page with the gradient: clear at the top, a thin material once content scrolls under it.
    static func applyPageLook(to page: UIViewController) {
        let atEdge = UINavigationBarAppearance()
        atEdge.configureWithTransparentBackground()
        let scrolled = UINavigationBarAppearance()
        scrolled.configureWithTransparentBackground()
        scrolled.backgroundEffect = UIBlurEffect(style: .systemThinMaterial)
        page.navigationItem.scrollEdgeAppearance = atEdge
        page.navigationItem.standardAppearance = scrolled
    }

    /// "Liquid Glass" with a switch: on at launch; off shows the tag lists and the tab bar flat.
    static func barButtonItem() -> UIBarButtonItem {
        let title = CYLScenarioLocalizedString(.liquidGlass)
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .footnote)
        label.textColor = .label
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

/// The page background of the tab pages: the two-color diagonal gradient of the current appearance (pale in light mode,
/// deep in dark mode) over the whole screen, behind everything, with
/// two waves moving across its lower part, so the glass section cards, tags and tail fold control have something to
/// refract. Core Animation runs the waves (no timer); with Reduce Motion the gradient is still, without waves.
final class CYLScenarioBackdropView: UIView {
    override static var layerClass: AnyClass { CAGradientLayer.self }

    private struct Wave {
        let layer = CAShapeLayer()
        let color: KeyPath<CYLScenarioStyle.Palette, UIColor>
        /// Where the wave's middle line is, as a part of the height. Kept low: the title and status bar stay on the
        /// dark end.
        let level: CGFloat
        let amplitude: CGFloat
        /// The wavelength as a part of the width.
        let length: CGFloat
        /// Seconds to move by one wavelength.
        let period: CFTimeInterval
        let movesRight: Bool
    }

    private let waves = [
        Wave(color: \.upperWave, level: 0.60, amplitude: 28, length: 1.0, period: 9, movesRight: false),
        Wave(color: \.lowerWave, level: 0.76, amplitude: 22, length: 0.75, period: 7, movesRight: true)
    ]
    private static let animationKey = "wave"
    private var wavePathSize = CGSize.zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityElementsHidden = true
        clipsToBounds = true
        // swiftlint:disable:next force_cast - layerClass above fixes the type
        let gradient = layer as! CAGradientLayer
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        waves.forEach { gradient.addSublayer($0.layer) }
        updateColors()
        // Core Animation drops a repeating animation while the app is in the background, so it is added again.
        for name in [UIApplication.willEnterForegroundNotification,
                     UIAccessibility.reduceMotionStatusDidChangeNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(restartWaves), name: name, object: nil)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Layer colors do not follow the appearance by themselves.
    private func updateColors() {
        let palette = CYLScenarioStyle.palette(for: traitCollection.userInterfaceStyle)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        // swiftlint:disable:next force_cast - layerClass above fixes the type
        (layer as! CAGradientLayer).colors = [palette.start.cgColor, palette.end.cgColor]
        for wave in waves { wave.layer.fillColor = palette[keyPath: wave.color].cgColor }
        CATransaction.commit()
    }

    override func traitCollectionDidChange(_ previous: UITraitCollection?) {
        super.traitCollectionDidChange(previous)
        guard previous?.userInterfaceStyle != traitCollection.userInterfaceStyle else { return }
        updateColors()
        window?.rootViewController?.setNeedsStatusBarAppearanceUpdate()
    }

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
