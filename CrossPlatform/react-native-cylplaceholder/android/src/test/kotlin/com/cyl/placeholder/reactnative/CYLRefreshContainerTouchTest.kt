package com.cyl.placeholder.reactnative

import android.app.Activity
import android.view.View
import android.widget.FrameLayout
import android.widget.ScrollView
import com.facebook.react.uimanager.TouchTargetHelper
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLRefreshContainerTouchTest {
    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()

    // The header rests above the container; React Native's hit testing must not give it the touches of the view it lies
    // over.
    @Test
    fun theRestingHeaderDoesNotTakeTheTouchesOfTheViewAbove() {
        val page = FrameLayout(activity)
        val chip = View(activity).apply { id = 11 }
        val container = CYLRefreshContainerView(activity).apply {
            id = 21
            addView(ScrollView(activity))
        }
        page.addView(chip, FrameLayout.LayoutParams(400, 300))
        page.addView(container, FrameLayout.LayoutParams(400, 400).apply { topMargin = 300 })
        activity.setContentView(page)
        shadowOf(android.os.Looper.getMainLooper()).idleFor(java.time.Duration.ofMillis(100))

        assertEquals(11, TouchTargetHelper.findTargetTagForTouch(200f, 280f, page))
    }
}
