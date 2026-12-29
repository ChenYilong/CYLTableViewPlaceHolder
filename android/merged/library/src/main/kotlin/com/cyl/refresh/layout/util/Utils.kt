// Third-party refresh code (Apache-2.0, see the package's LICENSE.refresh-third-party.txt) translated to
// Kotlin; the JVM signatures match the Java version.
package com.cyl.refresh.layout.util

import android.content.res.Resources
import android.graphics.PointF
import android.view.View
import android.view.ViewGroup
import android.view.animation.Interpolator
import android.webkit.WebView
import android.widget.AbsListView
import android.widget.ScrollView
import androidx.coordinatorlayout.widget.CoordinatorLayout
import androidx.core.view.NestedScrollingChild
import androidx.core.view.NestedScrollingParent
import androidx.core.view.ScrollingView
import androidx.core.widget.NestedScrollView
import androidx.recyclerview.widget.RecyclerView
import com.google.android.material.appbar.AppBarLayout
import com.cyl.refresh.layout.api.RefreshComponent
import com.cyl.refresh.layout.api.RefreshKernel
import com.cyl.refresh.merged.R
import com.cyl.refresh.layout.listener.CoordinatorLayoutListener
import kotlin.math.exp

/**
 * Whether a scroll view can scroll further down. A ScrollView's or NestedScrollView's framework extent leaves its
 * bottom padding out, so `canScrollVertically(1)` turns false a padding early, and the end (the footer and the pull-up
 * load) comes too soon. Its own scroll limit counts the padding: the child's height, plus for NestedScrollView the
 * child's vertical margins, less the padded viewport. This asks that limit, with the framework's one-pixel tolerance.
 * Other views keep the framework check. A subclass that overrides `canScrollVertically` to lock its own scrolling is
 * not covered.
 */
internal fun View.canScrollDownPastPadding(): Boolean {
    if (this !is ScrollView && this !is NestedScrollView) return canScrollVertically(1)
    val scroller = this as ViewGroup
    return scroller.childCount > 0 && run {
        val child = scroller.getChildAt(0)
        val lp = child.layoutParams as? ViewGroup.MarginLayoutParams
        val margins = if (this is NestedScrollView && lp != null) lp.topMargin + lp.bottomMargin else 0
        scrollY < child.height + margins - (height - paddingTop - paddingBottom) - 1
    }
}

/**
 * Hooks a CoordinatorLayout content to its app bar (`DesignUtil`); works only when the app has the Material library.
 */
object DesignUtil {
    /**
     * When [content] is a CoordinatorLayout, nested scrolling is turned off and [listener] hears whether its app bar
     * allows refreshing (fully expanded) or loading more (fully collapsed).
     */
    /**
     * Whether CoordinatorLayout and AppBarLayout are on the class path: the Material library is compileOnly, and
     * without it every attach threw NoClassDefFoundError and printed its stack trace.
     */
    private val coordinatorLayoutAvailable: Boolean by lazy {
        try {
            Class.forName("androidx.coordinatorlayout.widget.CoordinatorLayout")
            Class.forName("com.google.android.material.appbar.AppBarLayout")
            true
        } catch (e: Throwable) {
            false
        }
    }

    @JvmStatic
    fun checkCoordinatorLayout(content: View, kernel: RefreshKernel, listener: CoordinatorLayoutListener) {
        if (!coordinatorLayoutAvailable) return
        try {
            if (content is CoordinatorLayout) {
                kernel.refreshLayout.setEnableNestedScroll(false)
                for (i in content.childCount - 1 downTo 0) {
                    val view = content.getChildAt(i)
                    if (view is AppBarLayout) {
                        view.addOnOffsetChangedListener { appBarLayout, verticalOffset ->
                            listener.onCoordinatorUpdate(
                                verticalOffset >= 0, appBarLayout.totalScrollRange + verticalOffset <= 0
                            )
                        }
                    }
                }
            }
        } catch (e: Throwable) {
            // The Material library may be missing at run time; then there is nothing to hook.
            e.printStackTrace()
        }
    }
}

/**
 * Helpers and the layout's interpolators.
 */
class CYLRefreshUtil(private val type: Int) : Interpolator {

    override fun getInterpolation(input: Float): Float {
        if (type == INTERPOLATOR_DECELERATE) return 1.0f - (1.0f - input) * (1.0f - input)
        val interpolated = VISCOUS_FLUID_NORMALIZE * viscousFluid(input)
        return if (interpolated > 0) interpolated + VISCOUS_FLUID_OFFSET else interpolated
    }

    /**
     * The helpers.
     */
    companion object {
        /**
         * The viscous-fluid interpolator.
         */
        @JvmField var INTERPOLATOR_VISCOUS_FLUID = 0

        /**
         * The decelerate interpolator.
         */
        @JvmField var INTERPOLATOR_DECELERATE = 1

        private val density = Resources.getSystem().displayMetrics.density
        private const val VISCOUS_FLUID_SCALE = 8.0f
        private val VISCOUS_FLUID_NORMALIZE = 1.0f / viscousFluid(1.0f)
        private val VISCOUS_FLUID_OFFSET = 1.0f - VISCOUS_FLUID_NORMALIZE * viscousFluid(1.0f)

        private fun viscousFluid(input: Float): Float {
            var x = input * VISCOUS_FLUID_SCALE
            if (x < 1.0f) {
                x -= 1.0f - exp(-x)
            } else {
                val start = 0.36787944117f
                x = 1.0f - exp(1.0f - x)
                x = start + x * (1.0f - start)
            }
            return x
        }

        /**
         * Measures [view]'s height with its layout parameters.
         */
        @JvmStatic
        fun measureViewHeight(view: View): Int {
            val p = view.layoutParams
                ?: ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
            val childWidthSpec = ViewGroup.getChildMeasureSpec(0, 0, p.width)
            val childHeightSpec = if (p.height > 0) View.MeasureSpec.makeMeasureSpec(p.height, View.MeasureSpec.EXACTLY)
            else View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED)
            view.measure(childWidthSpec, childHeightSpec)
            return view.measuredHeight
        }

        /**
         * Scrolls [listView] by [y] pixels.
         */
        @JvmStatic
        fun scrollListBy(listView: AbsListView, y: Int) {
            listView.scrollListBy(y)
        }

        /**
         * True for views that scroll by themselves (lists, scroll views, web views, nested scrolling children).
         */
        @JvmStatic
        fun isScrollableView(view: View): Boolean {
            if (view is RefreshComponent) return false
            return view is AbsListView
                || view is ScrollView
                || view is ScrollingView
                || view is WebView
                || view is NestedScrollingChild
        }

        /**
         * True for views that can be the content: scrolling views, pagers, nested scrolling parents.
         */
        @JvmStatic
        fun isContentView(view: View): Boolean {
            if (view is RefreshComponent) return false
            return isScrollableView(view) || isPager(view) || view is NestedScrollingParent
        }

        /**
         * True for a ViewPager or a ViewPager2 (or a subclass), found by class name: the kernel does not link either
         * class, so an app without viewpager2 (the layout around a plain list) does not crash with a
         * NoClassDefFoundError the first time a content view is checked.
         */
        @JvmStatic
        fun isPager(view: View): Boolean {
            var type: Class<*>? = view.javaClass
            while (type != null) {
                if (
                    type.name == "androidx.viewpager2.widget.ViewPager2"
                        || type.name == "androidx.viewpager.widget.ViewPager"
                ) return true
                type = type.superclass
            }
            return false
        }

        /**
         * Flings [scrollableView] with [velocity].
         */
        @JvmStatic
        fun fling(scrollableView: View, velocity: Int) {
            when (scrollableView) {
                is ScrollView -> scrollableView.fling(velocity)
                is AbsListView -> scrollableView.fling(velocity)
                is WebView -> scrollableView.flingScroll(0, velocity)
                is NestedScrollView -> scrollableView.fling(velocity)
                is RecyclerView -> scrollableView.fling(0, velocity)
            }
        }

        /**
         * True when [targetView] (or the child under [touch]) is at its top.
         */
        @JvmStatic
        fun canRefresh(targetView: View, touch: PointF?): Boolean {
            if (targetView.canScrollVertically(-1) && targetView.visibility == View.VISIBLE) return false
            if (targetView is ViewGroup && touch != null) {
                val point = PointF()
                for (i in targetView.childCount downTo 1) {
                    val child = targetView.getChildAt(i - 1)
                    if (isTransformedTouchPointInView(targetView, child, touch.x, touch.y, point)) {
                        val tag = child.getTag(R.id.srl_tag)
                        if ("fixed" == tag || "fixed-bottom" == tag) return false
                        touch.offset(point.x, point.y)
                        val can = canRefresh(child, touch)
                        touch.offset(-point.x, -point.y)
                        return can
                    }
                }
            }
            return true
        }

        /**
         * True when [targetView] (or the child under [touch]) is at its end; [contentFull] false also needs content
         * that scrolls.
         */
        @JvmStatic
        fun canLoadMore(targetView: View, touch: PointF?, contentFull: Boolean): Boolean {
            if (targetView.canScrollDownPastPadding() && targetView.visibility == View.VISIBLE) return false
            if (targetView is ViewGroup && touch != null && !isScrollableView(targetView)) {
                val point = PointF()
                for (i in targetView.childCount downTo 1) {
                    val child = targetView.getChildAt(i - 1)
                    if (isTransformedTouchPointInView(targetView, child, touch.x, touch.y, point)) {
                        val tag = child.getTag(R.id.srl_tag)
                        if ("fixed" == tag || "fixed-top" == tag) return false
                        touch.offset(point.x, point.y)
                        val can = canLoadMore(child, touch, contentFull)
                        touch.offset(-point.x, -point.y)
                        return can
                    }
                }
            }
            return contentFull || targetView.canScrollVertically(-1)
        }

        /**
         * True when ([x], [y]) in [group] is inside [child]; [outLocalPoint] gets the offset into the child.
         */
        @JvmStatic
        fun isTransformedTouchPointInView(
            group: View, child: View, x: Float, y: Float, outLocalPoint: PointF?
        ): Boolean {
            if (child.visibility != View.VISIBLE) return false
            val px = x + group.scrollX - child.left
            val py = y + group.scrollY - child.top
            val isInView = px >= 0 && py >= 0 && px < child.width && py < child.height
            if (isInView && outLocalPoint != null) outLocalPoint.set(px - x, py - y)
            return isInView
        }

        /**
         * [dpValue] in pixels.
         */
        @JvmStatic
        fun dp2px(dpValue: Float): Int = (0.5f + dpValue * density).toInt()

        /**
         * [pxValue] in dp.
         */
        @JvmStatic
        fun px2dp(pxValue: Int): Float = pxValue / density
    }
}
