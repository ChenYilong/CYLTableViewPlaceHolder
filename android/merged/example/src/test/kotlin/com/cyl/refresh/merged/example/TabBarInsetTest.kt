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
}
