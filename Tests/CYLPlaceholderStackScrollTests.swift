//
//  CYLPlaceholderStackScrollTests.swift
//  CYLTableViewPlaceHolder tests
//
//  [EN] The components of CYLPlaceholderStackView scroll only when they are taller than the view, so every button stays
//       reachable at the largest text size (docs/issue-progress.md, TODO 4.1). A short placeholder does not scroll.
//  [CN] CYLPlaceholderStackView 的组件只有在比视图高时才滚动，因此最大的字体下每个按钮都能触达（docs/issue-progress.md，TODO 4.1）。
//       较短的占位图不滚动。
//

import XCTest
import UIKit

final class CYLPlaceholderStackScrollTests: XCTestCase {

    /**
     * [EN] Hosts `view` in a window of `size` under a parent view controller that overrides the content size category
     *      (as CYLAutomaticPlaceholderTests does), then lays it out twice: the first pass sets the components' width.
     * [CN] 把 `view` 放进 `size` 大小的窗口，父视图控制器覆盖内容尺寸类别（与 CYLAutomaticPlaceholderTests 相同），
     *      然后布局两次：第一遍设置组件的宽度。
     */
    private func windowHosting(_ view: UIView, size: CGSize, category: UIContentSizeCategory) -> UIWindow {
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
        let parent = UIViewController()
        let child = UIViewController()
        window.rootViewController = parent
        parent.view.frame = window.bounds
        parent.addChild(child)
        child.view.frame = window.bounds
        parent.view.addSubview(child.view)
        child.didMove(toParent: parent)
        parent.setOverrideTraitCollection(UITraitCollection(preferredContentSizeCategory: category), forChild: child)
        view.frame = child.view.bounds
        child.view.addSubview(view)
        window.makeKeyAndVisible()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
        window.layoutIfNeeded()
        window.layoutIfNeeded()
        return window
    }

    /**
     * [EN] The scroll view that holds the components. Its absence fails the test: there is nothing to scroll.
     * [CN] 容纳组件的滚动视图。没有它测试即失败：没有可以滚动的内容。
     */
    private func scrollView(in stack: CYLPlaceholderStackView) throws -> UIScrollView {
        try XCTUnwrap(stack.subviews.compactMap { $0 as? UIScrollView }.first,
                      "the components of the stack scroll through a UIScrollView")
    }

    /**
     * [EN] Six long hints and two buttons: taller than a 375 x 400 window at the largest text size, with the buttons last.
     * [CN] 六段较长的提示文字加两个按钮：在最大的字体下比 375 x 400 的窗口高，按钮在最后。
     */
    private func tallStack() -> CYLPlaceholderStackView {
        var components = [CYLPlaceholderComponent]()
        for index in 1...6 {
            components.append(CYLPlaceholderComponent.hint(
                text: "Step \(index): the list could not be loaded, and this text wraps over several lines at the largest size."))
        }
        components.append(CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry))
        components.append(CYLPlaceholderComponent.button(title: "Contact support", style: .filled, action: .contactSupport))
        return CYLPlaceholderStackView(components: components, actions: nil)
    }

    // MARK: - Tests

    func testTallStackScrollsAndEveryButtonCanBeReachedAtTheLargestTextSize() throws {
        let stack = tallStack()
        let window = windowHosting(stack, size: CGSize(width: 375, height: 400),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertGreaterThan(scroll.contentSize.height, scroll.bounds.height, "the content is taller than the view")
        XCTAssertTrue(scroll.isScrollEnabled, "a stack taller than the view scrolls")

        let screen = window.bounds.insetBy(dx: -0.5, dy: -0.5)
        let buttons = stack.componentViews.filter { $0.isTapInteractive }
        XCTAssertEqual(buttons.count, 2, "both buttons are components with their own tap event")
        // [EN] Before any scrolling, a button lies below the screen: the test has something to prove.
        // [CN] 未滚动时，有按钮在屏幕之外：测试有需要证明的内容。
        XCTAssertTrue(buttons.contains { !screen.contains($0.convert($0.bounds, to: window)) },
                      "at least one button starts below the screen")
        for button in buttons {
            scroll.scrollRectToVisible(button.convert(button.bounds, to: scroll), animated: false)
            window.layoutIfNeeded()
            XCTAssertTrue(screen.contains(button.convert(button.bounds, to: window)),
                          "the button \(button.textLabel.text ?? "") can be scrolled into view")
        }
    }

    func testShortPlaceholderDoesNotScrollAtAnyTextSize() throws {
        let defaultStack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                               CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                                  actions: nil)
        let defaultWindow = windowHosting(defaultStack, size: CGSize(width: 375, height: 667), category: .large)
        defer { defaultWindow.isHidden = true }
        let defaultScroll = try scrollView(in: defaultStack)
        XCTAssertFalse(defaultScroll.isScrollEnabled, "a short placeholder does not scroll at the default text size")
        XCTAssertLessThanOrEqual(defaultScroll.contentSize.height, defaultScroll.bounds.height + 0.5)

        let largestStack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                                CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                                  actions: nil)
        let largestWindow = windowHosting(largestStack, size: CGSize(width: 375, height: 812),
                                          category: .accessibilityExtraExtraExtraLarge)
        defer { largestWindow.isHidden = true }
        let largestScroll = try scrollView(in: largestStack)
        XCTAssertFalse(largestScroll.isScrollEnabled, "a short placeholder does not scroll at the largest text size")
        XCTAssertLessThanOrEqual(largestScroll.contentSize.height, largestScroll.bounds.height + 0.5)
    }
}
