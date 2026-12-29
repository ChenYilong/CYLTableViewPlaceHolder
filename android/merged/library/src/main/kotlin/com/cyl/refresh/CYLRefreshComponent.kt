@file:Suppress("FunctionNaming") // cyl_ prefix and iOS-parity names, a documented project convention (AGENTS.md)
package com.cyl.refresh

import android.content.Context
import android.view.HapticFeedbackConstants
import android.view.MotionEvent import android.view.View import android.view.ViewGroup import androidx.recyclerview.widget.RecyclerView
import com.cyl.refresh.merged.R
import com.cyl.refresh.classics.ClassicsAbstract
import com.cyl.refresh.footer.ClassicsFooter
import com.cyl.refresh.header.ClassicsHeader
import com.cyl.refresh.layout.CYLRefreshLayout
import com.cyl.refresh.layout.api.RefreshComponent
import com.cyl.refresh.layout.api.RefreshFooter
import com.cyl.refresh.layout.api.RefreshHeader
import com.cyl.refresh.layout.api.RefreshLayout
import com.cyl.refresh.layout.constant.RefreshState
import com.cyl.refresh.layout.constant.SpinnerStyle
import com.cyl.refresh.layout.simple.SimpleComponent
import com.cyl.refresh.layout.listener.ScrollBoundaryDecider import com.cyl.refresh.layout.simple.SimpleMultiListener import com.cyl.refresh.layout.util.CYLRefreshUtil
import com.cyl.refresh.layout.util.canScrollDownPastPadding
import java.util.Date
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.math.max

/** Converts the seconds of the iOS-parity API to the milliseconds Android takes. */
internal const val CYL_MILLIS_PER_SECOND = 1000

/**
 * The iOS `CYLRefreshComponent` on Android (docs/Android-API-Map.md): the API both a header and a footer share, with
 * the iOS names, on top of CYLRefreshLayout. On iOS a component is attached to a scroll view; on Android it is attached
 * to the [CYLRefreshLayout] that wraps the content ([attach], or `refreshLayout.cyl_header` / `cyl_footer`), and
 * [view] is the CYLRefreshLayout header or footer it shows.
 */
/**
 * Runs [block] once the layout is back at rest (its state None), checking every 50 ms for up to 5 s: the hand-off of a
 * refresh asked while the other control is busy and the two are not exclusive.
 */
internal fun CYLRefreshLayout.whenIdle(block: () -> Unit) {
    var tries = 0
    val check = object : Runnable {
        override fun run() {
            if (state == RefreshState.None) block() else if (++tries < 100) postDelayed(this, 50)
        }
    }
    postDelayed(check, 50)
}

abstract class CYLRefreshComponent internal constructor(
    /**
     * The CYLRefreshLayout header or footer this component shows.
     */
    val view: RefreshComponent,
) {
    internal abstract val isHeader: Boolean

    init {
        // iOS `finishingDurationWithSuccess:` (finishDuration by default): the classic views hold their finished text
        // as long as the component says, so a subclass that overrides the hook is honored, as on iOS. A drawn style
        // keeps its own finish animation (on iOS too, a drawn header defines its own hold).
        val hold: (Boolean) ->
            Int =
                { success -> (finishingDurationWithSuccess(success) * CYL_MILLIS_PER_SECOND).toInt().coerceAtLeast(0) }
        when (val classic = view) {
            is CYLClassicsHeaderView -> classic.finishHold = hold
            is CYLClassicsFooterView -> classic.finishHold = hold
        }
    }

    /**
     * The layout the component is attached to (the iOS `scrollView`'s counterpart), or null.
     */
    var refreshLayout: CYLRefreshLayout? = null
        private set

    /**
     * The scrolling content of the layout the component is attached to (`scrollView`).
     */
    val scrollView: View?
        get() = refreshLayout?.let { layout ->
            (0 until layout.childCount).map { layout.getChildAt(it) }.firstOrNull {
                it !== view.view && it !== layout.refreshHeader?.view && it !== layout.refreshFooter?.view
            }
        }

    /**
     * Whether the component is attached to a layout (`attached`).
     */
    val attached: Boolean
        get() = refreshLayout != null

    /**
     * The fast animation's duration, in seconds (`fastAnimationDuration`).
     */
    var fastAnimationDuration: Double = CYLRefreshConst.CYLRefreshFastAnimationDuration

    /**
     * The slow animation's duration, in seconds (`slowAnimationDuration`).
     */
    var slowAnimationDuration: Double = CYLRefreshConst.CYLRefreshSlowAnimationDuration

    /**
     * Sets both animation durations to 0 (`setAnimationDisabled`).
     */
    fun setAnimationDisabled(): CYLRefreshComponent = apply {
        fastAnimationDuration = 0.0
        slowAnimationDuration = 0.0
    }

    /**
     * Called when the component starts refreshing (`refreshingBlock`).
     */
    var refreshingBlock: CYLRefreshComponentRefreshingBlock? = null

    /**
     * Called with the component when it starts refreshing (`refreshingHandler`), after [refreshingBlock].
     */
    var refreshingHandler: CYLRefreshComponentHandler? = null

    /**
     * Called once a refresh has begun (`beginRefreshingCompletionBlock`).
     */
    var beginRefreshingCompletionBlock: CYLRefreshComponentBeginRefreshingCompletionBlock? = null

    /**
     * Called when the closing animation of a refresh starts (`endRefreshingAnimationBeginAction`).
     */
    var endRefreshingAnimationBeginAction: CYLRefreshComponentAction? = null

    /**
     * Called once a refresh has ended and closed (`endRefreshingCompletionBlock`).
     */
    var endRefreshingCompletionBlock: CYLRefreshComponentEndRefreshingCompletionBlock? = null

    /**
     * Calls [refreshingBlock], [refreshingHandler], then [beginRefreshingCompletionBlock], in the iOS order
     * (`executeRefreshingCallback`).
     */
    open fun executeRefreshingCallback() {
        refreshingBlock?.invoke()
        refreshingHandler?.invoke(this)
        beginRefreshingCompletionBlock?.invoke()
    }

    /**
     * Starts refreshing (`beginRefreshing`); before the layout is on screen, the state is [CYLRefreshState.WillRefresh]
     * until it shows.
     */
    abstract fun beginRefreshing()

    /**
     * Starts refreshing and calls [completion] once it has begun (`beginRefreshingWithCompletionBlock:`).
     */
    fun beginRefreshingWithCompletionBlock(completion: CYLRefreshComponentBeginRefreshingCompletionBlock) {
        beginRefreshingCompletionBlock = completion
        beginRefreshing()
    }

    /**
     * Ends refreshing (`endRefreshing`).
     */
    fun endRefreshing() = endRefreshingWithSuccess(true)

    /**
     * Ends refreshing and calls [completion] once it has closed (`endRefreshingWithCompletionBlock:`).
     */
    fun endRefreshingWithCompletionBlock(completion: CYLRefreshComponentEndRefreshingCompletionBlock) {
        endRefreshingCompletionBlock = completion
        endRefreshing()
    }

    /**
     * Ends refreshing, showing success or failure (`endRefreshingWithSuccess:`).
     */
    fun endRefreshingWithSuccess(success: Boolean) {
        lastRefreshSucceeded = success
        finish(success)
    }

    internal abstract fun finish(success: Boolean)

    /**
     * Whether the last refresh succeeded (`lastRefreshSucceeded`).
     */
    var lastRefreshSucceeded: Boolean = true
        private set

    /**
     * Whether the component is refreshing or about to (`refreshing`).
     */
    val isRefreshing: Boolean
        get() = state == CYLRefreshState.Refreshing || state == CYLRefreshState.WillRefresh

    /**
     * The state (`state`).
     */
    open val state: CYLRefreshState
        get() = when (phase) {
            CYLRefreshPhase.Idle, CYLRefreshPhase.PullToRefresh, CYLRefreshPhase.Finishing -> CYLRefreshState.Idle
            CYLRefreshPhase.ReleaseToRefresh, CYLRefreshPhase.SecondaryArmed -> CYLRefreshState.Pulling
            CYLRefreshPhase.WillRefresh -> CYLRefreshState.WillRefresh
            CYLRefreshPhase.NoMoreData -> CYLRefreshState.NoMoreData
            else -> CYLRefreshState.Refreshing
        }

    /**
     * The detailed phase (`phase`).
     */
    var phase: CYLRefreshPhase = CYLRefreshPhase.Idle
        private set

    /**
     * True when [phase] is one of [phases] (`isInAnyPhase:`).
     */
    fun isInAnyPhase(vararg phases: CYLRefreshPhase): Boolean = phase in phases

    /**
     * True when [phase] is one of [phases] (`isInPhases:`).
     */
    fun isInPhases(phases: Collection<CYLRefreshPhase>): Boolean = phase in phases

    private val phaseObservers = CopyOnWriteArrayList<(CYLRefreshComponent, CYLRefreshPhase, CYLRefreshPhase) -> Unit>()

    /**
     * Calls [observer] with the old and new phase on every change (`addPhaseObserver:`).
     */
    fun addPhaseObserver(observer: (CYLRefreshComponent, CYLRefreshPhase, CYLRefreshPhase) -> Unit) {
        phaseObservers += observer
    }

    /**
     * Stops calling [observer] (`removePhaseObserver:`).
     */
    fun removePhaseObserver(observer: (CYLRefreshComponent, CYLRefreshPhase, CYLRefreshPhase) -> Unit) {
        phaseObservers -= observer
    }

    /**
     * How far the component is pulled, as a share of its height (`pullingPercent`).
     */
    var pullingPercent: Float = 0f
        private set

    /**
     * How far the component is pulled, in pixels (`dragOffset`).
     */
    var dragOffset: Int = 0
        private set

    /**
     * The component's alpha follows [pullingPercent] while it is pulled (`automaticallyChangeAlpha`).
     */
    var automaticallyChangeAlpha: Boolean = false
        set(value) {
            field = value
            if (value && state == CYLRefreshState.Idle) view.view.alpha = pullingPercent.coerceIn(0f, 1f)
            if (!value) view.view.alpha = 1f
        }

    /**
     * Whether pulling can refresh at all (`refreshEnabled`).
     */
    var refreshEnabled: Boolean = true
        set(value) {
            field = value
            refreshLayout?.let { applyEnabled(it) }
        }

    /**
     * The share of the component's height to pull before releasing refreshes (`triggerRate`).
     */
    var triggerRate: Float = 1f
        set(value) {
            field = value
            refreshLayout?.let { applyTriggerRate(it) }
        }

    /**
     * How long the finished text stays, in seconds (`finishDuration`); used by the classic header and footer.
     */
    var finishDuration: Double = 0.5
        set(value) {
            field = value
            (view as? ClassicsAbstract<*>)?.setFinishDuration((value * CYL_MILLIS_PER_SECOND).toInt())
        }

    /**
     * How the component moves with the pull (`scrollMode`); the classic header and footer change their spinner style.
     */
    var scrollMode: CYLRefreshScrollMode
        get() = when (view.spinnerStyle) {
            SpinnerStyle.FixedFront -> CYLRefreshScrollMode.Front
            SpinnerStyle.FixedBehind -> CYLRefreshScrollMode.Behind
            else -> if (view.spinnerStyle.scale) CYLRefreshScrollMode.Stretch else CYLRefreshScrollMode.Move
        }
        set(value) {
            val style = when (value) {
                CYLRefreshScrollMode.Move -> SpinnerStyle.Translate
                CYLRefreshScrollMode.Stretch -> SpinnerStyle.Scale
                CYLRefreshScrollMode.Front -> SpinnerStyle.FixedFront
                CYLRefreshScrollMode.Behind -> SpinnerStyle.FixedBehind
            }
            when (val component = view) {
                is ClassicsAbstract<*> -> component.setSpinnerStyle(style)
                // Every drawn style is a SimpleComponent: it moves as asked too (iOS sets it on any component).
                is com.cyl.refresh.layout.simple.SimpleComponent -> component.cylSpinnerStyle = style
            }
            view.view.requestLayout()
        }

    /**
     * The accent color (text and icons), or 0 for the component's own (`colorAccent`).
     */
    var colorAccent: Int = 0
        set(value) {
            field = value
            applyColors()
        }

    /**
     * The primary color (background), or 0 for the component's own (`colorPrimary`).
     */
    var colorPrimary: Int = 0
        set(value) {
            field = value
            applyColors()
        }

    private fun applyColors() {
        if (colorPrimary == 0 && colorAccent == 0) return
        (view as? ClassicsAbstract<*>)?.let {
            if (colorPrimary != 0) it.setPrimaryColor(colorPrimary)
            if (colorAccent != 0) it.setAccentColor(colorAccent)
            return
        }
        view.setPrimaryColors(colorPrimary, colorAccent)
    }

    /**
     * Vibrates once when the pull passes the trigger (`hapticFeedback`).
     */
    var hapticFeedback: Boolean = false

    /**
     * Whether a refresh and a load exclude each other (`exclusiveWithOtherRefresh`). On (default), beginRefreshing is
     * refused while the other control is busy (blockedByOtherRefreshBlock). Off, it is not refused: CYLRefreshLayout
     * shows one control at a time, so the busy one finishes and this one starts (iOS runs both at once).
     */
    var exclusiveWithOtherRefresh: Boolean = true

    /**
     * Called when [beginRefreshing] is refused because the other component is busy (`blockedByOtherRefreshBlock`).
     */
    var blockedByOtherRefreshBlock: CYLRefreshComponentAction? = null

    /**
     * Whether the component holds its refreshing position (`expanded`).
     */
    val expanded: Boolean
        get() = phase == CYLRefreshPhase.Releasing
            || phase == CYLRefreshPhase.Refreshing
            || phase == CYLRefreshPhase.WillRefresh

    /**
     * The component's height when open, in pixels (`expandHeight`).
     */
    val expandHeight: Int
        get() = view.view.height

    /**
     * The farthest the component can be pulled open, in dp; 0 for no limit of its own (`maxPullDistance`).
     */
    var maxPullDistance: Float = 0f
        set(value) {
            field = value
            refreshLayout?.let { applyMaxPullDistance(it) }
        }

    /**
     * Whether the component keeps reporting the pull while its view is hidden (`notifiesWhenHidden`). Off, a hidden
     * component skips the pull: no pullingPercent, didScrollWithOffset or icon scrubbing, as iOS's KVO returns early.
     */
    var notifiesWhenHidden: Boolean = true

    /**
     * Whether reaching the trigger starts at once, without a release (`triggersWhenReached`): a footer loads when
     * reached (CYLRefreshLayout's auto load more); a header refreshes as soon as the pull arms it (iOS
     * CYLRefreshHeader: `beginRefreshing` on reaching Pulling).
     */
    var triggersWhenReached: Boolean = false
        set(value) {
            field = value
            if (!isHeader) refreshLayout?.setEnableAutoLoadMore(value)
        }

    /**
     * Where a pull may start (`triggerMode`): [CYLRefreshTriggerMode.Anywhere] (default) also lets a drag that started
     * in the middle of the list carry on into the pull; [CYLRefreshTriggerMode.OnEdge] only a drag that started at the
     * edge. The start is read at the touch down from the scrolling view under the finger, whatever its type (a
     * RecyclerView, a ScrollView, a WebView...).
     */
    var triggerMode: CYLRefreshTriggerMode = CYLRefreshTriggerMode.Anywhere
        set(value) {
            field = value
            refreshLayout?.let { CYLRefreshBridge.of(it).applyTriggerMode() }
        }

    /**
     * Whether the component hides while it has nothing to show (`autoHideRefresh`).
     */
    var autoHideRefresh: Boolean = false
        set(value) {
            field = value
            updateAutoHideVisibility()
        }

    /**
     * Whether the component is at rest and not pulled, so auto hide may hide it (`isReadyToAutoHide`).
     */
    fun isReadyToAutoHide(): Boolean = phase == CYLRefreshPhase.Idle && dragOffset == 0

    /**
     * Applies [autoHideRefresh] now (`updateAutoHideVisibility`).
     */
    fun updateAutoHideVisibility() {
        view.view.visibility = if (autoHideRefresh && isReadyToAutoHide()) View.INVISIBLE else View.VISIBLE
    }

    /**
     * Starts refreshing with an opening animation of [duration] seconds that overshoots by [overOffset] pixels; with
     * [force], also when a pull is under way (`beginRefreshingWithDuration:overOffset:force:`).
     */
    fun beginRefreshingWithDuration(duration: Double, overOffset: Float, force: Boolean) {
        val layout = refreshLayout ?: return
        if (force && layout.state != RefreshState.None && !isRefreshing) layout.closeHeaderOrFooter()
        val height = max(1, expandHeight)
        val rate = 1f + overOffset / height
        val started = if (isHeader) layout.autoRefresh(0, (duration * CYL_MILLIS_PER_SECOND).toInt(), rate, false)
            else layout.autoLoadMore(0, (duration * CYL_MILLIS_PER_SECOND).toInt(), rate, false)
        if (!started && !isRefreshing) blockedByOtherRefreshBlock?.invoke()
    }

    internal abstract fun applyMaxPullDistance(layout: CYLRefreshLayout)

    /**
     * Attaches the component to [layout] (`attach:`), replacing its header (or footer).
     */
    fun attach(layout: CYLRefreshLayout): CYLRefreshComponent = apply {
        refreshLayout = layout
        if (isHeader) layout.setRefreshHeader(view as RefreshHeader) else layout.setRefreshFooter(view as RefreshFooter)
        CYLRefreshBridge.of(layout).attach(this)
        applyEnabled(layout)
        applyTriggerRate(layout)
        if (maxPullDistance > 0f) view.view.post { applyMaxPullDistance(layout) }
        if (!isHeader && triggersWhenReached) layout.setEnableAutoLoadMore(true)
        CYLRefreshBridge.of(layout).applyTriggerMode()
        didAttachToScrollView(layout)
    }

    internal fun detach() {
        refreshLayout?.let { willDetachFromScrollView(it) }
        refreshLayout = null
    }

    internal abstract fun applyEnabled(layout: CYLRefreshLayout)

    internal abstract fun applyTriggerRate(layout: CYLRefreshLayout)

    // MARK: - Subclass hooks (the iOS names)

    /**
     * Called once attached to [layout] (`didAttachToScrollView:`).
     */
    protected open fun didAttachToScrollView(layout: CYLRefreshLayout) {}

    /**
     * Called before leaving [layout] (`willDetachFromScrollView:`).
     */
    protected open fun willDetachFromScrollView(layout: CYLRefreshLayout) {}

    /**
     * Called as the pull moves (`didScrollWithOffset:percent:dragging:`).
     */
    protected open fun didScrollWithOffset(offset: Int, percent: Float, dragging: Boolean) {}

    /**
     * Called on every phase change (`phaseDidChangeFrom:to:`).
     */
    protected open fun phaseDidChangeFrom(old: CYLRefreshPhase, new: CYLRefreshPhase) {}

    /**
     * Called when a refresh ends (`refreshDidFinishWithSuccess:`).
     */
    protected open fun refreshDidFinishWithSuccess(success: Boolean) {}

    /**
     * How long the finished state shows, in seconds (`finishingDurationWithSuccess:`).
     */
    open fun finishingDurationWithSuccess(success: Boolean): Double = finishDuration

    // MARK: - Driven by the layout

    internal fun moved(offset: Int, percent: Float, dragging: Boolean) {
        if (!notifiesWhenHidden && view.view.visibility != View.VISIBLE) return
        dragOffset = offset
        pullingPercent = percent
        // FIX: the icon's animation follows the pull at rest, as iOS `setPullingPercent:` and HarmonyOS do (an animated
        // icon that scrubs while pulling, CYLRefreshIconView.scrubsWhilePulling); only an icon that exists already.
        if (state == CYLRefreshState.Idle) {
            (view.view.getTag(R.id.cyl_refresh_icon_view) as? CYLRefreshIconView)?.updateForPullingPercent(percent)
        }
        if (dragging) (this as? CYLRefreshHeader)?.floor?.lastDragOffset = offset
        if (dragging) (this as? CYLRefreshBackFooter)?.floor?.lastDragOffset = offset
        if (autoHideRefresh) updateAutoHideVisibility()
        if (automaticallyChangeAlpha) {
            view.view.alpha = if (state == CYLRefreshState.Refreshing) 1f else percent.coerceIn(0f, 1f)
        }
        didScrollWithOffset(offset, percent, dragging)
    }

    internal fun setPhase(new: CYLRefreshPhase) {
        val old = phase
        if (old == new) return
        phase = new
        if (new == CYLRefreshPhase.ReleaseToRefresh && hapticFeedback)
            view.view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
        // iOS triggersWhenReached: an armed header refreshes now, without waiting for the release.
        if (new == CYLRefreshPhase.ReleaseToRefresh && isHeader && triggersWhenReached) {
            refreshLayout?.let { layout ->
                layout.post { if (phase == CYLRefreshPhase.ReleaseToRefresh) layout.cylRefreshNow() }
            }
        }
        if (autoHideRefresh) updateAutoHideVisibility()
        phaseDidChangeFrom(old, new)
        phaseObservers.forEach { it(this, old, new) }
        when {
            new == CYLRefreshPhase.Finishing -> {
                refreshDidFinishWithSuccess(lastRefreshSucceeded)
                endRefreshingAnimationBeginAction?.invoke()
            }
            old == CYLRefreshPhase.Finishing && (new == CYLRefreshPhase.Idle || new == CYLRefreshPhase.NoMoreData) -> {
                didEndRefreshing()
                endRefreshingCompletionBlock?.invoke()
            }
        }
    }

    internal open fun didEndRefreshing() {}

    /**
     * The phase of a layout state, for this side.
     */
    internal open fun phaseOf(state: RefreshState): CYLRefreshPhase? = when (state) {
        RefreshState.None, RefreshState.PullDownCanceled, RefreshState.PullUpCanceled -> CYLRefreshPhase.Idle
        RefreshState.PullDownToRefresh, RefreshState.PullUpToLoad -> CYLRefreshPhase.PullToRefresh
        RefreshState.ReleaseToRefresh, RefreshState.ReleaseToLoad -> CYLRefreshPhase.ReleaseToRefresh
        RefreshState.RefreshReleased, RefreshState.LoadReleased -> CYLRefreshPhase.Releasing
        RefreshState.Refreshing, RefreshState.Loading -> CYLRefreshPhase.Refreshing
        RefreshState.RefreshFinish, RefreshState.LoadFinish -> CYLRefreshPhase.Finishing
        RefreshState.ReleaseToTwoLevel -> CYLRefreshPhase.SecondaryArmed
        RefreshState.TwoLevelReleased, RefreshState.TwoLevel -> CYLRefreshPhase.SecondaryOpen
        RefreshState.TwoLevelFinish -> CYLRefreshPhase.SecondaryClosing
    }

    internal fun layoutStateChanged(state: RefreshState) {
        val mine = state == RefreshState.None || (isHeader && state.isHeader) || (!isHeader && state.isFooter)
        if (!mine) return
        phaseOf(state)?.let { setPhase(it) }
    }

    internal fun markWillRefresh() = setPhase(CYLRefreshPhase.WillRefresh)

    // MARK: - Chaining (`CYLRefreshComponent (ChainingGrammar)`)

    /**
     * Sets [automaticallyChangeAlpha] (`cyl_autoChangeTransparency:`).
     */
    fun cyl_autoChangeTransparency(enabled: Boolean): CYLRefreshComponent = apply { automaticallyChangeAlpha = enabled }

    /**
     * Sets [beginRefreshingCompletionBlock] (`cyl_afterBeginningAction:`).
     */
    fun cyl_afterBeginningAction(action: CYLRefreshComponentAction): CYLRefreshComponent =
        apply { beginRefreshingCompletionBlock = action }

    /**
     * Sets [endRefreshingAnimationBeginAction] (`cyl_endingAnimationBeginningAction:`).
     */
    fun cyl_endingAnimationBeginningAction(action: CYLRefreshComponentAction): CYLRefreshComponent =
        apply { endRefreshingAnimationBeginAction = action }

    /**
     * Sets [endRefreshingCompletionBlock] (`cyl_afterEndingAction:`).
     */
    fun cyl_afterEndingAction(action: CYLRefreshComponentAction): CYLRefreshComponent =
        apply { endRefreshingCompletionBlock = action }

    /**
     * Attaches the component to [layout] (`cyl_linkTo:`).
     */
    fun cyl_linkTo(layout: CYLRefreshLayout): CYLRefreshComponent = attach(layout)
}

/**
 * The iOS `CYLRefreshHeader` on Android: pull down to refresh. [view] defaults to the classic header.
 */
open class CYLRefreshHeader(view: RefreshHeader) : CYLRefreshComponent(view) {

    /**
     * A header that draws nothing, as a plain iOS `CYLRefreshHeader`: with [addPhaseObserver], [pullingPercent] or an
     * overridden [didScrollWithOffset] it is a listener header (flutter_easy_refresh's `ListenerHeader`).
     */
    constructor(context: Context) : this(CYLRefreshSilentHeaderView(context))

    override val isHeader = true

    /**
     * The key the last update time is stored under (`lastUpdatedTimeKey`).
     */
    var lastUpdatedTimeKey: String = CYLRefreshConst.CYLRefreshHeaderLastUpdatedTimeKey

    /**
     * When the header last finished refreshing, or null (`lastUpdatedTime`), kept across launches.
     */
    val lastUpdatedTime: Date?
        get() {
            val context = view.view.context
            val time = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).getLong(lastUpdatedTimeKey, 0)
            return if (time == 0L) null else Date(time)
        }

    /**
     * The top inset the header ignores, in dp (`ignoredScrollViewContentInsetTop`): the layout's header inset start.
     */
    var ignoredScrollViewContentInsetTop: Float = 0f
        set(value) {
            field = value
            refreshLayout?.setHeaderInsetStart(value)
        }

    /**
     * Whether the content moves down to keep the refreshing header in sight (`addsRefreshingInset`).
     */
    var addsRefreshingInset: Boolean = true
        set(value) {
            field = value
            refreshLayout?.setEnableHeaderTranslationContent(value)
        }

    /**
     * Whether a finished refresh resets the footer's "no more data" (`resetsFooterAfterRefresh`).
     */
    var resetsFooterAfterRefresh: Boolean = false

    internal val floor = CYLRefreshSecondaryFloor(this)

    /**
     * Pulling this far and releasing opens the second floor instead of refreshing, in dp; 0 for never
     * (`secondaryTriggerOffset`).
     */
    var secondaryTriggerOffset: Float by floor::triggerOffset

    /**
     * The open second floor's height, in dp; 0 for the layout's height (`secondaryDimension`).
     */
    var secondaryDimension: Float by floor::dimension

    /**
     * Pushing the open second floor up this far and releasing closes it, in dp (`secondaryCloseTriggerOffset`).
     */
    var secondaryCloseTriggerOffset: Float by floor::closeTriggerOffset

    /**
     * A release at least this fast (dp per second), past the refresh trigger, opens the second floor
     * (`secondaryVelocity`), as on iOS.
     */
    var secondaryVelocity: Float by floor::velocity

    /**
     * The second floor's content, placed over the layout and slid in by the pull (`secondaryView`); the layout's
     * parent should be a FrameLayout.
     */
    var secondaryView: View? by floor::view

    /**
     * Whether the second floor is open (`secondaryOpen`).
     */
    val secondaryOpen: Boolean get() = floor.isOpen

    /**
     * Called after the second floor has opened (`secondaryOpenedBlock`).
     */
    var secondaryOpenedBlock: CYLRefreshComponentAction? by floor::openedBlock

    /**
     * Called after the second floor has closed (`secondaryClosedBlock`).
     */
    var secondaryClosedBlock: CYLRefreshComponentAction? by floor::closedBlock

    /**
     * Opens the second floor (`openSecondary`).
     */
    fun openSecondary() = floor.open()

    /**
     * Closes the second floor (`closeSecondary`).
     */
    fun closeSecondary() = floor.close()

    internal fun released() {
        if (floor.openOnReleaseIfPulledFar()) refreshLayout?.finishRefresh(0, true, null)
    }

    override fun beginRefreshing() {
        val layout = refreshLayout ?: return
        if (layout.state.isFooter && layout.state != RefreshState.None) {
            if (exclusiveWithOtherRefresh) {
                blockedByOtherRefreshBlock?.invoke()
                return
            }
            // Not exclusive: the layout shows one control at a time, so the load ends first, then the refresh starts.
            layout.finishLoadMore(0, true, false)
            layout.whenIdle { layout.autoRefresh() }
            return
        }
        if (!layout.isAttachedToWindow) markWillRefresh()
        layout.autoRefresh()
    }

    /**
     * The header's height, in dp (`setExpandHeight:`).
     */
    fun setExpandHeight(dp: Float) {
        refreshLayout?.setHeaderHeight(dp)
    }

    override fun applyMaxPullDistance(layout: CYLRefreshLayout) {
        val height = view.view.height
        if (maxPullDistance > 0f && height > 0)
            layout.setHeaderMaxDragRate(max(1f, maxPullDistance * view.view.resources.displayMetrics.density / height))
    }

    override fun finish(success: Boolean) {
        refreshLayout?.finishRefresh(success)
    }

    override fun applyEnabled(layout: CYLRefreshLayout) {
        layout.setEnableRefresh(refreshEnabled)
    }

    override fun applyTriggerRate(layout: CYLRefreshLayout) {
        layout.setHeaderTriggerRate(triggerRate)
    }

    override fun didEndRefreshing() {
        if (!lastRefreshSucceeded) return
        val now = Date()
        view.view.context.getSharedPreferences(
            PREFERENCES, Context.MODE_PRIVATE
        ).edit().putLong(lastUpdatedTimeKey, now.time).apply()
        (view as? ClassicsHeader)?.setLastUpdateTime(now)
        if (resetsFooterAfterRefresh) refreshLayout?.cyl_footer?.resetNoMoreData()
    }

    /**
     * Makes headers with the iOS factory names.
     */
    companion object {
        private const val PREFERENCES = "CYLRefresh"

        /**
         * A classic header calling [block] when it refreshes (`headerWithRefreshingBlock:`).
         */
        @JvmStatic
        fun headerWithRefreshingBlock(context: Context, block: CYLRefreshComponentRefreshingBlock): CYLRefreshHeader =
            CYLRefreshHeader(ClassicsHeader(context)).apply { refreshingBlock = block }
    }
}

/**
 * The iOS `CYLRefreshFooter` on Android: pull up to load more. [view] defaults to the classic footer.
 */
open class CYLRefreshFooter(view: RefreshFooter) : CYLRefreshComponent(view) {

    override val isHeader = false

    /**
     * Whether there is no more data (`noMoreData`).
     */
    var noMoreData: Boolean = false
        private set

    /**
     * The bottom inset the footer ignores, in dp (`ignoredScrollViewContentInsetBottom`): the layout's footer inset
     * start.
     */
    var ignoredScrollViewContentInsetBottom: Float = 0f
        set(value) {
            field = value
            refreshLayout?.setFooterInsetStart(value)
        }

    override val state: CYLRefreshState
        get() = if (noMoreData && phase != CYLRefreshPhase.Refreshing) CYLRefreshState.NoMoreData else super.state

    override fun beginRefreshing() {
        val layout = refreshLayout ?: return
        if (layout.state.isHeader && layout.state != RefreshState.None) {
            if (exclusiveWithOtherRefresh) {
                blockedByOtherRefreshBlock?.invoke()
                return
            }
            // Not exclusive: the refresh ends first, then the load starts (one control at a time on Android).
            layout.finishRefresh(0, true, null)
            layout.whenIdle { layout.autoLoadMore() }
            return
        }
        if (!layout.isAttachedToWindow) markWillRefresh()
        layout.autoLoadMore()
    }

    /**
     * Whether a pull still loads after "no more data" (`loadsAfterNoMoreData`); when on, a pull clears "no more data"
     * first.
     */
    var loadsAfterNoMoreData: Boolean = false

    override fun applyMaxPullDistance(layout: CYLRefreshLayout) {
        val height = view.view.height
        if (maxPullDistance > 0f && height > 0)
            layout.setFooterMaxDragRate(max(1f, maxPullDistance * view.view.resources.displayMetrics.density / height))
    }

    override fun finish(success: Boolean) {
        refreshLayout?.finishLoadMore(success)
    }

    /**
     * How long a load that ends with "no more data" holds the footer open, in milliseconds.
     */
    internal open val noMoreDataHoldMillis: Int get() = 0

    /**
     * Ends loading and shows "no more data" (`endRefreshingWithNoMoreData`).
     */
    fun endRefreshingWithNoMoreData() {
        noMoreData = true
        val hold = noMoreDataHoldMillis
        if (hold > 0) refreshLayout?.finishLoadMore(hold, true, true) else refreshLayout?.finishLoadMoreWithNoMoreData()
        if (loadsAfterNoMoreData) refreshLayout?.let { layout ->
            layout.postDelayed({ if (noMoreData) { noMoreData = false; layout.setNoMoreData(false) } }, 1500)
        }
    }

    /**
     * Shows "no more data" (`noticeNoMoreData`).
     */
    fun noticeNoMoreData() {
        noMoreData = true
        refreshLayout?.setNoMoreData(true)
    }

    /**
     * Clears "no more data" (`resetNoMoreData`).
     */
    fun resetNoMoreData() {
        noMoreData = false
        refreshLayout?.setNoMoreData(false)
    }

    override fun applyEnabled(layout: CYLRefreshLayout) {
        layout.setEnableLoadMore(refreshEnabled)
    }

    override fun applyTriggerRate(layout: CYLRefreshLayout) {
        layout.setFooterTriggerRate(triggerRate)
    }

    /**
     * Makes footers with the iOS factory names.
     */
    companion object {
        /**
         * A classic footer calling [block] when it loads (`footerWithRefreshingBlock:`).
         */
        @JvmStatic
        fun footerWithRefreshingBlock(context: Context, block: CYLRefreshComponentRefreshingBlock): CYLRefreshFooter =
            CYLRefreshFooter(ClassicsFooter(context)).apply { refreshingBlock = block }
    }
}

/**
 * Forwards a layout's events to its header and footer components (one per layout, kept in a tag).
 */
internal class CYLRefreshBridge private constructor(private val layout: CYLRefreshLayout) : SimpleMultiListener() {
    var header: CYLRefreshHeader? = null
    var footer: CYLRefreshFooter? = null

    fun attach(component: CYLRefreshComponent) {
        if (component is CYLRefreshHeader) {
            header?.takeIf { it !== component }?.detach()
            header = component
        } else if (component is CYLRefreshFooter) {
            footer?.takeIf { it !== component }?.detach()
            footer = component
        }
    }

    /**
     * Whether the list was at its top (or bottom) edge when the current drag started.
     */
    internal var startedAtTop = true
    internal var startedAtBottom = true
    private var watchedList: RecyclerView? = null

    /**
     * Records where each drag starts, for the trigger mode.
     */
    private val dragStart by lazy { object : RecyclerView.SimpleOnItemTouchListener() {
        override fun onInterceptTouchEvent(rv: RecyclerView, e: MotionEvent): Boolean {
            if (e.actionMasked == MotionEvent.ACTION_DOWN) dragStarted(rv)
            return false
        }
    } }

    internal fun dragStarted(list: View) {
        startedAtTop = !list.canScrollVertically(-1)
        startedAtBottom = !list.canScrollDownPastPadding()
    }

    /**
     * Installs a scroll boundary decider when a component pulls only from the edge, and removes it otherwise.
     */
    fun applyTriggerMode() {
        val headerOnEdge = header?.triggerMode == CYLRefreshTriggerMode.OnEdge
        val footerOnEdge = footer?.triggerMode == CYLRefreshTriggerMode.OnEdge
        if (!headerOnEdge && !footerOnEdge) {
            watchedList?.removeOnItemTouchListener(dragStart)
            watchedList = null
            layout.cylDragStartListener = null
            layout.setScrollBoundaryDecider(null)
            return
        }
        // Any content view (a WebView, a ScrollView, a ListView...): the layout reports the scrolling view under the
        // finger at ACTION_DOWN (for a touch on a RecyclerView, after its listener below).
        layout.cylDragStartListener = { view -> dragStarted(view) }
        if (hasRecyclerView) layout.post {
            val list = findList(layout)
            if (list !== watchedList) {
                watchedList?.removeOnItemTouchListener(dragStart)
                list?.addOnItemTouchListener(dragStart)
                watchedList = list
            }
        }
        layout.setScrollBoundaryDecider(object : ScrollBoundaryDecider {
            override fun canRefresh(content: View) =
                CYLRefreshUtil.canRefresh(content, null)
                    && (header?.triggerMode != CYLRefreshTriggerMode.OnEdge || startedAtTop)

            override fun canLoadMore(content: View) =
                CYLRefreshUtil.canLoadMore(content, null, true)
                    && (footer?.triggerMode != CYLRefreshTriggerMode.OnEdge || startedAtBottom)
        })
    }

    private fun findList(view: View): RecyclerView? {
        if (view is RecyclerView) return view
        if (view !is ViewGroup) return null
        for (i in 0 until view.childCount) {
            val child = view.getChildAt(i)
            if (child === header?.view?.view || child === footer?.view?.view) continue
            findList(child)?.let { return it }
        }
        return null
    }

    override fun onRefresh(refreshLayout: RefreshLayout) {
        header?.executeRefreshingCallback()
    }

    override fun onLoadMore(refreshLayout: RefreshLayout) {
        footer?.executeRefreshingCallback()
    }

    override fun onHeaderReleased(header: RefreshHeader?, headerHeight: Int, maxDragHeight: Int) {
        this.header?.released()
    }

    override fun onFooterReleased(footer: RefreshFooter?, footerHeight: Int, maxDragHeight: Int) {
        (this.footer as? CYLRefreshBackFooter)?.released()
    }

    override fun onStateChanged(refreshLayout: RefreshLayout, oldState: RefreshState, newState: RefreshState) {
        header?.layoutStateChanged(newState)
        footer?.layoutStateChanged(newState)
        // MJRefresh #1430: a paged list (one with a SnapHelper) left between pages when a refresh or a load ends, for
        // example after the app restored an offset while the header was open, goes back to its nearest page.
        if (newState == RefreshState.None && oldState != RefreshState.None && hasRecyclerView) {
            layout.post { findList(layout)?.let { snapToPage(it) } }
        }
    }

    override fun onHeaderMoving(
        header: RefreshHeader?, isDragging: Boolean, percent: Float, offset: Int, headerHeight: Int, maxDragHeight: Int
    ) {
        this.header?.moved(offset, percent, isDragging)
    }

    override fun onFooterMoving(
        footer: RefreshFooter?, isDragging: Boolean, percent: Float, offset: Int, footerHeight: Int, maxDragHeight: Int
    ) {
        this.footer?.moved(offset, percent, isDragging)
    }

    companion object {
        /**
         * Scrolls [list] to the page its SnapHelper would settle on, when it has one and sits between pages.
         */
        internal fun snapToPage(list: RecyclerView) {
            val snap = list.onFlingListener as? androidx.recyclerview.widget.SnapHelper ?: return
            val manager = list.layoutManager ?: return
            val page = snap.findSnapView(manager) ?: return
            val distance = snap.calculateDistanceToFinalSnap(manager, page) ?: return
            if (distance[0] != 0 || distance[1] != 0) list.smoothScrollBy(distance[0], distance[1])
        }

        /**
         * Whether the app ships RecyclerView (the library only compiles against it).
         */
        private val hasRecyclerView =
            runCatching { Class.forName("androidx.recyclerview.widget.RecyclerView") }.isSuccess

        fun of(layout: CYLRefreshLayout): CYLRefreshBridge {
            (layout.getTag(R.id.cyl_refresh_bridge) as? CYLRefreshBridge)?.let { return it }
            val bridge = CYLRefreshBridge(layout)
            layout.setTag(R.id.cyl_refresh_bridge, bridge)
            layout.setOnMultiListener(bridge)
            return bridge
        }

        fun existing(layout: CYLRefreshLayout): CYLRefreshBridge? =
            layout.getTag(R.id.cyl_refresh_bridge) as? CYLRefreshBridge
    }
}

/**
 * A header view that draws nothing, behind [CYLRefreshHeader] (context).
 */
internal class CYLRefreshSilentHeaderView(context: Context) : SimpleComponent(context, null, 0), RefreshHeader

/**
 * The layout's header component (the iOS `UIScrollView.cyl_header`); setting it attaches it. Null removes it and turns
 * pull to refresh off, as a scroll view without a header on iOS.
 */
var CYLRefreshLayout.cyl_header: CYLRefreshHeader?
    get() = CYLRefreshBridge.existing(this)?.header
    set(value) {
        if (value != null) {
            value.attach(this)
        } else {
            CYLRefreshBridge.existing(this)?.let { it.header?.detach(); it.header = null }
            setEnableRefresh(false)
        }
    }

/**
 * The layout's footer component (the iOS `UIScrollView.cyl_footer`); setting it attaches it. Null removes it and turns
 * loading more off, as a scroll view without a footer on iOS.
 */
var CYLRefreshLayout.cyl_footer: CYLRefreshFooter?
    get() = CYLRefreshBridge.existing(this)?.footer
    set(value) {
        if (value != null) {
            value.attach(this)
        } else {
            CYLRefreshBridge.existing(this)?.let { it.footer?.detach(); it.footer = null }
            setEnableLoadMore(false)
        }
    }

/**
 * Hides both components while they have nothing to show (the iOS `UIScrollView.cyl_autoHideRefresh`).
 */
var CYLRefreshLayout.cyl_autoHideRefresh: Boolean
    get() = cyl_autoHideRefreshHeader && cyl_autoHideRefreshFooter
    set(value) {
        cyl_autoHideRefreshHeader = value
        cyl_autoHideRefreshFooter = value
    }

/**
 * Hides the header while it has nothing to show (`cyl_autoHideRefreshHeader`).
 */
var CYLRefreshLayout.cyl_autoHideRefreshHeader: Boolean
    get() = cyl_header?.autoHideRefresh == true
    set(value) { cyl_header?.autoHideRefresh = value }

/**
 * Hides the footer while it has nothing to show (`cyl_autoHideRefreshFooter`).
 */
var CYLRefreshLayout.cyl_autoHideRefreshFooter: Boolean
    get() = cyl_footer?.autoHideRefresh == true
    set(value) { cyl_footer?.autoHideRefresh = value }

/**
 * Attaches [startHeader] and starts refreshing with it (`cyl_beginRefreshingWithStartHeader:`).
 */
fun CYLRefreshLayout.cyl_beginRefreshingWithStartHeader(startHeader: CYLRefreshHeader) {
    cyl_header = startHeader
    startHeader.beginRefreshing()
}

/**
 * The number of rows of the list inside the layout, 0 when it holds no RecyclerView with an adapter
 * (`cyl_totalDataCount`).
 */
fun CYLRefreshLayout.cyl_totalDataCount(): Int {
    fun count(view: View): Int? {
        if (view is androidx.recyclerview.widget.RecyclerView) return view.adapter?.itemCount ?: 0
        if (view is android.view.ViewGroup)
            for (i in 0 until view.childCount) count(view.getChildAt(i))?.let { return it }
        return null
    }
    return runCatching { count(this) }.getOrNull() ?: 0
}
