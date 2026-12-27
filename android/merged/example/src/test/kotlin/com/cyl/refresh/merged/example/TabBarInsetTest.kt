package com.cyl.refresh.merged.example

import android.app.Activity
import android.content.Context
import android.view.View
import android.widget.FrameLayout
import android.widget.ScrollView
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import androidx.test.core.app.ApplicationProvider
import com.cyl.refresh.CYLRefreshBackNormalFooter
import com.cyl.refresh.cyl_footer
import com.cyl.refresh.layout.CYLRefreshLayout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner

/** A tab page reserves exactly the tab bar, on its list when it has one (owner, 2026-12-25). */
@RunWith(RobolectricTestRunner::class)
class TabBarInsetTest {

    private val context = ApplicationProvider.getApplicationContext<Context>()

    private fun dispatch(view: View, bottom: Int) {
        val insets = WindowInsetsCompat.Builder().setInsets(WindowInsetsCompat.Type.systemBars(), Insets.of(0, 0, 0, bottom)).build()
        ViewCompat.dispatchApplyWindowInsets(view, insets)
    }

    @Test
    fun aListScrollsUnderTheBarAndEndsExactlyAboveIt() {
        val list = RecyclerView(context).apply { layoutManager = LinearLayoutManager(context) }
        val page = FrameLayout(context).apply { addView(list) }
        page.cylEndAboveTabBar()
        dispatch(list, 214)
        assertEquals(214, list.paddingBottom)
        assertEquals(0, page.paddingBottom)
        assertFalse(list.clipToPadding)
        // The classic bar, or a hidden one, covers nothing.
        dispatch(list, 0)
        assertEquals(0, list.paddingBottom)
    }

    @Test
    fun askingTwiceAddsTheInsetOnce() {
        val page = FrameLayout(context).apply { setPadding(0, 0, 0, 10) }
        page.cylEndAboveTabBar()
        dispatch(page, 214)
        page.cylEndAboveTabBar()
        dispatch(page, 214)
        assertEquals(224, page.paddingBottom)
    }

    @Test
    fun atTheListsEndTheFooterRestsAtTheBarsTop() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val content = View(activity).apply { minimumHeight = 5000 }
        val scroll = ScrollView(activity).apply { addView(content, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 5000)) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(scroll)
        val footer = CYLRefreshBackNormalFooter(activity)
        layout.cyl_footer = footer
        activity.setContentView(layout)
        layout.cylEndAboveTabBar()
        dispatch(layout, 214)
        dispatch(scroll, 214)
        fun footerTopAfterAFrame(): Int {
            repeat(2) {
                layout.measure(View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(2000, View.MeasureSpec.EXACTLY))
                layout.layout(0, 0, 1080, 2000)
                layout.viewTreeObserver.dispatchOnPreDraw()
            }
            return footer.view.view.top
        }
        // Mid-list, rows scroll under the bar: the footer waits below the layout.
        assertEquals(2000, footerTopAfterAFrame())
        scroll.scrollTo(0, 100_000)
        assertEquals(2000 - 214, footerTopAfterAFrame())
    }

    @Test
    fun aPageWithNothingToScrollEndsAboveTheBar() {
        val page = FrameLayout(context)
        page.cylEndAboveTabBar()
        dispatch(page, 214)
        assertEquals(214, page.paddingBottom)
    }

    /** The Refresh tab's root as StackPage.push builds it: a refresh layout around a tag menu with a ScrollView inside. */
    @Test
    fun aRefreshRootsMenuEndsAboveTheBarWhenTheInsetArrivesAtThePage() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val tags = View(activity).apply { minimumHeight = 3000 }
        val scroll = ScrollView(activity).apply { addView(tags, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 3000)) }
        val menu = FrameLayout(activity).apply { addView(scroll, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(menu)
        layout.cyl_footer = CYLRefreshBackNormalFooter(activity)
        val page = FrameLayout(activity).apply { addView(layout, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)) }
        page.cylEndAboveTabBar()
        activity.setContentView(page)
        dispatch(page, 214)
        assertEquals(214, scroll.paddingBottom)
        assertFalse(scroll.clipToPadding)
    }

    /**
     * The Refresh tab's tag menu, in Liquid Glass and flat: the tag list reports the same height whatever the bottom padding
     * is (it does not shrink to fit the padding), so the ScrollView's range grows by exactly the padding. The padding that ends
     * the list at the bar's top therefore does not limit the scroll range.
     */
    @Test
    fun theTagMenuScrollRangeGrowsByItsBottomPaddingInGlassAndFlat() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        try {
            for (flat in listOf(false, true)) {
                ExampleStyle.isFlat = flat
                val sections = List(40) { s -> MenuSection("Section $s", List(12) { i -> MenuItem("Tag $s-$i", null, null) {} }) }
                val menu = tagMenu(activity, sections)
                val scroll = menu.getChildAt(1) as ScrollView
                val list = scroll.getChildAt(0)
                activity.setContentView(FrameLayout(activity).apply { addView(menu, FrameLayout.LayoutParams(VIEWPORT_WIDTH, VIEWPORT_HEIGHT)) })
                fun layoutWithPadding(pad: Int): Int {
                    scroll.setPadding(0, 0, 0, pad)
                    scroll.clipToPadding = false
                    menu.measure(View.MeasureSpec.makeMeasureSpec(VIEWPORT_WIDTH, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(VIEWPORT_HEIGHT, View.MeasureSpec.EXACTLY))
                    menu.layout(0, 0, VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
                    // The ScrollView's own range: the list's height past the viewport's inside the padding.
                    return maxOf(0, list.height - (scroll.height - scroll.paddingTop - scroll.paddingBottom))
                }
                val rangeWithoutPadding = layoutWithPadding(0)
                val listHeight = list.height
                println("CYLRANGE flat=$flat pad=0 listHeight=$listHeight range=$rangeWithoutPadding")
                assertTrue("the list is taller than the viewport, so it can scroll", listHeight > VIEWPORT_HEIGHT)
                for (pad in listOf(9, 231)) {
                    val range = layoutWithPadding(pad)
                    println("CYLRANGE flat=$flat pad=$pad listHeight=${list.height} range=$range")
                    assertEquals("the list keeps its height with padding $pad", listHeight, list.height)
                    assertEquals("the range grows by the padding $pad", rangeWithoutPadding + pad, range)
                }
            }
        } finally {
            ExampleStyle.isFlat = false
        }
    }

    /**
     * The menu that ends above the bar scrolls to its real end, past the padding; the default menu keeps the framework's
     * extent, which stops a padding short (`canScrollVertically(1)` false), so the refresh layout would take the next pull
     * as a load.
     */
    @Test
    fun theRefreshMenuScrollsToItsEndPastThePaddingAndTheDefaultMenuStopsShort() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val sections = List(40) { s -> MenuSection("Section $s", List(12) { i -> MenuItem("Tag $s-$i", null, null) {} }) }
        val plain = tagMenu(activity, sections)
        val fitted = tagMenu(activity, sections, endsAboveBarTop = true)
        val plainScroll = plain.getChildAt(1) as ScrollView
        val fittedScroll = fitted.getChildAt(1) as ScrollView
        val range = layoutMenu(plain, plainScroll, BAR_HEIGHT)
        assertEquals(range, layoutMenu(fitted, fittedScroll, BAR_HEIGHT))
        assertTrue("the list has a range to scroll", range > 0)
        // The framework's extent is the viewport, so it reports the end a padding too early.
        plainScroll.scrollTo(0, range - BAR_HEIGHT)
        assertFalse(plainScroll.canScrollVertically(1))
        // The Refresh menu keeps scrolling to the real end.
        fittedScroll.scrollTo(0, range - 2)
        assertTrue(fittedScroll.canScrollVertically(1))
        fittedScroll.scrollTo(0, range)
        assertFalse(fittedScroll.canScrollVertically(1))
    }

    /** Lays [menu] out in the viewport with [pad] under its list, and returns the ScrollView's range (the list past the padded viewport). */
    private fun layoutMenu(menu: FrameLayout, scroll: ScrollView, pad: Int): Int {
        scroll.setPadding(0, 0, 0, pad)
        scroll.clipToPadding = false
        menu.measure(View.MeasureSpec.makeMeasureSpec(VIEWPORT_WIDTH, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(VIEWPORT_HEIGHT, View.MeasureSpec.EXACTLY))
        menu.layout(0, 0, VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
        return maxOf(0, scroll.getChildAt(0).height - (scroll.height - scroll.paddingTop - scroll.paddingBottom))
    }

    private companion object {
        const val BAR_HEIGHT = 231
        const val VIEWPORT_WIDTH = 1080
        const val VIEWPORT_HEIGHT = 2125
    }
}
