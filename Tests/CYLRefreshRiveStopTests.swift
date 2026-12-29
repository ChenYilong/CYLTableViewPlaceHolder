//
//  CYLRefreshRiveStopTests.swift
//  CYLTableViewPlaceHolder tests
//
//  [EN] Rive's own stop callback reaching the finish hold of CYLRefreshRiveHeader: the private
//       CYLRiveStopReportingViewModel reports `player(pausedWithModel:)` / `player(stoppedWithModel:)` as `onStop`, and
//       the header ends its hold early instead of waiting for `finishTimeout`. The unit runner has no RiveRuntime
//       (CYLRefreshRiveFinishLatchTests covers the latch without it), so this test runs in the animation runner with a
//       real file: the trigger fixture of Tests/run-animation-tests.rb (CYLTabBarController's check.riv). Its first
//       state machine and first trigger input are read from the file, so the test does not depend on their names.
//  [CN] Rive 自身的停止回调到达 CYLRefreshRiveHeader 的结束停留：私有的 CYLRiveStopReportingViewModel 把
//       `player(pausedWithModel:)` / `player(stoppedWithModel:)` 报告为 `onStop`，刷新头提前结束停留，而不是等到 `finishTimeout`。
//       单元测试运行器没有 RiveRuntime（CYLRefreshRiveFinishLatchTests 在没有它的情况下覆盖 latch），所以本测试在动画测试运行器中用真实文件
//       运行：Tests/run-animation-tests.rb 的触发器样例（CYLTabBarController 的 check.riv）。第一个状态机和第一个触发器输入从文件中读取，
//       因此测试不依赖它们的名字。
//

import CYLTableViewPlaceHolder
import RiveRuntime
import UIKit
import XCTest

@available(*, deprecated, message: "CYLRefreshRiveHeader uses Rive's legacy API.")
final class CYLRefreshRiveStopTests: XCTestCase {
    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
    }

    private func waitUntil(timeout: TimeInterval, _ condition: () -> Bool) {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition() && deadline.timeIntervalSinceNow > 0 { spin(0.05) }
    }

    /// The fixture's first state machine and its first trigger input.
    private func stateMachineAndTrigger(of url: URL) throws -> (machine: String, trigger: String) {
        let file = try RiveFile(data: Data(contentsOf: url), loadCdn: false)
        let artboard = try file.artboard()
        let machineName = try XCTUnwrap(artboard.stateMachineNames().first, "the trigger fixture has a state machine")
        let machine = try artboard.stateMachine(fromName: machineName)
        for index in 0..<machine.inputCount() {
            let input = try machine.input(from: index)
            if input.isTrigger() { return (machineName, input.name()) }
        }
        throw XCTSkip("the trigger fixture's state machine \(machineName) has no trigger input")
    }

    func testAFinishAnimationThatStopsEndsTheHoldBeforeTheTimeout() throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "check", withExtension: "riv"))
        let (machineName, triggerName) = try stateMachineAndTrigger(of: url)
        let style = CYLRefreshRiveStyle(fileURL: url)
        style.stateMachineName = machineName
        style.finishTrigger = triggerName
        // [EN] Far longer than the file's animation: a hold that ends before it can only come from the stop callback.
        // [CN] 远长于文件中的动画：在此之前结束的停留只能来自停止回调。
        style.finishTimeout = 8
        let header = try XCTUnwrap(CYLRefreshRiveHeader(style: style), "the header loads the fixture")

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        window.isHidden = false
        let scrollView = UIScrollView(frame: window.bounds)
        scrollView.contentSize = CGSize(width: 375, height: 2000)
        window.addSubview(scrollView)
        scrollView.cylHeader = header

        header.beginRefreshing()
        waitUntil(timeout: 5) { header.phase == .refreshing }
        XCTAssertEqual(header.phase, .refreshing, "the header refreshes")
        // [EN] Let the state machine settle in its refreshing state first, so the stop that follows belongs to the
        // finish.
        // [CN] 先让状态机在刷新状态下稳定，之后的停止才属于结束动画。
        spin(1.5)

        let start = Date()
        header.endRefreshing()
        waitUntil(timeout: 12) { !header.isRefreshing }
        let hold = Date().timeIntervalSince(start)
        XCTAssertFalse(header.isRefreshing, "the refresh ended")
        XCTAssertLessThan(hold, 6, "the finish animation stopped and ended the hold before the 8 s finishTimeout (hold \(hold) s)")
    }
}
