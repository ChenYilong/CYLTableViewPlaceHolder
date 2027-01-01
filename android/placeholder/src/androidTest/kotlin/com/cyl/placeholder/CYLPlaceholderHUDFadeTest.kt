package com.cyl.placeholder

import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

/**
 * The box dismiss fade on a device, in real time: the same case as CYLPlaceholderHUDTest
 * .aShowDuringTheBoxDismissFadeStaysAtFullAlpha. A dismiss starts the fade (150 ms); a show 50 ms later must stop it.
 */
@RunWith(AndroidJUnit4::class)
class CYLPlaceholderHUDFadeTest {

    @Test
    fun aShowDuringTheBoxDismissFadeStaysAtFullAlpha() {
        ActivityScenario.launch(HudHostActivity::class.java).use { scenario ->
            lateinit var hud: CYLPlaceholderHUD
            scenario.onActivity { activity ->
                hud = CYLPlaceholderHUD(activity, activity.container)
                hud.show()
            }
            Thread.sleep(300)
            scenario.onActivity { hud.dismiss() }
            Thread.sleep(50)
            scenario.onActivity { hud.show() }
            Thread.sleep(300)
            scenario.onActivity {
                assertTrue("the HUD stays on screen 350 ms after the dismiss", hud.visible)
                assertEquals("the fade no longer dims the HUD", 1f, hud.alpha, 0.001f)
                assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
            }
            Thread.sleep(1000)
            scenario.onActivity {
                assertTrue("the fade's end does not remove the new HUD", hud.visible)
            }
        }
    }
}
