package com.cyl.refresh.merged.example

import android.app.Activity
import android.content.Context
import android.view.View
import android.widget.FrameLayout
import android.widget.ScrollView
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.widget.NestedScrollView
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import androidx.test.core.app.ApplicationProvider
import com.cyl.refresh.CYLRefreshBackNormalFooter
import com.cyl.refresh.cyl_footer
import com.cyl.refresh.layout.CYLRefreshLayout
import com.cyl.refresh.layout.util.CYLRefreshUtil
import com.cyl.tabbar.CYLTabBar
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
        val insets = WindowInsetsCompat.Builder()
            .setInsets(WindowInsetsCompat.Type.systemBars(), Insets.of(0, 0, 0, bottom))
            .build()
        ViewCompat.dispatchApplyWindowInsets(view, insets)
    }

    @Test
    fun aListScrollsUnderTheBarAndPadsItsBottomByTheInset() {
        val list = RecyclerView(context).apply { layoutManager = LinearLayoutManager(context) }
        val page = FrameLayout(context).apply { addView(list) }
        page.cylEndAboveTabBar()
        dispatch(list, 214)
        assertEquals(214, list.paddingBottom)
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
    fun atTheListsEndTheFooterRestsAtTheBarsTopOnTheWindowInsetPath() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val content = View(activity).apply { minimumHeight = 5000 }
        val scroll = ScrollView(activity).apply {
            addView(content, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 5000))
        }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(scroll)
        val footer = CYLRefreshBackNormalFooter(activity)
        layout.cyl_footer = footer
        activity.setContentView(layout)
        scroll.cylEndAboveTabBar()
        dispatch(layout, 214)
        dispatch(scroll, 214)
        fun footerTopAfterAFrame(): Int {
            repeat(2) {
                layout.measure(
                    View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY),
                    View.MeasureSpec.makeMeasureSpec(2000, View.MeasureSpec.EXACTLY)
                )
                layout.layout(0, 0, 1080, 2000)
                layout.viewTreeObserver.dispatchOnPreDraw()
            }
            return footer.view.view.top
        }
        // Mid-list, rows scroll under the bar: the footer waits below the layout.
        assertEquals(2000, footerTopAfterAFrame())
        // The real end is 5000 + 214 - 2000 = 3214. The footer waits 114 px short of it, and 2 px short of it.
        scroll.scrollTo(0, 3100)
        assertEquals(2000, footerTopAfterAFrame())
        scroll.scrollTo(0, 3212)
        assertEquals(2000, footerTopAfterAFrame())
        scroll.scrollTo(0, 3214)
        assertEquals(2000 - 214, footerTopAfterAFrame())
        scroll.scrollTo(0, 100_000)
        assertEquals(2000 - 214, footerTopAfterAFrame())
    }

    /**
     * The load gate: in the bottom padding a drag up scrolls the list, and the load starts one pixel before the real
     * end (the framework's tolerance). The framework's extent alone would call the list at its end from 2999 (5000 -
     * 2000 - 1), 215 px before 3214.
     */
    @Test
    fun aPaddedScrollViewLoadsOnlyAtItsRealEnd() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val content = View(activity).apply { minimumHeight = 5000 }
        val scroll = ScrollView(activity).apply {
            addView(content, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 5000))
        }
        scroll.cylEndAboveTabBar()
        activity.setContentView(scroll)
        dispatch(scroll, 214)
        scroll.measure(
            View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(2000, View.MeasureSpec.EXACTLY)
        )
        scroll.layout(0, 0, 1080, 2000)
        // 3100 lies in the padding band: not the list's end, so no load.
        scroll.scrollTo(0, 3100)
        assertFalse(CYLRefreshUtil.canLoadMore(scroll, null, true))
        scroll.scrollTo(0, 3212)
        assertFalse(CYLRefreshUtil.canLoadMore(scroll, null, true))
        // The padded limit is 3214; the framework's one-pixel tolerance makes 3213 the first load.
        scroll.scrollTo(0, 3213)
        assertTrue(CYLRefreshUtil.canLoadMore(scroll, null, true))
        scroll.scrollTo(0, 100_000)
        assertTrue(CYLRefreshUtil.canLoadMore(scroll, null, true))
    }

    /**
     * A NestedScrollView's own limit also counts its child's bottom margin, here 72 px: the list ends at 5000 + 72 -
     * 2000 = 3072, so a drag up at 3070 still scrolls and the load waits until 3071 (the framework's one-pixel
     * tolerance).
     */
    @Test
    fun aNestedScrollViewLoadsOnlyPastTheChildBottomMargin() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val content = View(activity).apply { minimumHeight = 5000 }
        val scroll = NestedScrollView(activity).apply {
            addView(
                content,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 5000).apply { bottomMargin = 72 }
            )
        }
        activity.setContentView(scroll)
        scroll.measure(
            View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(2000, View.MeasureSpec.EXACTLY)
        )
        scroll.layout(0, 0, 1080, 2000)
        scroll.scrollTo(0, 3070)
        assertFalse(CYLRefreshUtil.canLoadMore(scroll, null, true))
        scroll.scrollTo(0, 3071)
        assertTrue(CYLRefreshUtil.canLoadMore(scroll, null, true))
        // With 214 px of bottom padding the limit is 5000 + 72 - (2000 - 214) = 3286, so the load starts at 3285.
        scroll.setPadding(0, 0, 0, 214)
        scroll.clipToPadding = false
        scroll.scrollTo(0, 3284)
        assertFalse(CYLRefreshUtil.canLoadMore(scroll, null, true))
        scroll.scrollTo(0, 3285)
        assertTrue(CYLRefreshUtil.canLoadMore(scroll, null, true))
    }

    /**
     * The Feed page calls the helper on its list, which sits inside a frame inside its refresh layout: the layout's
     * footer still rises.
     */
    @Test
    fun aListInsideARefreshLayoutRaisesTheLayoutsFooterWhenTheListIsTheReceiver() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val list = RecyclerView(activity).apply { layoutManager = LinearLayoutManager(activity) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(FrameLayout(activity).apply {
            addView(
                list,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
        })
        activity.setContentView(layout)
        list.cylEndAboveTabBar()
        dispatch(layout, 214)
        assertEquals(214, layout.bottomOverlayInset)
    }

    /**
     * The Refresh tab measures from the bar, called on its list: the footer's space is the page's bottom minus the
     * bar's top (231 px in this fixture).
     */
    @Test
    fun aRefreshFooterRestsAtTheBarsTopWhenItMeasuresFromTheBar() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val list = RecyclerView(activity).apply { layoutManager = LinearLayoutManager(activity) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(list)
        val page = pageWithBar(activity, layout)
        list.cylEndAboveTabBar(measuredFromBar = true)
        layoutPage(page)
        layout.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, layout.bottomOverlayInset)
    }

    /**
     * The Refresh tab's lists take the bar's space as their bottom padding. The Refresh root is the receiver, as
     * StackPage.push calls it, so the list's end stops at the bar's top (231 px in this fixture).
     */
    @Test
    fun aRefreshListPadsItsBottomToTheBarTop() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val list = RecyclerView(activity).apply { layoutManager = LinearLayoutManager(activity) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(FrameLayout(activity).apply {
            addView(
                list,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
        })
        val page = pageWithBar(activity, layout)
        layout.cylEndAboveTabBar(measuredFromBar = true)
        layoutPage(page)
        layout.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, list.paddingBottom)
        assertFalse(list.clipToPadding)
    }

    /**
     * The helper may run before its page is attached (the Refresh tab builds its pages before they are pushed). Once
     * the page leaves the window the bar's pre-draw check must be gone, so a later pass does not move the footer.
     */
    @Test
    fun aRefreshFooterStopsFollowingTheBarOnceItsPageIsDetached() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val list = RecyclerView(activity).apply { layoutManager = LinearLayoutManager(activity) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(FrameLayout(activity).apply {
            addView(
                list,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
        })
        val page = pageWithBar(activity, layout, attach = false)
        layout.cylEndAboveTabBar(measuredFromBar = true)
        activity.setContentView(page)
        layoutPage(page)
        layout.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, layout.bottomOverlayInset)
        activity.setContentView(FrameLayout(activity))
        activity.window.decorView.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, layout.bottomOverlayInset)
    }

    /**
     * The Refresh tab's root is the refresh layout itself (StackPage.push calls the helper on it): its footer rests at
     * the bar's top too.
     */
    @Test
    fun aRefreshRootLayoutRestsItsFooterAtTheBarsTopWhenItIsTheReceiver() {
        // StackPage.push calls the helper on the Refresh tab's root, the refresh layout itself
        // (RefreshExamplesPage.root), so this test uses the layout as receiver. The list as receiver
        // has its own test, aRefreshFooterRestsAtTheBarsTopWhenItMeasuresFromTheBar.
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val list = RecyclerView(activity).apply { layoutManager = LinearLayoutManager(activity) }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(list)
        val page = pageWithBar(activity, layout)
        layout.cylEndAboveTabBar(measuredFromBar = true)
        layoutPage(page)
        layout.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, layout.bottomOverlayInset)
    }

    @Test
    fun aPageWithNothingToScrollEndsAboveTheBar() {
        val page = FrameLayout(context)
        page.cylEndAboveTabBar()
        dispatch(page, 214)
        assertEquals(214, page.paddingBottom)
    }

    /**
     * A refresh layout around a tag menu with a ScrollView inside, under a page that takes the window inset (the
     * default path, not measuredFromBar). The Refresh tab's own call (StackPage.push, measuredFromBar) is covered by
     * aRefreshTagMenuScrollViewPadsItsBottomToTheBarTop.
     */
    @Test
    fun aRefreshRootsMenuEndsAboveTheBarWhenTheInsetArrivesAtThePage() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val tags = View(activity).apply { minimumHeight = 3000 }
        val scroll = ScrollView(activity).apply {
            addView(tags, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, 3000))
        }
        val menu = FrameLayout(activity).apply {
            addView(
                scroll,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
        }
        val layout = CYLRefreshLayout(activity)
        layout.setRefreshContent(menu)
        layout.cyl_footer = CYLRefreshBackNormalFooter(activity)
        val page = FrameLayout(activity).apply {
            addView(
                layout,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
        }
        page.cylEndAboveTabBar()
        activity.setContentView(page)
        dispatch(page, 214)
        assertEquals(214, scroll.paddingBottom)
        assertFalse(scroll.clipToPadding)
    }

    /**
     * The Refresh tab's root menu gets the measured-from-bar path (StackPage.push calls the helper on the root with
     * measuredFromBar): the menu's ScrollView takes the bar's space as its bottom padding, so its end stops at the
     * bar's top.
     */
    @Test
    fun aRefreshTagMenuScrollViewPadsItsBottomToTheBarTop() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val sections = List(40) { s ->
            MenuSection("Section $s", List(12) { i -> MenuItem("Tag $s-$i", null, null) {} })
        }
        val menu = tagMenu(activity, sections)
        val scroll = menu.getChildAt(1) as ScrollView
        val page = pageWithBar(activity, menu)
        menu.cylEndAboveTabBar(measuredFromBar = true)
        layoutPage(page)
        menu.viewTreeObserver.dispatchOnPreDraw()
        assertEquals(PAGE_HEIGHT - BAR_TOP, scroll.paddingBottom)
        assertFalse(scroll.clipToPadding)
    }

    /**
     * The Refresh tab's tag menu, in Liquid Glass and flat: the list keeps its height whatever the bottom padding is,
     * and the load gate ([CYLRefreshUtil.canLoadMore]) stops at the padded end, the list's height less the viewport
     * less the padding. The end is computed from that geometry, so this checks the gate against it; no device run.
     */
    @Test
    fun theTagMenuLoadsOnlyAtItsPaddedEndInGlassAndFlat() {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        try {
            for (flat in listOf(false, true)) {
                ExampleStyle.isFlat = flat
                val sections = List(40) { s ->
                    MenuSection("Section $s", List(12) { i -> MenuItem("Tag $s-$i", null, null) {} })
                }
                val menu = tagMenu(activity, sections)
                val scroll = menu.getChildAt(1) as ScrollView
                val list = scroll.getChildAt(0)
                activity.setContentView(FrameLayout(activity).apply {
                    addView(menu, FrameLayout.LayoutParams(VIEWPORT_WIDTH, VIEWPORT_HEIGHT))
                })
                fun layoutWithPadding(pad: Int) {
                    scroll.setPadding(0, 0, 0, pad)
                    scroll.clipToPadding = false
                    menu.measure(
                        View.MeasureSpec.makeMeasureSpec(VIEWPORT_WIDTH, View.MeasureSpec.EXACTLY),
                        View.MeasureSpec.makeMeasureSpec(VIEWPORT_HEIGHT, View.MeasureSpec.EXACTLY)
                    )
                    menu.layout(0, 0, VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
                }
                layoutWithPadding(0)
                val listHeight = list.height
                assertTrue("the list is taller than the viewport, so it can scroll", listHeight > VIEWPORT_HEIGHT)
                for (pad in listOf(9, 231)) {
                    layoutWithPadding(pad)
                    assertEquals("the list keeps its height with padding $pad", listHeight, list.height)
                    // The load gate uses the same padded end: a drag up stops 2 px short of it, and the load starts at
                    // it.
                    val end = list.height - (scroll.height - pad)
                    scroll.scrollTo(0, end - 2)
                    assertFalse(
                        "flat=$flat padding $pad: ${end - 2} is inside the padding, no load",
                        CYLRefreshUtil.canLoadMore(scroll, null, true)
                    )
                    scroll.scrollTo(0, end)
                    assertTrue(
                        "flat=$flat padding $pad: the padded end $end loads",
                        CYLRefreshUtil.canLoadMore(scroll, null, true)
                    )
                }
            }
        } finally {
            ExampleStyle.isFlat = false
        }
    }

    /**
     * A refresh layout and a [BAR_HEIGHT] px tab bar in a [PAGE_HEIGHT] px page, attached to the activity. The bar's
     * top is at [BAR_TOP] and its bottom stops short of the page's bottom, so the footer's space is the page's bottom
     * minus the bar's top, not the bar's height.
     */
    private fun pageWithBar(activity: Activity, content: View, attach: Boolean = true): FrameLayout {
        val page = FrameLayout(activity).apply {
            addView(
                content,
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
            )
            addView(
                CYLTabBar(activity),
                FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, BAR_HEIGHT)
                    .apply { topMargin = BAR_TOP }
            )
        }
        if (attach) activity.setContentView(page)
        return page
    }

    private fun layoutPage(page: FrameLayout) {
        page.measure(
            View.MeasureSpec.makeMeasureSpec(VIEWPORT_WIDTH, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(PAGE_HEIGHT, View.MeasureSpec.EXACTLY)
        )
        page.layout(0, 0, VIEWPORT_WIDTH, PAGE_HEIGHT)
    }

    private companion object {
        const val BAR_HEIGHT = 150
        const val BAR_TOP = 2169
        const val PAGE_HEIGHT = 2400
        const val VIEWPORT_WIDTH = 1080
        const val VIEWPORT_HEIGHT = 2125
    }
}
