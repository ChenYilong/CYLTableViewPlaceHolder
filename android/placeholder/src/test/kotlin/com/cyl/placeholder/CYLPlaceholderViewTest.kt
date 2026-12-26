package com.cyl.placeholder

import android.content.Context
import android.graphics.Color
import android.view.View
import androidx.test.core.app.ApplicationProvider
import com.cyl.animateditem.CYLAnimatedItemAxis
import com.cyl.animateditem.CYLAnimatedItemView
import com.cyl.tabbar.cylBadge
import com.cyl.tabbar.cylBadgeCenterOffset
import com.cyl.tabbar.cylRefreshBadge
import org.junit.Assert.assertSame
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * CYLPlaceholderView with the iOS API (docs/Android-API-Map.md), a CYLAnimatedItemView of CYLTabBarController.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLPlaceholderViewTest {

    private val context: Context = ApplicationProvider.getApplicationContext()

    @Test
    fun everyStyleHasItsIconAndEveryMessageItsText() {
        CYLPlaceholderStyle.entries.forEach { assertNotNull(it.name, CYLPlaceholderView.imageForStyle(context, it)) }
        assertEquals("CYLPlaceholderWifiOff", CYLPlaceholderView.imageNameForStyle(CYLPlaceholderStyle.WifiOff))
        assertEquals(
            "No internet connection",
            CYLPlaceholderView.localizedTextForMessage(context, CYLPlaceholderMessage.NoInternet)
        )
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.WifiOff, CYLPlaceholderMessage.NoInternet)
        assertNotNull(view.imageView.drawable)
        assertEquals("No internet connection", view.textLabel.text.toString())
        assertEquals("No internet connection", view.itemAttributes["CYLPlaceholderItemTitle"].toString())
    }

    @Test
    fun aBadgeShowsDotsNumbersAndTexts() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "Inbox")
        view.placeholderBadgeValue = "3"
        assertEquals(View.VISIBLE, view.badgeLabel!!.visibility)
        assertEquals("3", view.badgeLabel!!.text)
        assertSame("CYLBadge's own view", view.imageView.cylBadge, view.badgeLabel)
        assertEquals("Inbox, 3", view.contentDescription)
        view.placeholderBadgeValue = ""
        assertTrue(view.badgeLabel!!.isDot)
        view.placeholderBadgeValue = null
        assertNull(view.badgeLabel)
        assertEquals("Inbox", view.contentDescription)
    }

    @Test
    fun theStackDoesNotClipTheBadgeThatLeavesItsItem() {
        val stack = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoContent)
        assertFalse(stack.clipChildren)
        assertFalse(stack.stackView.clipChildren)
    }

    /** iOS 3c196dd9: an icon without a color is black or white by the appearance, and the tint color when selected. */
    @Test
    fun anIconWithoutAColorIsTheLabelColorAndTheTintWhenSelected() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "Inbox")
        fun tint() = androidx.core.widget.ImageViewCompat.getImageTintList(view.imageView)!!.defaultColor
        assertEquals(android.graphics.Color.BLACK, tint())
        assertEquals(android.graphics.Color.BLACK, view.defaultIconColor)
        view.selectedState = true
        assertEquals(ACCENT, tint())
        view.selectedState = false
        // A change of appearance while the view lives.
        val night = android.content.res.Configuration(view.resources.configuration)
        night.uiMode = android.content.res.Configuration.UI_MODE_NIGHT_YES
        org.robolectric.RuntimeEnvironment.setQualifiers("+night")
        view.dispatchConfigurationChanged(night)
        assertEquals(android.graphics.Color.WHITE, tint())
        view.defaultIconColor = android.graphics.Color.RED
        assertEquals(android.graphics.Color.RED, tint())
        view.selectedState = true
        assertEquals("a set color is kept when selected", android.graphics.Color.RED, tint())
        view.defaultSelectedIconColor = android.graphics.Color.GREEN
        assertEquals(android.graphics.Color.GREEN, tint())
        view.selectedState = false
        assertEquals(android.graphics.Color.RED, tint())
    }

    // The engine paints one-color icons itself, over the tint list: these are the colors it is given.
    @Test
    fun theEngineGetsTheIconColor() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "x")
        assertEquals(Color.BLACK, view.resolvedIconColor())
        view.selectedState = true
        assertEquals(Color.rgb(0x00, 0x7A, 0xFF), view.resolvedIconColor())
        view.selectedState = false
        view.isScenarioLineIcon = true
        assertEquals(Color.rgb(0x99, 0x99, 0x99), view.resolvedIconColor())
        view.selectedState = true
        assertEquals(Color.rgb(0x99, 0x99, 0x99), view.resolvedIconColor())
        view.selectedState = false
        view.defaultIconColor = Color.RED
        assertEquals(Color.RED, view.resolvedIconColor())
        view.defaultSelectedIconColor = Color.GREEN
        view.selectedState = true
        assertEquals(Color.GREEN, view.resolvedIconColor())
    }

    @Test
    fun onlyTheBundledLineArtFilesAreLineIcons() {
        assertTrue(CYLPlaceholderScenarioCatalog.isScenarioLineIcon("CYLPlaceholderNoInternet.json"))
        assertFalse(CYLPlaceholderScenarioCatalog.isScenarioLineIcon("CYLPlaceholderSuccess.json"))
    }

    /** CYLBadge's number rules: capped at 99, and no badge for 0. */
    @Test
    fun badgeNumbersFollowCYLBadge() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "Inbox")
        view.placeholderBadgeValue = "100"
        assertEquals("99+", view.badgeLabel!!.text)
        assertEquals("Inbox, 99+", view.contentDescription)
        view.placeholderBadgeValue = "0"
        assertNull(view.badgeLabel)
        assertEquals("Inbox", view.contentDescription)
    }

    /** The shared appearance and badgeCenterOffset reach CYLBadge. */
    @Test
    fun theBadgeAppearanceAndOffsetReachCYLBadge() {
        val appearance = CYLPlaceholderBadgeAppearance.sharedAppearance
        val color = appearance.backgroundColor
        try {
            appearance.backgroundColor = android.graphics.Color.BLUE
            val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "Inbox")
            view.badgeCenterOffset = floatArrayOf(3f, 4f)
            view.placeholderBadgeValue = "new"
            val badge = view.badgeLabel!!
            assertEquals(android.graphics.Color.BLUE, badge.badgeBackgroundColor)
            assertEquals(appearance.textColor, badge.badgeTextColor)
            assertEquals(appearance.font, badge.badgeFont.size, 0f)
            assertNull("a capsule", badge.badgeCornerRadius)
            assertEquals(com.cyl.animateditem.CYLOffset(3f, 4f), view.imageView.cylBadgeCenterOffset)
            view.badgeCenterOffset = floatArrayOf(1f, 2f)
            assertEquals(com.cyl.animateditem.CYLOffset(1f, 2f), view.imageView.cylBadgeCenterOffset)
        } finally {
            appearance.backgroundColor = color
        }
    }

    /** The badge sits on the icon's top trailing corner, the left one right to left, with the offset mirrored. */
    @Test
    fun theBadgeSitsOnTheTrailingCorner() {
        // A library test manifest declares no RTL support, without which every view stays left to right.
        context.applicationInfo.flags =
            context.applicationInfo.flags or android.content.pm.ApplicationInfo.FLAG_SUPPORTS_RTL
        // The badge's center, measured from the icon's trailing edge towards outside.
        fun outwards(direction: Int, offset: Float): Float {
            val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Inbox, "Inbox")
            view.imageView.layoutDirection = direction
            assertEquals("the direction applies", direction, view.imageView.layoutDirection)
            view.badgeCenterOffset = floatArrayOf(offset, 0f)
            view.placeholderBadgeValue = "new"
            view.measure(
                View.MeasureSpec.makeMeasureSpec(600, View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(800, View.MeasureSpec.EXACTLY)
            )
            view.layout(0, 0, 600, 800)
            view.imageView.cylRefreshBadge()
            val badge = view.badgeLabel!!
            val icon = view.imageView
            assertTrue("measured", badge.width > 0 && icon.width > 0)
            val center = (badge.left + badge.right) / 2f
            return if (direction == View.LAYOUT_DIRECTION_RTL) icon.left - center else center - icon.right
        }
        for (offset in floatArrayOf(0f, 6f)) {
            val ltr = outwards(View.LAYOUT_DIRECTION_LTR, offset)
            assertTrue("past the right edge: $ltr", ltr > 0)
            assertEquals(ltr, outwards(View.LAYOUT_DIRECTION_RTL, offset), 1f)
        }
    }

    @Test
    fun aTapRunsTheHandlerUnlessTurnedOff() {
        var taps = 0
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Refresh, "Reload")
        assertFalse(view.tapInteractive)
        view.tapHandler = { taps++ }
        assertTrue(view.tapInteractive)
        view.performClick()
        assertEquals(1, taps)
        view.tapInteractionEnabled = false
        assertFalse(view.performTap())
        assertEquals(1, taps)
    }

    @Test
    fun selectionChangesTheColors() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Favorite, "Saved")
        view.defaultSelectedTitleColor = 0xFFFF0000.toInt()
        assertEquals(view.defaultTitleColor, view.textLabel.currentTextColor)
        view.selectedState = true
        assertEquals(0xFFFF0000.toInt(), view.textLabel.currentTextColor)
    }

    @Test
    fun anAnimationPlaysThroughTheRegisteredFactory() {
        val calls = ArrayList<String>()
        CYLPlaceholderView.registerAnimationFactory({ ctx, path ->
            object : CYLPlaceholderAnimationPlayer {
                override val view = View(ctx)
                override val ready = true
                override var errorHandler: ((Throwable) -> Unit)? = null
                override var readyHandler: (() -> Unit)? = null
                override fun play() { calls += "play:$path" }
                override fun stop() { calls += "stop" }
                override fun showLastFrame() { calls += "last" }
                override fun setAnimationProgress(progress: Float) { calls += "progress:$progress" }
                override fun setAnimationSpeed(speed: Float) { calls += "speed:$speed" }
                override fun setAnimationRepeatCount(count: Int) { calls += "repeat:$count" }
                override fun setAnimationColors(colors: List<Int>) { /* not needed */ }
            }
        }, "json")
        try {
            val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Empty, CYLPlaceholderMessage.Empty)
            assertFalse("no animator for the file type", view.setAnimationFile("a.unknownext"))
            assertTrue(view.setAnimationFile("CYLPlaceholderEmpty.json"))
            assertNotNull(view.animationView)
            assertEquals("the animation shows over the icon", View.INVISIBLE, view.imageView.visibility)
            assertTrue("repeats for ever by default", calls.contains("repeat:0"))
            calls.clear()
            view.playPlaceholderAnimation()
            view.setPlaceholderAnimationSpeed(2f)
            view.stopPlaceholderAnimation()
            assertEquals(listOf("play:CYLPlaceholderEmpty.json", "speed:2.0", "stop"),
                calls.filter { it.startsWith("play:") || it == "speed:2.0" || it == "stop" })
            view.animationRepeatCount = 1
            assertEquals("plays once", "repeat:1", calls.last())
        } finally {
            CYLPlaceholderView.registerAnimationFactory(null, "json")
        }
    }

    // TODO(PR #824): re-add `aPlaceholderViewDoesNotLetTheItemBaseClassDrivePlayback` (a new CYLPlaceholderView reports
    // drivesAnimationPlayback == false) together with the explicit `drivesAnimationPlayback = false` in the view's
    // init, once CYLTabBarController 82b85e064 is in every commit the CI resolver can pick (docs/Task-Log.md,
    // 2026-11-24).

    @Test
    fun aSelectionChangeDoesNotStartOrRestartThePlayer() {
        val calls = ArrayList<String>()
        CYLPlaceholderView.registerAnimationFactory({ ctx, path ->
            object : CYLPlaceholderAnimationPlayer {
                override val view = View(ctx)
                override val ready = true
                override var errorHandler: ((Throwable) -> Unit)? = null
                override var readyHandler: (() -> Unit)? = null
                override fun play() { calls += "play:$path" }
                override fun stop() { calls += "stop" }
                override fun showLastFrame() { calls += "last" }
                override fun setAnimationProgress(progress: Float) { calls += "progress:$progress" }
                override fun setAnimationSpeed(speed: Float) { calls += "speed:$speed" }
                override fun setAnimationRepeatCount(count: Int) { calls += "repeat:$count" }
                override fun setAnimationColors(colors: List<Int>) { /* not needed */ }
            }
        }, "json")
        try {
            val view = CYLPlaceholderView(context, CYLPlaceholderStyle.Empty, CYLPlaceholderMessage.Empty)
            assertTrue(view.setAnimationFile("CYLPlaceholderEmpty.json"))
            calls.clear()
            view.selectedState = true
            view.selectedState = false
            view.isSelected = true
            assertEquals("selecting the view never touches the player", emptyList<String>(), calls)
        } finally {
            CYLPlaceholderView.registerAnimationFactory(null, "json")
        }
    }

    @Test
    fun isACYLAnimatedItemViewOnTheVerticalAxis() {
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.WifiOff, CYLPlaceholderMessage.NoInternet)
        val item: CYLAnimatedItemView = view
        assertEquals(CYLAnimatedItemAxis.Vertical, item.axis)
        assertSame("imageView is the inherited icon view", item.iconView, view.imageView)
        assertSame("textLabel is the inherited title view", item.titleView, view.textLabel)
        assertEquals("No internet connection", item.title.toString())
        assertNotNull(item.image)
    }

    @Test
    fun withoutAnAnimationLibraryTheCoreShowsTheStaticImage() {
        // [EN] The core depends on no animation library: the engine finds none of them by reflection here.
        for (
            name in listOf(
                "com.airbnb.lottie.LottieAnimationView", "org.libpag.PAGView",
                "app.rive.runtime.kotlin.RiveAnimationView"
            )
        ) {
            assertFalse("$name is not on the core's classpath", runCatching { Class.forName(name) }.isSuccess)
        }
        val view = CYLPlaceholderView(context, CYLPlaceholderStyle.NoInternet, "Offline")
        val icon = view.imageView.drawable
        for (file in listOf("CYLPlaceholderLoading.json", "CYLPlaceholderLoading.pag", "CYLPlaceholderLoading.riv")) {
            assertFalse(file, view.setAnimationFile("asset:${CYLPlaceholderStackView.ANIMATION_FOLDER}/$file"))
            assertNull(file, view.animationView)
            assertEquals(file, View.VISIBLE, view.imageView.visibility)
            assertSame("the static image given at setup", icon, view.imageView.drawable)
        }
        // [EN] The file is kept, as CYLAnimatedItemView does; local options after '?' move behind '#'.
        assertFalse(view.setAnimationFile("asset:CYLRefreshIcon.riv?artboard=refresh&animation=active"))
        assertEquals("asset:CYLRefreshIcon.riv#artboard=refresh&animation=active", view.animationURL)
        // [EN] No static image: the inherited placeholder shows (CYLAnimatedItemView's display priority).
        val bare = CYLPlaceholderView(context, null, "Loading")
        assertFalse(
            bare.setAnimationFile("asset:${CYLPlaceholderStackView.ANIMATION_FOLDER}/CYLPlaceholderLoading.json")
        )
        assertNotNull("the component's placeholder", bare.imageView.drawable)
    }

    @Test
    fun anImageSequencePlaysAndScrubsLikeAnAnimationFile() {
        val view = CYLPlaceholderView(context, null, "Loading")
        val frames = listOf(
            android.graphics.drawable.ColorDrawable(1), android.graphics.drawable.ColorDrawable(2),
            android.graphics.drawable.ColorDrawable(3)
        )
        assertFalse(view.setAnimationImages(emptyList()))
        assertTrue(view.setAnimationImages(frames, 0.3))
        val sequence = view.imageView.drawable as android.graphics.drawable.AnimationDrawable
        assertEquals(3, sequence.numberOfFrames)
        assertEquals(View.VISIBLE, view.imageView.visibility)
        // [EN] AnimationDrawable keeps its own copy of each frame: compare with its frame list.
        view.setPlaceholderAnimationProgress(1f)
        assertSame(sequence.getFrame(2), sequence.current)
        view.setPlaceholderAnimationProgress(0f)
        assertSame(sequence.getFrame(0), sequence.current)
        view.showPlaceholderAnimationLastFrame()
        assertSame(sequence.getFrame(2), sequence.current)
        assertEquals(frames, view.itemAttributes["CYLPlaceholderItemImages"])
        val one = CYLPlaceholderView(context, null, null)
        assertTrue(one.setAnimationImages(listOf(frames[0])))
        assertSame("a single image stays still", frames[0], one.imageView.drawable)
    }

    @Test
    fun itemAttributesTakeAnImageSequence() {
        val frames = listOf(android.graphics.drawable.ColorDrawable(1), android.graphics.drawable.ColorDrawable(2))
        val view = CYLPlaceholderView.fromItemAttributes(
            context, mapOf("CYLPlaceholderItemImages" to frames, "CYLPlaceholderItemAnimationDuration" to 0.4)
        )!!
        assertTrue(view.imageView.drawable is android.graphics.drawable.AnimationDrawable)
        var message: String? = null
        assertEquals(
            null,
            CYLPlaceholderView.fromItemAttributes(
                context, mapOf("CYLPlaceholderItemImages" to listOf("x"))
            ) { message = it.message }
        )
        assertEquals("CYLPlaceholderItemImages must be a list of drawables.", message)
    }

    /** iOS `cyl_setBadgeValue:`: a new value pops the badge from 0.6 when animatesChanges is on and it is on screen. */
    @Test
    fun badgeChangesPopWhenAnimated() {
        val activity = org.robolectric.Robolectric.buildActivity(android.app.Activity::class.java).setup().get()
        val view = CYLPlaceholderView(activity)
        activity.setContentView(view)
        val appearance = CYLPlaceholderBadgeAppearance.sharedAppearance
        val wasAnimating = appearance.animatesChanges
        try {
            appearance.animatesChanges = true
            view.placeholderBadgeValue = "7"
            assertEquals("starts small", 0.6f, view.badgeLabel!!.scaleX, 0.001f)
            org.robolectric.shadows.ShadowLooper.idleMainLooper(1, java.util.concurrent.TimeUnit.SECONDS)
            assertEquals("ends at its size", 1f, view.badgeLabel!!.scaleX, 0.001f)
            appearance.animatesChanges = false
            view.placeholderBadgeValue = "8"
            assertEquals("no pop when off", 1f, view.badgeLabel!!.scaleX, 0.001f)
        } finally {
            appearance.animatesChanges = wasAnimating
        }
    }

    /** iOS reportsContentSize: off (default) the view fills a wrap-content limit; on, it measures to its content. */
    @Test
    fun reportsContentSizeChoosesBetweenFillingAndContent() {
        val view = CYLPlaceholderView(context, null, "Title")
        val limit = View.MeasureSpec.makeMeasureSpec(1000, View.MeasureSpec.AT_MOST)
        assertFalse(view.reportsContentSize)
        view.measure(limit, limit)
        assertEquals(1000, view.measuredWidth)
        assertEquals(1000, view.measuredHeight)
        view.reportsContentSize = true
        view.measure(limit, limit)
        assertTrue("content size", view.measuredWidth < 1000 && view.measuredHeight < 1000)
        val stack = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoSearchResults)
        assertTrue(
            "stack items report their content", (stack.componentViews.first() as CYLPlaceholderView).reportsContentSize
        )
    }
}
