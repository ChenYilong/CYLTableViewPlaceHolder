import UIKit
import XCTest

// [EN] Who owns the bottom inset, one row per cell: inset adjustment × bar × when the app writes × value × footer.
//      Only public API, so the same file runs on master for the baseline.
// [CN] 底部 inset 归属表，一格一行：inset 调整方式 × 标签栏 × 应用写入时机 × 写入值 × 刷新尾。只用公开 API，master 上也能跑。
final class CYLRefreshFooterInsetTableTests: XCTestCase, UITableViewDataSource {
    private enum Bar: String, CaseIterable { case none, translucent, opaque }
    private enum When: String, CaseIterable { case beforeFooter, beforeWindow, inWindow }
    private enum Write {
        case set(CGFloat), add(CGFloat)
        static let all: [Write] = [.set(16), .set(49), .set(83), .set(127), .set(300), .add(20), .add(-10)]
        var name: String {
            switch self {
            case .set(let value): return "=\(Int(value))"
            case .add(let value): return "+=\(Int(value))"
            }
        }
        func apply(to table: UITableView) {
            switch self {
            case .set(let value): table.contentInset.bottom = value
            case .add(let value): table.contentInset.bottom += value
            }
        }
    }

    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 40 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.dequeueReusableCell(withIdentifier: "cell") ?? UITableViewCell(style: .default,
            reuseIdentifier: "cell")
    }

    private func spin() { RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05)) }

    func testAutomaticFooterInsetTable() { run(back: false) }

    func testSpringBackFooterInsetTable() { run(back: true) }

    private func run(back: Bool) {
        for never in [false, true] {
            for bar in Bar.allCases {
                for when in When.allCases {
                    for write in Write.all {
                        cell(back: back, never: never, bar: bar, when: when, write: write)
                    }
                }
            }
        }
    }

    // swiftlint:disable:next cyclomatic_complexity function_body_length - one cell of the ownership table
    private func cell(back: Bool, never: Bool, bar: Bar, when: When, write: Write) {
        let page = UITableViewController(style: .plain)
        let table: UITableView = page.tableView
        table.dataSource = self
        table.rowHeight = 50
        table.estimatedRowHeight = 0
        if never { table.contentInsetAdjustmentBehavior = .never }
        self.window?.isHidden = true
        let window = UIWindow(frame: UIScreen.main.bounds)
        var tabs: UITabBarController?
        if bar == .none {
            window.rootViewController = page
        } else {
            let controller = UITabBarController()
            page.tabBarItem = UITabBarItem(title: "a", image: nil, tag: 0)
            controller.viewControllers = [page]
            controller.tabBar.isTranslucent = bar == .translucent
            window.rootViewController = controller
            tabs = controller
        }
        self.window = window
        let footer: CYLRefreshFooter
        if back {
            footer = CYLRefreshBackNormalFooter(refreshingBlock: {})
        } else {
            let auto = CYLRefreshAutoNormalFooter(refreshingBlock: {})
            auto.isAutomaticallyRefresh = false
            footer = auto
        }

        var written: CGFloat = 0
        if when == .beforeFooter { write.apply(to: table) }
        table.cylFooter = footer
        if when == .beforeWindow {
            XCTAssertNil(table.window)
            write.apply(to: table)
        }
        window.makeKeyAndVisible()
        spin()
        if when == .inWindow {
            // [EN] The footer's part before the write comes from the rules, not from the inset, so a wrong part fails
            //      here
            //      and cannot leak into the expected value of a relative write.
            // [CN] 写入前刷新尾的部分按规则推算，不读取 inset：部分算错时在此失败，也不会进入增量写入的期望值。
            let barPart: CGFloat = never && bar == .translucent ? (tabs?.tabBar.frame.height ?? 0) : 0
            let part: CGFloat = bar == .none ? (back ? 0 : 44) : barPart
            XCTAssertEqual(table.contentInset.bottom, part, accuracy: 0.5,
                "back=\(back) never=\(never) bar=\(bar): part")
            switch write {
            case .set(let value): written = value
            case .add(let value): written = part + value
            }
            write.apply(to: table)
            spin()
        }
        table.setContentOffset(CGPoint(x: 0,
            y: table.contentSize.height - table.bounds.height + table.adjustedContentInset.bottom - 10),
                               animated: false)
        spin()
        let shown = table.contentInset.bottom
        table.cylFooter = nil
        let removed = table.contentInset.bottom

        let overlap: CGFloat = bar == .translucent ? (tabs?.tabBar.frame.height ?? 0) : 0
        let own: CGFloat
        switch write {
        case .set(let value), .add(let value): own = when == .inWindow ? written : value
        }
        let height: CGFloat = 44
        var expected: (shown: CGFloat, removed: CGFloat)
        if bar == .none {
            if back {
                expected = (own, own)
            } else if when == .inWindow {
                // [EN] No bar: a write in the window replaces the footer's room, as on master (documented limit).
                // [CN] 无标签栏：窗口内写入替换掉刷新尾的空间，与 master 相同（已记录的限制）。
                expected = (own, own < height ? own : own - height)
            } else {
                expected = (own + height, own)
            }
        } else if never {
            // [EN] An app inset already there when the automatic footer is set, at least as tall as the footer and
            //      above the bar (keyboard), gets the footer's room on top. [CN] 设置自动刷新尾前已存在、不小于刷新尾高度且高出
            //      标签栏的应用 inset（键盘）之上另留刷新尾高度。
            let above = !back && when == .beforeFooter && own >= height && own > overlap
            expected = (above ? own + height : max(own, overlap), own)
            // [EN] Limit: a write equal to the bar height over the footer's own reservation cannot be told from it.
            // [CN] 限制：覆盖刷新尾预留值且等于标签栏高度的写入无法与之区分。
            if when == .inWindow, bar == .translucent, abs(own - overlap) < 0.5 { expected.removed = 0 }
        } else if back {
            expected = (own, own)
        } else {
            expected = (own >= height ? own + height : max(own, 0), own)
        }

        let name = "adj=\(never ? "never" : "default") bar=\(bar.rawValue) when=\(when.rawValue) write=\(write.name) "
            + "footer=\(back ? "back" : "auto")"
        print("CELL \(name) shown=\(Int(shown.rounded())) removed=\(Int(removed.rounded()))")
        XCTAssertEqual(shown, expected.shown, accuracy: 0.5, "\(name): shown")
        XCTAssertEqual(removed, expected.removed, accuracy: 0.5, "\(name): removed")
    }
}
