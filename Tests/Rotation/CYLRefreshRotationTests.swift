import UIKit
import XCTest

// [EN] A real orientation change of the window scene, so it needs the host app (Tests/run-tests.rb,
//      PlaceholderRotationTests).
// [CN] 对窗口场景做真正的方向切换，因此需要宿主应用（Tests/run-tests.rb 的 PlaceholderRotationTests）。
// swiftlint:disable:next type_body_length - one hosted class for every rotation case
final class CYLRefreshRotationTests: XCTestCase, UITableViewDataSource {
    private var window: UIWindow?

    override func tearDown() {
        if #available(iOS 16.0, *) {
            window?.windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
        }
        spin()
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 40 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.dequeueReusableCell(withIdentifier: "cell") ?? UITableViewCell(style: .default,
            reuseIdentifier: "cell")
    }

    private func spin() { RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2)) }

    // [EN] The bar the case runs under. [CN] 用例所在的标签栏。
    private enum Bar { case translucent, opaque, replaced }

    func testTheFooterAreaFollowsARealRotation() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for back in [false, true] {
            for never in [false, true] {
                try rotate(back: back, never: never)
            }
        }
    }

    func testTheFooterAreaFollowsARotationUnderAnOpaqueBar() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for back in [false, true] {
            for never in [false, true] {
                try rotateOnce(back: back, never: never, bar: .opaque)
            }
        }
    }

    func testTheFooterAreaFollowsARotationUnderAReplacedBar() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for back in [false, true] {
            for never in [false, true] {
                try rotateOnce(back: back, never: never, bar: .replaced)
            }
        }
    }

    func testAnAutoHiddenFooterStaysInTheBarAreaAfterARotation() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for back in [false, true] {
            for never in [false, true] {
                try rotateOnce(back: back, never: never, bar: .translucent, autoHide: true)
            }
        }
    }

    // [EN] A rotation while the timed "no more data" hold runs, and after it ends. [CN] 定时的“无更多数据”保持期间旋转，以及结束后。
    func testATimedNoMoreDataHoldFollowsARotation() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for never in [false, true] {
            let footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
            footer.noMoreDataDisplayDuration = 40
            let (scene, window, table, tabs) = try show(footer, never: never, bar: .translucent)
            let name = "timed hold, never \(never)"
            rotateScene(scene, window, landscape: true)
            load(footer)
            footer.endRefreshingWithNoMoreData()
            for _ in 0..<20 where footer.state != .noMoreData { spin() }
            let held = Date()
            rotateScene(scene, window, landscape: false)
            XCTAssertLessThan(Date().timeIntervalSince(held), 40, "\(name): still held")
            assertArea(table, tabs, never, "\(name), rotated while held")
            // [EN] The app writes 0 during the hold, with the short safe area where the system reports one (iPhone
            //      Air).
            // [CN] 保持期间应用写入 0，系统报告较小安全区域时（iPhone Air）同样成立。
            table.contentInset.bottom = 0
            spin()
            assertArea(table, tabs, never, "\(name), app wrote 0 while held")
            RunLoop.current.run(until: held.addingTimeInterval(42))
            for _ in 0..<5 { spin() }
            assertArea(table, tabs, never, "\(name), after the hold")
        }
    }

    @available(iOS 16.0, *)
    private func rotateOnce(back: Bool, never: Bool, bar: Bar, autoHide: Bool = false) throws {
        let footer: CYLRefreshFooter
        if back {
            footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        } else {
            let auto = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            auto.isAutomaticallyRefresh = false
            footer = auto
        }
        let (scene, window, table, tabs) = try show(footer, never: never, bar: bar, autoHide: autoHide)
        let name = "\(bar), auto-hide \(autoHide), back \(back), never \(never)"
        assertArea(table, tabs, never, "\(name), portrait")
        rotateScene(scene, window, landscape: true)
        assertArea(table, tabs, never, "\(name), landscape")
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated back")
        XCTAssertEqual(footer.layer.mask != nil, autoHide, "\(name): hidden exactly when auto-hide is on")
        load(footer)
        assertArea(table, tabs, never, "\(name), loading")
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded")

        rotateScene(scene, window, landscape: true)
        load(footer)
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated while loading")
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded after the rotation")

        guard let spring = footer as? CYLRefreshBackFooter else { return }
        spring.followsContentWhenNoMoreData = true
        rotateScene(scene, window, landscape: true)
        load(footer)
        footer.endRefreshingWithNoMoreData()
        for _ in 0..<20 where footer.state != .noMoreData { spin() }
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated while held")
        footer.resetNoMoreData()
        for _ in 0..<5 { spin() }
        assertArea(table, tabs, never, "\(name), after the hold")
    }

    @available(iOS 16.0, *)
    private func show(_ footer: CYLRefreshFooter, never: Bool, bar: Bar, autoHide: Bool = false) throws
        // swiftlint:disable:next large_tuple - the four objects of one hosted screen
        -> (UIWindowScene, UIWindow, UITableView, UITabBarController) {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        if never { page.tableView.contentInsetAdjustmentBehavior = .never }
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        let tabs = UITabBarController()
        tabs.viewControllers = [page]
        tabs.tabBar.isTranslucent = bar != .opaque
        if bar == .replaced {
            tabs.tabBar.isHidden = true
            page.additionalSafeAreaInsets.bottom = 49
        }
        self.window?.isHidden = true
        let window = UIWindow(windowScene: scene)
        window.rootViewController = tabs
        self.window = window
        page.tableView.cylFooter = footer
        page.tableView.cylAutoHideRefreshFooter = autoHide
        window.makeKeyAndVisible()
        spin()
        rotateScene(scene, window, landscape: false)
        return (scene, window, page.tableView, tabs)
    }

    @available(iOS 16.0, *)
    // swiftlint:disable:next function_body_length - one ordered rotation sequence
    private func rotate(back: Bool, never: Bool) throws {
        let footer: CYLRefreshFooter
        if back {
            footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        } else {
            let auto = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            auto.isAutomaticallyRefresh = false
            footer = auto
        }
        let (scene, window, table, tabs) = try show(footer, never: never, bar: .translucent)
        let name = "back \(back), never \(never)"
        assertArea(table, tabs, never, "\(name), portrait")
        rotateScene(scene, window, landscape: true)
        assertArea(table, tabs, never, "\(name), landscape")
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated back")

        // [EN] A load started after the rotation. [CN] 旋转之后开始的加载。
        load(footer)
        assertArea(table, tabs, never, "\(name), loading after rotation")
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded after rotation")

        // [EN] A rotation while the load runs. [CN] 加载过程中旋转。
        rotateScene(scene, window, landscape: true)
        load(footer)
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated while loading")
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded after rotating while loading")

        // [EN] Several rotations during one load: the inset does not grow. [CN] 一次加载中多次旋转：inset 不累加。
        load(footer)
        for _ in 0..<3 {
            rotateScene(scene, window, landscape: true)
            assertArea(table, tabs, never, "\(name), loading, landscape again")
            rotateScene(scene, window, landscape: false)
            assertArea(table, tabs, never, "\(name), loading, portrait again")
        }
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded after several rotations")

        // [EN] A relative write and its undo around a rotation during a load. [CN] 加载中增量写入、旋转、再撤销。
        load(footer)
        table.contentInset.bottom += 300
        spin()
        rotateScene(scene, window, landscape: true)
        rotateScene(scene, window, landscape: false)
        table.contentInset.bottom -= 300
        spin()
        // [EN] Under `.never` the automatic footer keeps its own height above the bar here: the app wrote while the
        //      footer held its part. [CN] `.never` 下自动刷新尾此时在标签栏之上多留自身高度：应用在刷新尾持有自身部分时写入过。
        let kept = never && !back ? footer.frame.height : 0
        assertArea(table, tabs, never, "\(name), loading, after a write and its undo", kept: kept)
        finish(footer)
        assertArea(table, tabs, never, "\(name), loaded after a write and its undo", kept: kept)

        // [EN] The app writes an inset during a load: it survives the rotation and the end of the load.
        // [CN] 应用在加载中写入 inset：旋转和加载结束后仍保留。
        guard let spring = footer as? CYLRefreshBackFooter else { return }
        rotateScene(scene, window, landscape: true)
        load(footer)
        table.contentInset.bottom = 200
        rotateScene(scene, window, landscape: false)
        XCTAssertEqual(table.contentInset.bottom, 200, accuracy: 0.5, "\(name): the app's value while loading")
        finish(footer)
        XCTAssertEqual(table.contentInset.bottom, 200, accuracy: 0.5, "\(name): the app's value after loading")

        // [EN] A rotation while "no more data" is held. [CN] “无更多数据”保持期间旋转。
        table.contentInset.bottom = 0
        spring.followsContentWhenNoMoreData = true
        spin()
        rotateScene(scene, window, landscape: true)
        load(footer)
        footer.endRefreshingWithNoMoreData()
        for _ in 0..<20 where footer.state != .noMoreData { spin() }
        rotateScene(scene, window, landscape: false)
        assertArea(table, tabs, never, "\(name), rotated while held")
        footer.resetNoMoreData()
        for _ in 0..<5 { spin() }
        assertArea(table, tabs, never, "\(name), after the hold")
    }

    @available(iOS 16.0, *)
    private func rotateScene(_ scene: UIWindowScene, _ window: UIWindow, landscape: Bool) {
        if (window.bounds.width > window.bounds.height) != landscape {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: landscape ? .landscapeRight : .portrait)) {
                XCTFail("rotation refused: \($0)")
            }
        }
        for _ in 0..<50 where (window.bounds.width > window.bounds.height) != landscape { spin() }
        XCTAssertEqual(window.bounds.width > window.bounds.height, landscape, "the window rotated")
        // [EN] The bar and the safe area settle after the bounds, when the rotation animation ends.
        // [CN] 标签栏与安全区域在旋转动画结束时才稳定，晚于窗口尺寸。
        for _ in 0..<10 { spin() }
    }

    private func load(_ footer: CYLRefreshFooter) {
        footer.beginRefreshing()
        for _ in 0..<20 where footer.state != .refreshing { spin() }
        for _ in 0..<5 { spin() }
        XCTAssertEqual(footer.state, .refreshing)
    }

    private func finish(_ footer: CYLRefreshFooter) {
        footer.endRefreshing()
        for _ in 0..<20 where footer.state != .idle { spin() }
        for _ in 0..<5 { spin() }
        XCTAssertEqual(footer.state, .idle)
    }

    private func assertArea(_ table: UITableView, _ tabs: UITabBarController, _ never: Bool, _ name: String,
                            kept: CGFloat = 0, file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<2 {
            let end = table.contentSize.height - table.bounds.height + table.adjustedContentInset.bottom
            table.setContentOffset(CGPoint(x: 0, y: end - 10), animated: false)
            table.setContentOffset(CGPoint(x: 0, y: end), animated: false)
            spin()
        }
        guard let footer = table.cylFooter else { return XCTFail(name, file: file, line: line) }
        guard let page = tabs.selectedViewController, let window = table.window else {
            return XCTFail(name, file: file, line: line)
        }
        // [EN] A replaced bar is where the page's safe area starts. [CN] 自绘标签栏的位置即页面安全区域的起点。
        let barTop = tabs.tabBar.isHidden ? window.bounds.maxY - page.view.safeAreaInsets.bottom
            : tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        // [EN] The footer's part is what the bar covers and the safe area does not: all of it under `.never`, else the
        //      shortfall iOS 26 can report after rotating back (65 for an 83 pt bar).
        // [CN] 刷新尾的部分 = 标签栏盖住而安全区域没有覆盖的高度：`.never` 下是全部，否则是 iOS 26 转回竖屏后可能少报的部分
        //      （83 报成 65）。
        let covered = max(0, table.convert(table.bounds, to: nil).maxY - barTop)
        let part = max(0, covered - (never ? 0 : table.safeAreaInsets.bottom))
        let state =
            "\(name): covered \(covered), safe \(table.safeAreaInsets.bottom), inset \(table.contentInset.bottom), "
            + "row end \(lastRow.maxY), bar top \(barTop)"
        XCTAssertEqual(table.contentInset.bottom, part + kept, accuracy: 0.5, "\(state): the footer's part", file: file,
            line: line)
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop + 1, "\(state): the last row clears the bar", file: file,
            line: line)
        // [EN] The one gap left: in landscape UIKit can keep the portrait safe area (83 under a 64 pt bar). The footer
        //      adds
        //      nothing then and the row ends 19 above the bar; subtracting from the system's safe area is not the
        //      footer's.
        // [CN] 仅剩的空隙：横屏时 UIKit 可能保留竖屏安全区域（64 pt 标签栏下仍为 83）。此时刷新尾不占 inset，末行高出标签栏 19；
        //      刷新尾不从系统安全区域中扣减。
        let excess = never ? 0 : max(0, table.safeAreaInsets.bottom - covered)
        XCTAssertLessThanOrEqual(excess, 19, "\(state): the system's extra safe area", file: file, line: line)
        XCTAssertEqual(barTop - lastRow.maxY, excess + kept, accuracy: 1, "\(state): no gap of the footer's own",
            file: file, line: line)
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, lastRow.maxY, accuracy: 1,
                       "\(state): the footer follows the last row", file: file, line: line)
    }
}
