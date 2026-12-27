package com.cyl.refresh.merged.example

import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.HorizontalScrollView
import android.widget.ScrollView
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.doOnAttach
import androidx.core.view.doOnDetach
import androidx.core.view.updatePadding
import androidx.core.widget.NestedScrollView
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.cyl.refresh.layout.CYLRefreshLayout
import com.cyl.tabbar.CYLTabBar

/**
 * Under a tab bar that floats over the pages (Liquid Glass, flat), CYLTabBarController hands the bar's height to the
 * pages as their bottom inset. That area is the refresh footer area (owner, 2026-12-25): the page's vertical lists end
 * above it and still scroll under the bar; a page with nothing to scroll ends above it. The classic bar gives 0.
 * A refresh layout around such a list gets the same height, so its footer fills the bar's area at the list's end.
 * It takes the target's window-insets listener, so a target must not have one of its own (no tab page or scroller
 * of this example does); a second call on the same target does nothing.
 * [measuredFromBar] takes the list's padding from the tab bar's top instead of the window inset (see [cylPadToBarTop]).
 */
internal fun View.cylEndAboveTabBar(measuredFromBar: Boolean = false) {
    val targets = ArrayList<View>().also { verticalScrollers(this, it) }.ifEmpty { listOf(this) }
    targets.forEach { if (measuredFromBar) it.cylPadToBarTop(this) else it.cylPadByBottomInset() }
    refreshLayouts(this).filter { layout -> targets.any { it !== layout && it.isInside(layout) } }.forEach { it.cylRaiseFooterByBottomInset() }
}

private fun refreshLayouts(view: View): List<CYLRefreshLayout> =
    listOfNotNull(view as? CYLRefreshLayout) +
        (view as? ViewGroup)?.let { group -> (0 until group.childCount).flatMap { refreshLayouts(group.getChildAt(it)) } }.orEmpty()

private fun View.isInside(ancestor: View): Boolean = generateSequence(parent) { it.parent }.any { it === ancestor }

private fun CYLRefreshLayout.cylRaiseFooterByBottomInset() {
    if (getTag(R.id.cyl_tab_bar_inset) != null) return
    setTag(R.id.cyl_tab_bar_inset, true)
    ViewCompat.setOnApplyWindowInsetsListener(this) { _, insets ->
        bottomOverlayInset = insets.getInsets(WindowInsetsCompat.Type.systemBars()).bottom
        insets
    }
    doOnAttach { ViewCompat.requestApplyInsets(it) }
}

private fun verticalScrollers(view: View, into: MutableList<View>) {
    when {
        view is ScrollView || view is NestedScrollView -> into += view
        view is RecyclerView -> if ((view.layoutManager as? LinearLayoutManager)?.orientation != RecyclerView.HORIZONTAL) into += view
        view is HorizontalScrollView -> Unit
        view is ViewGroup -> for (i in 0 until view.childCount) verticalScrollers(view.getChildAt(i), into)
    }
}

private fun View.cylPadByBottomInset() {
    if (getTag(R.id.cyl_tab_bar_inset) != null) return
    setTag(R.id.cyl_tab_bar_inset, true)
    val base = paddingBottom
    if (this is ViewGroup && (this is ScrollView || this is NestedScrollView || this is RecyclerView)) clipToPadding = false
    ViewCompat.setOnApplyWindowInsetsListener(this) { view, insets ->
        view.updatePadding(bottom = base + insets.getInsets(WindowInsetsCompat.Type.systemBars()).bottom)
        insets
    }
    // A pushed page is added after the window's insets were dispatched: ask for them again.
    doOnAttach { ViewCompat.requestApplyInsets(it) }
}

/**
 * Pads the list so its end stops at the tab bar's top, read from the bar on every pre-draw (the bar can move or change
 * height). The distance is taken from [page]'s bottom, not the list's own: a list nested in another one moves with it,
 * so its own bottom would feed back into its padding. The list's end is the bar's top itself, not the window's bottom
 * inset, so the list ends above the bar in both styles. The Refresh tab uses this; the other tabs keep
 * [cylPadByBottomInset].
 */
private fun View.cylPadToBarTop(page: View) {
    if (getTag(R.id.cyl_tab_bar_inset) != null) return
    setTag(R.id.cyl_tab_bar_inset, true)
    val base = paddingBottom
    if (this is ViewGroup && (this is ScrollView || this is NestedScrollView || this is RecyclerView)) clipToPadding = false
    var tabBar: CYLTabBar? = null
    var observer: ViewTreeObserver? = null
    lateinit var check: ViewTreeObserver.OnPreDrawListener
    check = ViewTreeObserver.OnPreDrawListener {
        val bar = tabBar?.takeIf { it.isAttachedToWindow } ?: findTabBar().also { tabBar = it }
        fitBottomToBarTop(base, bar, page)
        true
    }
    doOnAttach { observer = it.viewTreeObserver.also { o -> o.addOnPreDrawListener(check) } }
    doOnDetach {
        observer?.removeOnPreDrawListener(check)
        observer = null
    }
}

/**
 * Sets this list's bottom padding to [base] plus the space from [reference]'s bottom to [tabBar]'s top (0 with no shown
 * bar, or a bar that does not overlap the page).
 */
internal fun View.fitBottomToBarTop(base: Int, tabBar: View?, reference: View) {
    val pad = base + spaceBelowBarTop(reference, tabBar)
    if (paddingBottom != pad) updatePadding(bottom = pad)
}

private fun spaceBelowBarTop(reference: View, tabBar: View?): Int {
    if (tabBar == null || !tabBar.isShown) return 0
    val pageBottom = IntArray(2).also { reference.getLocationInWindow(it) }.let { it[1] + reference.height }
    val barTop = IntArray(2).also { tabBar.getLocationInWindow(it) }[1]
    return (pageBottom - barTop).coerceAtLeast(0)
}

private fun View.findTabBar(): CYLTabBar? = (rootView as? ViewGroup)?.let(::firstTabBar)

private fun firstTabBar(view: View): CYLTabBar? = when (view) {
    is CYLTabBar -> view
    is ViewGroup -> (0 until view.childCount).firstNotNullOfOrNull { firstTabBar(view.getChildAt(it)) }
    else -> null
}
