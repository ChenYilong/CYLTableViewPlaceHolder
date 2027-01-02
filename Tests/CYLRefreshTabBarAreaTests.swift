// swiftlint:disable file_length - one test class per behaviour, tab bar area

import XCTest
import UIKit

// [EN] The acceptance criterion "footer area under a tab bar" (docs/Refresh-Styles.md): at the end of a long list the
//      last row ends at the tab bar's top and the footer lies in the bar's area; without a tab bar the footer keeps its
//      own height, apart from the differences of limit (a) there and in the CHANGELOG.
// [CN] 验收标准“标签栏下的刷新尾区域”（docs/Refresh-Styles.md）：长列表滚到末尾时，最后一行止于标签栏顶部，刷新尾位于标签栏区域内；
//      没有标签栏时刷新尾仍占自身高度，该文档限制 (a) 与 CHANGELOG 记录的差异除外。
// swiftlint:disable:next type_body_length - one test class per behaviour, tab bar area
final class CYLRefreshTabBarAreaTests: XCTestCase, UITableViewDataSource {
    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 40 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }

    private func spin() {
        window?.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    }

    private func makeTable(footer: CYLRefreshFooter, tabBar: Bool, translucent: Bool = true,
                           autoHide: Bool = false, toEnd: Bool = true) -> (UITableView, UITabBarController?) {
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        var tabs: UITabBarController?
        if tabBar {
            let controller = UITabBarController()
            page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
            controller.viewControllers = [page]
            controller.tabBar.isTranslucent = translucent
            window.rootViewController = controller
            tabs = controller
        } else {
            window.rootViewController = page
        }
        self.window = window
        page.tableView.cylFooter = footer
        page.tableView.cylAutoHideRefreshFooter = autoHide
        window.makeKeyAndVisible()
        spin()
        if toEnd { scrollToEnd(page.tableView) }
        return (page.tableView, tabs)
    }

    private func scrollToEnd(_ table: UIScrollView) {
        for _ in 0..<2 {
            let end = table.contentSize.height - table.bounds.height + table.adjustedContentInset.bottom
            // [EN] A real scroll: setting the same offset again reports nothing. [CN] 真正滚动一次：重复设置相同 offset 不会有通知。
            table.setContentOffset(CGPoint(x: 0, y: end - 10), animated: false)
            table.setContentOffset(CGPoint(x: 0, y: end), animated: false)
            spin()
        }
    }

    private func assertFooterInTheBarArea(_ table: UITableView, _ tabs: UITabBarController?, _ name: String,
                                          file: StaticString = #filePath, line: UInt = #line) {
        guard let bar = tabs?.tabBar, let footer = table.cylFooter else { return XCTFail(name, file: file, line: line) }
        let barTop = bar.convert(bar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertEqual(lastRow.maxY, barTop, accuracy: 1, "\(name): the last row ends at the bar's top", file: file,
            line: line)
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                       "\(name): the footer starts at the bar's top", file: file, line: line)
    }

    func testFooterAreaIsTheTabBarArea() {
        for back in [false, true] {
            for translucent in [true, false] {
                for autoHide in [true, false] {
                    let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
                        : CYLRefreshAutoNormalFooter(refreshingBlock: {})
                    (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
                    let (table, tabs) = makeTable(footer: footer, tabBar: true, translucent: translucent,
                        autoHide: autoHide)
                    let name = "back \(back), translucent \(translucent), autoHide \(autoHide)"
                    assertFooterInTheBarArea(table, tabs, name)
                    if !translucent, let bar = tabs?.tabBar {
                        XCTAssertEqual(table.convert(table.bounds, to: nil).maxY, bar.convert(bar.bounds, to: nil).minY,
                                       accuracy: 1, "\(name): the table ends at the opaque bar's top")
                    }
                    XCTAssertEqual(footer.layer.mask != nil, autoHide, "\(name): hidden exactly when auto-hide is on")
                    footer.endRefreshingWithNoMoreData()
                    spin()
                    scrollToEnd(table)
                    assertFooterInTheBarArea(table, tabs, "\(name), no more data")
                }
            }
        }
    }

    // [EN] The same area with inset adjustment off: there the inset is the footer's own, opaque bar and auto-hide
    //      included.
    // [CN] 关闭 inset 调整时的同一区域：inset 由刷新尾自己加，包括不透明标签栏与自动隐藏。
    func testFooterAreaIsTheTabBarAreaWithoutInsetAdjustment() {
        for back in [false, true] {
            for translucent in [true, false] {
                for autoHide in [true, false] {
                    let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
                        : CYLRefreshAutoNormalFooter(refreshingBlock: {})
                    (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
                    let (table, tabs) = makeTable(footer: footer, tabBar: true, translucent: translucent,
                        autoHide: autoHide,
                                                  toEnd: false)
                    table.contentInsetAdjustmentBehavior = .never
                    table.setNeedsLayout()
                    footer.setNeedsLayout()
                    spin()
                    scrollToEnd(table)
                    let name = "never, back \(back), translucent \(translucent), autoHide \(autoHide)"
                    assertFooterInTheBarArea(table, tabs, name)
                    XCTAssertEqual(footer.layer.mask != nil, autoHide, "\(name): hidden exactly when auto-hide is on")
                    footer.endRefreshingWithNoMoreData()
                    spin()
                    scrollToEnd(table)
                    assertFooterInTheBarArea(table, tabs, "\(name), no more data")
                }
            }
        }
    }

    func testAutoFooterAreaFollowsHiding() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        let inset = table.adjustedContentInset.bottom
        footer.isHidden = true
        spin()
        XCTAssertTrue(footer.isHidden)
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "hidden: the footer adds nothing")
        footer.isHidden = false
        spin()
        XCTAssertEqual(table.adjustedContentInset.bottom, inset, accuracy: 0.5, "hiding and showing keeps the area")
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "removing leaves no inset behind")
    }

    // [EN] The holds start only when "no more data" ends a load, so each test enters it from `.refreshing`.
    // [CN] 只有“无更多数据”结束一次加载时才会保持，因此每个测试都从 `.refreshing` 进入。
    func testTheNoMoreDataDisplayHoldStaysInTheBarArea() {
        assertHoldStaysInTheBarArea { $0.noMoreDataDisplayDuration = 2 }
    }

    func testTheFollowingNoMoreDataHoldStaysInTheBarArea() {
        assertHoldStaysInTheBarArea { $0.followsContentWhenNoMoreData = true }
    }

    private func assertHoldStaysInTheBarArea(_ configure: (CYLRefreshBackFooter) -> Void,
                                             file: StaticString = #filePath, line: UInt = #line) {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        configure(footer)
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        XCTAssertEqual(footer.state, .refreshing, file: file, line: line)
        spin()
        footer.endRefreshingWithNoMoreData()
        for _ in 0..<20 where footer.state != .noMoreData { spin() }
        XCTAssertEqual(footer.state, .noMoreData, file: file, line: line)
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "held: no height of its own", file: file,
            line: line)
        assertFooterInTheBarArea(table, tabs, "held", file: file, line: line)
        footer.resetNoMoreData()
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "after the hold", file: file, line: line)
    }

    // [EN] An app write during a load or a "no more data" hold: a value the bar is not covered by is topped up, a
    //      larger one
    //      stays as written, and the end of the load takes nothing from it.
    // [CN] 加载或“无更多数据”保持期间应用写入 inset：未盖住标签栏的值补足，更大的值保持原样，加载结束时不扣减。
    func testAnAppInsetWrittenDuringALoadOrAHoldKeepsTheLastRowAboveTheBar() {
        for never in [false, true] {
            for follows in [false, true] {
                for value in [CGFloat(0), 200] {
                    assertWriteDuringLoad(never: never, follows: follows, value: value, inHold: true)
                    assertWriteDuringLoad(never: never, follows: follows, value: value, inHold: false)
                }
            }
        }
    }

    private func assertWriteDuringLoad(never: Bool, follows: Bool, value: CGFloat, inHold: Bool) {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        if follows { footer.followsContentWhenNoMoreData = true } else { footer.noMoreDataDisplayDuration = 30 }
        let name = "never \(never), follows \(follows), value \(value), in hold \(inHold)"
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        if never { table.contentInsetAdjustmentBehavior = .never }
        footer.setNeedsLayout()
        spin()
        scrollToEnd(table)
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        XCTAssertEqual(footer.state, .refreshing, name)
        spin()
        if !inHold { table.contentInset.bottom = value }
        spin()
        if !inHold { assertRowClearsTheBar(table, tabs, "\(name), loading") }
        footer.endRefreshingWithNoMoreData()
        for _ in 0..<20 where footer.state != .noMoreData { spin() }
        XCTAssertEqual(footer.state, .noMoreData, name)
        spin()
        if inHold { table.contentInset.bottom = value }
        spin()
        guard let bar = tabs?.tabBar.frame.height else { window?.isHidden = true; return XCTFail(name) }
        let kept = value == 0 && never ? bar : value
        XCTAssertEqual(table.contentInset.bottom, kept, accuracy: 0.5, "\(name): held")
        assertRowClearsTheBar(table, tabs, "\(name), held")
        footer.resetNoMoreData()
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, kept, accuracy: 0.5, "\(name): after the hold")
        assertRowClearsTheBar(table, tabs, "\(name), after the hold")
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, value, accuracy: 0.5, "\(name): removed")
        window?.isHidden = true
    }

    // [EN] Relative writes during a load stay relative: the end of the load still gives the footer's part back, whether
    //      a
    //      layout ran between the write and the end or not.
    // [CN] 加载中的增量写入保持增量语义：无论写入与结束之间是否布局，加载结束时仍归还刷新尾的部分。
    func testRelativeAppWritesDuringALoadAreGivenBack() {
        for sameTurn in [false, true] {
            // [EN] A keyboard of 300 that closes during the load. [CN] 300 的键盘在加载中收起。
            assertLoad("-=300", never: false, before: 300, sameTurn: sameTurn, writes: [{ $0 -= 300 }], after: 0,
                removed: 0)
            assertLoad("-=300", never: true, before: 300, sameTurn: sameTurn, writes: [{ $0 -= 300 }], after: nil,
                removed: 0)
            // [EN] A keyboard that opens and closes during the load. [CN] 键盘在加载中弹出又收起。
            for remove in [true, false] {
                assertLoad("+=300 -=300", never: true, before: nil, sameTurn: sameTurn, writes: [{ $0 += 300 },
                    { $0 -= 300 }],
                           after: nil, removed: 0, hide: !remove)
            }
            // [EN] An absolute 0 over a loading part: nothing is taken from it. [CN] 覆盖加载部分的绝对值 0：不从中扣减。
            assertLoad("=0", never: false, before: 300, sameTurn: sameTurn, writes: [{ $0 = 0 }], after: 0, removed: 0)
            assertLoad("=0", never: true, before: 300, sameTurn: sameTurn, writes: [{ $0 = 0 }], after: nil, removed: 0)
        }
        // [EN] The same write with no observer to see it. [CN] 没有观察回调看到的同一写入。
        assertLoad("=0", never: false, before: 300, sameTurn: true, writes: [{ $0 = 0 }], after: 0, removed: 0,
            observed: false)
        assertLoad("=0", never: true, before: 300, sameTurn: true, writes: [{ $0 = 0 }], after: nil, removed: 0,
            observed: false)
    }

    // [EN] The same as a timed "no more data" hold ends. [CN] 定时的“无更多数据”保持结束时同样如此。
    func testARelativeAppWriteInTheTurnThatEndsAHoldIsGivenBack() {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        footer.noMoreDataDisplayDuration = 30
        let (table, _) = makeTable(footer: footer, tabBar: true)
        table.contentInset.bottom = 300
        spin()
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        footer.endRefreshingWithNoMoreData()
        for _ in 0..<20 where footer.state != .noMoreData { spin() }
        spin()
        // [EN] No observer sees this write; the end of the hold has to notice it. [CN] 没有观察回调看到这次写入，需由保持结束时发现。
        footer.isUserInteractionEnabled = false
        table.contentInset.bottom = 0
        footer.resetNoMoreData()
        waitWithoutLayout { footer.state == .idle }
        footer.isUserInteractionEnabled = true
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5)
        window?.isHidden = true
    }

    // [EN] `before` is written at rest, `writes` during the load; `after` nil means the bar's height, the footer's own.
    // [CN] `before` 在静止时写入，`writes` 在加载中写入；`after` 为 nil 表示标签栏高度（刷新尾自身部分）。
    // swiftlint:disable:next function_parameter_count - each parameter is one axis of the case
    private func assertLoad(_ kind: String, never: Bool, before: CGFloat?, sameTurn: Bool,
                            writes: [(inout CGFloat) -> Void],
                            after: CGFloat?, removed: CGFloat, hide: Bool = false, observed: Bool = true) {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        let name = "\(kind), never \(never), before \(before ?? 0), \(writes.count) writes, "
            + "same turn \(sameTurn), hide \(hide), "
            + "observed \(observed)"
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        if never { table.contentInsetAdjustmentBehavior = .never }
        footer.setNeedsLayout()
        spin()
        if let before = before { table.contentInset.bottom = before }
        spin()
        scrollToEnd(table)
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        // [EN] UIKit reports an inset write to the offset observer at once; switching the footer's observers off leaves
        //      the end of the load to notice the write itself.
        // [CN] UIKit 会在写入 inset 时立即回调 offset 观察者；关闭刷新尾的观察后，需由加载结束时自行发现这次写入。
        footer.isUserInteractionEnabled = observed
        for (index, write) in writes.enumerated() {
            var bottom = table.contentInset.bottom
            write(&bottom)
            table.contentInset.bottom = bottom
            if !sameTurn || index < writes.count - 1 { spin() }
        }
        // [EN] A keyboard taken back during the load leaves the bar's area at once, not when the load ends.
        // [CN] 加载中收起的键盘立即只留下标签栏区域，而不是等到加载结束。
        if never && observed && !sameTurn && after == nil && before != nil && footer.state == .refreshing
            && kind == "-=300" {
            XCTAssertEqual(table.contentInset.bottom, tabs?.tabBar.frame.height ?? 0, accuracy: 0.5,
                           "\(name): during the load")
            assertRowClearsTheBar(table, tabs, "\(name), during the load")
        }
        footer.endRefreshing()
        // [EN] No layout before the footer has given its inset back: `spin` lays out first and would hide the race.
        // [CN] 刷新尾归还 inset 之前不做布局：`spin` 会先布局，从而掩盖竞态。
        waitWithoutLayout { footer.state == .idle }
        footer.isUserInteractionEnabled = true
        spin()
        spin()
        guard let bar = tabs?.tabBar.frame.height else { window?.isHidden = true; return XCTFail(name) }
        XCTAssertEqual(table.contentInset.bottom, after ?? bar, accuracy: 0.5, "\(name): after the load")
        assertRowClearsTheBar(table, tabs, "\(name), after the load")
        if hide {
            footer.isHidden = true
            spin()
        } else {
            table.cylFooter = nil
        }
        // [EN] With inset adjustment off a hidden footer keeps the bar reserved. [CN] 关闭 inset 调整时，隐藏的刷新尾仍保留标签栏区域。
        XCTAssertEqual(table.contentInset.bottom, hide && never ? bar : removed, accuracy: 0.5,
                       "\(name): without the footer")
        window?.isHidden = true
    }

    private func waitWithoutLayout(_ done: () -> Bool) {
        for _ in 0..<100 where !done() { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
        XCTAssertTrue(done())
    }

    private func assertRowClearsTheBar(_ table: UITableView, _ tabs: UITabBarController?, _ name: String,
                                       file: StaticString = #filePath, line: UInt = #line) {
        guard let bar = tabs?.tabBar else { return XCTFail(name, file: file, line: line) }
        scrollToEnd(table)
        let barTop = bar.convert(bar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop + 1, "\(name): the last row clears the bar", file: file,
            line: line)
    }

    // [EN] Flat style in a navigation tab: the tab's own child is the navigation controller, so its added inset is the
    //      drawn bar, not content above it. The last row and the footer's top sit at the drawn bar's top.
    // [CN] 导航控制器标签页中的扁平样式：标签页的直接子控制器是导航控制器，它增加的 inset 就是自绘标签栏而非其上方内容。最后一行与
    //      刷新尾顶部都位于自绘标签栏顶部。
    func testAReplacedBarInANavigationTabEndsTheListAtItsTop() {
        for bySetter in hidingWays {
            for back in [false, true] {
                assertListEndsAtTheReplacedBar(bySetter: bySetter, back: back)
            }
        }
    }

    private func assertListEndsAtTheReplacedBar(bySetter: Bool, back: Bool) {
        let name = "setTabBarHidden \(bySetter), back \(back)"
        let (page, table) = listPage(inputBar: nil)
        let navigation = UINavigationController(rootViewController: page)
        let tabs = show(tabs: navigation)
        hideTabBar(of: tabs, bySetter: bySetter)
        navigation.additionalSafeAreaInsets.bottom = 49
        spin()
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        if back {
            footer.beginRefreshing()
            for _ in 0..<20 where footer.state != .refreshing { spin() }
            spin()
            spin()
        }
        scrollToEnd(table)
        guard let window = window else { return XCTFail(name) }
        let barTop = window.bounds.maxY - navigation.view.safeAreaInsets.bottom
        let lastRow = IndexPath(row: table.numberOfRows(inSection: 0) - 1, section: 0)
        XCTAssertEqual(table.convert(table.rectForRow(at: lastRow), to: nil).maxY, barTop, accuracy: 1,
                       "\(name): the last row ends at the bar")
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                       "\(name): the footer starts at the bar")
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "\(name): the safe area is the footer's room")
    }

    // [EN] A tab controller that ends above the window's bottom (embedded): its bar is measured against its
    //      own view, so the list ends at that bar.
    // [CN] 底部未到达窗口底部的标签控制器（嵌入）：标签栏相对它自己的视图判断，列表止于该标签栏。
    func testATabControllerEndingAboveTheWindowsBottomKeepsTheBarArea() {
        for back in [false, true] {
            assertEmbeddedListEndsAtItsBar(back: back)
        }
    }

    private func assertEmbeddedListEndsAtItsBar(back: Bool) {
        let name = "back \(back)"
        let (page, table) = listPage(inputBar: nil)
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        let tabs = UITabBarController()
        tabs.viewControllers = [page]
        let container = UIViewController()
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = container
        self.window = window
        window.makeKeyAndVisible()
        container.addChild(tabs)
        tabs.view.frame = CGRect(x: 0, y: 0, width: window.bounds.width, height: window.bounds.height - 200)
        tabs.view.autoresizingMask = []
        container.view.addSubview(tabs.view)
        tabs.didMove(toParent: container)
        spin()
        let footer = restingFooter(back: back, in: table)
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        XCTAssertLessThan(barTop, window.bounds.maxY - 200, name)
        let lastRow = IndexPath(row: table.numberOfRows(inSection: 0) - 1, section: 0)
        XCTAssertEqual(table.convert(table.rectForRow(at: lastRow), to: nil).maxY, barTop, accuracy: 1,
                       "\(name): the last row ends at the bar")
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                       "\(name): the footer starts at the bar")
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "\(name): the safe area is the footer's room")
    }

    // [EN] A nested list reaching below the screen, inset adjustment off: only what the tab bar covers on screen is
    //      reserved, not the part below it. A list that ends on screen still ends its last row at the bar.
    // [CN] 延伸到屏幕下方、关闭 inset 调整的嵌套列表：只预留标签栏在屏幕上盖住的高度，不含屏幕之外部分。止于屏幕内的列表末行仍止于标签栏。
    func testAListReachingBelowTheScreenReservesOnlyWhatTheBarCovers() {
        for back in [false, true] {
            for below in [CGFloat(-40), 0, 500] {
                assertOnlyTheBarIsReserved(below: below, back: back)
            }
        }
    }

    private func assertOnlyTheBarIsReserved(below: CGFloat, back: Bool) {
        let name = "back \(back), \(below) below the screen"
        let page = UIViewController()
        let tabs = show(tabs: page)
        let outer = UIScrollView(frame: page.view.bounds)
        outer.contentInsetAdjustmentBehavior = .never
        let table = UITableView(frame: page.view.bounds, style: .plain)
        table.frame.size.height += below
        table.dataSource = self
        table.contentInsetAdjustmentBehavior = .never
        outer.contentSize = table.frame.size
        outer.addSubview(table)
        page.view.addSubview(outer)
        spin()
        let footer = restingFooter(back: back, in: table)
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let covered = min(table.convert(table.bounds, to: nil).maxY, UIScreen.main.bounds.maxY) - barTop
        XCTAssertEqual(footer.tabBarOverlap(of: table) ?? -1, covered, accuracy: 0.5, name)
        XCTAssertEqual(table.contentInset.bottom, covered, accuracy: 0.5, name)
        if below <= 0 {
            let lastRow = IndexPath(row: table.numberOfRows(inSection: 0) - 1, section: 0)
            XCTAssertEqual(table.convert(table.rectForRow(at: lastRow), to: nil).maxY, barTop, accuracy: 1,
                           "\(name): the last row ends at the bar")
        }
        window?.isHidden = true
    }

    // [EN] A collection view under a visible tab bar, as a table view: the last item ends at the bar's top and the
    //      footer starts there, at rest and while loading.
    // [CN] 可见标签栏下的 collection view 与 table view 相同：静止和加载时最后一个 item 都止于标签栏顶部，刷新尾从那里开始。
    func testACollectionViewUnderATabBarEndsItsLastItemAtTheBar() {
        for back in [false, true] {
            assertCollectionEndsAtTheBar(back: back)
        }
    }

    private func assertCollectionEndsAtTheBar(back: Bool) {
        let page = UIViewController()
        let tabs = show(tabs: page)
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: page.view.bounds.width, height: 50)
        layout.minimumLineSpacing = 0
        let list = UICollectionView(frame: page.view.bounds, collectionViewLayout: layout)
        list.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "item")
        list.dataSource = self
        page.view.addSubview(list)
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        list.cylFooter = footer
        spin()
        scrollToEnd(list)
        assertLastItem(of: list, and: footer, endAt: tabs, "back \(back), at rest")
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        spin()
        scrollToEnd(list)
        assertLastItem(of: list, and: footer, endAt: tabs, "back \(back), loading")
        footer.endRefreshing()
        window?.isHidden = true
    }

    private func assertLastItem(of list: UICollectionView, and footer: CYLRefreshFooter,
                                endAt tabs: UITabBarController, _ name: String) {
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let last = IndexPath(item: list.numberOfItems(inSection: 0) - 1, section: 0)
        guard let item = list.layoutAttributesForItem(at: last) else { return XCTFail(name) }
        XCTAssertEqual(list.convert(item.frame, to: nil).maxY, barTop, accuracy: 1,
                       "\(name): the last item ends at the bar")
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                       "\(name): the footer starts at the bar")
    }

    // [EN] A list pinned to the safe area above a translucent bar ends at the bar's top, so a footer in the bar's area
    //      would be clipped away: it keeps its own height, as without a bar. Under an opaque bar nothing changes.
    // [CN] 固定到安全区域、位于半透明标签栏上方的列表止于标签栏顶部，放进标签栏区域的刷新尾会被整个裁掉：因此像没有标签栏一样
    //      占自身高度。不透明标签栏下行为不变。
    func testAListPinnedAboveATranslucentBarKeepsItsFooterInView() {
        for translucent in [true, false] {
            for back in [false, true] {
                assertPinnedList(translucent: translucent, back: back)
            }
        }
    }

    private func assertPinnedList(translucent: Bool, back: Bool, replacedBySetter: Bool? = nil) {
        let way = String(describing: replacedBySetter)
        let name = "translucent \(translucent), back \(back), replaced by setter \(way)"
        // [EN] A visible opaque bar keeps a spring-back footer's load out of the list; a drawn bar does not.
        // [CN] 可见的不透明标签栏下回弹刷新尾加载时不进入列表；自绘标签栏下进入。
        let inView = translucent || replacedBySetter != nil
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        table.translatesAutoresizingMaskIntoConstraints = false
        page.view.addSubview(table)
        let tabs = show(tabs: page)
        tabs.tabBar.isTranslucent = translucent
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: page.view.topAnchor),
            table.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: page.view.safeAreaLayoutGuide.bottomAnchor)
        ])
        if let bySetter = replacedBySetter {
            hideTabBar(of: tabs, bySetter: bySetter)
            page.additionalSafeAreaInsets.bottom = 49
        }
        spin()
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        scrollToEnd(table)
        // [EN] A spring-back footer is out of sight at rest, with or without a bar.
        // [CN] 回弹刷新尾静止时本就不可见，有无标签栏都一样。
        assertVisible(inView && !back, footer, in: table, "\(name), at rest")
        if replacedBySetter != nil { XCTAssertNil(footer.tabBarOverlap(of: table), name) }
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        spin()
        scrollToEnd(table)
        assertVisible(inView, footer, in: table, "\(name), loading")
        footer.endRefreshing()
        window?.isHidden = true
    }

    // [EN] A spring-back load started under a bar, then an outer view moves the list off the bar: the loading footer
    //      is in view again.
    // [CN] 在标签栏下开始的回弹加载，随后外层视图把列表移出标签栏区域：加载中的刷新尾重新可见。
    func testALoadingSpringBackFooterFollowsAListMovedOffTheBar() {
        let page = UIViewController()
        let tabs = show(tabs: page)
        let outer = UIView(frame: page.view.bounds)
        page.view.addSubview(outer)
        let table = UITableView(frame: outer.bounds, style: .plain)
        table.dataSource = self
        outer.addSubview(table)
        spin()
        let footer = restingFooter(back: true, in: table)
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "under the bar")
        outer.frame.origin.y = -200
        spin()
        spin()
        scrollToEnd(table)
        XCTAssertLessThan(table.convert(table.bounds, to: nil).maxY,
                          tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY, "setup: off the bar")
        assertVisible(true, footer, in: table, "moved off the bar")
        outer.frame.origin.y = 0
        spin()
        spin()
        scrollToEnd(table)
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "moved back under the bar")
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                       "moved back under the bar: the footer starts at the bar")
        footer.endRefreshing()
    }

    private func assertVisible(_ visible: Bool, _ footer: CYLRefreshFooter, in table: UITableView, _ name: String) {
        let frame = footer.convert(footer.bounds, to: nil)
        let shown = frame.intersection(table.convert(table.bounds, to: nil))
        let height: CGFloat = visible ? footer.frame.height : 0
        XCTAssertEqual(shown.isNull ? 0 : shown.height, height, accuracy: 0.5, "\(name): footer in view")
        XCTAssertEqual(table.contentInset.bottom, height, accuracy: 0.5, "\(name): inset")
    }

    // [EN] An automatic footer at rest, or a spring-back footer while it loads, scrolled to the list's end.
    // [CN] 静止的自动刷新尾，或加载中的回弹刷新尾，列表滚到末尾。
    private func restingFooter(back: Bool, in table: UIScrollView) -> CYLRefreshFooter {
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        if back {
            footer.beginRefreshing()
            for _ in 0..<20 where footer.state != .refreshing { spin() }
            spin()
            spin()
        }
        scrollToEnd(table)
        return footer
    }

    // [EN] The tab's child is a table view controller, so its view is the list: an input bar pinned to that view's
    //      frame under a hidden tab bar is still the page's own bar.
    // [CN] 标签页的子控制器是表格控制器，其视图就是列表：隐藏标签栏时固定在该视图框架上的输入栏仍是页面自己的输入栏。
    func testAnInputBarPinnedToATableViewControllerKeepsTheFooterAboveIt() {
        for bySetter in hidingWays {
            for back in [false, true] {
                assertFooterAboveAPinnedInputBar(bySetter: bySetter, back: back)
            }
        }
    }

    private func assertFooterAboveAPinnedInputBar(bySetter: Bool, back: Bool) {
        let name = "setTabBarHidden \(bySetter), back \(back)"
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        let tabs = show(tabs: page)
        hideTabBar(of: tabs, bySetter: bySetter)
        page.additionalSafeAreaInsets.bottom = 49
        let table: UITableView = page.tableView
        let input = pinInputBar(to: table)
        spin()
        let footer = restingFooter(back: back, in: table)
        let inputFrame = input.convert(input.bounds, to: nil)
        table.setContentOffset(CGPoint(x: 0, y: table.contentOffset.y - 100), animated: false)
        spin()
        XCTAssertEqual(input.convert(input.bounds, to: nil).minY, inputFrame.minY, accuracy: 0.5,
                       "\(name): the input bar does not scroll")
        scrollToEnd(table)
        XCTAssertNil(footer.tabBarOverlap(of: table), name)
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5, name)
        XCTAssertLessThanOrEqual(footer.convert(footer.bounds, to: nil).maxY, inputFrame.minY + 1,
                                 "\(name): above the input bar")
    }

    private func pinInputBar(to table: UITableView) -> UIView {
        let input = UIView()
        input.translatesAutoresizingMaskIntoConstraints = false
        table.addSubview(input)
        NSLayoutConstraint.activate([
            input.topAnchor.constraint(equalTo: table.safeAreaLayoutGuide.bottomAnchor),
            input.leadingAnchor.constraint(equalTo: table.frameLayoutGuide.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: table.frameLayoutGuide.trailingAnchor),
            input.heightAnchor.constraint(equalToConstant: 49)
        ])
        return input
    }

    // [EN] UIKit leaves an opaque bar out of the safe area of a page that extends under it. A hidden footer then adds
    //      the missing part, never its own height, and gives it back once the safe area covers the bar.
    // [CN] 页面延伸到不透明标签栏下方时，UIKit 的安全区域不含标签栏。隐藏的刷新尾此时只补缺少的部分，不加自身高度；安全区域覆盖标签栏后归还。
    func testAHiddenFooterKeepsTheLastRowAboveAnOpaqueBarTheSafeAreaMisses() throws {
        for back in [false, true] {
            for hideFirst in [false, true] {
                try assertHiddenFooterAboveAnOpaqueBar(back: back, hideFirst: hideFirst)
            }
        }
    }

    private func assertHiddenFooterAboveAnOpaqueBar(back: Bool, hideFirst: Bool) throws {
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        let name = "back \(back), hidden before attach \(hideFirst)"
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        page.extendedLayoutIncludesOpaqueBars = true
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        if hideFirst { footer.isHidden = true }
        page.tableView.cylFooter = footer
        let tabs = UITabBarController()
        tabs.viewControllers = [UINavigationController(rootViewController: page)]
        tabs.tabBar.isTranslucent = false
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = tabs
        self.window = window
        window.makeKeyAndVisible()
        spin()
        if !hideFirst { footer.isHidden = true }
        spin()
        let table: UITableView = page.tableView
        let barHeight = window.bounds.maxY - tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let missing = barHeight - table.safeAreaInsets.bottom
        try XCTSkipIf(missing <= 0.5, "this runtime's safe area covers an opaque bar")
        assertRowClearsTheBar(table, tabs, "\(name), hidden")
        XCTAssertEqual(table.contentInset.bottom, missing, accuracy: 0.5, "\(name): only the missing part")
        page.additionalSafeAreaInsets.bottom = missing
        spin()
        spin()
        // [EN] Given back at the next scroll, as a shown footer does. [CN] 下次滚动时归还，与显示中的刷新尾一致。
        assertRowClearsTheBar(table, tabs, "\(name), covered")
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "\(name): the safe area covers the bar")
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertEqual(lastRow.maxY, barTop, accuracy: 1, "\(name): nothing is counted twice")
    }

    // [EN] An app write equal to the bar height, over the footer's own write of the same value, is the app's: removing
    //      the footer, shown or hidden, leaves it, so the last row stays above the bar.
    // [CN] 应用写入的值等于标签栏高度、与刷新尾自己写入的值相同时，该值属于应用：移除显示或隐藏的刷新尾后保留，末行仍在标签栏上方。
    func testAnAppInsetEqualToTheBarStaysAfterRemovalWithoutInsetAdjustment() {
        for back in [false, true] {
            for hidden in [false, true] {
                let name = "back \(back), hidden \(hidden)"
                let footer = restingFooterView(back: back)
                let (table, tabs) = makeTable(footer: footer, tabBar: true)
                table.contentInsetAdjustmentBehavior = .never
                footer.setNeedsLayout()
                spin()
                footer.isHidden = hidden
                spin()
                guard let bar = tabs?.tabBar.frame.height else { return XCTFail(name) }
                XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "\(name): the footer's part")
                table.contentInset.bottom = bar
                spin()
                table.cylFooter = nil
                XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "\(name): the app's value stays")
                assertRowClearsTheBar(table, tabs, name)
                window?.isHidden = true
            }
        }
    }

    // [EN] Writing back the inset that is there (another edge, unchanged) is not an app value for the bottom: removal
    //      and hiding the bar leave what they leave without the write.
    // [CN] 原样写回现有 inset（其他边，未改变）不算应用给底部的值：移除刷新尾、隐藏标签栏后的结果与不写时相同。
    func testAnUnchangedWriteBackKeepsTheFooterItsInsetWithoutInsetAdjustment() {
        for (back, loading) in [(false, false), (true, true), (true, false)] {
            for app in [CGFloat(0), 40] {
                for hideBar in [false, true] {
                    var left: [CGFloat] = []
                    for writesBack in [false, true] {
                        let (table, tabs) = makeTable(footer: CYLRefreshAutoNormalFooter(refreshingBlock: {}),
                                                      tabBar: true)
                        table.cylFooter = nil
                        table.contentInsetAdjustmentBehavior = .never
                        table.contentInset.bottom = app
                        let footer: CYLRefreshFooter
                        if back && !loading {
                            footer = restingFooterView(back: true)
                            table.cylFooter = footer
                        } else {
                            footer = restingFooter(back: back, in: table)
                        }
                        spin()
                        if writesBack {
                            let top = table.contentInset.top
                            table.contentInset.top = top
                            spin()
                        }
                        if hideBar {
                            tabs?.tabBar.isHidden = true
                            table.setNeedsLayout()
                            footer.setNeedsLayout()
                        } else {
                            table.cylFooter = nil
                        }
                        spin()
                        left.append(table.contentInset.bottom)
                        window?.isHidden = true
                    }
                    let name = "back \(back), loading \(loading), app \(app), bar hidden \(hideBar)"
                    XCTAssertEqual(left[1], left[0], accuracy: 0.5, name)
                    if !hideBar { XCTAssertEqual(left[1], app, accuracy: 0.5, "\(name): the app's own") }
                }
            }
        }
    }

    // [EN] The header's own writes, also ones that change nothing, take nothing from the footer: removal leaves 0.
    // [CN] 刷新头自己的写入（包括没有任何改变的写入）不会拿走刷新尾的部分：移除后剩 0。
    func testAHeaderRefreshLeavesTheFooterItsOwnInsetWithoutInsetAdjustment() {
        for back in [false, true] {
            let footer = restingFooterView(back: back)
            let (table, _) = makeTable(footer: footer, tabBar: true)
            table.contentInsetAdjustmentBehavior = .never
            footer.setNeedsLayout()
            spin()
            let header = CYLRefreshNormalHeader(refreshingBlock: {})
            table.cylHeader = header
            spin()
            header.beginRefreshing()
            for _ in 0..<20 where header.state != .refreshing { spin() }
            spin()
            header.endRefreshing()
            for _ in 0..<20 where header.state != .idle { spin() }
            spin()
            scrollToEnd(table)
            table.cylFooter = nil
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "back \(back)")
            window?.isHidden = true
        }
    }

    // [EN] Owner, 2026-12-25: only the bar counts. A raised button above it (CYLTabBarController's plus button) adds
    //      nothing.
    // [CN] 所有者 2026-12-25：只算标签栏本身。凸出在其上方的按钮（CYLTabBarController 的 plus 按钮）不增加任何 inset。
    func testARaisedButtonAboveTheBarIsNotPartOfTheArea() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        let bulge = UIButton(frame: CGRect(x: 150, y: -30, width: 80, height: 80))
        tabs?.tabBar.addSubview(bulge)
        table.setNeedsLayout()
        footer.setNeedsLayout()
        spin()
        scrollToEnd(table)
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "the bulge adds no inset")
        assertFooterInTheBarArea(table, tabs, "raised button")
    }

    // [EN] A container that hides the system bar and draws its own (CYLTabBarController's flat style) is a tab bar too.
    // [CN] 隐藏系统标签栏并自绘的容器（CYLTabBarController 的扁平样式）同样算标签栏。
    func testAReplacementBarCountsAndAHiddenBarDoesNot() {
        for back in [false, true] {
            for never in [false, true] {
                for autoHide in [false, true] {
                    assertReplacedBar(back: back, never: never, autoHide: autoHide, replaced: true)
                    assertReplacedBar(back: back, never: never, autoHide: autoHide, replaced: false)
                }
            }
        }
    }

    private func assertReplacedBar(back: Bool, never: Bool, autoHide: Bool, replaced: Bool) {
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        let name = "back \(back), never \(never), auto-hide \(autoHide), replaced \(replaced)"
        let (table, tabs) = makeTable(footer: footer, tabBar: true, autoHide: autoHide)
        if never { table.contentInsetAdjustmentBehavior = .never }
        tabs?.tabBar.isHidden = true
        if replaced { tabs?.selectedViewController?.additionalSafeAreaInsets.bottom = 49 }
        table.setNeedsLayout()
        footer.setNeedsLayout()
        spin()
        scrollToEnd(table)
        guard let page = tabs?.selectedViewController, let window = window else { return XCTFail(name) }
        let covered = page.view.safeAreaInsets.bottom
        let own: CGFloat = replaced ? (never ? covered : 0) : (back ? 0 : footer.frame.height)
        XCTAssertEqual(table.contentInset.bottom, own, accuracy: 0.5, name)
        if replaced {
            XCTAssertEqual(footer.layer.mask != nil, autoHide, "\(name): hidden exactly when auto-hide is on")
            XCTAssertGreaterThanOrEqual(covered, 49)
            let barTop = window.bounds.maxY - covered
            let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
            XCTAssertEqual(lastRow.maxY, barTop, accuracy: 1, "\(name): the last row ends at the replaced bar's top")
            XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, barTop, accuracy: 1,
                           "\(name): the footer starts at the replaced bar's top")
        }
        window.isHidden = true
    }

    // [EN] A driven layout in a tab controller arms and loads as without one: at the footer's height, and in view.
    // [CN] 标签控制器中的驱动布局与没有标签栏时一样就绪和加载：按刷新尾高度，且保持可见。
    func testADrivenLayoutUnderATabBarArmsAndLoadsAtTheFooterHeight() {
        assertDrivenLoad(tabBar: false, translucent: true)
        assertDrivenLoad(tabBar: true, translucent: true)
        assertDrivenLoad(tabBar: true, translucent: false)
    }

    private func assertDrivenLoad(tabBar: Bool, translucent: Bool) {
        let name = "tab bar \(tabBar), translucent \(translucent)"
        let page = UIViewController()
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        if tabBar {
            let tabs = UITabBarController()
            page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
            tabs.viewControllers = [page]
            tabs.tabBar.isTranslucent = translucent
            window.rootViewController = tabs
        } else {
            window.rootViewController = page
        }
        self.window = window
        window.makeKeyAndVisible()
        spin()
        let layout = CYLRefreshDrivenLayout(frame: page.view.bounds)
        page.view.addSubview(layout)
        var calls = 0
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: { calls += 1 })
        layout.footer = footer
        spin()
        guard let scrollView = footer.superview as? UIScrollView else { return XCTFail(name) }
        layout.drive(offset: -(footer.expandHeight + 5), dragging: true)
        XCTAssertEqual(footer.state, .pulling, "\(name): armed")
        layout.release()
        cylWait(timeout: 15) { calls == 1 }
        spin()
        XCTAssertTrue(footer.isRefreshing, name)
        XCTAssertEqual(scrollView.contentInset.bottom, footer.frame.height, accuracy: 0.5, "\(name): loading inset")
        XCTAssertLessThanOrEqual(footer.convert(footer.bounds, to: nil).maxY,
                                 layout.convert(layout.bounds, to: nil).maxY + 0.5, "\(name): in view while loading")
        footer.endRefreshing()
        cylWait(timeout: 15) { footer.state == .idle }
    }

    // [EN] Removing the footer at the end of the list gives all of its inset back, also when it had to add the bar's
    //      height.
    // [CN] 在列表末尾移除刷新尾时归还全部 inset，包括它补上的标签栏高度。
    func testRemovingTheFooterGivesBackAnInsetItAdded() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, _) = makeTable(footer: footer, tabBar: true)
        table.contentInsetAdjustmentBehavior = .never
        spin()
        scrollToEnd(table)
        XCTAssertGreaterThan(table.contentInset.bottom, 0, "the footer added the bar's height")
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5)
    }

    // [EN] The app's own inset above the bar (a toolbar, the keyboard) puts the footer above the bar: it needs its
    //      height.
    // [CN] 应用自己在标签栏上方设置的 inset（工具栏、键盘）使刷新尾位于标签栏上方：需要自身高度。
    func testAnAppInsetAboveTheBarKeepsRoomForTheFooter() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, _) = makeTable(footer: footer, tabBar: true)
        // [EN] A toolbar: shorter than the tab bar, taller than the footer. [CN] 工具栏：比标签栏矮，比刷新尾高。
        table.contentInset.bottom = 49
        spin()
        scrollToEnd(table)
        XCTAssertEqual(table.contentInset.bottom, 49 + footer.frame.height, accuracy: 0.5)
    }

    // [EN] An app that sets a bottom inset and then clears it (the keyboard) leaves no negative and no doubled inset.
    // [CN] 应用设置底部 inset 后又清除（键盘）：不出现负值，也不重复叠加。
    func testClearingTheAppInsetLeavesTheFooterAreaRight() {
        for never in [false, true] {
            let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            footer.isAutomaticallyRefresh = false
            let (table, _) = makeTable(footer: footer, tabBar: true)
            if never {
                table.contentInsetAdjustmentBehavior = .never
                spin()
                scrollToEnd(table)
            }
            let resting = table.contentInset.bottom
            for round in 1...2 {
                let name = "never \(never), round \(round)"
                table.contentInset.bottom = 300
                spin()
                scrollToEnd(table)
                XCTAssertGreaterThanOrEqual(table.contentInset.bottom, 300 - resting, "\(name): the app's inset stays")
                XCTAssertEqual(table.contentInset.bottom, never ? 300 : 300 + footer.frame.height, accuracy: 0.5,
                               "\(name): \(never ? "as written" : "footer room")")
                table.contentInset.bottom = 0
                spin()
                scrollToEnd(table)
                XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "\(name): cleared")
            }
            footer.isHidden = true
            spin()
            XCTAssertEqual(table.contentInset.bottom, never ? resting : 0, accuracy: 0.5, "never \(never): hidden")
            footer.isHidden = false
            spin()
            XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "never \(never): shown again")
            table.contentInset.bottom = 0
            table.cylFooter = nil
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "never \(never): removed")
        }
    }

    // [EN] Without a tab bar, removing the footer gives back exactly its part: a negative app inset stays, and so does
    //      an
    //      inset the app wrote over the footer's part.
    // [CN] 没有标签栏时，移除刷新尾只归还它自己的部分：应用的负 inset 保留，应用覆盖刷新尾部分后写入的 inset 也保留。
    func testWithoutATabBarRemovingTheFooterKeepsTheAppInset() {
        for before in [true, false] {
            let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            footer.isAutomaticallyRefresh = false
            let (table, _) = makeTable(footer: CYLRefreshAutoNormalFooter(refreshingBlock: {}), tabBar: false)
            table.cylFooter = nil
            if before { table.contentInset.bottom = -20 }
            table.cylFooter = footer
            spin()
            if !before { table.contentInset.bottom = 16 }
            spin()
            table.cylFooter = nil
            XCTAssertEqual(table.contentInset.bottom, before ? -20 : 16, accuracy: 0.5, "before \(before)")
        }
    }

    // [EN] With inset adjustment off, a spring-back footer keeps the last row at the bar's top, at rest and after a
    //      load.
    // [CN] 关闭 inset 调整时，回弹刷新尾让最后一行停在标签栏顶部，静止和加载后都一样。
    func testASpringBackFooterReservesTheBarAreaWithoutInsetAdjustment() {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        table.contentInsetAdjustmentBehavior = .never
        spin()
        scrollToEnd(table)
        let resting = table.contentInset.bottom
        XCTAssertGreaterThan(resting, 0)
        assertFooterInTheBarArea(table, tabs, "never, at rest")
        footer.beginRefreshing()
        spin()
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "never, loading")
        footer.endRefreshing()
        spin()
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "never, after loading")
        footer.isHidden = true
        spin()
        XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "never, hidden: the bar stays reserved")
        footer.isHidden = false
        spin()
        XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "never, shown again")
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "never, removed")
    }

    // [EN] With inset adjustment off, a spring-back footer leaves an app inset as written (a toolbar over the bar, a
    //      keyboard), gives nothing of it back on removal, and takes the area again once the app clears it.
    // [CN] 关闭 inset 调整时，回弹刷新尾保持应用写入的 inset（标签栏上方的工具栏、键盘），移除时不扣减它，应用清除后重新保留区域。
    func testASpringBackFooterKeepsAnAppInsetWithoutInsetAdjustment() {
        for app: CGFloat in [127, 300] {
            let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
            let (table, _) = makeTable(footer: footer, tabBar: true)
            table.contentInsetAdjustmentBehavior = .never
            spin()
            scrollToEnd(table)
            let resting = table.contentInset.bottom
            XCTAssertGreaterThan(resting, 0)
            table.contentInset.bottom = app
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, app, accuracy: 0.5, "app \(app) stays")
            table.contentInset.bottom = 0
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "app \(app) cleared")
            // [EN] A relative change and its reverse. [CN] 增量修改及其撤销。
            table.contentInset.bottom += app
            spin()
            table.contentInset.bottom -= app
            spin()
            XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "app \(app) added and taken back")
            table.contentInset.bottom = app
            spin()
            table.cylFooter = nil
            XCTAssertEqual(table.contentInset.bottom, app, accuracy: 0.5, "app \(app) after removal")
        }
    }

    // [EN] With inset adjustment off, the automatic footer keeps an app inset as large as the bar exactly, tops a
    //      smaller
    //      one up to the bar, and repeated keyboard cycles, absolute or relative, never grow the inset.
    // [CN] 关闭 inset 调整时，自动刷新尾原样保持不小于标签栏的应用 inset，把较小的补到标签栏高度；反复弹出收起键盘（绝对赋值或增量
    //      修改）inset 都不增长。
    func testTheAutoFooterKeepsAnAppInsetWithoutInsetAdjustment() {
        for app: CGFloat in [127, 300] {
            let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            footer.isAutomaticallyRefresh = false
            let (table, tabs) = makeTable(footer: footer, tabBar: true)
            table.contentInsetAdjustmentBehavior = .never
            spin()
            scrollToEnd(table)
            let resting = table.contentInset.bottom
            assertFooterInTheBarArea(table, tabs, "never, resting")
            func settle(_ expected: CGFloat, _ name: String) {
                spin()
                scrollToEnd(table)
                XCTAssertEqual(table.contentInset.bottom, expected, accuracy: 0.5, "app \(app): \(name)")
            }
            for round in 1...3 {
                table.contentInset.bottom = app
                settle(app, "shown \(round)")
                table.contentInset.bottom = 0
                settle(resting, "hidden \(round)")
                table.contentInset.bottom += app
                settle(resting + app, "added \(round)")
                table.contentInset.bottom -= app
                settle(resting, "taken back \(round)")
            }
            table.contentInset.bottom -= 10
            settle(resting, "-= 10 keeps the bar covered")
            table.contentInset.bottom = app
            settle(app, "before removal")
            table.cylFooter = nil
            XCTAssertEqual(table.contentInset.bottom, app, accuracy: 0.5, "app \(app) after removal")
        }
    }

    // [EN] The keyboard's inset is already there when the footer is set, inset adjustment off: the footer stays above
    //      it. Taking it back leaves the bar covered, and later relative writes do not grow the inset.
    // [CN] 关闭 inset 调整时，设置刷新尾前键盘 inset 已存在：刷新尾位于其上方。撤销后仍盖住标签栏，之后的增量写入不会使 inset 累积。
    func testAKeyboardInsetAlreadyThereKeepsTheFooterAboveIt() {
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        show(tabs: page)
        let table: UITableView = page.tableView
        table.contentInsetAdjustmentBehavior = .never
        table.contentInset.bottom = 336
        spin()
        let footer = restingFooter(back: false, in: table)
        XCTAssertEqual(table.contentInset.bottom, 336 + footer.frame.height, accuracy: 0.5, "set over the keyboard")
        let keyboardTop = UIScreen.main.bounds.maxY - 336
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).maxY, keyboardTop, accuracy: 1, "above the keyboard")
        table.contentInset.bottom -= 336
        spin()
        scrollToEnd(table)
        let resting = table.contentInset.bottom
        for round in 1...3 {
            table.contentInset.bottom += 336
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, resting + 336, accuracy: 0.5, "added \(round)")
            table.contentInset.bottom -= 336
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "taken back \(round)")
        }
    }

    // [EN] An app inset written after the footer is set, inset adjustment off, stays as written (also off-pixel,
    //      written twice, after hiding and showing): the last row ends above it, and closing leaves the bar's area.
    // [CN] 关闭 inset 调整时，设置刷新尾之后写入的应用 inset 保持原样（含不落在像素上的值、重复写入、隐藏再显示后）：最后一行停在其
    //      上方，收起后只留标签栏区域。
    func testAnInsetWrittenAfterTheFooterStaysAsWritten() throws {
        for app: CGFloat in [100, 100.5, 127, 336] {
            let table = keyboardTable()
            table.contentInset.bottom = 0
            let footer = restingFooter(back: false, in: table)
            spin()
            let bar = try XCTUnwrap(footer.tabBarOverlap(of: table))
            func check(_ name: String) {
                spin()
                scrollToEnd(table)
                XCTAssertEqual(table.contentInset.bottom, app, accuracy: 0.5, "app \(app): \(name)")
                let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
                XCTAssertLessThanOrEqual(lastRow.maxY, UIScreen.main.bounds.maxY - app + 1, "app \(app): \(name)")
            }
            table.contentInset.bottom = app
            check("written")
            table.contentInset.bottom = app
            check("written again")
            footer.isHidden = true
            check("hidden")
            footer.isHidden = false
            check("shown again")
            table.contentInset.bottom = 0
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "app \(app): closed")
            table.cylFooter = nil
            spin()
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "app \(app): removed")
            window?.isHidden = true
        }
    }

    // [EN] A keyboard added with `+=` during a load that opened without one gets the footer's room, and gives it back.
    //      An absolute value written during the load, also off-pixel, stays as written.
    // [CN] 加载开始后用 `+=` 弹出的键盘之上留出刷新尾空间，收起后归还。加载中写入的绝对值（含不落在像素上的值）保持原样。
    func testAKeyboardOpenedDuringALoadGetsTheFootersRoom() throws {
        let table = keyboardTable()
        table.contentInset.bottom = 0
        let footer = restingFooter(back: true, in: table)
        footer.endRefreshing()
        for _ in 0..<20 where footer.state != .idle { spin() }
        spin()
        let bar = try XCTUnwrap(footer.tabBarOverlap(of: table))
        func check(_ expected: CGFloat, _ name: String) {
            spin()
            spin()
            XCTAssertEqual(table.contentInset.bottom, expected, accuracy: 0.25, name)
        }
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        table.contentInset.bottom += 300
        check(bar + 300 + footer.frame.height, "opened during the load")
        table.contentInset.bottom -= 300
        check(bar, "taken back during the load")
        table.contentInset.bottom = 200.5
        check(200.5, "an absolute value")
        table.contentInset.bottom = 0
        check(bar, "cleared")
        table.contentInset.bottom += 300
        spin()
        footer.endRefreshing()
        for _ in 0..<20 where footer.state != .idle { spin() }
        check(bar + 300, "the load ends under the keyboard")
        table.cylFooter = nil
    }

    // [EN] Only a value one `insetMark` below a pixel is the footer's mark: other off-pixel values are the app's.
    // [CN] 只有比像素值小一个 `insetMark` 的值才是刷新尾标记：其他不落在像素上的值属于应用。
    func testOnlyTheFootersOwnMarkCountsAtBothScales() throws {
        guard #available(iOS 17.0, *) else { throw XCTSkip("trait overrides need iOS 17") }
        let table = keyboardTable()
        let footer = restingFooter(back: false, in: table)
        let mark: CGFloat = 1.0 / 1024
        for (scale, own) in [(CGFloat(2), CGFloat(100.25)), (3, 100.5)] {
            table.traitOverrides.displayScale = scale
            table.updateTraitsIfNeeded()
            XCTAssertFalse(footer.carriesInsetMark(own, in: table), "\(scale)x: the app's \(own)")
            XCTAssertFalse(footer.carriesInsetMark(100, in: table), "\(scale)x: on a pixel")
            XCTAssertTrue(footer.carriesInsetMark(100 - mark, in: table), "\(scale)x: marked")
        }
    }

    // [EN] A keyboard added with `+=` before a load and taken back during it leaves only the bar's area at once.
    // [CN] 加载前用 `+=` 弹出、加载中收起的键盘：立即只留标签栏区域。
    func testAKeyboardTakenBackDuringALoadLeavesTheBarsArea() throws {
        let table = keyboardTable()
        table.contentInset.bottom = 0
        let footer = restingFooter(back: true, in: table)
        footer.endRefreshing()
        for _ in 0..<20 where footer.state != .idle { spin() }
        spin()
        let bar = try XCTUnwrap(footer.tabBarOverlap(of: table))
        table.contentInset.bottom += 300
        spin()
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        spin()
        table.contentInset.bottom -= 300
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "during the load")
        table.contentInset.bottom += 300
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, bar + 300 + footer.frame.height, accuracy: 0.5,
                       "the keyboard back during the load")
        table.contentInset.bottom -= 300
        spin()
        footer.endRefreshing()
        for _ in 0..<20 where footer.state != .idle { spin() }
        spin()
        XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "ended")
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "removed")
    }

    // [EN] With inset adjustment off, a footer set over the keyboard's inset, shown or hidden at that time, stays above
    //      it through hiding and showing, without growing.
    // [CN] 关闭 inset 调整时，在键盘 inset 之上设置的刷新尾（设置时显示或隐藏）经隐藏、显示后仍在其上方，且不累积。
    func testAFooterShownAgainStaysAboveAKeyboardInsetAlreadyThere() {
        for hidden in [false, true] {
            let table = keyboardTable()
            let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            footer.isAutomaticallyRefresh = false
            footer.isHidden = hidden
            table.cylFooter = footer
            spin()
            XCTAssertEqual(table.contentInset.bottom, hidden ? 336 : 336 + footer.frame.height, accuracy: 0.5,
                           "set hidden \(hidden)")
            for cycle in 1...3 {
                footer.isHidden = false
                spin()
                XCTAssertEqual(table.contentInset.bottom, 336 + footer.frame.height, accuracy: 0.5,
                               "hidden \(hidden), shown \(cycle)")
                footer.isHidden = true
                spin()
                XCTAssertEqual(table.contentInset.bottom, 336, accuracy: 0.5, "hidden \(hidden), hidden \(cycle)")
            }
            table.cylFooter = nil
            spin()
            XCTAssertEqual(table.contentInset.bottom, 336, accuracy: 0.5, "removed, set hidden \(hidden)")
        }
    }

    // [EN] Taking that app inset back exactly leaves the footer the bar's area, and removing it then leaves nothing.
    // [CN] 原样撤销该应用 inset 后，刷新尾占用标签栏区域；此后移除刷新尾不留任何 inset。
    func testTakingBackAKeyboardInsetAlreadyThereThenRemovingLeavesNothing() throws {
        let table = keyboardTable()
        let footer = restingFooter(back: false, in: table)
        table.contentInset.bottom -= 336
        spin()
        scrollToEnd(table)
        let bar = try XCTUnwrap(footer.tabBarOverlap(of: table))
        XCTAssertEqual(table.contentInset.bottom, bar, accuracy: 0.5, "taken back")
        table.cylFooter = nil
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "removed")
    }

    // [EN] A turn without the bar while the app's inset sits on the footer's part does not lose that part: once the
    //      app takes its inset back and the footer is removed, nothing is left.
    // [CN] 应用 inset 叠加在刷新尾部分之上时经过无标签栏的回合，该部分不丢失：应用撤销其 inset 并移除刷新尾后不留任何 inset。
    func testHidingTheBarUnderAnAppInsetWrittenDuringALoadLeavesNothingBehind() throws {
        for bySetter in hidingWays {
            let page = UITableViewController(style: .plain)
            page.tableView.dataSource = self
            page.tableView.rowHeight = 50
            page.tableView.estimatedRowHeight = 0
            let tabs = show(tabs: page)
            let table: UITableView = page.tableView
            table.contentInsetAdjustmentBehavior = .never
            let footer = restingFooter(back: false, in: table)
            let resting = table.contentInset.bottom
            footer.beginRefreshing()
            spin()
            table.contentInset.bottom += 300
            spin()
            hideTabBar(of: tabs, bySetter: bySetter)
            spin()
            scrollToEnd(table)
            showTabBar(of: tabs, bySetter: bySetter)
            spin()
            scrollToEnd(table)
            table.contentInset.bottom -= 300
            spin()
            footer.endRefreshing()
            spin()
            scrollToEnd(table)
            XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "setTabBarHidden \(bySetter): ended")
            table.cylFooter = nil
            spin()
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "setTabBarHidden \(bySetter): removed")
            window?.isHidden = true
        }
    }

    // [EN] Hiding the tab bar or the footer under a keyboard's `+=`, then showing it again and taking the keyboard
    //      back, with and without a scroll in between: nothing stale is left, and removal leaves 0.
    // [CN] 键盘 `+=` 之上隐藏标签栏或刷新尾，再显示并收起键盘（中间滚动与否）：不残留旧值，移除后剩 0。
    func testShowingAgainUnderAKeyboardLeavesNothingStale() {
        for hideFooter in [false, true] {
            for bySetter in hideFooter ? [false] : hidingWays {
                for (scrollHidden, scrollShown) in [(true, true), (true, false), (false, false)] {
                    for writeHidden in [false, true] {
                        assertShowingAgain(hideFooter: hideFooter, bySetter: bySetter, writeHidden: writeHidden,
                                           scroll: (scrollHidden, scrollShown))
                    }
                }
            }
        }
    }

    private func assertShowingAgain(hideFooter: Bool, bySetter: Bool, writeHidden: Bool, scroll: (Bool, Bool)) {
        let name = "footer \(hideFooter), setter \(bySetter), write hidden \(writeHidden), scroll \(scroll)"
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        let tabs = show(tabs: page)
        let table: UITableView = page.tableView
        table.contentInsetAdjustmentBehavior = .never
        let footer = restingFooter(back: false, in: table)
        let resting = table.contentInset.bottom
        // [EN] A load, so that the footer can be hidden with the tab bar's rules still running. [CN] 加载中。
        if !hideFooter {
            footer.beginRefreshing()
            spin()
        }
        if !writeHidden { table.contentInset.bottom += 300 }
        spin()
        if hideFooter {
            footer.isHidden = true
        } else {
            hideTabBar(of: tabs, bySetter: bySetter)
        }
        spin()
        if writeHidden { table.contentInset.bottom += 300 }
        spin()
        if scroll.0 { scrollToEnd(table) }
        if hideFooter {
            footer.isHidden = false
        } else {
            showTabBar(of: tabs, bySetter: bySetter)
        }
        spin()
        if scroll.1 { scrollToEnd(table) }
        table.contentInset.bottom -= 300
        spin()
        if !hideFooter { footer.endRefreshing() }
        spin()
        XCTAssertEqual(table.contentInset.bottom, resting, accuracy: 0.5, "\(name): shown again")
        table.cylFooter = nil
        spin()
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "\(name): removed")
        window?.isHidden = true
    }

    private func keyboardTable() -> UITableView {
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        show(tabs: page)
        page.tableView.contentInsetAdjustmentBehavior = .never
        page.tableView.contentInset.bottom = 336
        spin()
        return page.tableView
    }

    // [EN] The flat style on a table view controller with a view pinned wholly below the page: it is parked, not an
    //      input bar, so the footer takes the drawn bar's area.
    // [CN] 扁平样式的 table view controller 上固定在页面下缘之下的视图：它是停放的视图而非输入栏，刷新尾使用自绘标签栏区域。
    func testAViewPinnedBelowAScrollViewPageIsNotAnInputBar() {
        for never in [false, true] {
            let page = UITableViewController(style: .plain)
            let table: UITableView = page.tableView
            table.dataSource = self
            if never { table.contentInsetAdjustmentBehavior = .never }
            let tabs = show(tabs: page)
            tabs.tabBar.isHidden = true
            page.additionalSafeAreaInsets.bottom = 49
            let parked = UIView()
            parked.translatesAutoresizingMaskIntoConstraints = false
            table.addSubview(parked)
            NSLayoutConstraint.activate([
                parked.topAnchor.constraint(equalTo: table.frameLayoutGuide.bottomAnchor),
                parked.leadingAnchor.constraint(equalTo: table.frameLayoutGuide.leadingAnchor),
                parked.widthAnchor.constraint(equalTo: table.frameLayoutGuide.widthAnchor),
                parked.heightAnchor.constraint(equalToConstant: 100)
            ])
            spin()
            let footer = restingFooter(back: false, in: table)
            XCTAssertEqual(footer.tabBarOverlap(of: table) ?? -1, table.safeAreaInsets.bottom, accuracy: 0.5,
                           "never \(never): under the drawn bar")
            XCTAssertEqual(table.contentInset.bottom, never ? table.safeAreaInsets.bottom : 0, accuracy: 0.5,
                           "never \(never): the bar's area")
            window?.isHidden = true
        }
    }

    // [EN] The usual `viewDidLoad` order: inset adjustment off, the footer, then the app's inset, all before the table
    //      is in a
    //      window. The app's inset stays as written, also after the footer is removed.
    // [CN] 常见的 `viewDidLoad` 顺序：关闭 inset 调整、设置刷新尾、再写应用的 inset，全部发生在表格进入窗口之前。应用的 inset 保持
    //      原样，移除刷新尾后也是。
    func testAnAppInsetWrittenBeforeTheWindowStaysWithoutInsetAdjustment() {
        for app: CGFloat in [127, 300] {
            let page = UITableViewController(style: .plain)
            page.tableView.dataSource = self
            page.tableView.rowHeight = 50
            page.tableView.estimatedRowHeight = 0
            self.window?.isHidden = true
            let window = UIWindow(frame: UIScreen.main.bounds)
            let tabs = UITabBarController()
            page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
            tabs.viewControllers = [page]
            window.rootViewController = tabs
            self.window = window
            let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            footer.isAutomaticallyRefresh = false
            page.tableView.contentInsetAdjustmentBehavior = .never
            page.tableView.cylFooter = footer
            page.tableView.contentInset.bottom = app
            XCTAssertNil(page.tableView.window)
            window.makeKeyAndVisible()
            spin()
            scrollToEnd(page.tableView)
            XCTAssertEqual(page.tableView.contentInset.bottom, app, accuracy: 0.5, "app \(app) stays")
            page.tableView.cylFooter = nil
            XCTAssertEqual(page.tableView.contentInset.bottom, app, accuracy: 0.5, "app \(app) after removal")
        }
    }

    // [EN] The default footer loads by itself: under a bar it waits for the end of the list.
    // [CN] 默认刷新尾自动加载：标签栏上方时，到列表末尾才加载。
    func testTheAutoFooterLoadsAtTheEndUnderATabBar() {
        var loads = 0
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: { loads += 1 })
        let (table, _) = makeTable(footer: footer, tabBar: true, toEnd: false)
        XCTAssertTrue(footer.isAutomaticallyRefresh)
        let end = table.contentSize.height - table.bounds.height + table.adjustedContentInset.bottom
        table.setContentOffset(CGPoint(x: 0, y: end - 200), animated: false)
        table.setContentOffset(CGPoint(x: 0, y: end - 100), animated: false)
        spin()
        XCTAssertEqual(loads, 0, "not before the end")
        scrollToEnd(table)
        XCTAssertEqual(loads, 1, "at the end")
    }

    // [EN] Header auto-hide under a tab bar hides the retracted header and leaves the footer's area as it is.
    // [CN] 标签栏下刷新头自动隐藏：收回的刷新头被隐藏，刷新尾区域不变。
    func testHeaderAutoHideUnderATabBar() {
        for (back, never) in [(false, false), (false, true), (true, false), (true, true)] {
            for (translucent, autoHide) in [(true, true), (true, false), (false, true), (false, false)] {
                let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
                    : CYLRefreshAutoNormalFooter(refreshingBlock: {})
                (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
                let name = "back \(back), never \(never), translucent \(translucent), header auto-hide \(autoHide)"
                let (table, tabs) = makeTable(footer: footer, tabBar: true, translucent: translucent, toEnd: false)
                if never { table.contentInsetAdjustmentBehavior = .never }
                let header = CYLRefreshNormalHeader(refreshingBlock: {})
                table.cylHeader = header
                table.cylAutoHideRefreshHeader = autoHide
                table.setContentOffset(CGPoint(x: 0, y: -table.adjustedContentInset.top), animated: false)
                spin()
                XCTAssertEqual(header.layer.mask != nil, autoHide,
                    "\(name): header hidden exactly when auto-hide is on")
                scrollToEnd(table)
                assertFooterInTheBarArea(table, tabs, name)
                window?.isHidden = true
            }
        }
    }

    // [EN] A little spacing of the app's own does not bring the footer back above the bar.
    // [CN] 应用自己的少量间距不会让刷新尾回到标签栏上方。
    func testSmallAppSpacingAddsNoFooterHeight() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, tabs) = makeTable(footer: footer, tabBar: true)
        table.contentInset.bottom = 16
        spin()
        scrollToEnd(table)
        XCTAssertEqual(table.contentInset.bottom, 16, accuracy: 0.5, "the footer adds nothing")
        guard let bar = tabs?.tabBar else { window?.isHidden = true; return XCTFail("no tab bar") }
        let barTop = bar.convert(bar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertEqual(lastRow.maxY, barTop - 16, accuracy: 1)
    }

    // [EN] A page pushed on top of one that hides the bar has no bar either: nothing changes there.
    // [CN] 在隐藏标签栏的页面之上 push 的页面同样没有标签栏：行为不变。
    func testAPageAboveOneThatHidesTheBarHasNoBar() {
        let list = UITableViewController(style: .plain)
        list.tableView.dataSource = self
        let navigation = UINavigationController(rootViewController: UIViewController())
        let hiding = UIViewController()
        hiding.hidesBottomBarWhenPushed = true
        navigation.pushViewController(hiding, animated: false)
        navigation.pushViewController(list, animated: false)
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        show(tabs: navigation)
        list.tableView.cylFooter = footer
        spin()
        scrollToEnd(list.tableView)
        XCTAssertEqual(list.tableView.contentInset.bottom, footer.frame.height, accuracy: 0.5)
    }

    // [EN] A list that ends above its own input bar is not under a replaced tab bar.
    // [CN] 止于自身输入栏上方的列表不在自绘标签栏之下。
    func testAListThatEndsAboveAReplacedBarKeepsItsHeight() {
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        table.frame = UIScreen.main.bounds.inset(by: UIEdgeInsets(top: 0, left: 0, bottom: 200, right: 0))
        page.view.addSubview(table)
        let tabs = show(tabs: page)
        tabs.tabBar.isHidden = true
        page.additionalSafeAreaInsets.bottom = 49
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        scrollToEnd(table)
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5)
    }

    // [EN] An input bar of the page's own ends the list exactly where the hidden tab bar starts: there is no tab bar.
    // [CN] 页面自己的输入栏让列表恰好止于隐藏标签栏的起点：此时没有标签栏。
    func testAnInputBarThatEndsTheListAtAHiddenBarsTopIsNotATabBar() throws {
        for never in [false, true] {
            for bySetter in hidingWays {
                let auto = CYLRefreshAutoNormalFooter(refreshingBlock: {})
                auto.isAutomaticallyRefresh = false
                let autoName = "auto, never \(never), setTabBarHidden \(bySetter)"
                let table = try listAboveInputBar(bySetter: bySetter, never: never, footer: auto, autoName)
                scrollToEnd(table)
                XCTAssertEqual(table.contentInset.bottom, auto.frame.height, accuracy: 0.5, autoName)
                XCTAssertLessThanOrEqual(auto.convert(auto.bounds, to: nil).maxY,
                                         table.convert(table.bounds, to: nil).maxY + 1,
                                         "\(autoName): above the input bar")

                let back = CYLRefreshBackNormalFooter(refreshingBlock: {})
                let backName = "back, never \(never), setTabBarHidden \(bySetter)"
                let list = try listAboveInputBar(bySetter: bySetter, never: never, footer: back, backName)
                scrollToEnd(list)
                XCTAssertEqual(list.contentInset.bottom, 0, accuracy: 0.5, "\(backName): at rest")
                back.beginRefreshing()
                for _ in 0..<20 where back.state != .refreshing { spin() }
                spin()
                XCTAssertEqual(list.contentInset.bottom, back.frame.height, accuracy: 0.5, "\(backName): loading")
                back.endRefreshing()
                for _ in 0..<20 where back.state != .idle { spin() }
                spin()
                XCTAssertEqual(list.contentInset.bottom, 0, accuracy: 0.5, "\(backName): loaded")
                window?.isHidden = true
            }
        }
    }

    // [EN] An input bar the page adds with `additionalSafeAreaInsets` under a hidden tab bar is not a drawn tab bar:
    //      the footer keeps its room above it, also with the page inside a navigation controller.
    // [CN] 标签栏隐藏时页面用 `additionalSafeAreaInsets` 加的输入栏不是自绘标签栏：刷新尾仍在其上方占位，页面位于导航控制器内时亦然。
    func testAnInputBarUnderAHiddenTabBarKeepsTheFooterAboveIt() {
        for inNavigation in [false, true] {
            for bySetter in hidingWays {
                for back in [false, true] {
                    assertFooterAboveAnInputBar(inNavigation: inNavigation, bySetter: bySetter, back: back)
                }
            }
        }
    }

    private func assertFooterAboveAnInputBar(inNavigation: Bool, bySetter: Bool, back: Bool) {
        let name = "navigation \(inNavigation), setTabBarHidden \(bySetter), back \(back)"
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        let input = UIView()
        page.view.addSubview(table)
        page.view.addSubview(input)
        table.translatesAutoresizingMaskIntoConstraints = false
        input.translatesAutoresizingMaskIntoConstraints = false
        page.additionalSafeAreaInsets.bottom = 49
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: page.view.topAnchor),
            table.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: page.view.bottomAnchor),
            input.topAnchor.constraint(equalTo: page.view.safeAreaLayoutGuide.bottomAnchor),
            input.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            input.heightAnchor.constraint(equalToConstant: 49)
        ])
        let tabs = show(tabs: inNavigation ? UINavigationController(rootViewController: page) : page)
        hideTabBar(of: tabs, bySetter: bySetter)
        spin()
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        scrollToEnd(table)
        XCTAssertNil(footer.tabBarOverlap(of: table), name)
        if back {
            footer.beginRefreshing()
            for _ in 0..<20 where footer.state != .refreshing { spin() }
            spin()
            spin()
        }
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5, name)
        XCTAssertLessThanOrEqual(footer.convert(footer.bounds, to: nil).maxY,
                                 input.convert(input.bounds, to: nil).minY + 1, "\(name): above the input bar")
        if back { footer.endRefreshing() }
        window?.isHidden = true
    }

    // [EN] The flat style with a view parked below the page (a closed sheet, a toast): it is not an input bar, so the
    //      footer still takes the drawn bar's area.
    // [CN] 扁平样式下有停放在页面下方的视图（未弹出的 sheet、toast）：它不是输入栏，刷新尾仍使用自绘标签栏区域。
    func testAViewParkedBelowThePageIsNotAnInputBar() {
        for bySetter in hidingWays {
            for back in [false, true] {
                assertParkedViewIsNoBar(bySetter: bySetter, back: back)
            }
        }
    }

    private func assertParkedViewIsNoBar(bySetter: Bool, back: Bool) {
        let name = "setTabBarHidden \(bySetter), back \(back)"
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        table.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let tabs = show(tabs: page)
        table.frame = page.view.bounds
        page.view.addSubview(table)
        let parked = UIView(frame: CGRect(x: 0, y: page.view.bounds.height, width: page.view.bounds.width / 2,
                                          height: 200))
        page.view.addSubview(parked)
        hideTabBar(of: tabs, bySetter: bySetter)
        page.additionalSafeAreaInsets.bottom = 49
        spin()
        let footer = restingFooter(back: back, in: table)
        XCTAssertEqual(footer.tabBarOverlap(of: table) ?? -1, table.safeAreaInsets.bottom, accuracy: 0.5, name)
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "\(name): no footer room")
        window?.isHidden = true
    }

    // [EN] The flat style with a navigation tab: the drawn bar is the navigation controller's inset, and the inner
    //      page's input bar (its own inset) or the toolbar is above it: the footer keeps its room above that.
    // [CN] 扁平样式且标签页为导航控制器：自绘栏是导航控制器的 inset，内层页面的输入栏（自身 inset）或工具栏在其上方：
    //      刷新尾仍在它们上方占位。
    func testContentAboveAReplacedBarInANavigationTabKeepsTheFooterAboveIt() {
        for bySetter in hidingWays {
            for toolbar in [false, true] {
                for back in [false, true] {
                    assertFooterAboveContentOnAReplacedBar(bySetter: bySetter, toolbar: toolbar, back: back)
                }
            }
        }
    }

    private func assertFooterAboveContentOnAReplacedBar(bySetter: Bool, toolbar: Bool, back: Bool) {
        let name = "setTabBarHidden \(bySetter), toolbar \(toolbar), back \(back)"
        let input = UIView()
        let (page, table) = listPage(inputBar: toolbar ? nil : input)
        let navigation = UINavigationController(rootViewController: page)
        if toolbar {
            page.toolbarItems = [UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)]
            navigation.isToolbarHidden = false
        }
        let tabs = show(tabs: navigation)
        hideTabBar(of: tabs, bySetter: bySetter)
        navigation.additionalSafeAreaInsets.bottom = 49
        spin()
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        scrollToEnd(table)
        XCTAssertNil(footer.tabBarOverlap(of: table), name)
        if back {
            footer.beginRefreshing()
            for _ in 0..<20 where footer.state != .refreshing { spin() }
            spin()
            spin()
        }
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5, name)
        // [EN] The footer ends at the safe area's end or above, and so above what the page put below it.
        // [CN] 刷新尾止于安全区域下缘或其上方，因而在页面放在其下的内容之上。
        let safeBottom = page.view.convert(page.view.bounds, to: nil).maxY - page.view.safeAreaInsets.bottom
        XCTAssertLessThanOrEqual(footer.convert(footer.bounds, to: nil).maxY, safeBottom + 1, name)
        if !toolbar {
            XCTAssertLessThanOrEqual(footer.convert(footer.bounds, to: nil).maxY,
                                     input.convert(input.bounds, to: nil).minY + 1, "\(name): above the input bar")
        }
        if back { footer.endRefreshing() }
        window?.isHidden = true
    }

    // [EN] A page whose list fills it, with an optional 49 pt input bar made with `additionalSafeAreaInsets`.
    // [CN] 列表铺满页面，可选带一个用 `additionalSafeAreaInsets` 做的 49 pt 输入栏。
    private func listPage(inputBar input: UIView?) -> (UIViewController, UITableView) {
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        table.translatesAutoresizingMaskIntoConstraints = false
        page.view.addSubview(table)
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: page.view.topAnchor),
            table.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: page.view.bottomAnchor)
        ])
        if let input = input {
            page.additionalSafeAreaInsets.bottom = 49
            input.translatesAutoresizingMaskIntoConstraints = false
            page.view.addSubview(input)
            NSLayoutConstraint.activate([
                input.topAnchor.constraint(equalTo: page.view.safeAreaLayoutGuide.bottomAnchor),
                input.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
                input.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
                input.heightAnchor.constraint(equalToConstant: 49)
            ])
        }
        return (page, table)
    }

    // [EN] The flat style: the system bar is hidden, the drawn one is the page's extra safe area. A list that ends at
    //      it behaves as without a bar: the footer is inside the list, above the drawn bar.
    // [CN] 扁平样式：系统标签栏隐藏，自绘栏即页面的额外安全区域。止于其顶部的列表与没有标签栏时一样：刷新尾在列表内、自绘栏上方。
    func testAListThatEndsAtAReplacedBarKeepsItsFooterInView() {
        for bySetter in hidingWays {
            for translucent in [true, false] {
                for back in [false, true] {
                    assertPinnedList(translucent: translucent, back: back, replacedBySetter: bySetter)
                }
            }
        }
    }

    // [EN] The ways to hide the system tab bar here: `isHidden` always (the flat style's way below iOS 18),
    //      `setTabBarHidden` from iOS 18.
    // [CN] 本系统上隐藏系统标签栏的方式：`isHidden` 总是可用（iOS 18 以下扁平样式即用它），iOS 18 起另有 `setTabBarHidden`。
    private var hidingWays: [Bool] {
        if #available(iOS 18.0, *) { return [true, false] }
        return [false]
    }

    private func hideTabBar(of tabs: UITabBarController, bySetter: Bool) {
        if !bySetter {
            tabs.tabBar.isHidden = true
        } else if #available(iOS 18.0, *) {
            tabs.setTabBarHidden(true, animated: false)
        }
    }

    private func showTabBar(of tabs: UITabBarController, bySetter: Bool) {
        if !bySetter {
            tabs.tabBar.isHidden = false
        } else if #available(iOS 18.0, *) {
            tabs.setTabBarHidden(false, animated: false)
        }
    }

    // [EN] The list above a 49 pt input bar, ending at the hidden tab bar's top; the tab bar is hidden by
    //      `setTabBarHidden`, or by `isHidden` with the input bar 34 pt above the screen's bottom.
    // [CN] 位于 49 pt 输入栏上方、止于隐藏标签栏顶部的列表；标签栏由 `setTabBarHidden` 隐藏，或由 `isHidden` 隐藏且输入栏距屏幕底部 34 pt。
    private func listAboveInputBar(bySetter: Bool, never: Bool, footer: CYLRefreshFooter,
                                   _ name: String) throws -> UITableView {
        let page = UIViewController()
        let table = UITableView(frame: .zero, style: .plain)
        table.dataSource = self
        if never { table.contentInsetAdjustmentBehavior = .never }
        let input = UIView()
        page.view.addSubview(table)
        page.view.addSubview(input)
        table.translatesAutoresizingMaskIntoConstraints = false
        input.translatesAutoresizingMaskIntoConstraints = false
        let tabs = show(tabs: page)
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let screen = UIScreen.main.bounds.maxY
        let below = bySetter
            ? input.bottomAnchor.constraint(equalTo: page.view.safeAreaLayoutGuide.bottomAnchor)
            : input.bottomAnchor.constraint(equalTo: page.view.bottomAnchor, constant: barTop + 49 - screen)
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: page.view.topAnchor),
            table.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: input.topAnchor),
            input.leadingAnchor.constraint(equalTo: page.view.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: page.view.trailingAnchor),
            input.heightAnchor.constraint(equalToConstant: 49),
            below
        ])
        hideTabBar(of: tabs, bySetter: bySetter)
        spin()
        table.cylFooter = footer
        spin()
        let hiddenBar = try XCTUnwrap(tabs.tabBar.superview).convert(tabs.tabBar.frame, to: nil)
        // [EN] The coincidence under test. [CN] 本用例要覆盖的重合。
        XCTAssertEqual(table.convert(table.bounds, to: nil).maxY, hiddenBar.minY, accuracy: 0.5, "\(name): setup")
        XCTAssertNil(footer.tabBarOverlap(of: table), name)
        return table
    }

    @discardableResult
    private func show(tabs page: UIViewController) -> UITabBarController {
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        let tabs = UITabBarController()
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        tabs.viewControllers = [page]
        window.rootViewController = tabs
        self.window = window
        window.makeKeyAndVisible()
        spin()
        return tabs
    }

    // [EN] A toolbar or an `additionalSafeAreaInsets` input bar above a visible tab bar is in the safe area: the footer
    //      keeps its height above it, both at rest and while a spring-back footer loads.
    // [CN] 可见标签栏上方的工具栏或 `additionalSafeAreaInsets` 输入栏位于安全区域内：刷新尾静止时与回弹刷新尾加载时都在其上方占自身高度。
    func testAToolbarAboveTheTabBarKeepsTheFooterHeight() {
        for back in [false, true] {
            let page = UITableViewController(style: .plain)
            page.toolbarItems = [UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)]
            let navigation = UINavigationController(rootViewController: page)
            navigation.isToolbarHidden = false
            assertFooterAboveTheSafeArea(page.tableView, of: page, in: navigation, back: back, "toolbar, back \(back)")
        }
    }

    func testAnInputBarAboveAVisibleTabBarKeepsTheFooterHeight() {
        for back in [false, true] {
            let page = UITableViewController(style: .plain)
            page.additionalSafeAreaInsets.bottom = 49
            assertFooterAboveTheSafeArea(page.tableView, of: page, in: page, back: back, "input bar, back \(back)")
        }
    }

    private func assertFooterAboveTheSafeArea(_ table: UITableView, of page: UIViewController,
                                              in root: UIViewController, back: Bool, _ name: String,
                                              file: StaticString = #filePath, line: UInt = #line) {
        table.dataSource = self
        table.rowHeight = 50
        table.estimatedRowHeight = 0
        let tabs = show(tabs: root)
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        table.cylFooter = footer
        spin()
        scrollToEnd(table)
        if back {
            footer.beginRefreshing()
            for _ in 0..<20 where footer.state != .refreshing { spin() }
            XCTAssertEqual(footer.state, .refreshing, name, file: file, line: line)
            // [EN] Let the loading animation finish. [CN] 等加载动画结束。
            for _ in 0..<5 { spin() }
        }
        let safeBottom = page.view.convert(page.view.bounds, to: nil).maxY - page.view.safeAreaInsets.bottom
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        XCTAssertLessThan(safeBottom, barTop - 0.5, "\(name): something sits above the bar", file: file, line: line)
        let frame = footer.convert(footer.bounds, to: nil)
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertEqual(frame.maxY, safeBottom, accuracy: 1, "\(name): the footer ends at the safe area's edge",
                       file: file, line: line)
        XCTAssertEqual(lastRow.maxY, frame.minY, accuracy: 1, "\(name): the footer follows the last row", file: file,
                       line: line)
        if back { footer.endRefreshing() }
    }

    // [EN] A spring-back footer stays in the bar's area while it loads, and leaves no inset behind.
    // [CN] 回弹刷新尾加载时仍在标签栏区域内，结束后不残留 inset。
    func testASpringBackFooterLoadsInTheBarArea() {
        for translucent in [true, false] {
            let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
            let (table, tabs) = makeTable(footer: footer, tabBar: true, translucent: translucent)
            footer.beginRefreshing()
            spin()
            spin()
            spin()
            XCTAssertTrue(footer.isRefreshing)
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "translucent \(translucent): nothing added")
            assertFooterInTheBarArea(table, tabs, "loading, translucent \(translucent)")
            footer.endRefreshing()
            spin()
            spin()
            spin()
            XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5, "translucent \(translucent): after loading")
        }
    }

    func testWithoutATabBarASpringBackFooterStillAddsItsHeightWhileLoading() {
        let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        let (table, _) = makeTable(footer: footer, tabBar: false)
        footer.beginRefreshing()
        spin()
        spin()
        spin()
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5)
    }

    func testWithoutATabBarTheAutoFooterStillAddsItsHeight() {
        let footer = CYLRefreshAutoNormalFooter(refreshingBlock: {})
        footer.isAutomaticallyRefresh = false
        let (table, _) = makeTable(footer: footer, tabBar: false)
        XCTAssertEqual(table.contentInset.bottom, footer.frame.height, accuracy: 0.5)
        table.cylFooter = nil
        XCTAssertEqual(table.contentInset.bottom, 0, accuracy: 0.5)
    }
}

extension CYLRefreshTabBarAreaTests: UICollectionViewDataSource {
    // [EN] With inset adjustment off a hidden footer still keeps the last row above the bar, also after app writes made
    //      while it is hidden. The inset is checked at rest, before any scroll.
    // [CN] 关闭 inset 调整时，隐藏的刷新尾仍让最后一行停在标签栏上方，隐藏期间应用写入 inset 后也是如此。在任何滚动之前检查静止时的 inset。
    func testAHiddenFooterKeepsTheBarReservedWithoutInsetAdjustment() {
        for back in [false, true] {
            for translucent in [true, false] {
                for hideFirst in [false, true] { assertHiddenWithoutAdjustment(back, translucent, hideFirst) }
            }
        }
    }

    private func assertHiddenWithoutAdjustment(_ back: Bool, _ translucent: Bool, _ hideFirst: Bool) {
        let name = "back \(back), translucent \(translucent), hidden first \(hideFirst)"
        let footer = restingFooterView(back: back)
        let (table, tabs) = makeTable(footer: footer, tabBar: true, translucent: translucent, toEnd: false)
        if hideFirst { footer.isHidden = true }
        table.contentInsetAdjustmentBehavior = .never
        // [EN] The write tells the footer to check again, hidden or not. [CN] 这次写入让刷新尾重新检查，无论是否隐藏。
        table.contentInset.bottom = 0
        spin()
        guard let bar = tabs?.tabBar else { return XCTFail(name) }
        let barTop = bar.convert(bar.bounds, to: nil).minY
        let covered = max(0, table.convert(table.bounds, to: nil).maxY - barTop)
        if translucent { XCTAssertGreaterThan(covered, 0, name) }
        footer.isHidden = true
        spin()
        XCTAssertEqual(table.contentInset.bottom, covered, accuracy: 0.5, "\(name): hidden")
        for (write, expected) in [(CGFloat(0), covered), (300, 300), (0, covered)] {
            table.contentInset.bottom = write
            spin()
            XCTAssertEqual(table.contentInset.bottom, expected, accuracy: 0.5, "\(name): app writes \(write)")
        }
        table.contentInset.bottom -= 10
        spin()
        XCTAssertEqual(table.contentInset.bottom, covered, accuracy: 0.5, "\(name): app takes 10 away")
        scrollToEnd(table)
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop + 1, "\(name): the last row is above the bar")
    }

    // [EN] Turning inset adjustment off after the footer is hidden, with no inset write: the next scroll reserves
    //      the bar.
    // [CN] 刷新尾隐藏之后才关闭 inset 调整且没有写入 inset：下一次滚动时保留标签栏区域。
    func testAFooterHiddenBeforeAdjustmentIsTurnedOffReservesTheBar() {
        for back in [false, true] {
            let footer = restingFooterView(back: back)
            let (table, tabs) = makeTable(footer: footer, tabBar: true, toEnd: false)
            footer.isHidden = true
            spin()
            table.contentInsetAdjustmentBehavior = .never
            spin()
            scrollToEnd(table)
            guard let bar = tabs?.tabBar else { return XCTFail("back \(back)") }
            let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
            XCTAssertLessThanOrEqual(lastRow.maxY, bar.convert(bar.bounds, to: nil).minY + 1, "back \(back)")
        }
    }

    private func restingFooterView(back: Bool) -> CYLRefreshFooter {
        let footer: CYLRefreshFooter = back ? CYLRefreshBackNormalFooter(refreshingBlock: {})
            : CYLRefreshAutoNormalFooter(refreshingBlock: {})
        (footer as? CYLRefreshAutoFooter)?.isAutomaticallyRefresh = false
        return footer
    }

    // [EN] A bar drawn on the tab controller's view, with the system bar hidden and no `additionalSafeAreaInsets`.
    // [CN] 绘制在标签控制器视图上的标签栏：系统标签栏隐藏，且没有 `additionalSafeAreaInsets`。
    func testACustomBarWithoutAdditionalSafeAreaInsetsIsTheFooterArea() {
        for back in [false, true] {
            for never in [false, true] {
                for hidden in [false, true] { assertCustomBar(back: back, never: never, hidden: hidden) }
            }
        }
    }

    private func assertCustomBar(back: Bool, never: Bool, hidden: Bool) {
        let name = "back \(back), never \(never), hidden \(hidden)"
        let footer = restingFooterView(back: back)
        let (table, tabs) = makeTable(footer: footer, tabBar: true, toEnd: false)
        guard let tabs = tabs, let view = tabs.view else { return XCTFail(name) }
        if never { table.contentInsetAdjustmentBehavior = .never }
        tabs.tabBar.isHidden = true
        let custom = UIView(frame: CGRect(x: 0, y: view.bounds.maxY - 90, width: view.bounds.width, height: 90))
        view.addSubview(custom)
        footer.isHidden = hidden
        table.setNeedsLayout()
        footer.setNeedsLayout()
        spin()
        scrollToEnd(table)
        let barTop = custom.convert(custom.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        XCTAssertEqual(lastRow.maxY, barTop, accuracy: 1, "\(name): the last row ends at the custom bar's top")
    }

    // [EN] A narrow view (a raised button) or one parked below the screen is not a bar.
    // [CN] 窄视图（凸起按钮）或停放在屏幕下方的视图不是标签栏。
    func testANarrowOrParkedViewOnTheTabControllerIsNotABar() {
        for back in [false, true] {
            for parked in [false, true] {
                let footer = restingFooterView(back: back)
                let (table, tabs) = makeTable(footer: footer, tabBar: true, toEnd: false)
                guard let tabs = tabs, let view = tabs.view else { return XCTFail("back \(back)") }
                tabs.tabBar.isHidden = true
                let width = parked ? view.bounds.width : 80
                view.addSubview(UIView(frame: CGRect(x: 0, y: view.bounds.maxY - (parked ? 0 : 90),
                                                     width: width, height: 90)))
                table.setNeedsLayout()
                footer.setNeedsLayout()
                spin()
                scrollToEnd(table)
                XCTAssertEqual(table.contentInset.bottom, back ? 0 : footer.frame.height, accuracy: 0.5,
                               "back \(back), parked \(parked)")
            }
        }
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 40 }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "item", for: indexPath)
    }
}
