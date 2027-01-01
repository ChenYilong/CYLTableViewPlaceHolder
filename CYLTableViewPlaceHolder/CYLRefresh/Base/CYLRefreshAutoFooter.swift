//
//  CYLRefreshAutoFooter.swift
//  CYLRefresh
//
//  Created by MJ Lee on 15/4/24.
//  Copyright (c) 2015年 小码哥. All rights reserved.
//

// [EN] Swift since 2026-11-20 (docs/Swift-Migration.md, step 11), with the same Objective-C API (`automaticallyRefresh`
//      with its `isAutomaticallyRefresh` getter, `triggerAutomaticallyRefreshPercent`, `autoTriggerTimes`,
//      `loadsWhenContentNotFull`) and the same behavior: the automatic load when the footer scrolls into view, the trigger
//      count per drag, the bottom inset kept while shown, and the paging alignment after a load (issue MJRefresh#1610). The
//      private `-beginRefreshingWithoutValidation`, which `CYLRefreshAutoStateFooter` reached by selector, is the
//      internal `beginRefreshingWithoutValidation()`. The class factories (`+footerWithRefreshingBlock:`,
//      `+footerWithRefreshingTarget:refreshingAction:`) are inherited and still return the class they are sent to.
// [CN] 自 2026-11-20 起用 Swift 编写（docs/Swift-Migration.md 第 11 步），Objective-C API（getter 为 `isAutomaticallyRefresh` 的
//      `automaticallyRefresh`、`triggerAutomaticallyRefreshPercent`、`autoTriggerTimes`、`loadsWhenContentNotFull`）与行为均不变：滚动到可见时
//      自动加载、每次拖动的触发次数、显示时保留底部 inset、加载后分页对齐（issue MJRefresh#1610）。私有的 `-beginRefreshingWithoutValidation`
//      （`CYLRefreshAutoStateFooter` 曾按选择器调用）现为 internal 的 `beginRefreshingWithoutValidation()`。类工厂方法
//      （`+footerWithRefreshingBlock:`、`+footerWithRefreshingTarget:refreshingAction:`）继承而来，仍返回接收消息的类。

// swiftlint:disable file_length type_body_length - the inset rules share the private state they guard

import UIKit

/**
 * [EN] A footer that sits right after the content and loads more by itself when it scrolls into view (see
 *      `automaticallyRefresh` and `triggerAutomaticallyRefreshPercent`), or when tapped; the base of the automatic
 *      footers.
 * [CN] 紧跟在内容之后的刷新尾，滚动到可见时自动加载更多（见 `automaticallyRefresh` 与
 *      `triggerAutomaticallyRefreshPercent`），也可点击加载；各自动刷新尾的基类。
 */
@objc(CYLRefreshAutoFooter)
open class CYLRefreshAutoFooter: CYLRefreshFooter {

    // MARK: - Private state

    // [EN] 一个新的拖拽: the current load was started by a drag. [CN] 一个新的拖拽：当前加载由拖动触发。
    private var triggerByDrag = false
    private var leftTriggerTimes = 0
    private var storedAutomaticallyRefresh = false
    private var storedAutoTriggerTimes = 0
    // [EN] The bottom inset this footer has added: `cylH`, or under a tab bar only what the bar leaves uncovered.
    // [CN] 本刷新尾加入的底部 inset：`cylH`；位于标签栏上方时只补标签栏尚未覆盖的部分。
    private var reservedInset: CGFloat = 0
    private var updatingReservedInset = false
    // [EN] `contentInset.bottom` as the footer last wrote it: any other value was written by someone else.
    // [CN] 刷新尾上次写入后的 `contentInset.bottom`：其他值说明是别处写入的。
    private var writtenInset: CGFloat = 0
    // [EN] Whether the part was last reserved under a tab bar.
    // [CN] 上次保留时是否位于标签栏上方。
    private var reservedUnderBar = false
    // [EN] The app inset taller than the bar (keyboard) that the footer sits on with inset adjustment off.
    // [CN] 关闭 inset 调整时刷新尾所在的、高于标签栏的应用 inset（键盘）。
    private var keyboardInset: CGFloat?
    // [EN] The part and written value under the bar, kept while a turn without a bar adds on top of the app's inset.
    // [CN] 标签栏上方时的部分及写入值；在没有标签栏的回合于应用 inset 之上追加时保留。
    private var recordUnderBar: (part: CGFloat, written: CGFloat)?

    // MARK: - Public properties

    /**
     * [EN] Whether the footer loads by itself when it scrolls into view (default YES).
     * [CN] 是否自动刷新(默认为YES)。
     */
    @objc(automaticallyRefresh)
    open var isAutomaticallyRefresh: Bool {
        @objc(isAutomaticallyRefresh) get { storedAutomaticallyRefresh }
        @objc(setAutomaticallyRefresh:) set { storedAutomaticallyRefresh = newValue }
    }

    /**
     * [EN] How much of the footer must show before it loads by itself (default 1.0, the whole footer).
     * [CN] 当底部控件出现多少时就自动刷新(默认为1.0，也就是底部控件完全出现时，才会自动刷新)。
     */
    @objc open var triggerAutomaticallyRefreshPercent: CGFloat = 0

    /**
     * [EN] Automatic loads allowed per drag (default 1; only while dragging); -1 means unlimited.
     * [CN] 自动触发次数, 默认为 1, 仅在拖拽 ScrollView 时才生效; 如果为 -1, 则为无限触发。
     */
    @objc open var autoTriggerTimes: Int {
        get { storedAutoTriggerTimes }
        set {
            storedAutoTriggerTimes = newValue
            leftTriggerTimes = newValue
        }
    }

    /**
     * [EN] Loads more on a pull-up release when the content does not fill the scroll view; NO waits for content that
     *      fills it (CYLRefreshLayout's `setEnableLoadMoreWhenContentNotFull`). Default YES.
     * [CN] 内容不满一屏时，上拉松手也加载更多；NO 时等内容填满后才加载（对应 CYLRefreshLayout 的
     *      `setEnableLoadMoreWhenContentNotFull`）。默认 YES。
     */
    @objc open var loadsWhenContentNotFull = false

    // MARK: - Overrides of CYLRefreshComponent

    // [EN] The app's bottom inset when the footer was set, until the footer's first turn in a window.
    // [CN] 设置刷新尾时应用的底部 inset，保留到刷新尾首次在窗口中处理为止。
    private var insetWhenSet: CGFloat?

    /**
     * [EN] Moves the footer's bottom inset from the old scroll view to the new one and places the footer after the
     *      content. [CN] 把刷新尾的底部 inset 从旧滚动视图移到新滚动视图，并把刷新尾放在内容之后。
     */
    open override func willMove(toSuperview newSuperview: UIView?) {
        if let oldScrollView = scrollView, !isHidden || reservedInset != 0 {
            reserve(0, in: oldScrollView)
        }
        super.willMove(toSuperview: newSuperview)

        // 新的父控件
        keyboardInset = nil
        recordUnderBar = nil
        insetWhenSet = scrollView?.contentInset.bottom
        if let scrollView = scrollView {
            if !isHidden || wantedInset > 0 {
                reserve(wantedInset, in: scrollView)
            }

            // 设置位置
            cylY = scrollView.cylContentH + ignoredScrollViewContentInsetBottom
        }
    }

    /**
     * [EN] Sets the defaults: loads by itself once fully shown, once per drag, also with short content.
     * [CN] 设置默认值：完全出现时自动加载，每次拖动一次，内容不满一屏时也加载。
     */
    open override func prepare() {
        super.prepare()

        // 默认底部控件100%出现时才会自动刷新
        triggerAutomaticallyRefreshPercent = 1.0
        loadsWhenContentNotFull = true

        // 设置为默认状态
        isAutomaticallyRefresh = true

        autoTriggerTimes = 1
    }

    /**
     * [EN] Keeps the footer right after the content. [CN] 让刷新尾紧跟在内容之后。
     */
    open override func scrollViewContentSizeDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentSizeDidChange(change)

        let size = (change?[NSKeyValueChangeKey.newKey.rawValue] as? NSValue)?.cgSizeValue ?? .zero
        let contentHeight = size.height == 0 ? (scrollView?.cylContentH ?? 0) : size.height
        // 设置位置
        let y = contentHeight + ignoredScrollViewContentInsetBottom
        if cylY != y {
            cylY = y
        }
        updateReservedInset()
    }

    /**
     * [EN] Checks again whether a tab bar is below, once the footer is in a window.
     * [CN] 进入窗口后重新判断下方是否有标签栏。
     */
    open override func didMoveToWindow() {
        super.didMoveToWindow()
        updateReservedInset()
    }

    /**
     * [EN] An app that writes the bottom inset may have replaced the footer's part: checks again at the next layout.
     * [CN] 应用写入底部 inset 可能覆盖了刷新尾的部分：下次布局时重新检查。
     */
    open override func scrollViewContentInsetDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentInsetDidChange(change)
        if updatingReservedInset { return }
        // [EN] The app wrote the height the footer had reserved: it is the app's now, and stays after removal.
        // [CN] 应用写入了刷新尾预留的高度：该值从此属于应用，移除刷新尾后保留。
        if reservedUnderBar, let scrollView = scrollView, scrollView.contentInsetAdjustmentBehavior == .never,
           isUnmarked(scrollView.contentInset.bottom, of: writtenInset) {
            reservedInset = 0
            recordUnderBar = nil
        }
        setNeedsLayout()
    }

    /**
     * [EN] Also checks the tab bar area again (rotation, a tab bar shown or hidden).
     * [CN] 同时重新判断标签栏区域（旋转、标签栏显示或隐藏）。
     */
    open override func placeSubviews() {
        super.placeSubviews()
        updateReservedInset()
    }

    /**
     * [EN] A change of the safe area can mean a tab bar was shown or hidden.
     * [CN] 安全区域变化可能表示标签栏显示或隐藏。
     */
    open override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        updateReservedInset()
    }

    /**
     * [EN] Under a tab bar, "below the bottom bars" is measured with the current inset: the one recorded at attach
     *      predates
     *      the safe area.
     * [CN] 位于标签栏上方时，用当前 inset 判断是否在底部栏之下：挂上控件时记录的值早于安全区域。
     */
    open override func isReadyToAutoHide() -> Bool {
        guard let scrollView = scrollView, let overlap = tabBarOverlap(of: scrollView) else {
            return super.isReadyToAutoHide()
        }
        if state != .idle && state != .noMoreData { return false }
        let bottom = max(scrollView.cylInsetB - reservedPart(in: scrollView), overlap)
        return frame.minY >= scrollView.cylOffsetY + scrollView.bounds.height - bottom - 0.5
    }

    // MARK: - The area under a tab bar

    // [EN] Under a tab bar the footer's area is the bar's area (docs/Refresh-Styles.md, "footer area under a tab bar"):
    //      the content's last row ends at the bar's top and the footer lies behind the bar. Without one, `cylH`.
    // [CN] 位于标签栏上方时，刷新尾区域就是标签栏区域（docs/Refresh-Styles.md“标签栏下的刷新尾区域”）：内容最后一行止于标签栏顶部，
    //      刷新尾在标签栏后面。没有标签栏时仍为 `cylH`。
    private var wantedInset: CGFloat {
        guard let scrollView = scrollView else { return cylH }
        // [EN] With inset adjustment off, only what the app's inset leaves of the bar uncovered, unless the app's
        //      inset is taller than the bar by the footer's room (below). A hidden footer does this too, so the last
        //      row stays above the bar.
        // [CN] 关闭 inset 调整时，只补应用的 inset 尚未覆盖的标签栏部分；应用 inset 高出标签栏时见下文。隐藏的刷新尾同样如此，使最后一行
        //      停在标签栏上方。
        let part = reservedPart(in: scrollView)
        if scrollView.contentInsetAdjustmentBehavior == .never, let overlap = tabBarOverlap(of: scrollView) {
            let others = scrollView.cylInsetB - part
            // [EN] An app inset taller than the bar (keyboard) keeps the footer's height above it: one already there
            //      when the footer was set, or one written later as a value of the app's own, also after hiding or a
            //      write on top that is taken back. A relative write (`+=`) keeps the mark and stays as written.
            // [CN] 高于标签栏的应用 inset（键盘）之上保留刷新尾高度：设置刷新尾时已存在的，或之后作为应用自己的值写入的，隐藏后或叠加的
            //      写入撤销后仍然如此。增量写入（`+=`）保留标记，保持原样。
            let wasThere = insetWhenSet.map { abs(scrollView.contentInset.bottom - $0) < 0.5 } ?? false
            let isSame = keyboardInset.map { abs(others - $0) < 0.5 } ?? false
            // [EN] Not after a part added without a bar: it has no mark, so a `+=` on it would read as the app's.
            // [CN] 无标签栏时加入的部分除外：它没有标记，其上的 `+=` 会被误认为应用自己的值。
            let isAppValue = part == 0 && !carriesInsetMark(scrollView.contentInset.bottom, in: scrollView)
                && (reservedInset == 0 || carriesInsetMark(writtenInset, in: scrollView))
            if (wasThere || isSame || isAppValue) && others >= cylH && others > overlap + 0.5 {
                keyboardInset = others
                return isHidden ? 0 : cylH
            }
            return max(0, overlap - others)
        }
        if isHidden { return barShortfall(in: scrollView, without: part) }
        return roomUnderTabBar(in: scrollView, added: part) ?? cylH
    }

    // [EN] With inset adjustment off under a tab bar, the footer's part is in `contentInset.bottom` only while the
    //      value is the one the footer wrote (or was restored to it), that value less the app inset it sits on, or
    //      the one written under the bar before a turn without it; any other value is the app's alone. Elsewhere,
    //      what was added.
    // [CN] 标签栏上方且关闭 inset 调整时，仅当 `contentInset.bottom` 仍是（或恢复为）刷新尾写入的值、该值减去其所在的应用 inset，或无标签栏
    //      回合之前在标签栏上方写入的值时才包含它的部分；其他值全部属于应用。其他情况下即已加入的量。
    private func reservedPart(in scrollView: UIScrollView) -> CGFloat {
        guard reservedUnderBar, scrollView.contentInsetAdjustmentBehavior == .never else { return reservedInset }
        let bottom = scrollView.contentInset.bottom
        if abs(bottom - writtenInset) < 0.5 { return reservedInset }
        if let app = keyboardInset, abs(bottom - (writtenInset - app)) < 0.5 { return reservedInset }
        if let record = recordUnderBar, abs(bottom - record.written) < 0.5 { return record.part }
        // [EN] The app took its write back before the footer ran again: the part added without a bar is still on top.
        // [CN] 应用在刷新尾再次处理之前撤销了写入：无标签栏时加入的部分仍叠加在上面。
        if let record = recordUnderBar, abs(bottom - record.written - reservedInset) < 0.001 {
            return record.part + reservedInset
        }
        return 0
    }

    private func updateReservedInset() {
        guard !updatingReservedInset, superview === scrollView, let scrollView = scrollView,
              scrollView.window != nil else { return }
        // [EN] Without a bar nothing is added again, so this waits for the give-back. With inset adjustment off under a
        //      bar,
        //      the part counts only while the value is the written one, also when it was added without a bar
        //      (`reservedPart`).
        // [CN] 没有标签栏时不会重新加入，因此留到归还时再处理。标签栏上方且关闭 inset 调整时，仅当值仍是写入值时才计入该部分，即使它是
        //      在没有标签栏时加入的（`reservedPart`）。
        if tabBarOverlap(of: scrollView) != nil {
            if scrollView.contentInsetAdjustmentBehavior == .never {
                reservedUnderBar = true
            } else {
                forgetOverwrittenInset(in: scrollView)
            }
        }
        let wanted = wantedInset
        insetWhenSet = nil
        if abs(wanted - reservedPart(in: scrollView)) < 0.5 { return }
        reserve(wanted, in: scrollView)
        updateAutoHideVisibility()
    }

    // [EN] A `contentInset.bottom` that someone else wrote and that is smaller than the footer's part has replaced it:
    //      the part is gone. A negative inset the app had before the footer added its part is the footer's own write,
    //      so it is kept. Checked where it is used: a write can move the offset before the inset change is reported.
    // [CN] 别处写入且小于刷新尾已加部分的 `contentInset.bottom` 已覆盖该部分：该部分不存在了。刷新尾加入之前应用已有的负 inset，
    //      写入结果仍是刷新尾自己的值，因此保留。在使用处检查：写入可能在 inset 变化通知到达之前移动 offset。
    private func forgetOverwrittenInset(in scrollView: UIScrollView) {
        // [EN] `reservedPart` covers this case and keeps the record, so that a later `-=` can restore it.
        // [CN] 该情况由 `reservedPart` 处理并保留记录，之后的 `-=` 可以恢复它。
        if reservedUnderBar && scrollView.contentInsetAdjustmentBehavior == .never { return }
        let bottom = scrollView.contentInset.bottom
        if bottom < reservedInset - 0.5, abs(bottom - writtenInset) > 0.5 {
            reservedInset = 0
        }
    }

    // [EN] On hiding or showing: writes nothing when the part stays as it is, so the record of a part under an app's
    //      `+=` survives until the app takes it back.
    // [CN] 隐藏或显示时：部分不变则不写入，使应用 `+=` 之下的部分记录保留到应用撤销为止。
    private func reserveIfChanged() {
        guard let scrollView = scrollView else { return }
        let wanted = wantedInset
        if abs(wanted - reservedPart(in: scrollView)) < 0.5 { return }
        reserve(wanted, in: scrollView)
    }

    // [EN] Changes the footer's part of the bottom inset to `value`; a part the app wrote over is not given back. The
    //      flag
    //      keeps the offset and inset changes this causes from counting it again.
    // [CN] 把刷新尾占用的底部 inset 改为 `value`；已被应用覆盖的部分不再归还。标志位避免由此引发的 offset、inset 变化重复计算。
    private func reserve(_ value: CGFloat, in scrollView: UIScrollView) {
        // [EN] Nothing is added without a window: the app may still write its own inset, and a part added now could not
        //      be
        //      told from it later. `didMoveToWindow` adds the part on top of whatever the app wrote.
        // [CN] 没有窗口时不加任何内容：应用此后仍可能写入自己的 inset，先加的部分事后无法与之区分。`didMoveToWindow` 在应用
        //      写入的值之上再加入该部分。
        if value > 0 && scrollView.window == nil { return }
        if scrollView.window != nil { insetWhenSet = nil }
        let wasUpdating = updatingReservedInset
        updatingReservedInset = true
        forgetOverwrittenInset(in: scrollView)
        let marked = markedInset(value, in: scrollView)
        let delta = marked - reservedPart(in: scrollView)
        let underBar = tabBarOverlap(of: scrollView) != nil
        if !underBar, reservedUnderBar, scrollView.contentInsetAdjustmentBehavior == .never, value > 0,
           reservedInset > 0, abs(scrollView.contentInset.bottom - writtenInset) > 0.5 {
            recordUnderBar = (reservedInset, writtenInset)
        } else if underBar && value > 0 && delta != 0 {
            recordUnderBar = nil
        }
        reservedInset = marked
        reservedUnderBar = underBar
        scrollView.cylInsetB += delta
        writtenInset = scrollView.contentInset.bottom
        updatingReservedInset = wasUpdating
    }

    /**
     * [EN] Loads by itself when the footer has scrolled into view (`triggerAutomaticallyRefreshPercent`).
     * [CN] 刷新尾滚动到可见时自动加载（`triggerAutomaticallyRefreshPercent`）。
     */
    open override func scrollViewContentOffsetDidChange(_ change: [AnyHashable: Any]?) {
        sharingTabBarOverlap {
            super.scrollViewContentOffsetDidChange(change)
            updateReservedInset()
        }

        if state != .idle || !isAutomaticallyRefresh || !isRefreshEnabled || cylY == 0 ||
            scrollView?.cylHeader?.isRefreshing == true { return }
        guard let scrollView = scrollView else { return }

        // 内容超过一个屏幕
        if scrollView.cylInsetT + scrollView.cylContentH > scrollView.cylH {
            // 这里的_scrollView.cylContentH替换掉self.cylY更为合理
            if canTrigger() &&
                scrollView.cylOffsetY >= scrollView.cylContentH - scrollView.cylH + cylH * triggerAutomaticallyRefreshPercent +
                scrollView.cylInsetB - cylH {
                // 防止手松开时连续调用
                let old = (change?["old"] as? NSValue)?.cgPointValue ?? .zero
                let new = (change?["new"] as? NSValue)?.cgPointValue ?? .zero
                if new.y <= old.y { return }
                if new.y <= -scrollView.cylInsetT { return }

                if scrollView.isDragging {
                    triggerByDrag = true
                }
                // 当底部刷新控件完全出现时，才刷新
                beginRefreshing()
            }
        }
    }

    override func hiddenContentOffsetDidChange() {
        if reservedInset != 0 { sharingTabBarOverlap { updateReservedInset() } }
    }

    /**
     * [EN] Loads on a release at the end of the content; a drag start resets the trigger count.
     * [CN] 在内容末端松手时加载；拖动开始时重置触发次数。
     */
    open override func scrollViewPanStateDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewPanStateDidChange(change)

        let panState = scrollView?.panGestureRecognizer.state
        // [EN] loadsAfterNoMoreData: a pull at the end loads again. [CN] loadsAfterNoMoreData：在底部上拉时再次加载。
        if state == .noMoreData && loadsAfterNoMoreData && panState == .ended {
            resetNoMoreData()
        }
        if state != .idle || !isRefreshEnabled || scrollView?.cylHeader?.isRefreshing == true || !canTrigger() { return }
        guard let scrollView = scrollView else { return }

        switch scrollView.panGestureRecognizer.state {
        // 手松开
        case .ended:
            // 不够一个屏幕
            if scrollView.cylInsetT + scrollView.cylContentH <= scrollView.cylH {
                // 向上拽
                if loadsWhenContentNotFull && scrollView.cylOffsetY >= -scrollView.cylInsetT {
                    triggerByDrag = true
                    beginRefreshing()
                }
            } else {
                // 超出一个屏幕
                let threshold = scrollView.cylContentH + scrollView.cylInsetB - scrollView.cylH
                let offset = scrollView.cylOffsetY
                let epsilon = CGFloat.ulpOfOne
                // Allow arithmetic rounding error without treating a visible gap as the bottom.
                let tolerance = 64 * epsilon * max(1, max(abs(offset), abs(threshold)))
                if offset >= threshold - tolerance {
                    triggerByDrag = true
                    beginRefreshing()
                }
            }

        case .began:
            resetTriggerTimes()

        default:
            break
        }
    }

    // [EN] The driven mode (`CYLRefreshDrivenLayout`): a new drag resets the trigger count, as a pan `.began` does.
    // [CN] 驱动模式（`CYLRefreshDrivenLayout`）：新的拖动重置触发次数，与手势 `.began` 相同。
    func drivenDragBegan() {
        resetTriggerTimes()
    }

    // [EN] The driven mode: the finger lifted after a pull at the end of the host's content, which is the footer being in
    //      view, so it loads as a release at the end does (the driven scroll view has no content of its own, so the
    //      content-not-full test does not apply).
    // [CN] 驱动模式：宿主内容末端被上拉后手指抬起，即刷新尾已可见，按末端松手加载（驱动的滚动视图自身没有内容，故不适用内容不满一屏的判断）。
    func drivenReleased() {
        if state != .idle || !isRefreshEnabled || scrollView?.cylHeader?.isRefreshing == true || !canTrigger() { return }
        triggerByDrag = true
        beginRefreshing()
    }

    private var unlimitedTrigger: Bool {
        leftTriggerTimes == -1
    }

    /**
     * [EN] Does nothing when a drag started the load and this drag's automatic loads are used up.
     * [CN] 由拖动触发且本次拖动的自动加载次数已用完时不做任何事。
     */
    open override func beginRefreshing() {
        if triggerByDrag && leftTriggerTimes <= 0 && !unlimitedTrigger {
            return
        }

        super.beginRefreshing()
    }

    // [EN] Begins refreshing through CYLRefreshFooter's `-beginRefreshing`, past this class's trigger-count check: the tap
    //      on `CYLRefreshAutoStateFooter`'s idle text.
    // [CN] 经由 CYLRefreshFooter 的 `-beginRefreshing` 开始刷新，跳过本类的触发次数检查：供 `CYLRefreshAutoStateFooter` 点击闲置文字时调用。
    func beginRefreshingWithoutValidation() {
        super.beginRefreshing()
    }

    /**
     * [EN] Loads when refreshing starts; after a load, counts the trigger and puts a paging scroll view on a page.
     * [CN] 开始刷新时加载；加载结束后计入触发次数，并让分页滚动视图停在整页。
     */
    open override var state: CYLRefreshState {
        get { super.state }
        set {
            // [EN] CYLRefreshCheckState. [CN] 即 CYLRefreshCheckState。
            let oldState = state
            if newValue == oldState { return }
            super.state = newValue

            if newValue == .refreshing {
                executeRefreshingCallback()
            } else if newValue == .noMoreData || newValue == .idle {
                if triggerByDrag {
                    if !unlimitedTrigger {
                        leftTriggerTimes -= 1
                    }
                    triggerByDrag = false
                }

                if oldState == .refreshing {
                    if scrollView?.isPagingEnabled == true {
                        UIView.animate(withDuration: slowAnimationDuration, animations: {
                            self.alignPageAfterLoading()

                            self.endRefreshingAnimationBeginAction?()
                        }, completion: { _ in
                            self.endRefreshingCompletionBlock?()
                        })
                        return
                    }

                    endRefreshingCompletionBlock?()
                }
            }
        }
    }

    // [EN] Inside the end-of-load animation of a paging scroll view. [CN] 在分页滚动视图加载结束的动画中调用。
    private func alignPageAfterLoading() {
        guard let scrollView = scrollView else { return }
        if scrollView.isDragging || scrollView.isDecelerating {
            alignPageAfterScrollingStops()
            return
        }
        var offset = scrollView.contentOffset
        let bottomInset = scrollView.cylInsetB - (isHidden ? 0 : reservedPart(in: scrollView))
        let maximumOffset = max(-scrollView.cylInsetT, scrollView.cylContentH + bottomInset - scrollView.cylH)
        // FIX: issue MJRefresh#1610 (page alignment)
        // [EN] The load started with the footer's space showing past the last page, so the offset
        //      sits between two page boundaries; once new pages arrived it is no longer out of range,
        //      and paging would leave the page shifted by the footer's height. Rest on the nearest
        //      place paging itself can stop at: a page boundary within range, or the end of the content
        //      (which a caller's own bottom inset may put between two boundaries).
        // [CN] 加载开始时最后一页之后露出了刷新尾的空间，offset 位于两个分页边界之间；有新页加入后它不再越界，
        //      分页会让该页错开刷新尾的高度。停到分页本身能停下的最近位置：范围内的分页边界，或内容末端（调用方自己的
        //      底部 inset 可能使其位于两个边界之间）。
        let top = scrollView.cylInsetT
        var target = maximumOffset
        let pageHeight = scrollView.bounds.height
        if pageHeight > 0 {
            let boundary = ((offset.y + top) / pageHeight).rounded() * pageHeight - top
            if boundary <= maximumOffset && abs(boundary - offset.y) < abs(target - offset.y) {
                target = boundary
            }
        }
        offset.y = max(-top, target)
        if abs(offset.y - scrollView.contentOffset.y) > 0.5 {
            scrollView.contentOffset = offset
        }
    }

    // [EN] A load can end while the table still moves (a slow device, a second swipe); paging then stops where it was
    //      already heading, a footer's height off. Check again until the scrolling has stopped, unless a new load began
    //      or the scroll view left the window.
    // [CN] 加载可能在表格仍在滑动时结束（设备较慢，或又滑了一次）；分页随后停在原先的目标处，错开刷新尾的高度。持续复查直到滚动停止，
    //      开始了新的加载或滚动视图离开窗口时放弃。
    private func alignPageAfterScrollingStops() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self, self.state != .refreshing, !self.isHidden, let scrollView = self.scrollView,
                  scrollView.isPagingEnabled, scrollView.window != nil else { return }
            if scrollView.isDragging || scrollView.isDecelerating {
                self.alignPageAfterScrollingStops()
            } else {
                UIView.animate(withDuration: self.slowAnimationDuration) { self.alignPageAfterLoading() }
            }
        }
    }

    private func resetTriggerTimes() {
        leftTriggerTimes = autoTriggerTimes
    }

    /**
     * [EN] Hiding gives the footer's bottom inset back (and ends a load), keeping only the part of the tab bar nothing
     *      else covers; showing takes it again.
     * [CN] 隐藏时归还刷新尾的底部 inset（并结束加载），仅保留没有其他来源覆盖的标签栏部分；显示时重新占用。
     */
    open override var isHidden: Bool {
        get { super.isHidden }
        set {
            let lastHidden = isHidden

            super.isHidden = newValue

            if !lastHidden && newValue {
                state = .idle
                recordUnderBar = nil

                reserveIfChanged()
            } else if lastHidden && !newValue {
                reserveIfChanged()

                // 设置位置
                cylY = (scrollView?.cylContentH ?? 0) + ignoredScrollViewContentInsetBottom
            }
        }
    }
}

// swiftlint:enable file_length type_body_length
