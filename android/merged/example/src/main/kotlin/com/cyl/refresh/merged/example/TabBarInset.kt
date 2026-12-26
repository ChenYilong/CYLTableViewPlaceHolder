package com.cyl.refresh.merged.example

import android.view.View
import android.view.ViewGroup
import android.widget.HorizontalScrollView
import android.widget.ScrollView
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.doOnAttach
import androidx.core.view.updatePadding
import androidx.core.widget.NestedScrollView
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView

/**
 * Under a tab bar that floats over the pages (Liquid Glass, flat), CYLTabBarController hands the bar's height to the
 * pages as their bottom inset. That area is the refresh footer area (owner, 2026-12-25): the page's vertical lists end
 * above it and still scroll under the bar; a page with nothing to scroll ends above it. The classic bar gives 0.
 * It takes the target's window-insets listener, so a target must not have one of its own (no tab page or scroller
 * of this example does); a second call on the same target does nothing.
 */
internal fun View.cylEndAboveTabBar() {
    val targets = ArrayList<View>().also { verticalScrollers(this, it) }.ifEmpty { listOf(this) }
    targets.forEach { it.cylPadByBottomInset() }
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
