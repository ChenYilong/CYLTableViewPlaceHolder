// CYLPlaceholderHUD: the only HUD kernel, in its own folder (hud/). The package stays com.cyl.placeholder so every
// caller of CYLPlaceholderHUD keeps compiling (docs/Placeholder-HUD.md).
@file:Suppress("PackageDirectoryMismatch") // the file declares the parent package and lives in its own HUD folder

package com.cyl.placeholder

import android.animation.ObjectAnimator
import android.content.Context
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.drawable.ClipDrawable
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import androidx.annotation.ColorInt
import kotlin.math.max
import kotlin.math.min

/** The steps of the progress bars. */
private const val PROGRESS_STEPS = 1000

/**
 * The HUD's colors (iOS `CYLPlaceholderHUDStyle`).
 */
enum class CYLPlaceholderHUDStyle {
    /** Light or dark with the system. */
    Automatic,
    /** Dark content on a light box. */
    Light,
    /** Light content on a dark box. */
    Dark,
    /** [CYLPlaceholderHUD.foregroundColor] on [CYLPlaceholderHUD.hudBackgroundColor]. */
    Custom,
}

/**
 * What covers the screen behind the HUD (iOS `CYLPlaceholderHUDMaskType`).
 */
enum class CYLPlaceholderHUDMaskType {
    /** Nothing; touches reach the content. */
    None,
    /** Nothing visible, but touches are blocked. */
    Clear,
    /** A dim black layer. */
    Black,
    /** A dark gradient. */
    Gradient,
    /** [CYLPlaceholderHUD.backgroundLayerColor]. */
    Custom,
}

/**
 * Where a progress shows (`CYLPlaceholderHUDProgressStyle`; Android and HarmonyOS so far; the other platforms are
 * tracked in docs/Placeholder-HUD.md).
 */
enum class CYLPlaceholderHUDProgressStyle {
    /**
     * A bar inside the box in the centre (the default).
     */
    Box,

    /**
     * A thin bar along the top edge of the container, as a browser shows a page loading: no box and no status text.
     */
    TopBar,
}

/**
 * What the HUD shows (iOS `CYLPlaceholderHUDState`).
 */
enum class CYLPlaceholderHUDState {
    /** Nothing. */
    Hidden,
    /** A spinner. */
    Loading,
    /** A progress bar. */
    Progress,
    /** A success icon. */
    Success,
    /** An error icon. */
    Error,
    /** An info icon. */
    Info,
    /** An image of yours. */
    Image,
    /** Components or a scenario. */
    Custom,
}

/**
 * Called once the HUD has disappeared (iOS `CYLPlaceholderHUDDismissCompletion`).
 */
typealias CYLPlaceholderHUDDismissCompletion = () -> Unit

/**
 * A heads-up display over a container (iOS `CYLPlaceholderHUD`): a spinner, a progress bar, a success / error / info
 * icon or a placeholder scenario, with a status text. [sharedHUD] needs its [containerView] (for example the activity's
 * content view) before the class-level calls show anything.
 */
class CYLPlaceholderHUD(context: Context, containerView: ViewGroup? = null) : FrameLayout(context) {

    private val handler = Handler(Looper.getMainLooper())
    private val density = resources.displayMetrics.density

    private fun dp(value: Float) = (value * density).toInt()

    /** The container the HUD covers (`containerView`). */
    var containerView: ViewGroup? = containerView

    /** The box (`hudView`). */
    val hudView: LinearLayout = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        gravity = Gravity.CENTER
        accessibilityLiveRegion = ACCESSIBILITY_LIVE_REGION_POLITE
    }

    /** The box's content area (`contentView`). */
    val contentView: FrameLayout = FrameLayout(context)

    /** The icon and status (`placeholderView`). */
    var placeholderView: CYLPlaceholderView? = null
        private set

    private val spinner = ProgressBar(context)
    private val bar = ProgressBar(context, null, android.R.attr.progressBarStyleHorizontal)
        .apply { max = PROGRESS_STEPS }

    /**
     * The bar of [CYLPlaceholderHUDProgressStyle.TopBar]: the system's horizontal ProgressBar, so accessibility
     * services read it as a progress bar with its percentage.
     */
    internal val topBar = ProgressBar(context, null, android.R.attr.progressBarStyleHorizontal)
        .apply { max = PROGRESS_STEPS }

    /** The handlers of the shown components' actions (`actions`). */
    var actions: Map<String, CYLPlaceholderActionHandler> = emptyMap()
        private set

    /** What is shown (`state`). */
    var state: CYLPlaceholderHUDState = CYLPlaceholderHUDState.Hidden
        private set

    /** The status text (`status`). */
    var status: CharSequence? = null
        private set

    /** The progress, 0 to 1 (`progress`). */
    var progress: Float = 0f
        private set

    /** Whether the HUD is on screen, or waits for its grace time to appear (`visible`, iOS `isVisible`). */
    val visible: Boolean
        get() = (parent != null && state != CYLPlaceholderHUDState.Hidden) || pendingShow

    /**
     * How many activities wait for [popActivity] (`activityCount`): each [show], [showComponents] and [showScenario]
     * counts once, and a progress counts once until it is popped or dismissed.
     */
    var activityCount: Int = 0
        private set

    /** The colors (`style`). */
    var style: CYLPlaceholderHUDStyle = CYLPlaceholderHUDStyle.Automatic

    /** What covers the screen (`maskType`). */
    var maskType: CYLPlaceholderHUDMaskType = CYLPlaceholderHUDMaskType.None

    /**
     * Where [showProgress] shows (`progressStyle`): inside the box (the default), or as a thin bar along the top edge
     * of the container ([CYLPlaceholderHUDProgressStyle.TopBar]). The top bar is drawn in the theme's accent color, or
     * in [foregroundColor] with [CYLPlaceholderHUDStyle.Custom]; it shows no status text (the status is its
     * accessibility label). When the progress reaches 1, or the HUD is dismissed, the bar fills to the end and then
     * fades out. A progress of 1 while nothing is shown shows nothing. With the default [maskType], touches reach
     * the content.
     */
    var progressStyle: CYLPlaceholderHUDProgressStyle = CYLPlaceholderHUDProgressStyle.Box

    /**
     * The top bar's height, in dp (`topBarHeight`).
     */
    var topBarHeight: Float = 3f

    /** The content color for [CYLPlaceholderHUDStyle.Custom] (`foregroundColor`). */
    @ColorInt var foregroundColor: Int = Color.BLACK

    /** The box color for [CYLPlaceholderHUDStyle.Custom] (`hudBackgroundColor`). */
    @ColorInt var hudBackgroundColor: Int = Color.WHITE

    /** The mask color for [CYLPlaceholderHUDMaskType.Custom] (`backgroundLayerColor`). */
    @ColorInt var backgroundLayerColor: Int = Color.argb(0x66, 0, 0, 0)

    /** The status text size, in sp (the size of the iOS `font`). */
    var font: Float = 15f

    /** The status text's typeface, or null for the default (the family and weight of the iOS `font`). */
    var fontTypeface: android.graphics.Typeface? = null

    /** The box's corner radius, in dp (`cornerRadius`). */
    var cornerRadius: Float = 14f

    /** The box's smallest size, in dp: width and height (`minimumSize`). */
    var minimumSize: FloatArray = floatArrayOf(100f, 100f)

    /** The icon's side, in dp (`animationSize`). */
    var animationSize: Float = 56f

    /** The box's offset from the container's center, in dp: x and y (`offsetFromCenter`). */
    var offsetFromCenter: FloatArray = floatArrayOf(0f, 0f)

    /** The animation shown while loading, played by a registered factory (`loadingAnimationFileName`). */
    var loadingAnimationFileName: String? = null

    /** The animation shown with progress (`progressAnimationFileName`). */
    var progressAnimationFileName: String? = null

    /** The animation shown on success (`successAnimationFileName`). */
    var successAnimationFileName: String? = null

    /** The success icon, or null for the built-in one (`successImage`). */
    var successImage: Drawable? = null

    /** The error icon, or null for the built-in one (`errorImage`). */
    var errorImage: Drawable? = null

    /** The info icon, or null for the built-in one (`infoImage`). */
    var infoImage: Drawable? = null

    /**
     * Seconds a loading or progress HUD waits before it shows, so a quick task shows none (`graceTimeInterval`). A
     * [showWithStatus] or [showProgress] made meanwhile keeps the same wait and shows its newest content at its
     * deadline. [showComponents], [showScenario] and results replace a waiting HUD at once.
     */
    var graceTimeInterval: Double = 0.0

    /** The shortest time a success / error / info HUD stays, in seconds (`minimumDismissTimeInterval`). */
    var minimumDismissTimeInterval: Double = 1.5

    /** The longest time it stays, in seconds (`maximumDismissTimeInterval`). */
    var maximumDismissTimeInterval: Double = 5.0

    /** The fade-in duration, in seconds (`fadeInAnimationDuration`). */
    var fadeInAnimationDuration: Double = 0.15

    /** The fade-out duration, in seconds (`fadeOutAnimationDuration`). */
    var fadeOutAnimationDuration: Double = 0.15

    /** Whether success and error vibrate (`hapticsEnabled`). */
    var hapticsEnabled: Boolean = false

    private val dismissRunnable = Runnable { dismiss() }

    // Counts the new HUDs: a delayed dismiss asked for before a later one is skipped (iOS `generation`, bumped by every
    // `present`). A request that updates the shown or waiting HUD in place does not count. `ending`: a dismiss is under
    // way, so the next show is new.
    private var generation = 0
    private var ending = false

    // The box dismiss that is fading out (iOS `fadingOut`), and its completion: a show made meanwhile stops the fade
    // (cancelBoxFade), and the completion runs then.
    private var boxFading = false
    private var boxFadeCompletion: CYLPlaceholderHUDDismissCompletion? = null

    // The grace time (iOS `pendingShow`): one timer for the show waiting to appear. The requests made meanwhile replace
    // what the timer shows ([graceShow]) and keep the timer; [graceIsBar] says whether that show is a top bar.
    private var graceRunnable: Runnable? = null
    private var graceShow: (() -> Unit)? = null
    private var graceIsBar = false
    private val pendingShow: Boolean
        get() = graceRunnable != null
    private val topBarWaiting: Boolean
        get() = pendingShow && graceIsBar
    private val graceStart = Runnable {
        graceRunnable = null
        val pending = graceShow
        graceShow = null
        pending?.invoke()
    }

    // iOS's in-place branch (`isVisible` = presented || pendingShow): the same state updates the shown or waiting HUD.
    // A box update of a shown HUD is in place even while a top bar shows (iOS removes the bar first). A top bar update
    // needs a bar shown or waiting. A fading HUD is not updated in place.
    private fun updatesInPlace(newState: CYLPlaceholderHUDState, topBarShown: Boolean): Boolean {
        val showing = visible
        val bar =if (pendingShow) graceIsBar else topBar.parent === this
        return showing && !ending && !topBarFading && state == newState && (!topBarShown || bar)
    }

    /**
     * A request to show [newState] (iOS `present`). It counts as a new HUD unless [inPlace]. When the HUD is hidden and
     * [graceTimeInterval] is set, it waits for that time; a request made meanwhile keeps that timer and replaces what
     * the timer shows. Otherwise [showNow] runs at once.
     */
    private fun request(newState: CYLPlaceholderHUDState, inPlace: Boolean, isBar: Boolean, showNow: () -> Unit) {
        // A new request ends a fade (iOS clears `fadingOut` in `present`): a repeat during the wait is in place.
        ending = false
        if (!inPlace) generation++
        val waiting = pendingShow
        if (!waiting && !(graceTimeInterval > 0 && !visible)) {
            showNow()
            return
        }
        state = newState
        graceIsBar = isBar
        graceShow = showNow
        if (waiting) return
        graceRunnable = graceStart
        handler.postDelayed(graceStart, (graceTimeInterval * MILLIS_PER_SECOND).toLong())
    }

    // The top bar's end: it fills (topBarFill waits for that), then the HUD fades (topBarFading); topBarEndCompletion
    // holds the completions of the dismisses that asked for it.
    private var topBarAnimator: ObjectAnimator? = null
    private var topBarFill: Runnable? = null
    private var topBarFading = false
    private var topBarEndCompletion: CYLPlaceholderHUDDismissCompletion? = null

    init {
        hudView.addView(contentView, LinearLayout.LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT))
        addView(hudView, LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT, Gravity.CENTER))
    }

    override fun onTouchEvent(event: MotionEvent): Boolean = maskType != CYLPlaceholderHUDMaskType.None

    // The system's night mode: what the `Automatic` style follows.
    private val nightMode: Boolean
        get() = (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

    private val dark: Boolean
        get() = when (style) {
            CYLPlaceholderHUDStyle.Dark -> true
            CYLPlaceholderHUDStyle.Light, CYLPlaceholderHUDStyle.Custom -> false
            CYLPlaceholderHUDStyle.Automatic -> nightMode
        }

    private val contentColor: Int
        get() = if (style == CYLPlaceholderHUDStyle.Custom) foregroundColor else if (dark) Color.WHITE else Color.BLACK

    private fun applyLook() {
        val boxColor = if (style == CYLPlaceholderHUDStyle.Custom) hudBackgroundColor else if (dark) Color.argb(
            0xE6, 0x1C, 0x1C, 0x1E
        ) else Color.argb(0xF2, 0xFF, 0xFF, 0xFF)
        hudView.background = GradientDrawable().apply {
            setColor(boxColor)
            cornerRadius = dp(this@CYLPlaceholderHUD.cornerRadius).toFloat()
        }
        // A light box on a light page needs an edge: a soft shadow, as the system's HUD boxes have.
        hudView.elevation = dp(8f).toFloat()
        hudView.minimumWidth = dp(minimumSize[0])
        hudView.minimumHeight = dp(minimumSize[1])
        val padding = dp(16f)
        hudView.setPadding(padding, padding, padding, padding)
        hudView.translationX = offsetFromCenter[0] * density
        hudView.translationY = offsetFromCenter[1] * density
        background = when (maskType) {
            CYLPlaceholderHUDMaskType.None, CYLPlaceholderHUDMaskType.Clear -> null
            CYLPlaceholderHUDMaskType.Black -> GradientDrawable().apply { setColor(Color.argb(0x66, 0, 0, 0)) }
            CYLPlaceholderHUDMaskType.Gradient -> GradientDrawable().apply {
                gradientType = GradientDrawable.RADIAL_GRADIENT
                gradientRadius = max(resources.displayMetrics.widthPixels, resources.displayMetrics.heightPixels) / 2f
                colors = intArrayOf(Color.argb(0x22, 0, 0, 0), Color.argb(0x99, 0, 0, 0))
            }
            CYLPlaceholderHUDMaskType.Custom -> GradientDrawable().apply { setColor(backgroundLayerColor) }
        }
        isClickable = maskType != CYLPlaceholderHUDMaskType.None
    }

    /**
     * Where the HUD is added: [container] when it lays children over each other (a FrameLayout, RelativeLayout,
     * ConstraintLayout or CoordinatorLayout), else its nearest such ancestor (the window's content at worst). In a
     * LinearLayout the HUD would get only the space left after the other children, so a long status could not widen
     * the box (CYLSearchViewController's report: "Uploading tags…" clipped to "Uploa" in the 100 dp minimum box).
     */
    private fun hostFor(container: ViewGroup): ViewGroup {
        fun overlays(view: ViewGroup) = view is FrameLayout || view is android.widget.RelativeLayout ||
            view.javaClass.name.let { it.endsWith(".ConstraintLayout") || it.endsWith(".CoordinatorLayout") }
        var view: ViewGroup? = container
        while (view != null) {
            if (overlays(view)) return view
            view = view.parent as? ViewGroup
        }
        return container
    }

    /**
     * Holds the completion of a box dismiss until its fade ends or a show stops the fade. A dismiss made during
     * the fade adds its completion after the held ones, so every completion runs once, in order, as [endTopBar] does.
     */
    private fun holdBoxFadeCompletion(completion: CYLPlaceholderHUDDismissCompletion?) {
        val earlier = boxFadeCompletion
        boxFadeCompletion = when {
            earlier == null -> completion
            completion == null -> earlier
            else -> ({ earlier(); completion() })
        }
    }

    /**
     * Stops a box dismiss that is fading out, as a show made meanwhile does (iOS `present` clears `fadingOut`): the HUD
     * is back at full alpha, and the held completions run now, in order, as [cancelTopBarEnd] does. The fade's end
     * action does nothing once stopped.
     */
    private fun cancelBoxFade() {
        if (!boxFading) return
        boxFading = false
        animate().cancel()
        alpha = 1f
        val completion = boxFadeCompletion
        boxFadeCompletion = null
        completion?.invoke()
    }

    private fun present() {
        // A show made while a box dismiss fades out stops the fade.
        cancelBoxFade()
        val container = containerView?.let(::hostFor) ?: return
        applyLook()
        if (parent != null && parent !== container) (parent as ViewGroup).removeView(this)
        if (parent == null) {
            alpha = 0f
            container.addView(
                this, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
            )
            animate().alpha(1f).setDuration((fadeInAnimationDuration * MILLIS_PER_SECOND).toLong()).start()
        }
        bringToFront()
    }

    private fun showContent(
        newState: CYLPlaceholderHUDState, content: View?, statusText: CharSequence?, icon: Drawable?, animation: String?
    ) {
        ending = false
        handler.removeCallbacks(dismissRunnable)
        cancelTopBarEnd()
        removeTopBar()
        state = newState
        status = statusText
        contentView.removeAllViews()
        placeholderView = null
        val column = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
        }
        content?.let {
            (it.parent as? ViewGroup)?.removeView(it)
            val params = when (it) {
                spinner -> LinearLayout.LayoutParams(dp(animationSize), dp(animationSize))
                bar -> LinearLayout.LayoutParams(dp(160f), LayoutParams.WRAP_CONTENT)
                else -> LinearLayout.LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT)
            }
            column.addView(it, params)
        }
        if (icon != null || !statusText.isNullOrEmpty()) {
            val view = CYLPlaceholderView(context, icon, statusText).apply {
                reportsContentSize = true
                contentMargin = 0f
                defaultTitleColor = contentColor
                defaultIconColor = contentColor
                defaultTitleFont = font
                defaultTitleTypeface = fontTypeface
                iconSizeDp = com.cyl.animateditem.CYLSize(animationSize, animationSize)
                animation?.let { setAnimationFile(it); playPlaceholderAnimation() }
            }
            // FIX (CYLSearchViewController's report, "Uploading tags…" clipped to "Uploa"): added without layout
            // params, the view took a vertical LinearLayout's default width, MATCH_PARENT, which a wrap-content column
            // leaves out of its own width and then forces to the spinner's width. Wrap-content lets the status widen
            // the box, up to iOS's maximum: min(260 dp, the container's width - 32 dp), less the box's 16 dp padding on
            // each side.
            val hostWidthDp =
                ((containerView?.width?.takeIf { it > 0 } ?: resources.displayMetrics.widthPixels) / density)
            val maxBoxWidthDp = minOf(MAXIMUM_WIDTH_DP, maxOf(hostWidthDp - 32f, minimumSize[0]))
            view.preferredMaxLayoutWidth = dp(maxOf(0f, maxBoxWidthDp - 2 * 16f))
            placeholderView = view
            column.addView(view, LinearLayout.LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT))
        }
        contentView.addView(column)
        hudView.contentDescription = statusText
        present()
    }

    /** Shows a spinner (`show`); each call counts until [popActivity]. */
    fun show() = showWithStatus(null)

    /** Shows a spinner with [status] (`showWithStatus:`). */
    fun showWithStatus(status: CharSequence?) {
        activityCount++
        this.status = status
        request(CYLPlaceholderHUDState.Loading, updatesInPlace(CYLPlaceholderHUDState.Loading, false), isBar = false) {
            spinner.indeterminateTintList = android.content.res.ColorStateList.valueOf(contentColor)
            showContent(
                CYLPlaceholderHUDState.Loading, if (loadingAnimationFileName == null) spinner else null, this.status,
                null, loadingAnimationFileName
            )
        }
    }

    /** Shows a progress bar at [progress], 0 to 1 (`showProgress:`). */
    fun showProgress(progress: Float) = showProgress(progress, status)

    /**
     * Shows a progress bar at [progress] with [status] (`showProgress:status:`), in the box or along the top edge
     * ([progressStyle]), after [graceTimeInterval] when the HUD is not shown yet.
     */
    fun showProgress(progress: Float, status: CharSequence?) {
        val value = progress.coerceIn(0f, 1f)
        val topBarStyle = progressStyle == CYLPlaceholderHUDProgressStyle.TopBar
        if (topBarStyle && value >= 1f) {
            // iOS `showTopBar` at 100 %: a waiting top bar is dropped (`dismissAnimated`), a shown one ends,
            // and a waiting or shown spinner or box is left alone.
            if (topBarWaiting) {
                activityCount = 0
                generation++
                cancelGrace()
                return
            }
            if (pendingShow || topBar.parent !== this || topBarFading) return
            // iOS `dismissAnimated` resets the count first, also while the bar fills.
            activityCount = 0
            if (topBarFill != null) return
        }
        if (activityCount == 0 && !(topBarStyle && value >= 1f)) activityCount++
        // After the early returns above: an ignored call (a top bar at 100 % with nothing to end) leaves the progress
        // and the status alone.
        this.progress = value
        bar.progress = (value * PROGRESS_STEPS).toInt()
        this.status = status
        presentProgress()
    }

    /**
     * Presents the progress as a top bar or in the box, through [request]. It shows [status] as it is when the
     * show runs.
     */
    private fun presentProgress() {
        if (progressStyle == CYLPlaceholderHUDProgressStyle.TopBar) {
            request(
                CYLPlaceholderHUDState.Progress, updatesInPlace(CYLPlaceholderHUDState.Progress, true), isBar = true
            ) {
                showTopBar(this.status)
            }
        } else {
            request(
                CYLPlaceholderHUDState.Progress, updatesInPlace(CYLPlaceholderHUDState.Progress, false), isBar = false
            ) {
                showContent(CYLPlaceholderHUDState.Progress, bar, this.status, null, progressAnimationFileName)
            }
        }
    }

    /** Drops a show waiting for its grace time: nothing is shown for it (iOS `pendingShow` torn down). */
    private fun cancelGrace() {
        if (graceRunnable == null) return
        handler.removeCallbacks(graceStart)
        graceRunnable = null
        graceShow = null
        if (parent == null) state = CYLPlaceholderHUDState.Hidden
    }

    private val topBarColor: Int
        get() {
            if (style == CYLPlaceholderHUDStyle.Custom) return foregroundColor
            val value = TypedValue()
            val found = context.theme.resolveAttribute(android.R.attr.colorAccent, value, true)
            return if (
                found && value.type in TypedValue.TYPE_FIRST_COLOR_INT..TypedValue.TYPE_LAST_COLOR_INT
            ) value.data else TOP_BAR_DEFAULT_COLOR
        }

    private fun showTopBar(statusText: CharSequence?) {
        ending = false
        handler.removeCallbacks(dismissRunnable)
        cancelTopBarEnd()
        state = CYLPlaceholderHUDState.Progress
        status = statusText
        if (topBar.parent !== this) {
            contentView.removeAllViews()
            placeholderView = null
            hudView.visibility = GONE
            (topBar.parent as? ViewGroup)?.removeView(topBar)
            topBar.progress = 0
            addView(topBar, LayoutParams(LayoutParams.MATCH_PARENT, max(1, dp(topBarHeight)), Gravity.TOP))
        }
        // No track: only the filled part is drawn, as in a browser.
        topBar.progressDrawable = ClipDrawable(ColorDrawable(topBarColor), Gravity.START, ClipDrawable.HORIZONTAL)
        topBar.contentDescription = topBarDescription(statusText)
        moveTopBar((progress * PROGRESS_STEPS).toInt())
        present()
        if (progress >= 1f) {
            generation++
            endTopBar(null)
        }
    }

    private fun moveTopBar(target: Int) {
        topBarAnimator?.cancel()
        topBarAnimator = null
        if (target <= topBar.progress) {
            // A new page starts again from the left, at once.
            topBar.progress = target
        } else {
            topBarAnimator = ObjectAnimator.ofInt(topBar, "progress", topBar.progress, target).apply {
                duration = TOP_BAR_FILL_MILLIS
                start()
            }
        }
    }

    /**
     * The end of the top bar: it fills to 100 %, then the HUD fades out and [completion] is called. Once: while it
     * already ends, another call only adds its completion. A progress shown meanwhile cancels it ([cancelTopBarEnd]).
     */
    private fun endTopBar(completion: CYLPlaceholderHUDDismissCompletion?) {
        val earlier = topBarEndCompletion
        topBarEndCompletion = when {
            earlier == null -> completion
            completion == null -> earlier
            else -> ({ earlier(); completion() })
        }
        if (topBarFill != null || topBarFading) return
        moveTopBar(topBar.max)
        val fade = Runnable {
            topBarFill = null
            topBarFading = true
            animate().alpha(0f).setDuration((fadeOutAnimationDuration * MILLIS_PER_SECOND).toLong())
                .withEndAction { dismissed(topBarEndCompletion).run() }.start()
        }
        topBarFill = fade
        handler.postDelayed(fade, TOP_BAR_FILL_MILLIS)
    }

    /**
     * Stops the top bar's end, so a progress shown while it fills or fades stays on screen. The completion of the
     * dismiss it stops is still called: that dismiss is over.
     */
    private fun cancelTopBarEnd() {
        if (topBarFill == null && !topBarFading) return
        topBarFill?.let { handler.removeCallbacks(it) }
        topBarFill = null
        if (topBarFading) {
            topBarFading = false
            animate().cancel()
            alpha = 1f
        }
        val completion = topBarEndCompletion
        topBarEndCompletion = null
        completion?.invoke()
    }

    private fun removeTopBar() {
        topBarAnimator?.cancel()
        topBarAnimator = null
        if (topBar.parent === this) removeView(topBar)
        hudView.visibility = VISIBLE
    }

    /** The top bar's spoken label: the status, or the loading text when there is none. */
    private fun topBarDescription(statusText: CharSequence?): CharSequence? =
        if (statusText.isNullOrEmpty()) {
            CYLPlaceholderLocalization.localizedContext(context).getString(R.string.cyl_placeholder_loading_text)
        } else {
            statusText
        }

    /** Changes the status text in place (`setStatus:`). */
    fun setStatus(status: CharSequence?) {
        this.status = status
        placeholderView?.textLabel?.apply {
            text = status
            visibility = if (status.isNullOrEmpty()) GONE else VISIBLE
        }
        if (topBar.parent === this) topBar.contentDescription = topBarDescription(status)
        hudView.contentDescription = status
    }

    private fun showTimed(
        newState: CYLPlaceholderHUDState, icon: Drawable?, status: CharSequence?, animation: String? = null
    ) {
        activityCount = 0
        cancelGrace()
        generation++
        showContent(newState, null, status, icon, animation)
        if (
            hapticsEnabled && (newState == CYLPlaceholderHUDState.Success || newState == CYLPlaceholderHUDState.Error)
        ) {
            performHapticFeedback(HapticFeedbackConstants.CONFIRM)
        }
        handler.postDelayed(dismissRunnable, (displayDurationForString(status) * MILLIS_PER_SECOND).toLong())
    }

    /** Shows the info icon with [status], then hides (`showInfoWithStatus:`). */
    fun showInfoWithStatus(status: CharSequence?) =
        showTimed(
            CYLPlaceholderHUDState.Info,
            infoImage ?: CYLPlaceholderView.imageForStyle(context, CYLPlaceholderStyle.Info), status
        )

    /** Shows the success icon with [status], then hides (`showSuccessWithStatus:`). */
    fun showSuccessWithStatus(status: CharSequence?) =
        showTimed(
            CYLPlaceholderHUDState.Success,
            successImage ?: CYLPlaceholderView.imageForStyle(context, CYLPlaceholderStyle.Info), status,
            successAnimationFileName
        )

    /** Shows the error icon with [status], then hides (`showErrorWithStatus:`). */
    fun showErrorWithStatus(status: CharSequence?) =
        showTimed(
            CYLPlaceholderHUDState.Error,
            errorImage ?: CYLPlaceholderView.imageForStyle(context, CYLPlaceholderStyle.Error), status
        )

    /** Shows [image] with [status], then hides (`showImage:status:`). */
    fun showImage(image: Drawable?, status: CharSequence?) = showTimed(CYLPlaceholderHUDState.Image, image, status)

    /** Shows your [components]; [actions] handle their buttons (`showComponents:actions:`). */
    fun showComponents(components: List<CYLPlaceholderComponent>, actions: Map<String, CYLPlaceholderActionHandler>?) {
        activityCount++
        this.actions = actions.orEmpty()
        // Shown at once, in place of a waiting spinner or progress (as a timed result is), so that wait cannot
        // overwrite them.
        cancelGrace()
        generation++
        showContent(
            CYLPlaceholderHUDState.Custom, CYLPlaceholderStackView(context, components, actions), null, null, null
        )
    }

    /** Shows [scenario]; [actions] handle its buttons (`showScenario:actions:`). */
    fun showScenario(scenario: CYLPlaceholderScenario, actions: Map<String, CYLPlaceholderActionHandler>?) {
        activityCount++
        this.actions = actions.orEmpty()
        cancelGrace()
        generation++
        showContent(
            CYLPlaceholderHUDState.Custom, CYLPlaceholderStackView(context, scenario, actions), null, null, null
        )
    }

    /**
     * Ends one activity (`popActivity`): each [show], [showComponents] and [showScenario], and a progress once until it
     * ends. The HUD hides when no activity is left.
     */
    fun popActivity() {
        if (activityCount > 0) activityCount--
        if (activityCount == 0) dismiss()
    }

    /** Hides at once (`dismiss`). */
    fun dismiss() = dismissWithDelay(0.0, null)

    /** Hides, then calls [completion] (`dismissWithCompletion:`). */
    fun dismissWithCompletion(completion: CYLPlaceholderHUDDismissCompletion?) = dismissWithDelay(0.0, completion)

    /** Hides after [delay] seconds (`dismissWithDelay:`). */
    fun dismissWithDelay(delay: Double) = dismissWithDelay(delay, null)

    /**
     * Hides after [delay] seconds, then calls [completion] (`dismissWithDelay:completion:`). When another HUD is shown
     * meanwhile, it stays and only [completion] runs; the same spinner or progress updated in place is still hidden.
     */
    fun dismissWithDelay(delay: Double, completion: CYLPlaceholderHUDDismissCompletion?) {
        handler.removeCallbacks(dismissRunnable)
        // As iOS: an immediate dismiss drops a show still waiting for its grace time; a delayed one keeps it until its
        // delay ends the HUD.
        if (delay <= 0) cancelGrace()
        // At once, so a show() right after counts from 1 even though the queued dismiss below is then skipped.
        if (delay <= 0) {
            activityCount = 0
            ending = true
        }
        val asked = generation
        handler.postDelayed({
            if (asked != generation) {
                completion?.invoke()
                return@postDelayed
            }
            cancelGrace()
            ending = true
            activityCount = 0
            val finish = dismissed(completion)
            when {
                parent == null -> finish.run()
                // The top bar fills to the end first.
                topBar.parent === this -> endTopBar(completion)
                else -> {
                    boxFading = true
                    holdBoxFadeCompletion(completion)
                    // iOS `dismissAnimated`: a HUD shown again meanwhile (a new generation) stays;
                    // cancelBoxFade has run the completion then.
                    animate().alpha(0f).setDuration((fadeOutAnimationDuration * MILLIS_PER_SECOND).toLong())
                        .withEndAction {
                            // Reads the held completions now; a dismiss made meanwhile replaces this action.
                            if (boxFading && asked == generation) {
                                boxFading = false
                                val held = boxFadeCompletion
                                boxFadeCompletion = null
                                dismissed(held).run()
                            }
                        }.start()
                }
            }
        }, (delay * MILLIS_PER_SECOND).toLong())
    }

    private fun dismissed(completion: CYLPlaceholderHUDDismissCompletion?) = Runnable {
        topBarFading = false
        topBarEndCompletion = null
        (parent as? ViewGroup)?.removeView(this)
        state = CYLPlaceholderHUDState.Hidden
        placeholderView?.stopPlaceholderAnimation()
        removeTopBar()
        completion?.invoke()
    }

    /** How long a timed HUD with [string] stays, in seconds (`displayDurationForString:`). */
    fun displayDurationForString(string: CharSequence?): Double =
        min(max((string?.length ?: 0) * 0.06 + 0.5, minimumDismissTimeInterval), maximumDismissTimeInterval)

    /**
     * The shared HUD and its class-level calls (the iOS class methods).
     */
    companion object {
        private var shared: CYLPlaceholderHUD? = null

        /** The box's widest size, in dp (iOS `CYLPlaceholderHUDMaximumWidth`, 260 pt). */
        const val MAXIMUM_WIDTH_DP = 260f

        // The top bar: how long a step of the progress (and the last one, to 100 %) takes, and its color when the theme
        // has no accent color (the iOS system blue).
        private const val TOP_BAR_FILL_MILLIS = 200L
        private val TOP_BAR_DEFAULT_COLOR = Color.rgb(0x00, 0x7A, 0xFF)

        /**
         * The shared HUD for [containerView]'s window; set its container once (`sharedHUD`).
         */
        @JvmStatic
        fun sharedHUD(containerView: ViewGroup): CYLPlaceholderHUD {
            val hud = shared?.takeIf { it.context === containerView.context }
                ?: CYLPlaceholderHUD(containerView.context, containerView).also { shared = it }
            hud.containerView = containerView
            return hud
        }

        private fun current() = shared

        /** [show] on the shared HUD. */
        fun show() { current()?.show() }
        /** [showWithStatus] on the shared HUD. */
        fun showWithStatus(status: CharSequence?) { current()?.showWithStatus(status) }
        /** [showProgress] on the shared HUD. */
        fun showProgress(progress: Float) { current()?.showProgress(progress) }
        /** [showProgress] with a status on the shared HUD. */
        fun showProgress(progress: Float, status: CharSequence?) { current()?.showProgress(progress, status) }
        /** [setStatus] on the shared HUD. */
        fun setStatus(status: CharSequence?) { current()?.setStatus(status) }
        /** [showInfoWithStatus] on the shared HUD. */
        fun showInfoWithStatus(status: CharSequence?) { current()?.showInfoWithStatus(status) }
        /** [showSuccessWithStatus] on the shared HUD. */
        fun showSuccessWithStatus(status: CharSequence?) { current()?.showSuccessWithStatus(status) }
        /** [showErrorWithStatus] on the shared HUD. */
        fun showErrorWithStatus(status: CharSequence?) { current()?.showErrorWithStatus(status) }
        /** [showImage] on the shared HUD. */
        fun showImage(image: Drawable?, status: CharSequence?) { current()?.showImage(image, status) }
        /** [popActivity] on the shared HUD. */
        fun popActivity() { current()?.popActivity() }
        /** [dismiss] on the shared HUD. */
        fun dismiss() { current()?.dismiss() }
        /** [dismissWithCompletion] on the shared HUD. */
        fun dismissWithCompletion(completion: CYLPlaceholderHUDDismissCompletion?) {
            current()?.dismissWithCompletion(completion)
        }
        /** [dismissWithDelay] on the shared HUD. */
        fun dismissWithDelay(delay: Double) { current()?.dismissWithDelay(delay) }
        /** [dismissWithDelay] with a completion on the shared HUD. */
        fun dismissWithDelay(
            delay: Double, completion: CYLPlaceholderHUDDismissCompletion?
        ) { current()?.dismissWithDelay(delay, completion) }
        /** Whether the shared HUD is on screen (`isVisible`). */
        @JvmStatic fun isVisible(): Boolean = current()?.visible == true
        /** [displayDurationForString] of the shared HUD (default limits without one). */
        fun displayDurationForString(string: CharSequence?): Double =
            current()?.displayDurationForString(string) ?: min(max((string?.length ?: 0) * 0.06 + 0.5, 1.5), 5.0)
    }
}
