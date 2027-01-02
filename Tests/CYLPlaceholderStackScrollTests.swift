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

    func testItemsAreCenteredBetweenTheBarsWhenTheyDoNotScroll() throws {
        // [EN] A short stack in a table under both bars: its items sit midway between the navigation bar and the tab bar.
        // [CN] 表格位于两个栏之下的短堆叠：条目位于导航栏与标签栏之间的中央。
        for placement in TablePlacement.allCases {
            let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                             CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                                actions: nil)
            let host = tabHosting(stack, placement: placement)
            defer { host.window.isHidden = true }
            let scroll = try scrollView(in: stack)
            XCTAssertFalse(scroll.isScrollEnabled, "\(placement): a short placeholder does not scroll")
            let bars = barEdges(navigation: host.navigation, tabs: host.tabs, in: host.window)
            let items = stack.stackView.convert(stack.stackView.bounds, to: host.window)
            XCTAssertEqual(items.midY, (bars.navigationBottom + bars.tabTop) / 2, accuracy: 1,
                           "\(placement): the items are centered between the bars")
        }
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

    /// [EN] The table's rows, so that it scrolls. Kept by the test, as the table holds its data source weakly.
    /// [CN] 表格的行，使表格可以滚动。由测试保存，因为表格弱引用其数据源。
    private var rowSource: PlainRows?

    /// [EN] A table of `count` plain rows. [CN] 共 `count` 行普通行的表格。
    private final class PlainRows: NSObject, UITableViewDataSource {
        private let count: Int
        init(count: Int) { self.count = count }
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { count }
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            UITableViewCell(style: .default, reuseIdentifier: nil)
        }
    }

    /**
     * [EN] The bottom of the navigation bar and the top of the tab bar, in the window's coordinates.
     * [CN] 导航栏的底边与标签栏的顶边，以窗口坐标表示。
     */
    private func barEdges(navigation: UINavigationController, tabs: UITabBarController, in window: UIWindow)
        -> (navigationBottom: CGFloat, tabTop: CGFloat) {
        let navigationBar = navigation.navigationBar
        let tabBar = tabs.tabBar
        return (navigationBar.convert(navigationBar.bounds, to: window).maxY,
                tabBar.convert(tabBar.bounds, to: window).minY)
    }

    /**
     * [EN] A tab bar controller, a navigation controller, and a table in a window of 375 x 667 at the largest text size. The
     *      placeholder is put in the table with the given placement. `rows` gives the table that many rows, so that it scrolls.
     * [CN] 375 x 667 窗口中的标签栏控制器、导航控制器和表格，字体为最大。占位视图按给定位置放进表格。`rows` 给表格相应的行数，使其可以滚动。
     */
    private func tabHosting(_ stack: CYLPlaceholderStackView, placement: TablePlacement, rows: Int = 0)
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
        if rows > 0 {
            rowSource = PlainRows(count: rows)
            table.dataSource = rowSource
            table.reloadData()
        }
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

    func testTallStackUnderTheBarsKeepsItsOffsetAtFractionalPositions() throws {
        // [EN] Offsets a third of a point past a whole point. The covered insets used to be computed from the moving offset,
        //      and their rounding could reset the offset to the top in the middle of a scroll.
        // [CN] 偏离整数点三分之一个点的偏移。遮住的内缩量以前由移动的偏移计算，其舍入可能在滚动中途把偏移重置到顶部。
        for placement in TablePlacement.allCases {
            let stack = tallStack()
            let host = tabHosting(stack, placement: placement)
            defer { host.window.isHidden = true }
            let scroll = try scrollView(in: stack)
            let inset = scroll.contentInset
            let top = -inset.top
            let end = scroll.contentSize.height + inset.bottom - scroll.bounds.height
            XCTAssertGreaterThan(end - top, 60, "\(placement): precondition: the stack scrolls a long way")

            let step = max(1, Int((end - top) / 40))
            for whole in stride(from: 0, to: Int(end - top), by: step) {
                let y = top + CGFloat(whole) + 1.0 / 3.0
                guard y < end else { break }
                scroll.setContentOffset(CGPoint(x: 0, y: y), animated: false)
                host.window.layoutIfNeeded()
                XCTAssertEqual(scroll.contentOffset.y, y, accuracy: 0.01, "\(placement): the offset stays at \(y)")
                XCTAssertEqual(scroll.contentInset.top, inset.top, accuracy: 0.5, "\(placement): the top inset does not change")
            }

            // [EN] A third of a point from either end, the first and the last component are still clear of the bars.
            // [CN] 离任一端三分之一个点时，第一个与最后一个组件仍未被栏遮住。
            let bars = barEdges(navigation: host.navigation, tabs: host.tabs, in: host.window)
            let navigationBottom = bars.navigationBottom
            let tabTop = bars.tabTop
            let firstComponent = try XCTUnwrap(stack.componentViews.first)
            scroll.setContentOffset(CGPoint(x: 0, y: top + 1.0 / 3.0), animated: false)
            host.window.layoutIfNeeded()
            XCTAssertGreaterThanOrEqual(firstComponent.convert(firstComponent.bounds, to: host.window).minY,
                                        navigationBottom - 0.5, "\(placement): the first component is not under the navigation bar")
            let lastButton = try XCTUnwrap(stack.componentViews.last { $0.isTapInteractive })
            scroll.setContentOffset(CGPoint(x: 0, y: end - 1.0 / 3.0), animated: false)
            host.window.layoutIfNeeded()
            XCTAssertLessThanOrEqual(lastButton.convert(lastButton.bounds, to: host.window).maxY, tabTop + 0.5,
                                     "\(placement): the last button is not behind the tab bar")
        }
    }

    func testReloadPlacementMeasuresTheBarsAtRestNotWhereTheTableIsScrolled() throws {
        // [EN] The placeholder stays in the table's content while the table scrolls, so the bars move over it. Its insets are
        //      the ones at the table's rest position and do not follow the table's offset.
        // [CN] 表格滚动时占位图留在表格内容中，因此栏会移过它。它的内缩量是表格静止位置的值，不随表格的偏移而变。
        let stack = tallStack()
        let host = tabHosting(stack, placement: .frameAtOrigin, rows: 60)
        defer { host.window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertGreaterThan(host.table.contentSize.height, host.table.bounds.height, "precondition: the table scrolls")
        let rest = scroll.contentInset

        for offset in [CGFloat(120), 260, 400] {
            host.table.setContentOffset(CGPoint(x: 0, y: offset), animated: false)
            host.window.layoutIfNeeded()
            // [EN] A layout pass of the placeholder, as a reload makes, measures the insets again.
            // [CN] 占位图的一次布局（如刷新所做的）会重新测量内缩量。
            scroll.setNeedsLayout()
            host.window.layoutIfNeeded()
            XCTAssertEqual(scroll.contentInset.top, rest.top, accuracy: 0.5,
                           "with the table at offset \(offset), the top inset is the one at its rest position")
            XCTAssertEqual(scroll.contentInset.bottom, rest.bottom, accuracy: 0.5,
                           "with the table at offset \(offset), the bottom inset is the one at its rest position")
        }
    }

    // MARK: - Hosted in a plain page under the bars

    /**
     * [EN] A plain page (not a table or collection view) in a navigation controller under a tab bar controller, at the largest
     *      text size. The placeholder fills the page, so the bars lie over it.
     * [CN] 普通页面（不是表格或集合视图）位于标签栏控制器之下的导航控制器中，字体为最大。占位视图铺满页面，因此栏覆盖其上。
     */
    private func plainPageHosting(_ stack: CYLPlaceholderStackView)
        -> (window: UIWindow, tabs: UITabBarController, navigation: UINavigationController) {
        let page = UIViewController()
        let navigation = UINavigationController(rootViewController: page)
        let tabs = UITabBarController()
        tabs.viewControllers = [navigation]
        tabs.setOverrideTraitCollection(
            UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge), forChild: navigation)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        page.view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: page.view.topAnchor),
            stack.bottomAnchor.constraint(equalTo: page.view.bottomAnchor)
        ])
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
        window.layoutIfNeeded()
        window.layoutIfNeeded()
        return (window, tabs, navigation)
    }

    func testTallStackInAPlainPageKeepsItsFirstAndLastComponentsClearOfTheBars() throws {
        // [EN] Outside a table or collection view, the bars are still the safe area: the tall stack scrolls inside them.
        // [CN] 在表格或集合视图之外，栏仍是安全区：高的堆叠在栏之间滚动。
        let stack = tallStack()
        let host = plainPageHosting(stack)
        defer { host.window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertGreaterThan(stack.safeAreaInsets.top, 0, "precondition: the page extends under the navigation bar")
        XCTAssertGreaterThan(stack.safeAreaInsets.bottom, 0, "precondition: the page extends under the tab bar")
        XCTAssertTrue(scroll.isScrollEnabled, "the stack is taller than the clear part")
        let bars = barEdges(navigation: host.navigation, tabs: host.tabs, in: host.window)

        let lastButton = try XCTUnwrap(stack.componentViews.last { $0.isTapInteractive })
        scroll.setContentOffset(CGPoint(x: 0, y: scroll.contentSize.height + scroll.contentInset.bottom - scroll.bounds.height),
                                animated: false)
        host.window.layoutIfNeeded()
        XCTAssertLessThanOrEqual(lastButton.convert(lastButton.bounds, to: host.window).maxY, bars.tabTop + 0.5,
                                 "the last button is not behind the tab bar")

        scroll.setContentOffset(CGPoint(x: 0, y: -scroll.contentInset.top), animated: false)
        host.window.layoutIfNeeded()
        let firstComponent = try XCTUnwrap(stack.componentViews.first)
        XCTAssertGreaterThanOrEqual(firstComponent.convert(firstComponent.bounds, to: host.window).minY,
                                    bars.navigationBottom - 0.5, "the first component is not under the navigation bar")
    }

    func testShortStackInAPlainPageUnderTheBarsStaysCenteredInTheWholeView() throws {
        // [EN] A short stack is not moved by the bars: it stays centered in the whole page, as on master.
        // [CN] 较短的堆叠不因栏而移动：它与 master 相同，仍在整个页面中居中。
        let stack = CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint(text: "Offline"),
                                                         CYLPlaceholderComponent.button(title: "Retry", style: .filled, action: .retry)],
                                            actions: nil)
        let host = plainPageHosting(stack)
        defer { host.window.isHidden = true }
        let scroll = try scrollView(in: stack)
        XCTAssertFalse(scroll.isScrollEnabled, "a short stack does not scroll")
        XCTAssertEqual(scroll.contentInset.top, 0, accuracy: 0.5, "a short stack in a plain page is not inset")
        let items = stack.stackView.convert(stack.stackView.bounds, to: stack)
        XCTAssertEqual(items.midY, stack.bounds.midY, accuracy: 1, "the items are centered in the whole page")
    }
}
