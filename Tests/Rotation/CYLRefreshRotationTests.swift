import UIKit
import XCTest

// [EN] A real orientation change of the window scene, so it needs the host app (Tests/run-tests.rb, PlaceholderRotationTests).
// [CN] 对窗口场景做真正的方向切换，因此需要宿主应用（Tests/run-tests.rb 的 PlaceholderRotationTests）。
final class CYLRefreshRotationTests: XCTestCase, UITableViewDataSource {
    private var window: UIWindow?

    override func tearDown() {
        if #available(iOS 16.0, *) { window?.windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait)) }
        spin()
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 40 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.dequeueReusableCell(withIdentifier: "cell") ?? UITableViewCell(style: .default, reuseIdentifier: "cell")
    }

    private func spin() { RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2)) }

    func testTheFooterAreaFollowsARealRotation() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("requestGeometryUpdate needs iOS 16") }
        for back in [false, true] {
            for never in [false, true] {
                try rotate(back: back, never: never)
            }
        }
    }

    @available(iOS 16.0, *)
    private func rotate(back: Bool, never: Bool) throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let page = UITableViewController(style: .plain)
        page.tableView.dataSource = self
        page.tableView.rowHeight = 50
        page.tableView.estimatedRowHeight = 0
        if never { page.tableView.contentInsetAdjustmentBehavior = .never }
        page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
        let tabs = UITabBarController()
        tabs.viewControllers = [page]
        tabs.tabBar.isTranslucent = true
        let footer: CYLRefreshFooter
        if back {
            footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        } else {
            let auto = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            auto.isAutomaticallyRefresh = false
            footer = auto
        }
        self.window?.isHidden = true
        let window = UIWindow(windowScene: scene)
        window.rootViewController = tabs
        self.window = window
        page.tableView.cylFooter = footer
        window.makeKeyAndVisible()
        spin()
        let table: UITableView = page.tableView
        let name = "back \(back), never \(never)"
        rotateScene(scene, window, landscape: false)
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
                            file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<2 {
            let end = table.contentSize.height - table.bounds.height + table.adjustedContentInset.bottom
            table.setContentOffset(CGPoint(x: 0, y: end - 10), animated: false)
            table.setContentOffset(CGPoint(x: 0, y: end), animated: false)
            spin()
        }
        guard let footer = table.cylFooter else { return XCTFail(name, file: file, line: line) }
        let barTop = tabs.tabBar.convert(tabs.tabBar.bounds, to: nil).minY
        let lastRow = table.convert(table.rectForRow(at: IndexPath(row: 39, section: 0)), to: nil)
        // [EN] The footer's part is what the bar covers and the safe area does not: all of it under `.never`, else the
        //      shortfall iOS 26 can report after rotating back (65 for an 83 pt bar).
        // [CN] 刷新尾的部分 = 标签栏盖住而安全区域没有覆盖的高度：`.never` 下是全部，否则是 iOS 26 转回竖屏后可能少报的部分
        //      （83 报成 65）。
        let part = max(0, tabs.tabBar.frame.height - (never ? 0 : table.safeAreaInsets.bottom))
        print("ROTATION \(name): bar=\(tabs.tabBar.frame.height) safe=\(table.safeAreaInsets.bottom) "
              + "inset=\(table.contentInset.bottom) row=\(lastRow.maxY) barTop=\(barTop)")
        XCTAssertEqual(table.contentInset.bottom, part, accuracy: 0.5, "\(name): the footer's part", file: file, line: line)
        XCTAssertLessThanOrEqual(lastRow.maxY, barTop + 1, "\(name): the last row clears the bar", file: file, line: line)
        // [EN] iOS can also report a safe area taller than the bar (83 for 64, landscape a second time): the list then ends
        //      that much above the bar.
        // [CN] iOS 也可能报告比标签栏高的安全区域（再次横屏时 64 报成 83）：列表末尾就高出标签栏这么多。
        let excess = never ? 0 : max(0, table.safeAreaInsets.bottom - tabs.tabBar.frame.height)
        XCTAssertEqual(lastRow.maxY, barTop - excess, accuracy: 1, "\(name): no gap above the bar", file: file, line: line)
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, lastRow.maxY, accuracy: 1,
                       "\(name): the footer follows the last row", file: file, line: line)
    }
}
