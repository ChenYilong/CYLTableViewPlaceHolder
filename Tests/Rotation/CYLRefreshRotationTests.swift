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
            let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
            let page = UITableViewController(style: .plain)
            page.tableView.dataSource = self
            page.tableView.rowHeight = 50
            page.tableView.estimatedRowHeight = 0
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
            assertArea(page.tableView, tabs, "back \(back), portrait")
            for (orientation, landscape) in [(UIInterfaceOrientationMask.landscapeRight, true), (.portrait, false)] {
                scene.requestGeometryUpdate(.iOS(interfaceOrientations: orientation)) { XCTFail("rotation refused: \($0)") }
                for _ in 0..<50 where (window.bounds.width > window.bounds.height) != landscape { spin() }
                XCTAssertEqual(window.bounds.width > window.bounds.height, landscape, "the window rotated")
                // [EN] The bar and the safe area settle after the bounds, when the rotation animation ends.
                // [CN] 标签栏与安全区域在旋转动画结束时才稳定，晚于窗口尺寸。
                for _ in 0..<10 { spin() }
                assertArea(page.tableView, tabs, "back \(back), landscape \(landscape)")
            }
        }
    }

    private func assertArea(_ table: UITableView, _ tabs: UITabBarController, _ name: String,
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
        // [EN] After rotating back, iOS 26 can report a bottom safe area shorter than the bar (65 for 83). The automatic footer
        //      adds the difference; the spring-back footer adds nothing at rest, so the list ends that much under the bar.
        // [CN] 转回竖屏后，iOS 26 报告的底部安全区域可能小于标签栏（83 报成 65）。自动刷新尾补上差值；回弹刷新尾静止时不加，
        //      列表末尾就低于标签栏顶这么多。
        let short = max(0, tabs.tabBar.frame.height - table.safeAreaInsets.bottom)
        let back = footer is CYLRefreshBackFooter
        let end = barTop + (back ? short : 0)
        XCTAssertEqual(table.contentInset.bottom, back ? 0 : short, accuracy: 0.5, "\(name): the footer's part",
                       file: file, line: line)
        XCTAssertEqual(lastRow.maxY, end, accuracy: 1, "\(name): the last row's end", file: file, line: line)
        XCTAssertEqual(footer.convert(footer.bounds, to: nil).minY, end, accuracy: 1,
                       "\(name): the footer follows the last row", file: file, line: line)
    }
}
