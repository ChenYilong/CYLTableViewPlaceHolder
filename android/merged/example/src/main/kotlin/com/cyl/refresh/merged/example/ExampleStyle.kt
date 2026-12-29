package com.cyl.refresh.merged.example

import android.animation.ValueAnimator
import android.content.Context
import android.content.res.Configuration
import android.database.ContentObserver
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Shader
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.View
import android.view.animation.LinearInterpolator
import com.cyl.classifymenu.CYLTagBackgroundStyle
import com.cyl.tabbar.CYLEnums
import kotlin.math.sin

/** The text size of the example's list rows. */
internal const val ROW_TEXT_SP = 17f

/** The minimum height of a list row. */
internal const val ROW_MIN_HEIGHT_DP = 48f

/** The side padding of a page and of a row. */
internal const val ROW_PADDING_DP = 16f

/** How long a demo refresh pretends to load. */
internal const val DEMO_LOAD_MILLIS = 2000L

/**
 * The example's one place for its look (docs/instructions/examples.md, "Liquid Glass first, a flat switch, and the page
 * gradient"), as the iOS example's `CYLScenarioStyle`: Liquid Glass or flat for the tag lists and the tab bar together,
 * and the two-color gradient behind the tab pages, pale in light mode and deep in dark mode.
 */
object ExampleStyle {

    /** Kept in memory only, so every launch starts in Liquid Glass; it survives the activity's recreation. */
    var isFlat = false

    /** The tag lists' and their section cards' background style. */
    val tagBackgroundStyle: CYLTagBackgroundStyle
        get() = if (isFlat) CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat
            else CYLTagBackgroundStyle.CYLTagBackgroundStyleLiquidGlass

    /** The tab bar's style. */
    val tabBarStyle: CYLEnums.CYLTabBarStyleType
        get() = if (isFlat) CYLEnums.CYLTabBarStyleType.FlatDesign else CYLEnums.CYLTabBarStyleType.LiquidGlass

    /** The page gradient of one appearance, with its two waves. */
    data class Palette(val start: Int, val end: Int, val upperWave: Int, val lowerWave: Int)

    // Dark mode's sources, read on 2026-11-30 from the profile the iTerm2 running on macOS uses (only a macOS session
    // reads them): its Background Color and Foreground Color.
    private const val TERMINAL_BACKGROUND = 0xFF00033F.toInt()
    private const val TERMINAL_FOREGROUND = 0xFF00FFBC.toInt()

    // Light mode's two colors, a pale base: measured on 2026-11-30 from the owner's reference screenshot.
    private const val LIGHT_START = 0xFFA6FEE7.toInt()
    private const val LIGHT_END = 0xFFB8B8CA.toInt()

    private fun thin(color: Int, alpha: Float) = (color and 0x00FFFFFF) or ((alpha * 255).toInt() shl 24)

    /** Pale in light mode. */
    val LIGHT = Palette(LIGHT_START, LIGHT_END, thin(LIGHT_START, 0.55f), thin(LIGHT_END, 0.45f))

    /**
     * Deep in dark mode: the gradient ends a third of the way from the background to the foreground color (#005769).
     */
    val DARK = Palette(
        TERMINAL_BACKGROUND, 0xFF005769.toInt(), thin(TERMINAL_FOREGROUND, 0.16f), thin(TERMINAL_BACKGROUND, 0.35f)
    )

    private fun isNight(configuration: Configuration) =
        configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES

    /** The palette of [configuration]'s appearance. No appearance is forced: a theme change recreates the pages. */
    fun palette(configuration: Configuration): Palette = if (isNight(configuration)) DARK else LIGHT

    /** The content color on the gradient (iOS `label`): black in light mode, white in dark mode. */
    fun labelColor(context: Context): Int =
        if (isNight(context.resources.configuration)) 0xFFFFFFFF.toInt() else 0xFF000000.toInt()

    /** The secondary text color on the gradient. */
    fun secondaryLabelColor(context: Context): Int = thin(labelColor(context), 0.72f)
}

/**
 * One wave of the backdrop: [level] is its middle line as a part of the height, [length] its wavelength as a part of
 * the width, [period] the milliseconds it takes to move by one wavelength; [upper] picks the palette's wave color.
 */
data class Wave(
    val upper: Boolean, val level: Float, val amplitudeDp: Float, val length: Float, val period: Long,
    val movesRight: Boolean
) {

    /** The wave's color in [palette]. */
    fun color(palette: ExampleStyle.Palette): Int = if (upper) palette.upperWave else palette.lowerWave

    /** The horizontal move at [fraction] of a loop: from one end to the other is exactly one wavelength. */
    fun offset(fraction: Float, wavelength: Float): Float = if (movesRight) (fraction - 1f) * wavelength
        else -fraction * wavelength
}

/**
 * The page background of the tab pages: the two-color diagonal gradient of the current appearance with two waves moving
 * across its lower part, so the glass cards and tags have something to refract. A [ValueAnimator] runs each wave, only
 * while the view is shown; when the system's animations are off (Android's Reduce Motion) the gradient is still,
 * without waves.
 */
class BackdropView(context: Context) : View(context) {

    companion object {
        /** The two waves, kept in the lower part so the title and the status bar stay on the plain gradient. */
        val WAVES = listOf(
            Wave(true, 0.60f, 28f, 1.0f, 9000L, false),
            Wave(false, 0.76f, 22f, 0.75f, 7000L, true),
        )
    }

    /** The colors in use. */
    var palette: ExampleStyle.Palette = ExampleStyle.palette(context.resources.configuration)
        private set

    // An activity that handles the theme change itself keeps this view: take the new colors.
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        palette = ExampleStyle.palette(newConfig)
        shade(width, height)
        invalidate()
    }

    private fun shade(w: Int, h: Int) {
        gradientPaint.shader =
            LinearGradient(0f, 0f, w.toFloat(), h.toFloat(), palette.start, palette.end, Shader.TileMode.CLAMP)
    }

    private val gradientPaint = Paint()
    private val wavePaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val paths = WAVES.map { Path() }
    private var animators: List<ValueAnimator> = emptyList()

    /** True while the waves move. */
    val isMoving: Boolean get() = animators.isNotEmpty()

    // The setting can change while the app runs.
    private val motionObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
        override fun onChange(selfChange: Boolean) = restartWaves()
    }

    private fun reducesMotion(): Boolean =
        Settings.Global.getFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        context.contentResolver.registerContentObserver(
            Settings.Global.getUriFor(Settings.Global.ANIMATOR_DURATION_SCALE), false, motionObserver,
        )
        restartWaves()
    }

    override fun onDetachedFromWindow() {
        context.contentResolver.unregisterContentObserver(motionObserver)
        stopWaves()
        super.onDetachedFromWindow()
    }

    // Also after a return from the background: the window is visible again.
    override fun onWindowVisibilityChanged(visibility: Int) {
        super.onWindowVisibilityChanged(visibility)
        restartWaves()
    }

    override fun onVisibilityChanged(changedView: View, visibility: Int) {
        super.onVisibilityChanged(changedView, visibility)
        restartWaves()
    }

    private fun stopWaves() {
        animators.forEach { it.cancel() }
        animators = emptyList()
    }

    private fun restartWaves() {
        stopWaves()
        if (isAttachedToWindow && windowVisibility == VISIBLE && isShown && !reducesMotion()) {
            animators = WAVES.map { wave ->
                ValueAnimator.ofFloat(0f, 1f).apply {
                    duration = wave.period
                    repeatCount = ValueAnimator.INFINITE
                    interpolator = LinearInterpolator()
                    addUpdateListener { invalidate() }
                    start()
                }
            }
        }
        invalidate()
    }

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        shade(w, h)
        val density = resources.displayMetrics.density
        WAVES.zip(paths).forEach { (wave, path) ->
            path.reset()
            val wavelength = w * wave.length
            if (wavelength <= 0f) return@forEach
            val middle = h * wave.level
            // One wavelength wider than the view, so that moving it by one wavelength loops without a seam.
            val end = w + wavelength + 4f
            path.moveTo(0f, h.toFloat())
            var x = 0f
            while (x <= end) {
                path.lineTo(x, middle + wave.amplitudeDp * density * sin(2.0 * Math.PI * x / wavelength).toFloat())
                x += 4f
            }
            path.lineTo(x, h.toFloat())
            path.close()
        }
    }

    override fun onDraw(canvas: Canvas) {
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), gradientPaint)
        animators.forEachIndexed { index, animator ->
            val wave = WAVES[index]
            wavePaint.color = wave.color(palette)
            canvas.save()
            canvas.translate(wave.offset(animator.animatedValue as Float, width * wave.length), 0f)
            canvas.drawPath(paths[index], wavePaint)
            canvas.restore()
        }
    }
}
