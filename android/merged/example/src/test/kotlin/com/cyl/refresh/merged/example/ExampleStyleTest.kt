package com.cyl.refresh.merged.example

import android.content.Context
import android.content.res.Configuration
import androidx.test.core.app.ApplicationProvider
import com.cyl.classifymenu.CYLTagBackgroundStyle
import com.cyl.tabbar.CYLEnums
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The example's one style place: the switch's two looks, the light and dark backgrounds and the waves' seamless loop.
 */
@RunWith(RobolectricTestRunner::class)
class ExampleStyleTest {

    @After
    fun backToLiquidGlass() {
        ExampleStyle.isFlat = false
    }

    private fun list() = tagListOf(tagMenu(ApplicationProvider.getApplicationContext<Context>(),
        listOf(MenuSection("one", listOf(MenuItem("a", null, null) {})))))

    @Test
    fun everyLaunchStartsInLiquidGlassAndOneSwitchFlipsTheTagListsAndTheTabBar() {
        assertFalse(ExampleStyle.isFlat)
        assertEquals(CYLEnums.CYLTabBarStyleType.LiquidGlass, ExampleStyle.tabBarStyle)
        assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleLiquidGlass, list().style!!.backgroundStyle)
        ExampleStyle.isFlat = true
        assertEquals(CYLEnums.CYLTabBarStyleType.FlatDesign, ExampleStyle.tabBarStyle)
        assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat, list().style!!.backgroundStyle)
        assertEquals(CYLTagBackgroundStyle.CYLTagBackgroundStyleFlat, list().style!!.sectionBackgroundStyle)
    }

    @Test
    fun theBackgroundIsPaleInLightModeAndDeepInDarkModeWithoutForcingEither() {
        assertEquals(
            ExampleStyle.LIGHT, ExampleStyle.palette(Configuration().apply { uiMode = Configuration.UI_MODE_NIGHT_NO })
        )
        assertEquals(
            ExampleStyle.DARK, ExampleStyle.palette(Configuration().apply { uiMode = Configuration.UI_MODE_NIGHT_YES })
        )
        assertEquals(0xFFA6FEE7.toInt(), ExampleStyle.LIGHT.start)
        assertEquals(0xFFB8B8CA.toInt(), ExampleStyle.LIGHT.end)
        assertEquals(0xFF00033F.toInt(), ExampleStyle.DARK.start)
        assertEquals(0xFF005769.toInt(), ExampleStyle.DARK.end)
    }

    @Test
    @Config(qualifiers = "night")
    fun inDarkModeTheContentOnTheGradientIsWhite() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        assertEquals(0xFFFFFFFF.toInt(), ExampleStyle.labelColor(context))
    }

    @Test
    fun aWaveMovesByExactlyOneWavelengthAndNeverUncoversTheLeadingEdge() {
        for (wave in BackdropView.WAVES) {
            val start = wave.offset(0f, 400f)
            val end = wave.offset(1f, 400f)
            assertEquals(400f, Math.abs(end - start), 0.001f)
            assertEquals(0f, maxOf(start, end), 0.001f)
        }
    }
}
