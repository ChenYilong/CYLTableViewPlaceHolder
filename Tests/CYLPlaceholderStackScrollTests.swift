//
//  CYLPlaceholderStackScrollTests.swift
//  CYLTableViewPlaceHolder tests
//
//  [EN] CYLPlaceholderStackView centers its components in the part of the view the host's bars leave clear, and scrolls
//       them only when they are taller than that part, so every button stays reachable at the largest text size
//       (docs/issue-progress.md, TODO 4.1). A short placeholder does not scroll.
//  [CN] CYLPlaceholderStackView 把组件放在宿主的栏未遮住的部分中央，只有组件比该部分高时才滚动，因此最大的字体下每个按钮都能触达
//       （docs/issue-progress.md，TODO 4.1）。较短的占位图不滚动。
//

import XCTest
import UIKit

final class CYLPlaceholderStackScrollTests: XCTestCase {

    /// [EN] Where the placeholder sits in a table under the bars. [CN] 占位视图在栏下表格中的位置。
    private enum TablePlacement: CaseIterable {
        /// [EN] Pinned to the table's frame layout guide (the automatic path). [CN] 钉在表格的 frame 布局参考（自动路径）。
        case frameLayoutGuide
        /// [EN] Framed over the whole table from its origin (the reload path). [CN] 从表格原点起铺满整个表格（刷新路径）。
        case frameAtOrigin
    }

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
     * [EN] The part of the scroll view that the bars leave clear, in the window's coordinates.
     * [CN] 滚动视图中未被栏遮住的部分，以窗口坐标表示。
     */
    private func clearArea(of scroll: UIScrollView, in window: UIWindow) -> CGRect {
        scroll.convert(scroll.bounds.inset(by: scroll.contentInset), to: window)
    }

    /**
     * [EN] Scrolls the least amount that shows `rect` (in the scroll view's content coordinates) in the clear part.
     * [CN] 以最小的滚动量，使 `rect`（滚动视图内容坐标）显示在清晰部分中。
     */
    private func scrollToShow(_ scroll: UIScrollView, rect: CGRect) {
        let inset = scroll.contentInset
        let clear = scroll.bounds.height - inset.top - inset.bottom
        let lowest = max(-inset.top, scroll.contentSize.height + inset.bottom - scroll.bounds.height)
        var y = scroll.contentOffset.y
        if rect.minY < y + inset.top { y = rect.minY - inset.top }
        if rect.maxY > y + inset.top + clear { y = rect.maxY - inset.top - clear }
        scroll.setContentOffset(CGPoint(x: 0, y: min(max(y, -inset.top), lowest)), animated: false)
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

    // MARK: - Window

    func testTallStackScrollsAndEveryButtonCanBeReachedAtTheLargestTextSize() throws {
        let stack = tallStack()
        let window = windowHosting(stack, size: CGSize(width: 375, height: 400),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertTrue(scroll.isScrollEnabled, "a stack taller than the view scrolls")
        XCTAssertGreaterThan(scroll.contentSize.height, clearArea(of: scroll, in: window).height,
                             "the content is taller than the clear part")

        let buttons = stack.componentViews.filter { $0.isTapInteractive }
        XCTAssertEqual(buttons.count, 2, "both buttons are components with their own tap event")
        let clear = clearArea(of: scroll, in: window)
        // [EN] Before any scrolling, a button lies below the clear part: the test has something to prove.
        // [CN] 未滚动时，有按钮在清晰部分之外：测试有需要证明的内容。
        XCTAssertTrue(buttons.contains { !clear.contains($0.convert($0.bounds, to: window)) },
                      "at least one button starts below the clear part")
        for button in buttons {
            scrollToShow(scroll, rect: button.convert(button.bounds, to: scroll))
            window.layoutIfNeeded()
            XCTAssertTrue(clearArea(of: scroll, in: window).insetBy(dx: -0.5, dy: -0.5)
                            .contains(button.convert(button.bounds, to: window)),
                          "the button \(button.textLabel.text ?? "") can be scrolled into the clear part")
        }
    }

    func testTallStackReturnsToTheTopWhenItBecomesShort() throws {
        let stack = tallStack()
        let window = windowHosting(stack, size: CGSize(width: 375, height: 400),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertTrue(scroll.isScrollEnabled, "the stack starts tall")
        scroll.setContentOffset(CGPoint(x: 0, y: scroll.contentSize.height + scroll.contentInset.bottom - scroll.bounds.height),
                                animated: false)
        XCTAssertGreaterThan(scroll.contentOffset.y, -scroll.contentInset.top, "the stack is scrolled to its end")

        // [EN] The view grows past the content: the stack is no longer taller than its view, so it stops and shows the top.
        // [CN] 视图变高到超过内容：堆叠不再比视图高，因此停止滚动并显示顶部。
        stack.frame = CGRect(x: 0, y: 0, width: 375, height: scroll.contentSize.height + 200)
        window.layoutIfNeeded()
        XCTAssertFalse(scroll.isScrollEnabled, "a stack no taller than its view does not scroll")
        XCTAssertEqual(scroll.contentOffset.y, -scroll.contentInset.top, accuracy: 0.5, "the offset returns to the top")
    }

    func testItemsAreCenteredInTheClearAreaWhenTheyDoNotScroll() throws {
        let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                         CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                            actions: nil)
        let window = windowHosting(stack, size: CGSize(width: 375, height: 812), category: .large)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertFalse(scroll.isScrollEnabled, "a short placeholder does not scroll")
        let items = stack.stackView.convert(stack.stackView.bounds, to: window)
        XCTAssertEqual(items.midY, clearArea(of: scroll, in: window).midY, accuracy: 1,
                       "the items are centered between the bars")
    }

    func testPlainViewCentersItemsInTheWholeView() {
        // [EN] Outside a scroll view that directly holds the placeholder, nothing is covered: the items stay centered in
        //      the whole view, as before. This test also passes on master.
        // [CN] 不在直接容纳占位图的滚动视图中时，没有任何部分被遮住：条目仍在整个视图中居中，与以前相同。本测试在 master 上也通过。
        let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                         CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                            actions: nil)
        let window = windowHosting(stack, size: CGSize(width: 375, height: 812), category: .large)
        defer { window.isHidden = true }
        let items = stack.stackView.convert(stack.stackView.bounds, to: stack)
        XCTAssertEqual(items.midY, stack.bounds.midY, accuracy: 1, "the items are centered in the whole view")
    }

    func testShortPlaceholderStaysFullyVisibleAndStillAtAnyTextSize() {
        // [EN] Without a scroll view (as before this change) the stack is still, so the checks hold either way.
        // [CN] 没有滚动视图（如本变更之前）时堆叠不动，因此检查无论如何都成立。
        let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                         CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                            actions: nil)
        let window = windowHosting(stack, size: CGSize(width: 375, height: 812),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = stack.subviews.compactMap { $0 as? UIScrollView }.first
        XCTAssertFalse(scroll?.isScrollEnabled ?? false, "a short placeholder does not scroll at the largest text size")
        XCTAssertEqual(scroll?.contentOffset.y ?? 0, -(scroll?.contentInset.top ?? 0), accuracy: 0.5, "and stays at the top")
        for button in stack.componentViews.filter({ $0.isTapInteractive }) {
            XCTAssertTrue(window.bounds.contains(button.convert(button.bounds, to: window)),
                          "the button \(button.textLabel.text ?? "") is on screen without scrolling")
        }
    }

    func testWidthChangeRemeasuresTheItems() throws {
        let stack = tallStack()
        let window = windowHosting(stack, size: CGSize(width: 320, height: 400),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertTrue(scroll.isScrollEnabled, "the stack is tall at 320 points")

        // [EN] Widening the stack wraps the text into fewer lines: the items' height must follow the new width.
        // [CN] 加宽堆叠使文字换成更少的行：条目的高度必须跟随新的宽度。
        stack.frame = CGRect(x: 0, y: 0, width: 1000, height: 400)
        window.layoutIfNeeded()
        window.layoutIfNeeded()
        XCTAssertEqual(scroll.bounds.width, 1000, accuracy: 0.5)
        let items = try XCTUnwrap(scroll.subviews.first { $0 is CYLPlaceholderItemStackView },
                                  "the items are the scroll view's content")
        let clearHeight = scroll.bounds.height - scroll.contentInset.top - scroll.contentInset.bottom
        XCTAssertEqual(scroll.contentSize.height, max(items.intrinsicContentSize.height, clearHeight), accuracy: 1,
                       "the content height is the items' height at the new width")
    }

    func testFittingHeightIsTheItemsHeight() throws {
        let stack = tallStack()
        let window = windowHosting(stack, size: CGSize(width: 375, height: 400),
                                   category: .accessibilityExtraExtraExtraLarge)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        // [EN] Without its own height, the stack's fitting height must still hold the items (a host may size by it).
        // [CN] 没有自身高度时，堆叠的适应高度仍须容纳条目（宿主可能以它定高）。
        stack.translatesAutoresizingMaskIntoConstraints = false
        let fitted = stack.systemLayoutSizeFitting(CGSize(width: 375, height: UIView.layoutFittingCompressedSize.height),
                                                   withHorizontalFittingPriority: .required,
                                                   verticalFittingPriority: .fittingSizeLevel)
        let covered = scroll.contentInset.top + scroll.contentInset.bottom
        XCTAssertGreaterThanOrEqual(fitted.height, scroll.contentSize.height + covered - 0.5,
                                    "the fitting height holds every item and the bars")
        XCTAssertGreaterThan(fitted.height, 0, "the fitting height is not zero")
    }

    func testButtonsDoNotKeepADragThatStartsOnThem() throws {
        let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline")], actions: nil)
        let window = windowHosting(stack, size: CGSize(width: 375, height: 400), category: .large)
        defer { window.isHidden = true }
        let scroll = try scrollView(in: stack)
        // [EN] A control (a button) normally keeps the touch; here a drag on it must scroll the stack instead.
        // [CN] 控件（按钮）通常保留触摸；这里按钮上的拖动应改为滚动堆叠。
        XCTAssertTrue(scroll.touchesShouldCancel(in: UIButton(type: .system)))
    }

    // MARK: - Hosted in a table under the bars

    /**
     * [EN] A tab bar controller, a navigation controller, and a table in a window of 375 x 667 at the largest text size. The
     *      placeholder is put in the table with the given placement.
     * [CN] 375 x 667 窗口中的标签栏控制器、导航控制器和表格，字体为最大。占位视图按给定位置放进表格。
     */
    private func tabHosting(_ stack: CYLPlaceholderStackView, placement: TablePlacement)
        -> (window: UIWindow, tabs: UITabBarController, navigation: UINavigationController, table: UITableView) {
        let tableController = UITableViewController(style: .plain)
        let navigation = UINavigationController(rootViewController: tableController)
        let tabs = UITabBarController()
        tabs.viewControllers = [navigation]
        tabs.setOverrideTraitCollection(
            UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge), forChild: navigation)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        let table = tableController.tableView!
        table.addSubview(stack)
        switch placement {
        case .frameLayoutGuide:
            stack.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                stack.leadingAnchor.constraint(equalTo: table.frameLayoutGuide.leadingAnchor),
                stack.trailingAnchor.constraint(equalTo: table.frameLayoutGuide.trailingAnchor),
                stack.topAnchor.constraint(equalTo: table.frameLayoutGuide.topAnchor),
                stack.bottomAnchor.constraint(equalTo: table.frameLayoutGuide.bottomAnchor)
            ])
        case .frameAtOrigin:
            stack.frame = CGRect(origin: .zero, size: table.bounds.size)
        }
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
        window.layoutIfNeeded()
        window.layoutIfNeeded()
        return (window, tabs, navigation, table)
    }

    func testTallStackUnderTheBarsKeepsItsFirstAndLastComponentsClearOfThem() throws {
        for placement in TablePlacement.allCases {
            let stack = tallStack()
            let host = tabHosting(stack, placement: placement)
            defer { host.window.isHidden = true }
            let scroll = try scrollView(in: stack)

            let navigationBarBottom = host.navigation.navigationBar.convert(host.navigation.navigationBar.bounds,
                                                                            to: host.window).maxY
            let tabBarTop = host.tabs.tabBar.convert(host.tabs.tabBar.bounds, to: host.window).minY
            XCTAssertGreaterThan(host.table.safeAreaInsets.bottom, 0, "precondition: the table extends under the tab bar")
            XCTAssertGreaterThan(host.table.safeAreaInsets.top, 0, "precondition: the table extends under the navigation bar")
            XCTAssertTrue(scroll.isScrollEnabled, "\(placement): the stack is taller than the clear part")

            // [EN] Scrolled to its end, the last button ends above the tab bar, not behind it.
            // [CN] 滚动到末尾时，最后的按钮在标签栏之上，而不是在它后面。
            let lastButton = try XCTUnwrap(stack.componentViews.last { $0.isTapInteractive })
            scroll.setContentOffset(CGPoint(x: 0, y: scroll.contentSize.height + scroll.contentInset.bottom - scroll.bounds.height),
                                    animated: false)
            host.window.layoutIfNeeded()
            XCTAssertLessThanOrEqual(lastButton.convert(lastButton.bounds, to: host.window).maxY, tabBarTop + 0.5,
                                     "\(placement): the last button is not behind the tab bar")

            // [EN] At the top, the first component starts below the navigation bar, not under it.
            // [CN] 在顶部时，第一个组件位于导航栏之下，而不是在它下面。
            scroll.setContentOffset(CGPoint(x: 0, y: -scroll.contentInset.top), animated: false)
            host.window.layoutIfNeeded()
            let firstComponent = try XCTUnwrap(stack.componentViews.first)
            XCTAssertGreaterThanOrEqual(firstComponent.convert(firstComponent.bounds, to: host.window).minY,
                                        navigationBarBottom - 0.5,
                                        "\(placement): the first component is not under the navigation bar")
        }
    }
}
