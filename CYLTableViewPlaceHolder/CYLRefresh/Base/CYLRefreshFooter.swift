//
//  CYLRefreshFooter.swift
//  CYLRefresh
//
//  Created by MJ Lee on 15/3/5.
//  Copyright (c) 2015年 小码哥. All rights reserved.
//  上拉刷新控件
//

// [EN] Swift since 2026-11-20 (docs/Swift-Migration.md, step 11), with the same Objective-C API (the factories
//      `+footerWithRefreshingBlock:` / `+footerWithRefreshingTarget:refreshingAction:`, which Swift spells as the
//      initializers `init(refreshingBlock:)` / `init(refreshingTarget:refreshingAction:)` as before,
//      `endRefreshingWithNoMoreData`, the deprecated `noticeNoMoreData`, `resetNoMoreData`, `noMoreData` with its
//      `isNoMoreData` getter, `loadsAfterNoMoreData`, `ignoredScrollViewContentInsetBottom`, the deprecated
//      `automaticallyHidden`, and the `CYLRefreshNoMoreDataImage` methods `cyl_updateNoMoreDataImage:` /
//      `cyl_placeNoMoreDataImageBesideLabel:inset:size:`) and the same auto-hide below the bottom bars.
// [CN] 自 2026-11-20 起用 Swift 编写（docs/Swift-Migration.md 第 11 步），Objective-C API（工厂方法 `+footerWithRefreshingBlock:` /
//      `+footerWithRefreshingTarget:refreshingAction:`，Swift 仍写作初始化方法 `init(refreshingBlock:)` / `init(refreshingTarget:refreshingAction:)`；
//      `endRefreshingWithNoMoreData`、已废弃的 `noticeNoMoreData`、`resetNoMoreData`、getter 为 `isNoMoreData` 的 `noMoreData`、
//      `loadsAfterNoMoreData`、`ignoredScrollViewContentInsetBottom`、已废弃的 `automaticallyHidden`，以及 `CYLRefreshNoMoreDataImage` 的
//      `cyl_updateNoMoreDataImage:` / `cyl_placeNoMoreDataImageBesideLabel:inset:size:`）与底部栏下方的自动隐藏均不变。

import UIKit

// swiftlint:disable file_length - the tab bar area rules share the footer state they read

/**
 * [EN] The base class of the pull-up (load more) controls; set one as a scroll view's `cylFooter`.
 * [CN] 上拉加载更多控件的基类；设为滚动视图的 `cylFooter` 使用。
 */
@objc(CYLRefreshFooter)
open class CYLRefreshFooter: CYLRefreshComponent {

    // [EN] The view of `cyl_updateNoMoreDataImage:`. [CN] `cyl_updateNoMoreDataImage:` 的视图。
    fileprivate weak var noMoreDataImageView: UIImageView?
    private var storedAutomaticallyHidden = false
    // [EN] `tabBarOverlap` inside `sharingTabBarOverlap`: computed once, reused, dropped when the outermost one ends.
    // [CN] `sharingTabBarOverlap` 内的 `tabBarOverlap`：只计算一次并复用，最外层结束时丢弃。
    fileprivate var overlapSharers = 0
    fileprivate var sharedOverlap: CGFloat??

    // MARK: - Factories

    /**
     * [EN] Creates a footer that calls `refreshingBlock` when it loads (Objective-C `+footerWithRefreshingBlock:`).
     * [CN] 创建footer，加载时调用 `refreshingBlock`（Objective-C 的 `+footerWithRefreshingBlock:`）。
     */
    public convenience init(refreshingBlock: @escaping CYLRefreshComponentAction) {
        self.init()
        self.refreshingBlock = refreshingBlock
    }

    /**
     * [EN] Creates a footer that sends `action` to `target` when it loads (Objective-C
     *      `+footerWithRefreshingTarget:refreshingAction:`).
     * [CN] 创建footer，加载时向 `target` 发送 `action`（Objective-C 的 `+footerWithRefreshingTarget:refreshingAction:`）。
     */
    public convenience init(refreshingTarget target: Any, refreshingAction action: Selector) {
        self.init()
        setRefreshingTarget(target, refreshingAction: action)
    }

    /**
     * [EN] Objective-C: `+footerWithRefreshingBlock:`; returns an instance of the class it is sent to.
     * [CN] Objective-C：`+footerWithRefreshingBlock:`；返回接收消息的类的实例。
     */
    @objc(footerWithRefreshingBlock:)
    @available(swift, obsoleted: 1, message: "Use init(refreshingBlock:)")
    open class func objcFooter(refreshingBlock: @escaping CYLRefreshComponentAction) -> Self {
        let cmp = self.init()
        cmp.refreshingBlock = refreshingBlock
        return cmp
    }

    /**
     * [EN] Objective-C: `+footerWithRefreshingTarget:refreshingAction:`; returns an instance of the class it is sent to.
     * [CN] Objective-C：`+footerWithRefreshingTarget:refreshingAction:`；返回接收消息的类的实例。
     */
    @objc(footerWithRefreshingTarget:refreshingAction:)
    @available(swift, obsoleted: 1, message: "Use init(refreshingTarget:refreshingAction:)")
    open class func objcFooter(refreshingTarget target: Any, refreshingAction action: Selector) -> Self {
        let cmp = self.init()
        cmp.setRefreshingTarget(target, refreshingAction: action)
        return cmp
    }

    // MARK: - Public API

    /**
     * [EN] Shows that all data is loaded (`CYLRefreshStateNoMoreData`); from another thread it switches on the main queue.
     * [CN] 提示没有更多的数据；在其他线程调用时切换到主队列执行。
     */
    @objc open func endRefreshingWithNoMoreData() {
        if Thread.isMainThread {
            state = .noMoreData
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.state = .noMoreData
            }
        }
    }

    /**
     * [EN] Deprecated: does the same as `endRefreshingWithNoMoreData`; use that instead.
     * [CN] 已废弃：与 `endRefreshingWithNoMoreData` 作用相同，请改用它。
     */
    @available(*, deprecated, message: "使用endRefreshingWithNoMoreData")
    @objc open func noticeNoMoreData() {
        endRefreshingWithNoMoreData()
    }

    /**
     * [EN] Leaves the no-more-data state (back to idle); from another thread it switches on the main queue.
     * [CN] 重置没有更多的数据（消除没有更多数据的状态）；在其他线程调用时切换到主队列执行。
     */
    @objc open func resetNoMoreData() {
        if Thread.isMainThread {
            state = .idle
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.state = .idle
            }
        }
    }

    /**
     * [EN] YES while the footer shows that all data is loaded (`CYLRefreshStateNoMoreData`).
     * [CN] 加载尾显示已全部加载（`CYLRefreshStateNoMoreData`）时为 YES。
     */
    @objc(noMoreData)
    open var isNoMoreData: Bool {
        @objc(isNoMoreData) get { state == .noMoreData }
    }

    /**
     * [EN] Pulling past the end loads again after "no more data": the footer resets and refreshes
     *      (flutter_easy_refresh's `canLoadAfterNoMore`). Default NO.
     * [CN] “无更多数据”后拉过底部仍会再次加载：加载尾重置并开始刷新（对应 flutter_easy_refresh 的 `canLoadAfterNoMore`）。默认 NO。
     */
    @objc open var loadsAfterNoMoreData = false

    /**
     * [EN] How much of the scroll view's bottom content inset to ignore (points).
     * [CN] 忽略多少scrollView的contentInset的bottom。
     */
    @objc open var ignoredScrollViewContentInsetBottom: CGFloat = 0

    /**
     * [EN] Deprecated and without effect: show and hide the footer yourself. Default NO.
     * [CN] 自动根据有无数据来显示和隐藏（有数据就显示，没有数据隐藏。默认是NO）；已废弃，请自行控制footer的显示和隐藏。
     */
    @available(*, deprecated, message: "已废弃此属性，开发者请自行控制footer的显示和隐藏")
    @objc(automaticallyHidden)
    open var isAutomaticallyHidden: Bool {
        @objc(isAutomaticallyHidden) get { storedAutomaticallyHidden }
        @objc(setAutomaticallyHidden:) set { storedAutomaticallyHidden = newValue }
    }

    // MARK: - Overrides of CYLRefreshComponent

    /**
     * [EN] Sets the footer's height. [CN] 设置自己的高度。
     */
    open override func prepare() {
        super.prepare()

        // 设置自己的高度
        cylH = CYLRefreshFooterHeight
    }

    /**
     * [EN] Sets the footer as `scrollView.cylFooter` and returns it. [CN] 设为 `scrollView.cylFooter` 并返回自身。
     */
    open override func link(to scrollView: UIScrollView) -> Self {
        scrollView.cylFooter = self
        return self
    }

    // MARK: - Auto-hide

    /**
     * [EN] Idle (or showing "no more data") and wholly below the bottom bars' edge, where a glass tab bar would show it.
     * [CN] 空闲（或显示“无更多数据”）且完全位于底部栏边缘之下，即玻璃 tab bar 会透出它的位置。
     */
    open override func isReadyToAutoHide() -> Bool {
        if state != .idle && state != .noMoreData { return false }
        guard let scrollView = scrollView else { return true }
        let visibleBottom = scrollView.cylOffsetY + scrollView.bounds.height - scrollViewOriginalInset.bottom
        return frame.minY >= visibleBottom - 0.5
    }

    /**
     * [EN] Also applies `autoHideRefresh` again. [CN] 同时重新应用 `autoHideRefresh`。
     */
    open override func scrollViewContentOffsetDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentOffsetDidChange(change)
        updateAutoHideVisibility()
    }

    /**
     * [EN] Also applies `autoHideRefresh` again. [CN] 同时重新应用 `autoHideRefresh`。
     */
    open override func scrollViewContentSizeDidChange(_ change: [AnyHashable: Any]?) {
        super.scrollViewContentSizeDidChange(change)
        updateAutoHideVisibility()
    }

    /**
     * [EN] Also applies `autoHideRefresh` again. [CN] 同时重新应用 `autoHideRefresh`。
     */
    open override var state: CYLRefreshState {
        get { super.state }
        set {
            super.state = newValue
            updateAutoHideVisibility()
        }
    }

    /**
     * [EN] Also applies `autoHideRefresh` again. [CN] 同时重新应用 `autoHideRefresh`。
     */
    open override func placeSubviews() {
        super.placeSubviews()
        updateAutoHideVisibility()
    }
}

// [EN] Under a tab bar the footer's area is the bar's area (docs/Refresh-Styles.md, "footer area under a tab bar").
// [CN] 位于标签栏上方时，刷新尾区域就是标签栏区域（docs/Refresh-Styles.md“标签栏下的刷新尾区域”）。
extension CYLRefreshFooter {

    // [EN] With inset adjustment off under a tab bar, the footer leaves the inset this far below the height it
    //      reserves. The app's write of that height then differs from the footer's own value, while writing back the
    //      inset that is there (`contentInset.top = contentInset.top`) does not. Too small to see; a power of two, so
    //      sums stay exact.
    // [CN] 标签栏上方且关闭 inset 调整时，刷新尾让 inset 比其预留高度小这么多。应用写入该高度时即与刷新尾自己的值不同，而原样写回现有
    //      inset（`contentInset.top = contentInset.top`）则不会。小到看不见；取 2 的幂，使加减保持精确。
    private static let insetMark: CGFloat = 1.0 / 1024

    // [EN] `value` as the footer reserves it in `scrollView`, carrying `insetMark` where an app write must be told
    //      apart.
    // [CN] 刷新尾在 `scrollView` 中实际预留的 `value`，需要区分应用写入时带上 `insetMark`。
    func markedInset(_ value: CGFloat, in scrollView: UIScrollView) -> CGFloat {
        guard value > 0, scrollView.contentInsetAdjustmentBehavior == .never, tabBarOverlap(of: scrollView) != nil
        else { return value }
        return value - Self.insetMark
    }

    // [EN] Whether `bottom` is the unmarked height of the marked value `written`, outside a library `cylInsetB` write:
    //      the app wrote it.
    // [CN] 在本库 `cylInsetB` 写入之外，`bottom` 是否为带标记值 `written` 去掉标记后的高度：说明是应用写入的。
    func isUnmarked(_ bottom: CGFloat, of written: CGFloat) -> Bool {
        !UIScrollView.cylIsWritingSideInset && abs(bottom - written - Self.insetMark) < Self.insetMark / 2
    }

    // [EN] Whether `bottom` still carries `insetMark`, i.e. lies that far below a pixel: the app changed the footer's
    //      value by whole pixels (`+=`, `-=`). Any other off-pixel value (100.5 at 3x) is the app's own.
    // [CN] `bottom` 是否仍带有 `insetMark`（比某个像素值小这么多）：说明应用是按整像素在刷新尾的值上增减（`+=`、`-=`）。其他不落在
    //      像素上的值（3x 下的 100.5）是应用自己的值。
    func carriesInsetMark(_ bottom: CGFloat, in scrollView: UIScrollView) -> Bool {
        let traits = scrollView.traitCollection.displayScale
        let scale = traits > 0 ? traits : UIScreen.main.scale
        let pixels = (bottom + Self.insetMark) * scale
        return abs(pixels - pixels.rounded()) < scale * Self.insetMark / 2
    }

    // [EN] The bottom inset the footer must add on top of what `scrollView` already has, `added` being the part the
    //      footer itself has added; nil when the view is not under a tab bar.
    // [CN] 刷新尾需要在 `scrollView` 现有底部 inset 之上再增加多少；`added` 为刷新尾自己已增加的部分；不在标签栏下时为 nil。
    func roomUnderTabBar(in scrollView: UIScrollView, added: CGFloat) -> CGFloat? {
        guard let overlap = tabBarOverlap(of: scrollView) else { return nil }
        let others = scrollView.cylInsetB - added
        // [EN] A toolbar or an input bar made with `additionalSafeAreaInsets` sits in the safe area above a visible
        //      bar: the footer needs its own height above it. A taller safe area alone proves nothing (iOS 26 in
        //      landscape).
        //      With inset adjustment off the safe area is not part of the insets, so it does not count.
        // [CN] 工具栏或用 `additionalSafeAreaInsets` 做的输入栏位于可见标签栏上方的安全区域内：刷新尾需要在其上方占自身高度。仅安全区域
        //      更高说明不了什么（iOS 26 横屏）。关闭 inset 调整时安全区域不计入 inset，因此不算。
        if scrollView.contentInsetAdjustmentBehavior != .never && scrollView.safeAreaInsets.bottom > overlap + 0.5
            && hasContentAboveTheTabBar(scrollView) { return cylH }
        // [EN] The app's own inset, at least as tall as the footer (keyboard, a toolbar) and on top of what the bar
        //      covers,
        //      holds something above the bar: the footer needs its own height there. A smaller one is only spacing.
        // [CN] 应用自己设置、不小于刷新尾高度、且叠加在标签栏覆盖范围之上的 inset（键盘、工具栏）在标签栏上方放有内容：
        //      刷新尾需要自身高度。更小的 inset 只是间距。
        if scrollView.contentInset.bottom - added >= cylH && others > overlap + 0.5 { return cylH }
        // [EN] The footer's own `insetMark` is not a shortfall to fill.
        // [CN] 刷新尾自己的 `insetMark` 不算需要补足的缺口。
        if overlap - others >= Self.insetMark * 1.5 { return overlap - others }
        return -excessSafeArea(of: scrollView, over: overlap, without: added)
    }

    // [EN] A hidden footer reserves no height of its own. It still adds the part of the bar that nothing else covers
    //      (inset adjustment off, or an opaque bar over a page that extends below it), so the last row stays above the
    //      bar; `own` is its part of the current inset. With inset adjustment off the safe area is not in the insets.
    // [CN] 隐藏的刷新尾不为自身高度保留空间，但仍补上没有其他来源覆盖的标签栏部分（关闭 inset 调整，或不透明标签栏下方的延伸
    //      页面），使最后一行停在标签栏上方；`own` 为它在当前 inset 中的部分。关闭 inset 调整时安全区域不计入 inset。
    func barShortfall(in scrollView: UIScrollView, without own: CGFloat) -> CGFloat {
        guard let overlap = tabBarOverlap(of: scrollView) else { return 0 }
        guard scrollView.contentInsetAdjustmentBehavior == .never || scrollView.safeAreaInsets.bottom < overlap - 0.5
        else { return -excessSafeArea(of: scrollView, over: overlap, without: own) }
        return max(0, overlap - (scrollView.cylInsetB - own))
    }

    // [EN] How much the system's safe area exceeds the bar in landscape (UIKit can keep the portrait 83 under a 64 pt
    //      bar). The footer takes it back only when the app has no inset of its own (`own` is the footer's part) and
    //      nothing else explains the safe area: `additionalSafeAreaInsets`, a toolbar or a tab accessory.
    // [CN] 横屏时系统安全区域超出标签栏的高度（64 pt 标签栏下 UIKit 可能保留竖屏的 83）。仅当应用没有自己的 inset（`own` 为刷新尾
    //      部分）且安全区域没有其他来源（`additionalSafeAreaInsets`、工具栏、标签栏附属视图）时，刷新尾才扣回这部分。
    func excessSafeArea(of scrollView: UIScrollView, over overlap: CGFloat, without own: CGFloat) -> CGFloat {
        let excess = scrollView.safeAreaInsets.bottom - overlap
        guard excess > 0.5, overlap > 0, scrollView.contentInsetAdjustmentBehavior != .never,
              scrollView.traitCollection.verticalSizeClass == .compact,
              abs(scrollView.contentInset.bottom - own) < 0.5, !hasContentAboveTheTabBar(scrollView) else { return 0 }
        var responder: UIResponder? = scrollView
        while let next = responder?.next, !(next is UIViewController) { responder = next }
        guard let tabs = (responder?.next as? UIViewController)?.tabBarController, !tabs.tabBar.isHidden else {
            return 0
        }
        // [EN] By key: `bottomAccessory` needs the iOS 26 SDK. [CN] 用键名读取：`bottomAccessory` 需要 iOS 26 SDK。
        let accessory = "bottomAccessory"
        if tabs.responds(to: NSSelectorFromString(accessory)) && tabs.value(forKey: accessory) != nil { return 0 }
        return excess
    }

    // [EN] Runs `body` with one `tabBarOverlap` of this footer's scroll view: it walks the responder chain and, under a
    //      replaced bar, the page's views, and one offset change asks several times. `body` must not move the bar.
    // [CN] 在 `body` 内本刷新尾滚动视图的 `tabBarOverlap` 只计算一次：它会遍历响应链（自绘标签栏下还遍历页面视图），而一次
    //      offset 变化会多次询问。`body` 不得移动标签栏。
    func sharingTabBarOverlap(_ body: () -> Void) {
        overlapSharers += 1
        defer {
            overlapSharers -= 1
            if overlapSharers == 0 { sharedOverlap = nil }
        }
        body()
    }

    // [EN] Whether the page under a visible tab bar adds its own bottom safe area: `additionalSafeAreaInsets` or a
    //      shown navigation toolbar. A hidden bar's additional inset is the replaced bar itself (`tabBarOverlap`).
    // [CN] 可见标签栏下的页面是否自己增加了底部安全区域：`additionalSafeAreaInsets` 或显示中的导航工具栏。标签栏隐藏时的额外 inset
    //      就是替代它的自绘标签栏（见 `tabBarOverlap`）。
    private func hasContentAboveTheTabBar(_ scrollView: UIScrollView) -> Bool {
        var responder: UIResponder? = scrollView
        while let next = responder?.next, !(next is UIViewController) { responder = next }
        guard let owner = responder?.next as? UIViewController, let tabs = owner.tabBarController,
              !tabs.tabBar.isHidden else { return false }
        var page: UIViewController? = owner
        while let current = page, current !== tabs {
            if current.additionalSafeAreaInsets.bottom > 0 { return true }
            if let navigation = current as? UINavigationController, !navigation.isToolbarHidden { return true }
            page = current.parent
        }
        return false
    }

    // [EN] How far a bottom tab bar covers `scrollView`; 0 when the view stops at the bar (opaque bar), nil when the
    //      view
    //      is not under a bar (no bar, a pushed page that hides it, a view that ends above it).
    //      A container may hide the system bar and draw its own in the same place (CYLTabBarController's flat style):
    //      the selected page then gets that bar as `additionalSafeAreaInsets`. A hidden system bar alone is no bar,
    //      also when the view ends where it would start (an input bar of the page's own). An input bar the page adds
    //      with `additionalSafeAreaInsets` is a view of the page below its safe area: no tab bar either.
    // [CN] 底部标签栏盖住 `scrollView` 的高度；视图止于标签栏顶部（不透明标签栏）时为 0，视图不在标签栏下（没有标签栏、
    //      push 的页面隐藏了标签栏、视图止于标签栏上方）时为 nil。
    //      容器可能隐藏系统标签栏并在原处自绘（CYLTabBarController 的扁平样式）：这时选中页面通过
    //      `additionalSafeAreaInsets` 得到标签栏高度。只隐藏系统标签栏则没有标签栏，即使视图恰好止于其原起点（页面
    //      自己的输入栏）。页面用 `additionalSafeAreaInsets` 加的输入栏是页面自身位于安全区域下方的视图，同样不算标签栏。
    func tabBarOverlap(of scrollView: UIScrollView) -> CGFloat? {
        guard overlapSharers > 0, scrollView === self.scrollView else { return measuredTabBarOverlap(of: scrollView) }
        if let shared = sharedOverlap { return shared }
        let overlap = measuredTabBarOverlap(of: scrollView)
        sharedOverlap = .some(overlap)
        return overlap
    }

    private func measuredTabBarOverlap(of scrollView: UIScrollView) -> CGFloat? {
        // [EN] A driven layout's own scroll view is not the app's list: the host feeds the pull from the view's edge,
        //      so a part reserved for the bar would move the arming point and the loading position.
        // [CN] 驱动布局的自有滚动视图不是应用的列表：宿主从视图边缘输入拉动，为标签栏预留会改变就绪点和加载位置。
        if scrollView is CYLRefreshDrivenScrollView { return nil }
        var responder: UIResponder? = scrollView
        while let next = responder?.next, !(next is UIViewController) { responder = next }
        guard let owner = responder?.next as? UIViewController, let tabs = owner.tabBarController,
              let window = scrollView.window, let container = scrollView.superview else { return nil }
        var page = owner
        while page !== tabs {
            // [EN] UIKit keeps the bar hidden for every page pushed on top of one that hides it.
            // [CN] 某页面隐藏标签栏后，在它之上 push 的页面标签栏仍然隐藏。
            if let stack = page.navigationController?.viewControllers, let index = stack.firstIndex(of: page),
               stack[1..<max(1, index + 1)].contains(where: { $0.hidesBottomBarWhenPushed }) { return nil }
            guard let parent = page.parent, parent !== tabs else { break }
            page = parent
        }
        let bar = tabs.tabBar
        guard bar.window === window || bar.isHidden, let barContainer = bar.superview else { return nil }
        let barFrame = barContainer.convert(bar.frame, to: nil)
        let viewFrame = container.convert(scrollView.frame, to: nil)
        // [EN] A bar at the top (iPad) or below the tab controller, or a view that ends above the bar, is not under it.
        //      The tab controller's view, not the window: it can end above the window's bottom (embedded).
        // [CN] 顶部标签栏（iPad）、已移出标签控制器的标签栏，或止于标签栏上方的视图，都不算。以标签控制器的视图而非窗口为准：
        //      它可能止于窗口底部之上（嵌入）。
        let area = tabs.viewIfLoaded.map { $0.convert($0.bounds, to: nil) } ?? window.bounds
        let barAtBottom = barFrame.minY < area.maxY - 0.5 && barFrame.maxY >= area.maxY - 0.5
            && barFrame.minY > area.midY && viewFrame.maxY >= barFrame.minY - 0.5
        if !bar.isHidden {
            // [EN] A list reaching below the tab controller: what lies below that controller is not under the bar.
            // [CN] 列表延伸到标签控制器下方时：该控制器下方的部分不算被标签栏盖住。
            let shownBottom = min(viewFrame.maxY, area.maxY)
            return barAtBottom ? coveredByVisibleBar(bar, top: barFrame.minY, viewBottom: shownBottom) : nil
        }
        // [EN] A replaced bar: only for a view that reaches the page's safe area edge, not one that ends above it.
        // [CN] 自绘标签栏：仅限到达页面安全区域下缘的视图，止于其上方的视图不算。
        if page.additionalSafeAreaInsets.bottom > 0 {
            let pageBottom = page.view.convert(page.view.bounds, to: nil).maxY
            let safeBottom = pageBottom - page.view.safeAreaInsets.bottom
            if viewFrame.maxY >= safeBottom - 0.5
                && !hasOwnBar(in: page.view, under: safeBottom, above: pageBottom, minWidth: page.view.bounds.width / 2)
                && !hasPinnedBar(on: page.view, under: safeBottom, above: pageBottom,
                                 minWidth: page.view.bounds.width / 2)
                && !hasContentAboveTheReplacedBar(from: owner, to: page, in: tabs) {
                // [EN] A list ending at the drawn bar's top (no safe area of its own) clips a footer put in the
                //      bar's area: no bar for the footer. The hidden system bar says nothing about the drawn one.
                // [CN] 止于自绘标签栏顶部（自身没有底部安全区域）的列表会裁掉放进标签栏区域的刷新尾：视为没有标签栏。隐藏的系统标签栏
                //      无法说明自绘栏是否透明。
                return scrollView.safeAreaInsets.bottom < 0.5 ? nil : scrollView.safeAreaInsets.bottom
            }
            return nil
        }
        return coveredByUnsignalledBar(in: tabs, over: scrollView, viewFrame: viewFrame, area: area)
    }

    // [EN] A replaced bar that no `additionalSafeAreaInsets` announces: with the system bar hidden, a view of the tab
    //      controller's own view (not the one holding the list) that starts in its lower half, reaches its bottom edge
    //      and is at least half as wide. A narrower view (a raised button) or a list ending above it is no bar.
    // [CN] 没有用 `additionalSafeAreaInsets` 声明的自绘标签栏：系统标签栏隐藏时，标签控制器视图上（不含列表所在视图）起点位于
    //      下半部、到达其下缘且宽度不小于一半的视图。更窄的视图（凸起按钮）或止于其上方的列表不算。
    private func coveredByUnsignalledBar(in tabs: UITabBarController, over scrollView: UIScrollView,
                                         viewFrame: CGRect, area: CGRect) -> CGFloat? {
        let tops = tabs.view.subviews.compactMap { view -> CGFloat? in
            guard !view.isHidden, view.alpha >= 0.01, !(view is UITabBar), !tabs.tabBar.isDescendant(of: view),
                  !scrollView.isDescendant(of: view) else { return nil }
            let frame = tabs.view.convert(view.frame, to: nil)
            guard frame.maxY >= area.maxY - 0.5, frame.minY > area.midY, frame.minY < area.maxY - 0.5,
                  frame.width >= area.width / 2 else { return nil }
            return frame.minY
        }
        guard let top = tops.min() else { return nil }
        let covered = min(viewFrame.maxY, area.maxY) - top
        return covered > 0.5 ? covered : nil
    }

    // [EN] A list ending at a translucent bar's top (pinned to the safe area) clips a footer put in the bar's area: no
    //      bar for the footer. `isTranslucent` is what lets a list reach under the bar at all.
    // [CN] 止于半透明标签栏顶部的列表（固定到安全区域）会裁掉放进标签栏区域的刷新尾：对刷新尾视为没有标签栏。
    //      `isTranslucent` 决定列表能否延伸到标签栏下方。
    private func coveredByVisibleBar(_ bar: UITabBar, top: CGFloat, viewBottom: CGFloat) -> CGFloat? {
        let covered = max(0, viewBottom - top)
        return covered < 0.5 && bar.isTranslucent ? nil : covered
    }

    // [EN] Under a hidden system bar, only the tab's own child (`page`) carries the drawn bar's inset. A further
    //      `additionalSafeAreaInsets` below it, or a shown navigation toolbar, is content above that bar. The selected
    //      controller is skipped: in the More list the drawn bar's inset is on it too.
    // [CN] 系统标签栏隐藏时，只有标签页的直接子控制器（`page`）带有自绘标签栏的 inset。其下层再加的 `additionalSafeAreaInsets`，
    //      或显示中的导航工具栏，都是自绘栏上方的内容。跳过选中控制器：More 列表中它同样带有自绘栏的 inset。
    private func hasContentAboveTheReplacedBar(from owner: UIViewController, to page: UIViewController,
                                               in tabs: UITabBarController) -> Bool {
        var current: UIViewController? = owner
        while let controller = current, controller !== tabs {
            if controller !== page && controller !== tabs.selectedViewController
                && controller.additionalSafeAreaInsets.bottom > 0 { return true }
            if let navigation = controller as? UINavigationController, !navigation.isToolbarHidden { return true }
            if controller === page { break }
            current = controller.parent
        }
        return false
    }

    // [EN] Whether `view` shows a view of its own wholly below `edge` (window coordinates), at least `minWidth` wide:
    //      an input bar of the page. One that starts at or below `bottom`, the page's bottom edge, is parked off the
    //      page (a sheet, a toast): no bar. A drawn tab bar belongs to the tab bar
    //      controller, outside the page. Scroll views
    //      are not searched: their content reaches below the edge (`hasPinnedBar` handles a page that is one).
    // [CN] `view` 是否有整体位于 `edge`（窗口坐标）下方、宽度不小于 `minWidth` 的自身视图，即页面的输入栏。自绘标签栏属于
    //      标签栏控制器，不在页面内。起点在页面下缘 `bottom` 处或其下方的视图停放在页面之外（sheet、toast），不算输入栏。
    //      不搜索滚动视图：其内容本就延伸到该边缘下方（页面本身是滚动视图时见 `hasPinnedBar`）。
    private func hasOwnBar(in view: UIView, under edge: CGFloat, above bottom: CGFloat, minWidth: CGFloat) -> Bool {
        if view is UIScrollView { return false }
        return view.subviews.contains { subview in
            if subview.isHidden || subview.alpha < 0.01 { return false }
            let frame = view.convert(subview.frame, to: nil)
            if !(subview is UIScrollView), frame.minY >= edge - 0.5, frame.minY < bottom - 0.5,
               frame.height > 0.5, frame.width >= minWidth {
                return true
            }
            return hasOwnBar(in: subview, under: edge, above: bottom, minWidth: minWidth)
        }
    }

    // [EN] An input bar pinned to a scroll-view page: a direct subview whose top or bottom is constrained to the bottom
    //      of the frame or safe area layout guide, placed under `edge`. Its position comes from that constraint: a
    //      scroll is reported before Auto Layout moves the bar, so its frame is stale then. Others are not recognized.
    //      One that starts at or below `pageBottom` is parked off the page.
    // [CN] 固定在滚动视图页面上的输入栏：直接子视图，顶部或底部约束到 frame 或安全区域布局参考线的底部，且位于 `edge`
    //      之下。位置由该约束推算：滚动通知早于自动布局移动输入栏，此时它的 frame 是旧值。其他摆放方式不被识别。
    //      起点在页面下缘 `pageBottom` 处或其下方的视图停放在页面之外。
    private func hasPinnedBar(on view: UIView, under edge: CGFloat, above pageBottom: CGFloat,
                              minWidth: CGFloat) -> Bool {
        guard let list = view as? UIScrollView else { return false }
        let frameBottom = list.convert(list.bounds, to: nil).maxY
        return list.constraints.contains { pin in
            let barFirst = pin.firstItem is UIView
            guard let bar = (barFirst ? pin.firstItem : pin.secondItem) as? UIView, bar.superview === list,
                  !bar.isHidden, bar.alpha >= 0.01, bar.frame.height > 0.5, bar.frame.width >= minWidth,
                  (barFirst ? pin.secondAttribute : pin.firstAttribute) == .bottom else { return false }
            let barEdge = barFirst ? pin.firstAttribute : pin.secondAttribute
            let guide = barFirst ? pin.secondItem : pin.firstItem
            var bottom = frameBottom
            if guide === list.safeAreaLayoutGuide {
                bottom -= list.safeAreaInsets.bottom
            } else if guide !== list.frameLayoutGuide {
                return false
            }
            bottom += barFirst ? pin.constant : -pin.constant
            guard barEdge == .top || barEdge == .bottom else { return false }
            let top = bottom - (barEdge == .bottom ? bar.frame.height : 0)
            return top >= edge - 0.5 && top < pageBottom - 0.5
        }
    }
}

/**
 * [EN] The image shown beside the text in the no-more-data state, kept once for both normal footers
 *      (`CYLRefreshAutoNormalFooter` / `CYLRefreshBackNormalFooter`, whose `noMoreDataImage` uses it).
 * [CN] 无更多数据状态时显示在文字旁的图片，为两种 Normal 尾部统一实现（`CYLRefreshAutoNormalFooter` / `CYLRefreshBackNormalFooter` 的
 *      `noMoreDataImage` 使用它）。
 */
extension CYLRefreshFooter {

    /**
     * [EN] Shows `image` only in the no-more-data state (nil hides it); call when the image or the state changes.
     * [CN] 仅在无更多数据状态时显示 `image`（nil 表示隐藏）；图片或状态变化时调用。
     */
    @objc(cyl_updateNoMoreDataImage:)
    public func updateNoMoreDataImage(_ image: UIImage?) {
        let show = image != nil && state == .noMoreData
        if show && noMoreDataImageView == nil {
            // [EN] A system UIImageView, not CYLPlaceholderView: it sits beside stateLabel in place of the system
            //      arrow / spinner views of the classic footers and shows one small image with no title.
            // [CN] 用系统 UIImageView 而不是 CYLPlaceholderView：它代替经典刷新尾的系统箭头 / 菊花，放在 stateLabel 旁边，只显示一张小图、没有标题。
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFit
            imageView.isAccessibilityElement = false
            addSubview(imageView)
            noMoreDataImageView = imageView
        }
        noMoreDataImageView?.image = image
        noMoreDataImageView?.isHidden = !show
        setNeedsLayout()
    }

    /**
     * [EN] Places the image left of `label`'s text (`inset` apart), at `size` or, when zero, the image's own size; call
     *      from `placeSubviews`. [CN] 把图片放在 `label` 文字左侧（间距 `inset`），尺寸为 `size`，为零时使用图片自身尺寸；在 `placeSubviews` 中调用。
     */
    @objc(cyl_placeNoMoreDataImageBesideLabel:inset:size:)
    public func placeNoMoreDataImage(besideLabel label: UILabel?, inset: CGFloat, size: CGSize) {
        guard let imageView = noMoreDataImageView, !imageView.isHidden else { return }
        imageView.cylSize = (size.width > 0 && size.height > 0) ? size : (imageView.image?.size ?? .zero)
        var centerX = cylW * 0.5
        if let label = label, !label.isHidden { centerX -= inset + label.cylTextWidth() * 0.5 }
        imageView.center = CGPoint(x: centerX, y: cylH * 0.5)
    }
}
