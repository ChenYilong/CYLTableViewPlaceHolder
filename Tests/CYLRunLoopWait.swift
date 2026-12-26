//
//  CYLRunLoopWait.swift
//  CYLTableViewPlaceHolder tests
//
//  [EN] The one polling wait of the unit tests. It lives in a file of its own because every test file used to carry a
//  copy.
//  [CN] 单元测试共用的轮询等待。此前每个测试文件各有一份，现集中在此文件。
//

import XCTest

extension XCTestCase {

    /**
     * [EN] Runs the main run loop until `condition` holds, or until the test has run for `timeout` seconds. One turn
     *      counts at most 0.25 s: when a CI machine freezes the process (about 27 s on 2026-12-10, longer than the
     *      timeout), that time is not charged, since no animation or timer could run in it. A condition that never
     *      holds still ends the wait after `timeout` seconds of running.
     * [CN] 运行主循环，直到 `condition` 成立，或测试实际运行满 `timeout` 秒。每一轮最多计 0.25 秒：CI 机器冻结进程时（2026-12-10 约
     *      27 秒，超过超时时间），动画与定时器都无法执行，这段时间不计入。条件一直不成立时，仍在实际运行 `timeout` 秒后结束等待。
     */
    @discardableResult
    func cylWait(timeout: TimeInterval = 15, until condition: () -> Bool) -> Bool {
        let longestTurn: TimeInterval = 0.25
        let start = ProcessInfo.processInfo.systemUptime
        var turnStart = start
        var counted: TimeInterval = 0
        while !condition() {
            if counted >= timeout {
                // [EN] Tells a lost callback (both numbers alike) from a frozen machine. [CN] 区分回调丢失（两个数接近）与机器冻结。
                NSLog("cylWait gave up: %.1f s counted, %.1f s on the clock", counted, turnStart - start)
                return false
            }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
            let now = ProcessInfo.processInfo.systemUptime
            counted += min(now - turnStart, longestTurn)
            turnStart = now
        }
        return true
    }
}

final class CYLRunLoopWaitTests: XCTestCase {

    func testAFreezeLongerThanTheTimeoutDoesNotEndTheWait() {
        var checks = 0
        let held = cylWait(timeout: 1) {
            checks += 1
            if checks == 2 { Thread.sleep(forTimeInterval: 1.5) }
            return checks == 4
        }
        XCTAssertTrue(held, "the frozen 1.5 s are not charged to the 1 s timeout")
    }

    func testAConditionThatNeverHoldsEndsTheWaitAfterTheTimeout() {
        let start = ProcessInfo.processInfo.systemUptime
        XCTAssertFalse(cylWait(timeout: 0.5) { false }, "a lost callback still fails the test")
        XCTAssertGreaterThanOrEqual(ProcessInfo.processInfo.systemUptime - start, 0.5)
    }
}
