package com.cyl.placeholder

import android.os.SystemClock
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

private const val FADE_SECONDS = 1.0
private const val FADE_MILLIS = 1000L

/**
 * The box dismiss fade on a device. The fade lasts 1 s, so a show made while it runs lands well inside it. No fixed
 * sleeps: every wait is bounded on the uptime clock. The precondition (the fade is under way: alpha between 0 and 1)
 * and the show run in one main-thread step, so a show that lands after the fade has ended fails the precondition
 * instead of passing. The same steps run on a simulated clock in
 * CYLPlaceholderHUDTest.aShowDuringTheBoxDismissFadeStaysAtFullAlpha.
 */
@RunWith(AndroidJUnit4::class)
class CYLPlaceholderHUDFadeTest {

    @Test
    fun aShowDuringTheBoxDismissFadeStaysAtFullAlpha() {
        ActivityScenario.launch(HudHostActivity::class.java).use { scenario ->
            lateinit var hud: CYLPlaceholderHUD
            scenario.onActivity { activity ->
                hud = CYLPlaceholderHUD(activity, activity.container)
                hud.fadeOutAnimationDuration = FADE_SECONDS
                hud.show()
            }
            waitUntil("the HUD is shown") { scenario.read { hud.visible && hud.alpha == 1f } }

            var dismissedAt = 0L
            scenario.onActivity {
                hud.dismiss()
                dismissedAt = SystemClock.uptimeMillis()
            }
            waitUntil("the fade is under way") { scenario.read { hud.alpha < 0.95f } }

            // The precondition and the show in one main-thread step: the fade has started and not ended, and the show
            // lands inside it. A show made later would fail the precondition here, not pass the checks below.
            scenario.onActivity {
                assertTrue("the fade is under way when the show comes", hud.alpha > 0f && hud.alpha < 1f)
                assertTrue("the dismiss has not removed the HUD yet", hud.visible)
                hud.show()
                assertEquals("the show stops the fade at once", 1f, hud.alpha, 0.001f)
            }

            waitUntilUptime(dismissedAt + 350)
            scenario.onActivity {
                assertTrue("the HUD stays on screen 350 ms after the dismiss", hud.visible)
                assertEquals("the fade no longer dims the HUD", 1f, hud.alpha, 0.001f)
                assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
            }

            // Past the end of the fade (1 s after the dismiss), with a margin: the fade's end must not remove the HUD.
            waitUntilUptime(dismissedAt + FADE_MILLIS + 500)
            scenario.onActivity {
                assertTrue("the fade's end does not remove the new HUD", hud.visible)
                assertEquals(1f, hud.alpha, 0.001f)
            }
        }
    }

    private fun <T> ActivityScenario<HudHostActivity>.read(block: () -> T): T {
        var result: T? = null
        onActivity { result = block() }
        return checkNotNull(result)
    }

    private fun waitUntil(what: String, timeoutMillis: Long = 5_000, condition: () -> Boolean) {
        val deadline = SystemClock.uptimeMillis() + timeoutMillis
        while (!condition()) {
            check(SystemClock.uptimeMillis() < deadline) { "timed out waiting until $what" }
            Thread.sleep(5)
        }
    }

    private fun waitUntilUptime(deadline: Long) {
        while (SystemClock.uptimeMillis() < deadline) Thread.sleep(5)
    }
}
