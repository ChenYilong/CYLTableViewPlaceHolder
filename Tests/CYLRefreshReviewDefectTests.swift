//
//  CYLRefreshReviewDefectTests.swift
//  CYLTableViewPlaceHolder tests
//
//  [EN] Defects 1, 2, 3 and 6 found by the codebase review of 2026-11-29 (docs/Task-Log.md, "Learn the codebase"):
//       a header's own trigger rate, loadsAfterNoMoreData while "no more data" is held, a HUD shown again while it
//       fades out, and the refresh texts for Chinese.
//  [CN] 2026-11-29 代码阅读发现的缺陷 1、2、3、6（docs/Task-Log.md，“学习代码库”）：刷新头自己的触发比例、保持“无更多数据”时的
//       loadsAfterNoMoreData、淡出过程中再次显示的 HUD，以及中文的刷新文案。
//

import XCTest
import UIKit

private final class CYLDefectScrollView: UIScrollView {
    var fakeDragging = false
    override var isDragging: Bool { fakeDragging }
}

final class CYLRefreshReviewDefectTests: XCTestCase {

    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
    }

    func testAHeaderKeepsTheTriggerRateItSetsWhilePreparing() {
        XCTAssertEqual(CYLRefreshDeliveryHeader().triggerRate, 0.7, accuracy: 0.001)
        XCTAssertEqual(CYLRefreshFlyHeader().triggerRate, 0.5, accuracy: 0.001)
        XCTAssertEqual(CYLRefreshNormalHeader().triggerRate, 1, accuracy: 0.001, "the default stays 1")
    }

    // [EN] A footer that ended with "no more data" and is held open after the content; returns the resting bottom
    // offset.
    private func heldFooter(loadsAgain: Bool) -> (UIWindow, CYLDefectScrollView, CYLRefreshBackNormalFooter, CGFloat) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.isHidden = false
        let scrollView = CYLDefectScrollView(frame: window.bounds)
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentSize = CGSize(width: 320, height: 2000)
        window.addSubview(scrollView)
        let footer = CYLRefreshBackNormalFooter()
        scrollView.cylFooter = footer
        footer.followsContentWhenNoMoreData = true
        footer.loadsAfterNoMoreData = loadsAgain
        scrollView.contentOffset = CGPoint(x: 0, y: 2000 - 480)
        footer.beginRefreshing()
        spin(0.8)
        XCTAssertEqual(footer.state, .refreshing)
        footer.endRefreshingWithNoMoreData()
        spin(0.8)
        XCTAssertEqual(footer.state, .noMoreData)
        let rest = 2000 - 480 + scrollView.contentInset.bottom
        XCTAssertGreaterThan(scrollView.contentInset.bottom, 0, "the footer is held open")
        return (window, scrollView, footer, rest)
    }

    func testAPullPastAHeldNoMoreDataFooterLoadsAgain() {
        let (window, scrollView, footer, rest) = heldFooter(loadsAgain: true)
        var loads = 0
        footer.refreshingBlock = { loads += 1 }

        scrollView.fakeDragging = true
        scrollView.contentOffset = CGPoint(x: 0, y: rest + 5)
        XCTAssertEqual(footer.state, .noMoreData, "a short pull past the resting footer keeps no more data")

        scrollView.contentOffset = CGPoint(x: 0, y: rest + footer.frame.height + 20)
        XCTAssertNotEqual(footer.state, .noMoreData, "a pull past the trigger point ends the hold")
        // [EN] Giving the inset back moves the offset; a drag sends the next one, which arms the footer.
        // [CN] 归还 inset 会移动偏移；拖动会发送下一个偏移，使刷新尾就绪。
        scrollView.contentOffset = CGPoint(x: 0, y: rest + footer.frame.height + 21)
        XCTAssertEqual(footer.state, .pulling, "a pull past the trigger point arms the footer again")

        scrollView.fakeDragging = false
        scrollView.contentOffset = CGPoint(x: 0, y: rest + footer.frame.height + 19)
        spin(0.8)
        XCTAssertEqual(footer.state, .refreshing)
        XCTAssertEqual(loads, 1)
        window.isHidden = true
    }

    func testAHeldNoMoreDataFooterStaysWithoutLoadsAfterNoMoreData() {
        let (window, scrollView, footer, rest) = heldFooter(loadsAgain: false)
        scrollView.fakeDragging = true
        scrollView.contentOffset = CGPoint(x: 0, y: rest + footer.frame.height + 20)
        XCTAssertEqual(footer.state, .noMoreData)
        window.isHidden = true
    }

    func testAHUDShownAgainWhileFadingOutStays() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let container = UIView(frame: window.bounds)
        window.addSubview(container)
        window.isHidden = false
        let hud = CYLPlaceholderHUD(containerView: container)
        hud.fadeInAnimationDuration = 0
        hud.fadeOutAnimationDuration = 0.4
        hud.show(status: "First")
        spin(0.1)
        hud.dismiss()
        spin(0.1)
        hud.show(status: "Second")
        spin(1.0)
        XCTAssertTrue(hud.isVisible)
        XCTAssertEqual(hud.state, .loading)
        XCTAssertTrue(hud.superview === container)
        XCTAssertEqual(hud.alpha, 1, accuracy: 0.001)
        XCTAssertEqual(hud.contentView?.textLabel.text, "Second")
        window.isHidden = true
    }

    func testChineseWithoutATraditionalScriptOrRegionIsSimplified() {
        let config = CYLRefreshConfig.default
        let previous = config.languageCode
        defer { config.languageCode = previous }
        let expected = [
            "zh": "松开立即刷新", "zh-CN": "松开立即刷新", "zh-SG": "松开立即刷新",
            "zh-Hans": "松开立即刷新", "zh-Hans-HK": "松开立即刷新",
            "zh-Hant": "鬆開立即刷新", "zh-TW": "鬆開立即刷新", "zh-HK": "鬆開立即刷新",
            "zh-MO": "鬆開立即刷新", "zh_TW": "鬆開立即刷新", "zh-Hant-CN": "鬆開立即刷新"
        ]
        for (language, text) in expected.sorted(by: { $0.key < $1.key }) {
            config.languageCode = language
            XCTAssertEqual(Bundle.cylLocalizedString(forKey: CYLRefreshHeaderPullingText), text, language)
        }
    }

    // [EN] One language switch for the core: with no refresh `languageCode`, the refresh texts follow
    //      `CYLPlaceholderLocalization.language`, and a change tells the refresh controls (docs sweep 2026-12-09,
    //      issue-progress "localization lookup macros"). A refresh `languageCode` still wins.
    // [CN] 核心只有一个语言开关：刷新没有设置 `languageCode` 时，刷新文案跟随 `CYLPlaceholderLocalization.language`，切换时通知刷新控件；
    //      设置了刷新 `languageCode` 时仍以它为准。
    func testRefreshTextsFollowThePlaceholderLanguageUntilTheirOwnIsSet() {
        let config = CYLRefreshConfig.default
        let previousRefresh = config.languageCode
        let previousCore = CYLPlaceholderLocalization.language
        defer {
            CYLPlaceholderLocalization.language = previousCore
            config.languageCode = previousRefresh
        }
        config.languageCode = nil
        let notified = expectation(forNotification: .CYLRefreshDidChangeLanguage, object: config)
        CYLPlaceholderLocalization.language = "zh-Hant"
        wait(for: [notified], timeout: 1)
        XCTAssertEqual(Bundle.cylLocalizedString(forKey: CYLRefreshHeaderPullingText), "鬆開立即刷新")
        CYLPlaceholderLocalization.language = "zh-Hans"
        XCTAssertEqual(Bundle.cylLocalizedString(forKey: CYLRefreshHeaderPullingText), "松开立即刷新")
        config.languageCode = "zh-Hant"
        CYLPlaceholderLocalization.language = "zh-Hans"
        XCTAssertEqual(Bundle.cylLocalizedString(forKey: CYLRefreshHeaderPullingText), "鬆開立即刷新",
                       "the refresh's own language wins")
    }
}
