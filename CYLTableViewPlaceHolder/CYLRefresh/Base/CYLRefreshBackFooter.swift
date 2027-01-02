//
//  CYLRefreshBackFooter.swift
//  CYLRefresh
//
//  Created by MJ Lee on 15/4/24.
//  Copyright (c) 2015年 小码哥. All rights reserved.
//

// [EN] Swift since 2026-11-20 (docs/Swift-Migration.md, step 11), with the same Objective-C API
//      (`noMoreDataDisplayDuration`, `followsContentWhenNoMoreData`, `scrollsContentAfterLoading`, the second floor) and
//      the same behavior: the bottom inset given back after loading, a paging scroll view put back on a page (MJRefresh
//      #1430), "no more data" held for `noMoreDataDisplayDuration` or until the state changes (upstream #1585). The
//      private `happenOffsetY`, which `CYLRefreshDrawnFooter.swift` reached by selector, is the internal `happenOffsetY`.
//      The class factories (`+footerWithRefreshingBlock:`, `+footerWithRefreshingTarget:refreshingAction:`) are inherited
//      and still return the class they are sent to.
// [CN] 自 2026-11-20 起用 Swift 编写（docs/Swift-Migration.md 第 11 步），Objective-C API（`noMoreDataDisplayDuration`、
//      `followsContentWhenNoMoreData`、`scrollsContentAfterLoading`、二楼）与行为均不变：加载结束后归还底部 inset，分页滚动视图回到整页
//      （MJRefresh #1430），“无更多数据”保持 `noMoreDataDisplayDuration` 秒或直到状态改变（upstream #1585）。私有的 `happenOffsetY`
//      （`CYLRefreshDrawnFooter.swift` 曾按选择器调用）现为 internal 的 `happenOffsetY`。类工厂方法（`+footerWithRefreshingBlock:`、
//      `+footerWithRefreshingTarget:refreshingAction:`）继承而来，仍返回接收消息的类。

import UIKit

/**
 * [EN] A footer that stays hidden below the content and loads more when the user pulls up past it and releases; the
 *      scroll view rebounds when loading ends. The base of the back footers, with the optional second floor.
 * [CN] 隐藏在内容下方的刷新尾，用户上拉越过它并松手时加载更多，加载结束后滚动视图回弹。各回弹刷新尾的基类，支持可选的二楼。
 */
@objc(CYLRefreshBackFooter)
open class CYLRefreshBackFooter: CYLRefreshFooter {

    // MARK: - Private state

    private var lastRefreshCount = 0
    private var lastBottomDelta: CGFloat = 0
    // [EN] `lastBottomDelta` as the first app write during the load found it. [CN] 加载中第一次应用写入时的 `lastBottomDelta`。
    private var roomBeforeAppWrite: CGFloat = 0
    private var pagingRestingOffset: CGFloat = 0
    private var pagingRefreshOffset: CGFloat = 0
    // FIX: issue #1627 / #1507
    // [EN] Moves the offset when loading starts and ends in a scroll view that pins its section headers. An offset written
    //      inside a UIView animation animates the bounds, while the pinned header is placed once, at the final offset: it
    //      showed above the top (up to the footer's height) and slid back while the bounds animated. Written frame by
    //      frame, every frame lays out and pins the header again.
    // [CN] 在固定 section header 的滚动视图中，加载开始和结束时移动 offset。在 UIView 动画内写 offset 会动画 bounds，而固定的
    //      header 只按最终 offset 放置一次：它露出顶部之外（最多一个刷新尾高度），随 bounds 动画慢慢滑回。逐帧写入时，每一帧都重新布局并固定 header。
    private let offsetDriver = CYLRefreshOffsetDriver()

    private var holdingNoMoreData = false
    // [EN] The bottom inset held at rest under a tab bar when the app turns inset adjustment off, and the value
    //      written.
    // [CN] 应用关闭 inset 调整时，静止状态下在标签栏上方保留的底部 inset，以及写入后的值。
    private var restingInset: CGFloat = 0
    private var writtenInset: CGFloat = 0
    private var loadingRestingPart: CGFloat = 0
    private var loadingWritten: CGFloat = 0
    // [EN] Whether the footer holds an inset for a load or a hold (cleared when it gives it back), and whether the app
    //      has written to the inset since.
    // [CN] 刷新尾是否为加载或保持打开着 inset（归还时清除），以及应用之后是否写入过。
    private var holdsLoadingInset = false
    private var appWroteOverLoading = false
    // [EN] The loading inset was opened under a tab bar, so it follows the list off the bar.
    // [CN] 加载 inset 是在标签栏下打开的，因此列表移出标签栏区域时要跟着更新。
    private var openedUnderBar = false
    private var updatingRestingInset = false
    // [EN] Second floor state. [CN] 二楼状态。
    private var secondaryArmed = false
    private var secondaryClosePending = false
    private var secondaryClosing = false
    private var storedSecondaryOpen = false
    private var noMoreDataHoldToken: UInt = 0
    // [EN] Whether the current drag started with the list at the bottom edge (triggerMode). [CN] 当前拖动开始时列表是否在底部边缘（triggerMode）。
    // [EN] Also set by `CYLRefreshDrivenLayout`, whose host reports the edge itself. [CN] 驱动布局的宿主自己报告边缘，故该布局也会设置它。
    var dragStartedAtEdge = false
    private var storedSecondaryCloseTriggerOffset: CGFloat = 0
    private var storedSecondaryView: UIView?

    // MARK: - Public properties

    /**
     * Seconds the "no more data" text stays visible, with the footer held open, after a load that ends with
     * `endRefreshingWithNoMoreData`, before the scroll view rebounds (upstream #1585, case 2). Default 0: rebound at once, as
     * before. Starting another load, `resetNoMoreData` or removing the footer ends the hold at once. It does not apply when the
     * state is set without a load in progress, so the case "already no-more-data on entry; show the text for N seconds after a
     * pull-up" is not covered.
     */
    @objc open var noMoreDataDisplayDuration: TimeInterval = 0

    /**
     * [EN] Keeps the footer shown after the content while there is no more data, until the state changes
     *      (CYLRefreshLayout's `setEnableFooterFollowWhenNoMoreData`). Default NO.
     * [CN] 没有更多数据时让尾部一直显示在内容之后，直到状态改变（对应 CYLRefreshLayout 的
     *      `setEnableFooterFollowWhenNoMoreData`）。默认 NO。
     */
    @objc open var followsContentWhenNoMoreData = false

    /**
     * [EN] After loading more, leaves the new rows in the place the footer showed, so they come into view; NO keeps the
     *      old end of the content in place (CYLRefreshLayout's `setEnableScrollContentWhenLoaded`). Default YES.
     * [CN] 加载更多后，新数据留在尾部原来显示的位置，从而进入可见区域；NO 时保持原来内容末尾的位置（对应 CYLRefreshLayout 的
     *      `setEnableScrollContentWhenLoaded`）。默认 YES。
     */
    @objc open var scrollsContentAfterLoading = true

    /**
     * [EN] Pulling up at least this far (points) and releasing opens the footer's second floor below the list instead of
     *      loading; 0 (default) turns it off (flutter_easy_refresh's footer `secondaryTriggerOffset`).
     * [CN] 至少上拉这么远（点）后松手，会在列表下方打开刷新尾的二楼而不是加载；0（默认）关闭（对应 flutter_easy_refresh 刷新尾的
     *      `secondaryTriggerOffset`）。
     */
    @objc open var secondaryTriggerOffset: CGFloat = 0

    /**
     * [EN] Height of the open second floor (points); 0 (default) uses the scroll view's visible height.
     * [CN] 打开后二楼的高度（点）；0（默认）表示使用滚动视图的可见高度。
     */
    @objc open var secondaryDimension: CGFloat = 0

    /**
     * [EN] While open, pulling the content down this far (points) and releasing closes it. Default 80.
     * [CN] 打开时，把内容往下拉这么远（点）再松手即关闭。默认 80。
     */
    @objc open var secondaryCloseTriggerOffset: CGFloat {
        get { storedSecondaryCloseTriggerOffset > 0 ? storedSecondaryCloseTriggerOffset : 80 }
        set { storedSecondaryCloseTriggerOffset = newValue }
    }

    /**
     * [EN] The second floor's content, placed below the list across the whole floor (flutter_easy_refresh's
     *      `SecondaryBuilderFooter`). [CN] 二楼的内容视图，放在列表下方、铺满整个二楼（对应 flutter_easy_refresh 的 `SecondaryBuilderFooter`）。
     */
    @objc open var secondaryView: UIView? {
        get { storedSecondaryView }
        set {
            if storedSecondaryView !== newValue { storedSecondaryView?.removeFromSuperview() }
            storedSecondaryView = newValue
            placeSecondaryView()
        }
    }

    /**
     * [EN] YES while the second floor is open. [CN] 二楼打开时为 YES。
     */
    @objc(secondaryOpen)
    open var isSecondaryOpen: Bool {
        @objc(isSecondaryOpen) get { storedSecondaryOpen }
    }

    /**
     * [EN] Called when the second floor has opened. [CN] 二楼打开后调用。
     */
    @objc open var secondaryOpenedBlock: CYLRefreshComponentAction?

    /**
     * [EN] Called when the second floor has closed. [CN] 二楼关闭后调用。
     */
    @objc open var secondaryClosedBlock: CYLRefreshComponentAction?

    /**
     * [EN] Releasing a pull-up at least this fast (points per second) past the load trigger opens the second floor; 0
     *      (default) turns it off. [CN] 越过加载触发点后，以至少这个速度（点/秒）松手即打开二楼；0（默认）关闭。
     */
    @objc open var secondaryVelocity: CGFloat = 0

    // MARK: - Overrides of CYLRefreshComponent

    /**
     * [EN] Gives back a held bottom inset before leaving the scroll view, then places the footer.
     * [CN] 离开滚动视图前归还保持的底部 inset，然后放置刷新尾。
     */
    open override func willMove(toSuperview newSuperview: UIView?) {
        if newSuperview == nil {
            offsetDriver.stop()
            // Give back the held-open bottom inset while the scroll view is still known.
            endNoMoreDataHold()
        }
        if let scrollView = scrollView { reserveAtRest(0, in: scrollView) }
        super.willMove(toSuperview: newSuperview)

        scrollViewContentSizeDidChange(nil)
    }

    /**
     * [EN] Follows the pull-up: arms, loads on release, and the second floor. [CN] 跟随上拉：触发、松手加载以及二楼。
     */
    open override func scrollViewContentOffsetDidChange(_ change: [AnyHashable: Any]?) {
        sharingTabBarOverlap {
            super.scrollViewContentOffsetDidChange(change)
            updateRestingInset()
        }

        // 如果正在刷新，直接返回
        if state == .refreshing { return }
        // The inset is held open while "no more data" stays visible; it is not the original inset.
        if holdingNoMoreData {
            // [EN] loadsAfterNoMoreData: a pull past the trigger point beyond the held footer ends the hold and arms again.
            // [CN] loadsAfterNoMoreData：越过保持显示的刷新尾再拉过触发点时，结束保持并重新就绪。
            guard loadsAfterNoMoreData, let scrollView = scrollView, scrollView.isDragging else { return }
            let restingOffsetY = max(-scrollView.cylInsetT, scrollView.cylContentH - scrollView.cylH + scrollView.cylInsetB)
            if scrollView.cylOffsetY <= restingOffsetY + cylH * triggerRate { return }
            resetNoMoreData()
        }
        // [EN] The second floor holds its own inset. [CN] 二楼占用了自己的 inset。
        if isSecondaryOpen || secondaryClosing {
            followOpenSecondary()
            return
        }

        guard let scrollView = scrollView else { return }
        scrollViewOriginalInset = scrollView.cylInset

        // 当前的contentOffset
        var currentOffsetY = scrollView.cylOffsetY
        // 尾部控件刚好出现的offsetY
        let happenOffsetY = self.happenOffsetY
        // 如果是向下滚动到看不见尾部控件，直接返回
        if currentOffsetY <= happenOffsetY {
            // [EN] A pull dragged back to the edge disarms the footer; left armed, the next move would load. [CN] 拉回边缘即取消就绪；否则下一次移动会触发加载。
            if state == .pulling || state == .idle {
                if pullingPercent != 0 { pullingPercent = 0 }
                if state == .pulling { state = .idle }
            }
            return
        }

        // [EN] dragRate scales the pull. [CN] dragRate 按比例缩放拉动距离。
        if state != .noMoreData {
            currentOffsetY = offset(forDragRate: currentOffsetY, happenOffset: happenOffsetY)
        }
        var pullingPercent = (currentOffsetY - happenOffsetY) / (cylH * triggerRate)

        let normal2pullingOffsetY = happenOffsetY + cylH * triggerRate
        // 如果已全部加载，仅设置pullingPercent，然后返回
        if state == .noMoreData {
            // [EN] loadsAfterNoMoreData: pulling past the trigger point loads again. [CN] loadsAfterNoMoreData：拉过触发点再次加载。
            if loadsAfterNoMoreData && scrollView.isDragging && currentOffsetY > normal2pullingOffsetY {
                resetNoMoreData()
            } else {
                self.pullingPercent = pullingPercent
                return
            }
        }

        // [EN] Second floor: arm past its trigger while dragging, open on release. [CN] 二楼：拖动中越过触发点即就绪，松手打开。
        if secondaryTriggerOffset > 0 && state != .noMoreData {
            let armed = scrollView.isDragging && currentOffsetY - happenOffsetY >= secondaryTriggerOffset
            if scrollView.isDragging && armed != secondaryArmed {
                secondaryArmed = armed
                reportPhaseChange()
            } else if !scrollView.isDragging && secondaryArmed {
                openSecondary()
                return
            }
        }

        if scrollView.isDragging {
            // [EN] maxPullDistance: hold the pull at the limit. [CN] maxPullDistance：把上拉停在上限。
            if maxPullDistance > 0 && currentOffsetY - happenOffsetY > maxPullDistance {
                currentOffsetY = happenOffsetY + maxPullDistance
                pullingPercent = maxPullDistance / (cylH * triggerRate)
                scrollView.contentOffset = CGPoint(x: scrollView.cylOffsetX, y: currentOffsetY)
            }
            self.pullingPercent = pullingPercent
            // 普通 和 即将刷新 的临界点

            let mayArm = triggerMode == .anywhere || dragStartedAtEdge
            if state == .idle && isRefreshEnabled && mayArm && canTrigger() && currentOffsetY > normal2pullingOffsetY {
                // 转为即将刷新状态
                state = .pulling
                if triggersWhenReached { beginRefreshing() }
            } else if state == .pulling && currentOffsetY <= normal2pullingOffsetY {
                // 转为普通状态
                state = .idle
            }
        } else if state == .pulling {
            // 即将刷新 && 手松开
            // 开始刷新
            beginRefreshing()
        } else if pullingPercent < 1 {
            self.pullingPercent = pullingPercent
        }
    }

    /**
     * [EN] Places the footer below the content (or below the visible area when the content is shorter).
     * [CN] 把刷新尾放在内容下方（内容较短时放在可见区域下方）。
     */
    open override func scrollViewContentSizeDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentSizeDidChange(change)
        placeSecondaryView()

        let size = (change?[NSKeyValueChangeKey.newKey.rawValue] as? NSValue)?.cgSizeValue ?? .zero
        var contentHeight = size.height == 0 ? (scrollView?.cylContentH ?? 0) : size.height
        // 内容的高度
        contentHeight += ignoredScrollViewContentInsetBottom
        // 表格的高度
        let scrollHeight = (scrollView?.cylH ?? 0) - scrollViewOriginalInset.top - scrollViewOriginalInset.bottom +
            ignoredScrollViewContentInsetBottom
        // 设置位置
        let y = max(contentHeight, scrollHeight) - insetStart
        if cylY != y {
            cylY = y
        }
    }

    /**
     * [EN] Opens the bottom inset while loading and gives it back afterwards (held for "no more data" when asked).
     * [CN] 加载时打开底部 inset，结束后归还（需要时为“无更多数据”保持）。
     */
    open override var state: CYLRefreshState {
        get { super.state }
        set {
            // [EN] CYLRefreshCheckState. [CN] 即 CYLRefreshCheckState。
            let oldState = state
            if newValue == oldState { return }
            // [EN] A new load has no inset of its own yet. [CN] 新的加载尚无自己的 inset。
            if newValue == .refreshing { holdsLoadingInset = false }
            super.state = newValue

            // Leaving the held "no more data" state (reset, a new load) gives the bottom inset back first.
            if newValue != .noMoreData {
                endNoMoreDataHold()
            }

            // 根据状态来设置属性
            if newValue == .noMoreData || newValue == .idle {
                // 刷新完毕
                if oldState == .refreshing {
                    if newValue == .noMoreData && followsContentWhenNoMoreData {
                        // [EN] Held until the state changes (endNoMoreDataHold). [CN] 保持到状态改变（endNoMoreDataHold）。
                        holdingNoMoreData = true
                        noMoreDataHoldToken &+= 1
                    } else if newValue == .noMoreData && noMoreDataDisplayDuration > 0 {
                        holdNoMoreData(for: noMoreDataDisplayDuration)
                    } else {
                        restoreBottomInsetAfterRefresh()
                    }
                }

                let deltaH = heightForContentBreakView
                // 刚刷新完毕
                if oldState == .refreshing && deltaH > 0, let scrollView = scrollView,
                   scrollView.cylTotalDataCount() != lastRefreshCount {
                    scrollView.cylOffsetY = scrollView.cylOffsetY
                    // [EN] scrollsContentAfterLoading NO: the old end of the content stays at the bottom. [CN] 为 NO 时原来的内容末尾停在底部。
                    if !scrollsContentAfterLoading && scrollView.cylOffsetY > pagingRestingOffset {
                        scrollView.cylOffsetY = pagingRestingOffset
                        offsetDriver.retarget(to: pagingRestingOffset)
                    }
                }
            } else if newValue == .refreshing {
                // 记录刷新前的数量
                lastRefreshCount = scrollView?.cylTotalDataCount() ?? 0
                pagingRestingOffset = happenOffsetY

                if let scrollView = scrollView, CYLRefreshOffsetDriver.isNeeded(for: scrollView), fastAnimationDuration > 0 {
                    // FIX: issue #1627 / #1507: see offsetDriver.
                    let from = scrollView.cylOffsetY
                    let (bottom, target) = loadingLayout()
                    holdLoadingInset(bottom, in: scrollView)
                    pagingRefreshOffset = target
                    scrollView.cylOffsetY = from
                    offsetDriver.move(scrollView, from: from, to: pagingRefreshOffset, duration: fastAnimationDuration) {
                        [weak self] in self?.executeRefreshingCallback()
                    }
                    return
                }
                UIView.animate(withDuration: fastAnimationDuration, animations: {
                    let (bottom, target) = self.loadingLayout()
                    if let scrollView = self.scrollView { self.holdLoadingInset(bottom, in: scrollView) }
                    self.pagingRefreshOffset = target
                    self.scrollView?.cylOffsetY = self.pagingRefreshOffset
                }, completion: { _ in
                    self.executeRefreshingCallback()
                })
            }
        }
    }

    override func hiddenContentOffsetDidChange() {
        if restingInset != 0 { sharingTabBarOverlap { updateRestingInset() } }
    }

    // MARK: - 刷新结束：归还底部 inset


    // MARK: - At rest under a tab bar

    /**
     * [EN] Once in a window, reserves the tab bar's area when nothing else does.
     * [CN] 进入窗口后，在没有其他来源时保留标签栏区域。
     */
    open override func didMoveToWindow() {
        super.didMoveToWindow()
        updateRestingInset()
    }

    /**
     * [EN] A change of the safe area can mean a tab bar was shown or hidden.
     * [CN] 安全区域变化可能表示标签栏显示或隐藏。
     */
    open override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        updateRestingInset()
    }

    /**
     * [EN] An app that writes the bottom inset may have replaced the footer's part: checks again at the next layout.
     * [CN] 应用写入底部 inset 可能覆盖了刷新尾的部分：下次布局时重新检查。
     */
    open override func scrollViewContentInsetDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentInsetDidChange(change)
        if updatingRestingInset { return }
        // [EN] The app wrote the height the footer had reserved: the resting part is the app's now.
        // [CN] 应用写入了刷新尾预留的高度：静止部分从此属于应用。
        if let scrollView = scrollView, scrollView.contentInsetAdjustmentBehavior == .never,
           isUnmarked(scrollView.contentInset.bottom - (holdsLoadingInset ? lastBottomDelta : 0), of: writtenInset) {
            restingInset = 0
            loadingRestingPart = 0
        }
        setNeedsLayout()
    }

    /**
     * [EN] A hidden footer reserves no height of its own, only the part of the tab bar nothing else covers.
     * [CN] 隐藏的刷新尾不为自身高度保留空间，只补没有其他来源覆盖的标签栏部分。
     */
    open override var isHidden: Bool {
        get { super.isHidden }
        set {
            super.isHidden = newValue
            updateRestingInset()
        }
    }

    /**
     * [EN] Also checks the tab bar area again (rotation, a tab bar shown or hidden).
     * [CN] 同时重新判断标签栏区域（旋转、标签栏显示或隐藏）。
     */
    open override func placeSubviews() {
        super.placeSubviews()
        updateRestingInset()
    }

    // [EN] With `contentInsetAdjustmentBehavior = .never` the safe area does not keep the last row above the bar, so
    //      the
    //      footer does; also when the system's safe area is shorter than the bar (iOS 26 after rotating back to
    //      portrait). Otherwise it reserves nothing at rest. A load or a hold keeps its own inset up to date too.
    // [CN] `contentInsetAdjustmentBehavior = .never` 时安全区域不会让最后一行停在标签栏上方，由刷新尾保留；系统安全区域小于标签栏
    //      （iOS 26 转回竖屏后）时同样如此。其他情况静止时不占 inset。加载或保持期间同样更新自身的 inset。
    private func updateRestingInset() {
        guard !updatingRestingInset, !isSecondaryOpen, !secondaryClosing, superview === scrollView,
              let scrollView = scrollView, scrollView.window != nil else { return }
        if state == .refreshing || holdingNoMoreData {
            updateLoadingInset(in: scrollView)
            return
        }
        guard state == .idle || state == .noMoreData else { return }
        let contained = containedRestingInset(in: scrollView)
        let wanted = restingPart(in: scrollView, without: contained)
        if abs(wanted - contained) < 0.5 { return }
        reserveAtRest(wanted, in: scrollView)
        scrollViewOriginalInset.bottom = scrollView.cylInsetB
        updateAutoHideVisibility()
    }

    // [EN] What the footer has to reserve at rest, `own` being its part of the current inset.
    // [CN] 静止时刷新尾需要保留的高度，`own` 为当前 inset 中属于它的部分。
    private func restingPart(in scrollView: UIScrollView, without own: CGFloat) -> CGFloat {
        if isHidden { return barShortfall(in: scrollView, without: own) }
        guard let overlap = tabBarOverlap(of: scrollView) else { return 0 }
        guard scrollView.contentInsetAdjustmentBehavior == .never || scrollView.safeAreaInsets.bottom < overlap - 0.5
        else { return -excessSafeArea(of: scrollView, over: overlap, without: own) }
        return max(0, overlap - (scrollView.cylInsetB - own))
    }

    // [EN] Opens the loading inset and records it, with the resting part it contains.
    // [CN] 打开加载 inset，并记录它及其中的静止部分。
    private func holdLoadingInset(_ bottom: CGFloat, in scrollView: UIScrollView) {
        loadingRestingPart = containedRestingInset(in: scrollView)
        lastBottomDelta = bottom - scrollView.cylInsetB
        scrollView.cylInsetB = bottom
        loadingWritten = scrollView.contentInset.bottom
        holdsLoadingInset = true
        appWroteOverLoading = false
        openedUnderBar = tabBarOverlap(of: scrollView) != nil
    }

    // [EN] During a load or a hold: a rotation changes what the bar covers, and the footer replaces its own part
    //      (resting
    //      and loading). After the app writes, the loading part is no longer recomputed and only the rest rule applies.
    // [CN] 加载或保持期间：旋转改变标签栏覆盖高度，刷新尾替换自身部分（静止与加载）。应用写入后不再重算加载部分，只按静止规则处理。
    private func updateLoadingInset(in scrollView: UIScrollView) {
        // [EN] A list moved off the bar gets the footer's own height back, unless the app wrote the inset since.
        // [CN] 列表移出标签栏区域后恢复刷新尾自身高度，除非应用此后写过 inset。
        let underBar = tabBarOverlap(of: scrollView) != nil
        guard holdsLoadingInset,
              underBar || (openedUnderBar && abs(scrollView.contentInset.bottom - loadingWritten) < 0.5) else { return }
        noteAppWrite(in: scrollView)
        let own = loadingRestingPart + lastBottomDelta
        let resting = markedInset(restingPart(in: scrollView, without: own), in: scrollView)
        var added = lastBottomDelta
        let room = roomUnderTabBar(in: scrollView, added: own - resting) ?? cylH
        if appWroteOverLoading {
            // [EN] After an app write the load's room only comes and goes: gone when nothing is above the bar any more
            //      (a keyboard taken back), back when something is.
            // [CN] 应用写入后加载空间只会撤掉或恢复：标签栏上方不再有内容（键盘收起）时撤掉，再次出现时恢复。
            // [EN] A relative write (`+=`, it keeps `insetMark`) during a load that opened without room gets it too.
            // [CN] 加载时未留空间、加载中增量写入（`+=`，保留 `insetMark`）时同样补上。
            let relative = carriesInsetMark(scrollView.contentInset.bottom, in: scrollView)
            if underBar { added = room > 0 ? max(roomBeforeAppWrite, relative ? room : 0) : 0 }
        } else {
            added = room
            let others = scrollView.cylInsetB - own + resting
            let short = scrollView.contentSize.height - (scrollView.frame.height - scrollViewOriginalInset.top - others)
            if short < 0 && room > 0 { added -= short }
        }
        let delta = resting + added - own
        if abs(delta) >= 0.5 || abs(resting - loadingRestingPart) >= 0.5 {
            updatingRestingInset = true
            scrollView.cylInsetB += delta
            updatingRestingInset = false
            loadingWritten = scrollView.contentInset.bottom
            if abs(resting - loadingRestingPart) >= 0.5 {
                restingInset = resting
                writtenInset = loadingWritten - added
                loadingRestingPart = resting
            }
            lastBottomDelta = added
        }
        scrollViewOriginalInset.bottom = scrollView.cylInsetB - added
    }

    // [EN] An app write during a load or a hold. The loading part stays the footer's to give back, so relative writes
    //      (`+=`, `-=`) keep their meaning; a value smaller than that part replaced it, the automatic footer's rule
    //      (`forgetOverwrittenInset`). The record of the resting part is kept, so a value written back restores it.
    // [CN] 加载或保持期间的应用写入。加载部分仍由刷新尾归还，增量写入（`+=`、`-=`）保持原义；小于该部分的值视为覆盖了它，与自动
    //      刷新尾规则一致（`forgetOverwrittenInset`）。静止部分的记录保留，写回原值即恢复。
    private func noteAppWrite(in scrollView: UIScrollView) {
        let bottom = scrollView.contentInset.bottom
        guard holdsLoadingInset, tabBarOverlap(of: scrollView) != nil, abs(bottom - loadingWritten) >= 0.5 else {
            return
        }
        if !appWroteOverLoading { roomBeforeAppWrite = lastBottomDelta }
        appWroteOverLoading = true
        if bottom < lastBottomDelta - 0.5 {
            lastBottomDelta = 0
            roomBeforeAppWrite = 0
        }
        loadingRestingPart = containedRestingInset(in: scrollView)
        loadingWritten = bottom
    }

    // [EN] The footer's part of the current `contentInset.bottom`: all of what it added while the value is the one it
    //      wrote
    //      (or was restored to it), else none, because the app's value replaced it and stays as written. Nothing is
    //      forgotten: a `+=` followed by the same `-=` brings the part back.
    // [CN] 当前 `contentInset.bottom` 中属于刷新尾的部分：值仍是刷新尾写入的值（或恢复为该值）时为其全部加入量，否则为零，因为应用
    //      的值已覆盖它并保持原样。记录不清除：`+=` 之后再做相同的 `-=`，该部分随之回来。
    private func containedRestingInset(in scrollView: UIScrollView) -> CGFloat {
        let loading = holdsLoadingInset ? lastBottomDelta : 0
        return abs(scrollView.contentInset.bottom - loading - writtenInset) < 0.5 ? restingInset : 0
    }

    private func reserveAtRest(_ value: CGFloat, in scrollView: UIScrollView) {
        let marked = markedInset(value, in: scrollView)
        let delta = marked - containedRestingInset(in: scrollView)
        if delta == 0 { return }
        updatingRestingInset = true
        restingInset = marked
        scrollView.cylInsetB += delta
        writtenInset = scrollView.contentInset.bottom
        updatingRestingInset = false
    }

    // [EN] The bottom inset and offset of the loading state. Without a tab bar the footer shows above the content's
    //      end;
    //      under one it stays in the bar's area (the spinner is behind the bar) and the last row stays at the bar's
    //      top.
    // [CN] 加载状态的底部 inset 与 offset。没有标签栏时刷新尾显示在内容末端之后；有标签栏时保持在标签栏区域内（指示器在标签栏后面），
    //      最后一行仍止于标签栏顶部。
    private func loadingLayout() -> (bottom: CGFloat, offset: CGFloat) {
        var room = cylH
        var bottom = cylH + scrollViewOriginalInset.bottom
        let underBar = scrollView.flatMap { roomUnderTabBar(in: $0, added: 0) }
        if let underBar = underBar, let scrollView = scrollView {
            room = underBar
            bottom = scrollView.cylInsetB + underBar
        }
        let deltaH = heightForContentBreakView
        if deltaH < 0 && room > 0 {
            bottom -= deltaH
        }
        guard underBar != nil, let scrollView = scrollView else { return (bottom, happenOffsetY + cylH) }
        // [EN] From the current inset: the one recorded before the first scroll may predate the safe area.
        // [CN] 按当前 inset 计算：首次滚动前记录的值可能早于安全区域。
        return (bottom, max(-scrollView.cylInsetT, scrollView.cylContentH - scrollView.cylH + bottom))
    }

    // [EN] YES when a paging scroll view rests between two pages, as UIKit's paging deceleration can leave it after the
    //      footer's refresh animation moved the offset (MJRefresh #1430: the page ended about 0.22 of a page off).
    // [CN] 分页滚动视图停在两页之间时为 YES；刷新尾的动画改动 offset 后，UIKit 的分页减速可能把它留在这种位置（MJRefresh #1430）。
    private var isBetweenPages: Bool {
        guard let scrollView = scrollView else { return false }
        let page = scrollView.cylH
        if page <= 0 { return false }
        let position = (scrollView.cylOffsetY + scrollView.cylInsetT) / page
        return abs(position - position.rounded()) > 0.001
    }

    // [EN] Moves a paging scroll view onto the nearest page inside its content. [CN] 把分页滚动视图移到内容范围内最近的一页。
    private func alignToNearestPage() {
        guard let scrollView = scrollView else { return }
        let page = scrollView.cylH
        if page <= 0 { return }
        let top = -scrollView.cylInsetT
        let maxOffset = max(top, scrollView.cylContentH - page + scrollView.cylInsetB)
        var aligned = top + ((scrollView.cylOffsetY - top) / page).rounded() * page
        aligned = min(max(aligned, top), maxOffset)
        if abs(aligned - scrollView.cylOffsetY) > 0.001 {
            scrollView.setContentOffset(CGPoint(x: scrollView.cylOffsetX, y: aligned), animated: false)
        }
    }

    // swiftlint:disable:next function_body_length - one ordered inset hand-back
    private func restoreBottomInsetAfterRefresh() {
        // [EN] A paging scroll view goes back to the page it showed before the refresh when the offset is still the
        //      refresh's own, or when it rests between pages (#1430); a page the caller chose, a drag or a deceleration is
        //      left alone. [CN] 分页滚动视图在 offset 仍是刷新设置的值、或停在两页之间时（#1430）回到刷新前的页面；调用方选定的页面、
        //      拖动中或减速中不做处理。
        var restorePagingOffset = false
        if let scrollView = scrollView {
            restorePagingOffset = scrollView.isPagingEnabled && !scrollView.isDragging && !scrollView.isDecelerating &&
                (abs(scrollView.cylOffsetY - pagingRefreshOffset) < 0.001 || isBetweenPages)
            // [EN] An app write in this run-loop turn has had no layout yet. [CN] 本轮运行循环中的应用写入还未经过布局。
            noteAppWrite(in: scrollView)
        }
        // [EN] The inset is given back below. [CN] 下面归还 inset。
        holdsLoadingInset = false
        appWroteOverLoading = false
        if !restorePagingOffset, let scrollView = scrollView, CYLRefreshOffsetDriver.isNeeded(for: scrollView), slowAnimationDuration > 0 {
            // FIX: issue #1627 / #1507: see offsetDriver.
            let from = scrollView.cylOffsetY
            scrollView.cylInsetB -= lastBottomDelta
            // FIX: issue MJRefresh#1146
            // [EN] New rows arrived: the offset is left to UIKit. With self-sizing rows, the next layout corrects it for the
            //      rows above that reloadData laid out at their estimate; a moving offset would override that and jump.
            // [CN] 有新数据时 offset 交给 UIKit。自适应行高下，下一次布局会按 reloadData 以预估值布局的上方各行修正它；逐帧移动 offset
            //      会覆盖这次修正而跳动。
            if scrollView.cylTotalDataCount() != lastRefreshCount {
                UIView.animate(withDuration: slowAnimationDuration, delay: 0, options: reboundAnimationOptions, animations: {
                    self.endRefreshingAnimationBeginAction?()
                    if self.isAutomaticallyChangeAlpha { self.alpha = 0.0 }
                }, completion: { _ in
                    self.pullingPercent = 0.0
                    self.endRefreshingCompletionBlock?()
                })
                return
            }
            let maxOffset = max(-scrollView.cylInsetT, scrollView.cylContentH - scrollView.cylH + scrollView.cylInsetB)
            scrollView.cylOffsetY = from
            UIView.animate(withDuration: slowAnimationDuration, delay: 0, options: reboundAnimationOptions, animations: {
                self.endRefreshingAnimationBeginAction?()
                if self.isAutomaticallyChangeAlpha { self.alpha = 0.0 }
            })
            offsetDriver.move(scrollView, from: from, to: min(from, maxOffset), duration: slowAnimationDuration) { [weak self] in
                guard let self = self else { return }
                self.pullingPercent = 0.0
                self.endRefreshingCompletionBlock?()
            }
            return
        }
        UIView.animate(withDuration: slowAnimationDuration, delay: 0, options: reboundAnimationOptions, animations: {
            self.endRefreshingAnimationBeginAction?()

            if let scrollView = self.scrollView {
                scrollView.cylInsetB -= self.lastBottomDelta
            }
            if restorePagingOffset {
                self.scrollView?.cylOffsetY = self.pagingRestingOffset
            }
            // 自动调整透明度
            if self.isAutomaticallyChangeAlpha { self.alpha = 0.0 }
        }, completion: { _ in
            self.pullingPercent = 0.0
            // [EN] Anything that moved it during the animation cannot leave it between pages.
            // [CN] 动画期间的其他改动也不会让它停在两页之间。
            if restorePagingOffset, let current = self.scrollView, current.isPagingEnabled, !current.isDragging,
               !current.isDecelerating {
                self.alignToNearestPage()
            }

            self.endRefreshingCompletionBlock?()
        })
    }

    // MARK: - 无更多数据：保持显示一段时间再回弹

    private func holdNoMoreData(for duration: TimeInterval) {
        holdingNoMoreData = true
        noMoreDataHoldToken &+= 1
        let token = noMoreDataHoldToken
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            guard let self = self, self.holdingNoMoreData, self.noMoreDataHoldToken == token else { return }
            self.holdingNoMoreData = false
            self.restoreBottomInsetAfterRefresh()
        }
    }

    private func endNoMoreDataHold() {
        if !holdingNoMoreData { return }
        holdingNoMoreData = false
        noMoreDataHoldToken &+= 1
        restoreBottomInsetAfterRefresh()
    }

    // MARK: - 获得scrollView的内容 超出 view 的高度

    private var heightForContentBreakView: CGFloat {
        guard let scrollView = scrollView else { return 0 }
        let h = scrollView.frame.size.height - scrollViewOriginalInset.bottom - scrollViewOriginalInset.top
        return scrollView.contentSize.height - h
    }

    // [EN] 刚好看到上拉刷新控件时的contentOffset.y: the offset where the footer starts to show (`CYLRefreshDrawnFooter` reads it).
    // [CN] 刚好看到上拉刷新控件时的contentOffset.y（`CYLRefreshDrawnFooter` 读取）。
    var happenOffsetY: CGFloat {
        let deltaH = heightForContentBreakView
        if deltaH > 0 {
            return deltaH - scrollViewOriginalInset.top
        } else {
            return -scrollViewOriginalInset.top
        }
    }

    // MARK: - Trigger mode

    private func recordDragStart() {
        guard let scrollView = scrollView, scrollView.panGestureRecognizer.state == .began else { return }
        dragStartedAtEdge = scrollView.cylOffsetY >= happenOffsetY - 0.5
    }

    /**
     * [EN] A fast release can open the second floor; a drag start records whether the list was at its bottom edge.
     * [CN] 快速松手可打开二楼；拖动开始时记录列表是否位于底部边缘。
     */
    open override func scrollViewPanStateDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewPanStateDidChange(change)
        if let scrollView = scrollView {
            let pan = scrollView.panGestureRecognizer
            // [EN] A pull past the close trigger closes the floor when the finger lifts, even at rest. [CN] 下拉超过关闭触发距离后，手指抬起（即使静止）即关闭二楼。
            if (pan.state == .ended || pan.state == .cancelled) && isSecondaryOpen && secondaryClosePending && !secondaryClosing {
                closeSecondary()
                return
            }
            if pan.state == .ended && secondaryVelocity > 0 && secondaryTriggerOffset > 0 && !isSecondaryOpen &&
                !isRefreshing && state != .noMoreData {
                // [EN] A fast release past the load trigger opens the second floor. [CN] 越过加载触发点后快速松手即打开二楼。
                let velocity = -pan.velocity(in: scrollView).y
                let pulled = scrollView.cylOffsetY - happenOffsetY
                if velocity >= secondaryVelocity && pulled >= cylH * triggerRate {
                    openSecondary()
                    return
                }
            }
        }
        recordDragStart()
    }

    // MARK: - Second floor

    private var secondaryHeight: CGFloat {
        if secondaryDimension > 0 { return secondaryDimension }
        let height = scrollView?.bounds.height ?? 0
        return max(cylH, height - scrollViewOriginalInset.top - scrollViewOriginalInset.bottom)
    }

    /**
     * [EN] The second floor's phases before the inherited ones. [CN] 二楼的阶段优先于继承的阶段。
     */
    open override var phase: CYLRefreshPhase {
        if secondaryClosing { return .secondaryClosing }
        if isSecondaryOpen { return .secondaryOpen }
        if secondaryArmed { return .secondaryArmed }
        return super.phase
    }

    // [EN] The floor's view sits right below the content, across the whole floor. [CN] 二楼视图紧贴内容下方，铺满整个二楼。
    private func placeSecondaryView() {
        guard let view = secondaryView, let scrollView = scrollView else { return }
        if view.superview !== scrollView { scrollView.insertSubview(view, belowSubview: self) }
        let top = max(scrollView.cylContentH,
                      scrollView.bounds.height - scrollViewOriginalInset.top - scrollViewOriginalInset.bottom)
        view.frame = CGRect(x: -scrollView.cylInsetL, y: top, width: scrollView.cylW, height: secondaryHeight)
    }

    /**
     * [EN] Places the second floor's view. [CN] 放置二楼视图。
     */
    open override func didAttach(to scrollView: UIScrollView) {
        super.didAttach(to: scrollView)
        placeSecondaryView()
    }

    /**
     * [EN] Removes the second floor's view. [CN] 移除二楼视图。
     */
    open override func willDetach(from scrollView: UIScrollView) {
        secondaryView?.removeFromSuperview()
        super.willDetach(from: scrollView)
    }

    /**
     * [EN] Opens the second floor (flutter_easy_refresh's `openFooterSecondary`). [CN] 打开二楼（对应 flutter_easy_refresh 的 `openFooterSecondary`）。
     */
    @objc open func openSecondary() {
        if isSecondaryOpen || scrollView == nil || isRefreshing { return }
        secondaryArmed = false
        if state == .pulling { state = .idle }
        placeSecondaryView()
        storedSecondaryOpen = true
        reportPhaseChange()
        let height = secondaryHeight
        let bottom = scrollViewOriginalInset.bottom + height
        let target = happenOffsetY + height
        UIView.animate(withDuration: slowAnimationDuration, animations: {
            self.scrollView?.cylInsetB = bottom
            self.scrollView?.contentOffset = CGPoint(x: self.scrollView?.cylOffsetX ?? 0, y: target)
        }, completion: { _ in
            self.secondaryOpenedBlock?()
        })
    }

    /**
     * [EN] Closes the second floor (flutter_easy_refresh's `closeFooterSecondary`). [CN] 关闭二楼（对应 flutter_easy_refresh 的 `closeFooterSecondary`）。
     */
    @objc open func closeSecondary() {
        if !isSecondaryOpen || secondaryClosing { return }
        secondaryClosing = true
        secondaryClosePending = false
        reportPhaseChange()
        let bottom = scrollViewOriginalInset.bottom
        let target = max(happenOffsetY, -scrollViewOriginalInset.top)
        UIView.animate(withDuration: slowAnimationDuration, animations: {
            self.scrollView?.cylInsetB = bottom
            self.scrollView?.contentOffset = CGPoint(x: self.scrollView?.cylOffsetX ?? 0, y: target)
        }, completion: { _ in
            self.secondaryClosing = false
            self.storedSecondaryOpen = false
            self.pullingPercent = 0
            self.reportPhaseChange()
            self.updateAutoHideVisibility()
            self.secondaryClosedBlock?()
        })
    }

    // [EN] While open: pulling the content down past the close trigger and releasing closes the floor.
    // [CN] 打开时：把内容下拉超过关闭触发距离再松手，即关闭二楼。
    private func followOpenSecondary() {
        if secondaryClosing { return }
        let openOffsetY = happenOffsetY + secondaryHeight
        let pulled = openOffsetY - (scrollView?.cylOffsetY ?? 0)
        if scrollView?.isDragging == true {
            secondaryClosePending = pulled >= secondaryCloseTriggerOffset
        } else if secondaryClosePending {
            closeSecondary()
        }
    }
}

// FIX: issue #1627 / #1507
// [EN] Moves a scroll view's offset frame by frame (ease in, ease out), then runs the completion. A drag, a new move or
//      stop() ends it where it is and runs the completion then, as an interrupted UIView animation does.
// [CN] 逐帧移动滚动视图的 offset（缓入缓出），结束后执行 completion。拖动、新的移动或 stop() 让它停在当前位置并立即执行
//      completion，与被打断的 UIView 动画一致。
// [EN] Used by CYLRefreshBackFooter and CYLRefreshHeader. [CN] CYLRefreshBackFooter 与 CYLRefreshHeader 使用。
final class CYLRefreshOffsetDriver: NSObject {
    private weak var scrollView: UIScrollView?
    private var link: CADisplayLink?
    private var from: CGFloat = 0
    private var to: CGFloat = 0
    private var duration: TimeInterval = 0
    private var start: CFTimeInterval = 0
    private var completion: (() -> Void)?

    var isMoving: Bool { link != nil }

    // FIX: issue #1627 / #1507 / MJRefresh #1568
    // [EN] YES when UIKit places views of the scroll view once per layout from its bounds, so an offset written inside a
    //      UIView animation leaves them behind while the bounds animate: the pinned section headers of a plain table or of
    //      a flow layout that pins headers or footers, and the background view of a table or collection view.
    // [CN] UIKit 每次布局按 bounds 放置滚动视图中的某些视图时为 YES：在 UIView 动画内写 offset 会让它们在 bounds 动画期间落在后面。
    //      包括 plain 表格及固定 header/footer 的 flow layout 的 section header，以及表格、collection view 的背景视图。
    static func isNeeded(for scrollView: UIScrollView) -> Bool {
        if let table = scrollView as? UITableView {
            return table.style == .plain || table.backgroundView != nil
        }
        if let collection = scrollView as? UICollectionView {
            if collection.backgroundView != nil { return true }
            if let layout = collection.collectionViewLayout as? UICollectionViewFlowLayout {
                return layout.sectionHeadersPinToVisibleBounds || layout.sectionFootersPinToVisibleBounds
            }
        }
        return false
    }

    func move(_ scrollView: UIScrollView, from: CGFloat, to: CGFloat, duration: TimeInterval,
              completion: @escaping () -> Void) {
        stop()
        self.scrollView = scrollView
        self.from = from
        self.to = to
        self.duration = duration
        self.completion = completion
        start = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        let done = completion
        completion = nil
        done?()
    }

    // [EN] Moves on to another target from where it is now. [CN] 从当前位置改为移向另一个目标。
    func retarget(to target: CGFloat) {
        guard let scrollView = scrollView, isMoving else { return }
        from = scrollView.contentOffset.y
        to = target
        start = CACurrentMediaTime()
    }

    @objc private func step(_ link: CADisplayLink) {
        guard let scrollView = scrollView, !scrollView.isDragging else {
            stop()
            return
        }
        let t = min(1, (CACurrentMediaTime() - start) / duration)
        let eased = t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2
        scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: from + (to - from) * CGFloat(eased))
        if t >= 1 {
            stop()
        }
    }
}
