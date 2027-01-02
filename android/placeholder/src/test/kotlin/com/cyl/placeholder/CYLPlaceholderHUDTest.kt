package com.cyl.placeholder

import android.app.Activity
import android.os.Looper
import android.os.SystemClock
import android.view.ViewGroup
import android.widget.FrameLayout
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import java.time.Duration

/**
 * CYLPlaceholderHUD with the iOS API (docs/Android-API-Map.md).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
@Suppress("LargeClass") // the grace-time tables share one setup, so they stay in this class with the HUD tests
class CYLPlaceholderHUDTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()
    private val container = FrameLayout(activity).also { activity.setContentView(it) }

    private fun idle(ms: Long) = shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(ms))

    @Test
    fun loadingCountsActivitiesAndHidesWhenTheyEnd() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        hud.showWithStatus("Loading")
        idle(300)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        assertEquals(2, hud.activityCount)
        assertEquals("Loading", hud.placeholderView?.textLabel?.text.toString())
        hud.popActivity()
        idle(300)
        assertTrue("one activity is still running", hud.visible)
        hud.popActivity()
        idle(500)
        assertFalse(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Hidden, hud.state)
    }

    // As iOS (`generation`): a delayed dismiss asked for before a later show does not hide that show; its completion
    // still runs.
    @Test
    fun aLaterShowSurvivesAnEarlierDelayedDismiss() {
        val hud = CYLPlaceholderHUD(activity, container)
        var completed = false
        hud.showWithStatus("Please wait")
        hud.dismissWithDelay(2.0) { completed = true }
        idle(500)
        hud.showComponents(listOf(CYLPlaceholderComponent.hintComponentWithText("Custom")), null)
        idle(3000)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Custom, hud.state)
        assertTrue(completed)
        // As iOS: the spinner's activity and the components' activity both wait for popActivity.
        assertEquals(2, hud.activityCount)
        hud.popActivity()
        assertTrue(hud.visible)
        hud.popActivity()
        idle(1000)
        assertFalse(hud.visible)
        hud.show()
        idle(500)
        assertTrue(hud.visible)
        assertEquals(1, hud.activityCount)
    }

    // As iOS: the same spinner or progress shown again updates in place, so the delayed dismiss still hides it.
    @Test
    fun anUpdateInPlaceStillEndsWithTheDelayedDismiss() {
        val hud = CYLPlaceholderHUD(activity, container)
        val shows = listOf<() -> Unit>({ hud.showWithStatus("a") }, { hud.showProgress(0.3f) }, {
            hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
            hud.showProgress(0.5f)
        })
        for (show in shows) {
            show()
            idle(500)
            hud.dismissWithDelay(2.0)
            idle(500)
            show()
            idle(3000)
            assertFalse(hud.visible)
            assertEquals(0, hud.activityCount)
        }
    }

    // As iOS: a show after dismiss() is a new HUD, even the same spinner.
    @Test
    fun theSameSpinnerShownAfterDismissStays() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.showWithStatus("a")
        idle(500)
        hud.dismiss()
        hud.showWithStatus("b")
        idle(1000)
        assertTrue(hud.visible)
    }

    // As iOS: a box progress shown while a top bar shows updates in place, so the earlier delayed dismiss still hides
    // it.
    @Test
    fun aBoxProgressReplacingATopBarIsStillDismissed() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.3f)
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(300)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.Box
        hud.showProgress(0.5f)
        idle(3000)
        assertFalse(hud.visible)
        assertEquals(0, hud.activityCount)
    }

    // The normal top bar completion, showProgress(0.3) then showProgress(1.0), ends its count as iOS does; a later show
    // counts
    // from 1.
    @Test
    fun aTopBarEndedAt100PercentLeavesNoCount() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.3f)
        idle(300)
        hud.showProgress(1.0f)
        idle(3000)
        assertFalse(hud.visible)
        assertEquals(0, hud.activityCount)
        hud.showWithStatus("again")
        assertEquals(1, hud.activityCount)
    }

    // A top bar still waiting for its grace time that reaches 100 % ends with its count, as on iOS (`showTopBar` calls
    // `dismissAnimated`); a show after it counts from 1.
    @Test
    fun aTopBarEndedWhileItWaitsForItsGraceTimeLeavesNoCount() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.3f)
        idle(300)
        hud.showProgress(1.0f)
        idle(1500)
        assertFalse(hud.visible)
        assertEquals(0, hud.activityCount)
        hud.show()
        idle(1200)
        assertTrue(hud.visible)
        assertEquals(1, hud.activityCount)
        hud.popActivity()
        idle(1000)
        assertFalse(hud.visible)
    }

    // The Mac review's sequence with a grace time: a show waiting for it, a delayed dismiss, then another show. iOS
    // hides the HUD on time: the repeat show is in place, and the delayed dismiss still ends the HUD.
    // The timeline (ms):
    // show at 0 (shown at 1000 after the grace time), dismissWithDelay(2.0) at 300 (fires at 2300, then the 150 ms
    // fade), repeat show at 600. The HUD must be on screen at 2200 and gone by 2600, so a late hide fails.
    @Test
    fun aShowAgainAfterADelayedDismissDuringTheGraceTimeIsHiddenOnTime() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(300)
        hud.show()
        idle(1600)
        assertTrue("the repeat show is still on screen before the delayed dismiss", hud.visible)
        idle(400)
        assertFalse("the delayed dismiss hid it at 2.3 s, and its fade ended by 2.6 s", hud.visible)
        assertEquals(0, hud.activityCount)
    }

    // As iOS: a delayed dismiss does not drop a show still waiting for its grace time; it drops it when it ends the
    // HUD,
    // so the show never appears after the dismiss.
    @Test
    fun aDelayedDismissDropsAShowThatIsStillWaiting() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 3.0
        hud.show()
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(2500)
        assertFalse(hud.visible)
        idle(2000)
        assertFalse(hud.visible)
    }

    // A delayed dismiss that ends after the grace time lets the waiting show appear at the grace deadline, then hides
    // it
    // at the dismiss's own time. Dropping the wait at once (as master did) would leave the HUD hidden at 1500 ms.
    @Test
    fun aDelayedDismissEndingAfterTheGraceTimeShowsTheWaitingHUDThenHidesIt() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        hud.dismissWithDelay(2.0)
        idle(500)
        assertTrue("the waiting show counts as visible (iOS isVisible)", hud.visible)
        idle(1000)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        idle(1000)
        assertFalse(hud.visible)
    }

    // While a show waits for its grace time, the state already reads the kind it will show (master set it only when the
    // HUD appeared, so it read Hidden during the wait). `visible` is true during the wait (iOS `isVisible` = presented
    // || pendingShow), and the HUD is not yet attached to its container.
    @Test
    fun aWaitingShowReadsItsStateBeforeItAppears() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        assertTrue("a waiting show counts as visible (iOS isVisible)", hud.visible)
        assertEquals("not yet attached", null, hud.parent)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        hud.showProgress(0.3f)
        idle(300)
        assertTrue(hud.visible)
        assertEquals("still not attached", null, hud.parent)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
    }

    // A top bar shown while its label changes: setStatus also updates the bar's spoken label, as showProgress does.
    @Test
    fun aStatusSetWhileTheTopBarIsShownUpdatesItsLabel() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.4f, "Opening example.com")
        idle(400)
        assertEquals("Opening example.com", hud.topBar.contentDescription.toString())
        hud.setStatus("Loading example.org")
        assertEquals("Loading example.org", hud.topBar.contentDescription.toString())
        hud.setStatus(null)
        assertEquals("Loading", hud.topBar.contentDescription.toString())
        hud.dismiss()
        idle(500)
        assertFalse(hud.visible)
    }

    // The grace-time table (iOS `pendingShow`, `present` and its in-place branch). Each test fails on the previous
    // commit.

    // iOS keeps the first wait: a repeat spinner is in place, counts again, and shows at the first deadline.
    @Test
    fun aRepeatSpinnerKeepsTheFirstGraceDeadline() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.showWithStatus("a")
        idle(300)
        hud.showWithStatus("b")
        idle(800)
        assertTrue("shown at the first deadline, not a second wait", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        assertEquals(2, hud.activityCount)
    }

    // A progress that replaces a waiting spinner takes over its wait (iOS: a new kind is presented, the timer is kept).
    @Test
    fun aProgressReplacingAWaitingSpinnerKeepsTheFirstGraceDeadline() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.showProgress(0.3f, "Uploading")
        idle(800)
        assertTrue("shown at the first deadline", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
    }

    // A spinner that replaces a waiting progress takes over its wait.
    @Test
    fun aSpinnerReplacingAWaitingProgressKeepsTheFirstGraceDeadline() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.showProgress(0.3f)
        idle(300)
        hud.show()
        idle(800)
        assertTrue("shown at the first deadline", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
    }

    // A top bar that replaces a waiting spinner takes over its wait.
    @Test
    fun aTopBarReplacingAWaitingSpinnerKeepsTheFirstGraceDeadline() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.show()
        idle(300)
        hud.showProgress(0.3f)
        idle(800)
        assertTrue("shown at the first deadline", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertTrue("the bar, not the box", hud.topBar.parent === hud)
    }

    // The Mac review's case 2: a delayed dismiss asked before a progress of another kind does not end it (iOS presents
    // the
    // new kind, which bumps the generation).
    @Test
    fun aProgressAfterADelayedDismissDuringTheGraceTimeStays() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(300)
        hud.showProgress(0.5f)
        idle(2500)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
    }

    // The reverse: a spinner after a waiting progress and a delayed dismiss stays.
    @Test
    fun aSpinnerAfterADelayedDismissDuringTheGraceTimeStays() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.showProgress(0.3f)
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(300)
        hud.show()
        idle(2500)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
    }

    // The Mac review's case 1: components shown while a spinner waits replace it at once (as master's timed results
    // do);
    // the spinner's deadline must not overwrite them.
    @Test
    fun aComponentsReplacingAWaitingSpinnerIsNotOverwritten() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.showComponents(listOf(CYLPlaceholderComponent.hintComponentWithText("Custom")), null)
        idle(1500)
        assertEquals(CYLPlaceholderHUDState.Custom, hud.state)
        assertEquals(2, hud.activityCount)
    }

    @Test
    fun aScenarioReplacingAWaitingSpinnerIsNotOverwritten() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.showScenario(CYLPlaceholderScenario.Success, null)
        idle(1500)
        assertEquals(CYLPlaceholderHUDState.Custom, hud.state)
        assertEquals(2, hud.activityCount)
    }

    // iOS: a top bar at 100 % ends only a bar that shows or waits; a waiting spinner is left to show.
    @Test
    fun aTopBarAt100PercentLeavesAWaitingSpinnerToShow() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.show()
        idle(300)
        hud.showProgress(1.0f)
        idle(1000)
        assertTrue("the spinner still shows at its deadline", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        assertEquals(1, hud.activityCount)
    }

    // iOS: a top bar at 100 % with no bar shown does nothing: the spinner stays and its count is unchanged.
    @Test
    fun aTopBarAt100PercentDoesNotEndAShownSpinner() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.show()
        idle(300)
        hud.showProgress(1.0f)
        idle(1000)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        assertEquals(1, hud.activityCount)
    }

    // iOS: setStatus updates the waiting HUD's text, so the deadline shows the newest text.
    @Test
    fun aStatusSetWhileTheSpinnerWaitsIsShownAtTheDeadline() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.showWithStatus("Loading")
        idle(300)
        hud.setStatus("Almost")
        idle(1000)
        assertEquals("Almost", hud.placeholderView?.textLabel?.text.toString())
    }

    // A HUD reused after a dismiss: the next wait's repeat show is in place (iOS `fadingOut` is cleared when a show is
    // presented), so the delayed dismiss between the two shows still ends the HUD. Fails while the earlier dismiss's
    // flag
    // stays set through the wait.
    @Test
    fun aReusedHUDsWaitingShowIsInPlaceAfterAnEarlierDismiss() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(500)
        hud.dismiss()
        idle(1000)
        hud.graceTimeInterval = 1.0
        hud.show()
        idle(300)
        hud.dismissWithDelay(2.0)
        idle(300)
        hud.show()
        idle(3000)
        assertFalse(hud.visible)
        assertEquals(0, hud.activityCount)
    }

    // A top bar at 100 % returns before it touches anything (iOS `showTopBar`), so the spinner waiting for its deadline
    // keeps
    // its own text, not the status of the ignored call.
    @Test
    fun aTopBarAt100PercentLeavesAWaitingSpinnersTextAlone() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showWithStatus("Loading")
        idle(300)
        hud.showProgress(1.0f, "Done")
        idle(1000)
        assertTrue(hud.visible)
        assertEquals("Loading", hud.placeholderView?.textLabel?.text.toString())
    }

    // A progress counts once for popActivity, however often it is updated (iOS: a determinate show counts when none
    // does).
    @Test
    fun aProgressCountsOnceUntilPopped() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.showProgress(0.2f)
        hud.showProgress(0.4f)
        assertEquals(1, hud.activityCount)
        hud.popActivity()
        idle(1000)
        assertFalse(hud.visible)
    }

    // A show waiting for its grace time is in place (iOS `pendingShow`): a repeat show neither restarts the
    // dismissal state nor counts as a new HUD for the delayed dismiss; the HUD still shows and hides on time.
    @Test
    fun aRepeatShowWhileTheGraceTimeRunsIsInPlace() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 1.0
        hud.showWithStatus("a")
        idle(300)
        hud.showWithStatus("b")
        idle(1200)
        assertTrue(hud.visible)
        assertEquals(2, hud.activityCount)
        hud.dismissWithDelay(1.0)
        idle(1500)
        assertFalse(hud.visible)
        assertEquals(0, hud.activityCount)
    }

    @Test
    fun successHidesByItselfAfterItsDisplayDuration() {
        val hud = CYLPlaceholderHUD(activity, container)
        assertEquals(1.5, hud.displayDurationForString("Saved"), 0.001)
        assertEquals(5.0, hud.displayDurationForString("x".repeat(200)), 0.001)
        var completed = false
        hud.showSuccessWithStatus("Saved")
        idle(300)
        assertEquals(CYLPlaceholderHUDState.Success, hud.state)
        assertNotNull(hud.placeholderView?.imageView?.drawable)
        assertEquals("Saved", hud.hudView.contentDescription)
        idle(2000)
        assertFalse(hud.visible)
        hud.showErrorWithStatus("Failed")
        hud.dismissWithCompletion { completed = true }
        idle(500)
        assertTrue(completed)
    }

    @Test
    fun progressStatusAndScenario() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.showProgress(0.4f, "Uploading")
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertEquals(0.4f, hud.progress)
        hud.setStatus("Almost")
        assertEquals("Almost", hud.status)
        var ran: String? = null
        hud.showScenario(CYLPlaceholderScenario.Success, mapOf(CYLPlaceholderAction.Done to { a: String -> ran = a }))
        assertEquals(CYLPlaceholderHUDState.Custom, hud.state)
        assertEquals(1, hud.actions.size)
        hud.maskType = CYLPlaceholderHUDMaskType.Black
        hud.showWithStatus(null)
        assertTrue("a mask blocks touches", hud.isClickable)
        hud.dismiss()
        idle(500)
        assertFalse(hud.visible)
        assertEquals(null, ran)
    }

    @Test
    fun theGraceTimeHidesAQuickTask() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 0.5
        hud.show()
        idle(100)
        assertTrue("waiting counts as visible (iOS isVisible)", hud.visible)
        assertEquals("not yet attached", null, hud.parent)
        hud.popActivity()
        idle(1000)
        assertFalse(hud.visible)
    }

    @Test
    fun theSharedHUDNeedsItsContainer() {
        assertFalse(CYLPlaceholderHUD.isVisible())
        val hud = CYLPlaceholderHUD.sharedHUD(container)
        CYLPlaceholderHUD.showWithStatus("Shared")
        idle(300)
        assertTrue(CYLPlaceholderHUD.isVisible())
        assertEquals(container, hud.parent as ViewGroup)
        CYLPlaceholderHUD.dismiss()
        idle(500)
        assertFalse(CYLPlaceholderHUD.isVisible())
    }

    /** The grace time also delays a progress; updates keep the first wait and show the newest value. */
    @Test
    fun theGraceTimeDelaysAProgressAndKeepsItsNewestValue() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.graceTimeInterval = 0.5
        hud.showProgress(0.1f, "Uploading")
        idle(300)
        assertTrue("a waiting progress counts as visible (iOS isVisible)", hud.visible)
        assertEquals("not yet attached", null, hud.parent)
        assertEquals("the value is kept while waiting", 0.1f, hud.progress)
        hud.showProgress(0.6f)
        idle(300)
        assertTrue("the second call did not start the wait again", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertEquals(
            "a progress without a status keeps the waiting one", "Uploading",
            hud.placeholderView?.textLabel?.text.toString()
        )
        assertEquals(0.6f, hud.progress)
        hud.showProgress(0.7f)
        assertTrue("shown: no new wait", hud.visible)
        hud.dismiss()
        idle(500)
        assertFalse(hud.visible)
        // A status set while waiting is the one shown.
        hud.showProgress(0.1f, "Uploading")
        hud.setStatus("Almost")
        idle(600)
        assertEquals("Almost", hud.placeholderView?.textLabel?.text.toString())
        hud.dismiss()
        idle(500)
        // A task that ends within the grace time shows nothing.
        hud.showProgress(0.2f)
        hud.dismiss()
        idle(1000)
        assertFalse(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Hidden, hud.state)
    }

    /** The top bar: a thin bar at the top edge, no box, touches pass, an accessibility label. */
    @Test
    fun theTopBarIsAThinBarAtTheTopEdgeWithoutTheBox() {
        val hud = CYLPlaceholderHUD(activity, container)
        assertEquals("the box stays the default", CYLPlaceholderHUDProgressStyle.Box, hud.progressStyle)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.4f)
        idle(400)
        assertTrue(hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertTrue("the bar is the HUD's own child", hud.topBar.parent === hud)
        val params = hud.topBar.layoutParams as FrameLayout.LayoutParams
        assertEquals(android.view.Gravity.TOP, params.gravity)
        assertEquals(ViewGroup.LayoutParams.MATCH_PARENT, params.width)
        assertEquals((3 * activity.resources.displayMetrics.density).toInt(), params.height)
        assertEquals(400, hud.topBar.progress)
        assertEquals("no box", android.view.View.GONE, hud.hudView.visibility)
        assertEquals(null, hud.placeholderView)
        assertEquals("Loading", hud.topBar.contentDescription.toString())
        assertFalse("touches reach the page", hud.isClickable)
        hud.showProgress(0.5f, "Opening example.com")
        assertEquals("Opening example.com", hud.topBar.contentDescription.toString())
        // A box state takes the bar away and brings the box back.
        hud.showWithStatus("Loading")
        assertEquals(null, hud.topBar.parent)
        assertEquals(android.view.View.VISIBLE, hud.hudView.visibility)
        hud.dismiss()
        idle(500)
        assertFalse(hud.visible)
    }

    /**
     * At 100 % the top bar fills, then fades, by itself; a dismiss does the same; both end hidden, once. Robolectric
     * runs a started animation to its end within one idle, so the moments in between are not asserted here.
     */
    @Test
    fun theTopBarFillsThenFadesAt100PercentAndOnDismiss() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.3f)
        idle(300)
        assertEquals(300, hud.topBar.progress)
        hud.showProgress(1f)
        hud.showProgress(1f)
        assertTrue("it does not vanish at once: it fills first", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        idle(1000)
        assertFalse("faded by itself", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Hidden, hud.state)
        assertEquals("it was full when it went", 1000, hud.topBar.progress)
        assertEquals(null, hud.topBar.parent)
        // A late 100 % shows nothing.
        hud.showProgress(1f)
        idle(50)
        assertFalse(hud.visible)
        // Dismissed half way: it fills first, then fades, and the completion runs once.
        var completions = 0
        hud.showProgress(0.5f)
        idle(300)
        assertEquals("a new page starts from the left", 500, hud.topBar.progress)
        hud.dismissWithCompletion { completions++ }
        assertEquals(0, completions)
        idle(1000)
        assertFalse(hud.visible)
        assertEquals("filled to the end before it went", 1000, hud.topBar.progress)
        assertEquals(1, completions)
    }

    /** A new page's progress while the bar of the last one fills keeps the bar on screen. */
    @Test
    fun aProgressShownWhileTheTopBarEndsSurvives() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.showProgress(0.5f)
        idle(300)
        // The page is done (the bar starts to fill), and the next page starts in the same moment.
        hud.showProgress(1f)
        hud.showProgress(0.1f)
        assertEquals("a new page starts from the left", 100, hud.topBar.progress)
        idle(1000)
        assertTrue("still shown", hud.visible)
        assertEquals(1f, hud.alpha, 0f)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertTrue(hud.topBar.parent === hud)
        // The page is done again; a dismiss while the bar ends adds its completion and does not start a second end.
        var completions = 0
        hud.showProgress(1f)
        hud.dismissWithCompletion { completions++ }
        idle(1000)
        assertFalse(hud.visible)
        assertEquals(1, completions)
        // The grace time: a page that loads within it shows no bar at all.
        hud.graceTimeInterval = 0.5
        hud.showProgress(0.1f)
        hud.showProgress(0.8f)
        hud.showProgress(1f)
        idle(2000)
        assertFalse(hud.visible)
        assertEquals(null, hud.topBar.parent)
        // And one that takes longer shows it after the wait.
        hud.showProgress(0.2f)
        idle(600)
        assertTrue(hud.visible)
        assertEquals(200, hud.topBar.progress)
        hud.dismiss()
        idle(1000)
    }

    /** A new page's progress while the bar of the last one fades (frames held back) brings the bar back. */
    @Test
    fun aProgressShownWhileTheTopBarFadesSurvives() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.fadeOutAnimationDuration = 0.4
        var completions = 0
        hud.showProgress(0.5f)
        idle(300)
        hud.dismissWithCompletion { completions++ }
        // Frames only as time passes (a paused choreographer; else Robolectric runs a started animation to its end at
        // once): the fill's wait (200 ms) is over and the fade (400 ms) is half way.
        org.robolectric.shadows.ShadowChoreographer.setPaused(true)
        idle(400)
        assertTrue("not gone yet", hud.visible)
        assertTrue("fading: alpha " + hud.alpha, hud.alpha < 1f)
        assertEquals(0, completions)
        hud.showProgress(0.1f)
        assertEquals("the dismiss that was stopped is over", 1, completions)
        assertEquals(1f, hud.alpha, 0f)
        org.robolectric.shadows.ShadowChoreographer.setPaused(false)
        idle(1000)
        assertTrue("still shown", hud.visible)
        assertEquals(1f, hud.alpha, 0f)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
        assertEquals(100, hud.topBar.progress)
        assertEquals(1, completions)
        hud.dismiss()
        idle(1500)
        assertFalse(hud.visible)
    }

    /** In a LinearLayout page the HUD goes to the nearest overlaying ancestor, so it has the page's full size. */
    @Test
    fun hudInALinearLayoutCoversTheNearestOverlayingAncestor() {
        val page = android.widget.LinearLayout(activity).apply { orientation = android.widget.LinearLayout.VERTICAL }
        page.addView(
            android.view.View(activity),
            android.widget.LinearLayout.LayoutParams(
                android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT
            )
        )
        container.addView(
            page,
            android.view.ViewGroup.LayoutParams(
                android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT
            )
        )
        val hud = CYLPlaceholderHUD(activity, page)
        hud.showWithStatus("Uploading tags…")
        org.robolectric.shadows.ShadowLooper.idleMainLooper(500, java.util.concurrent.TimeUnit.MILLISECONDS)
        assertTrue("not squeezed into the LinearLayout", hud.parent === container)
        hud.dismiss()
    }

    /** The status view wraps its content (not the column's spinner width) and is capped at iOS's maximum width. */
    @Test
    fun statusWrapsItsContentUpToTheMaximumWidth() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.showWithStatus("Uploading tags…")
        org.robolectric.shadows.ShadowLooper.idleMainLooper(500, java.util.concurrent.TimeUnit.MILLISECONDS)
        val view = hud.placeholderView!!
        assertEquals(android.view.ViewGroup.LayoutParams.WRAP_CONTENT, view.layoutParams.width)
        val density = activity.resources.displayMetrics.density
        assertTrue(
            view.preferredMaxLayoutWidth in 1..((CYLPlaceholderHUD.MAXIMUM_WIDTH_DP - 32f) * density + 1).toInt()
        )
        hud.dismiss()
    }

    /**
     * Guard: a timed result bumps the generation, so an earlier delayed dismiss does not hide a result shown after it.
     */
    @Test
    fun aTimedResultShownAfterADelayedDismissIsNotHiddenByIt() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.minimumDismissTimeInterval = 5.0
        hud.show()
        idle(300)
        hud.dismissWithDelay(1.0)
        idle(300)
        hud.showSuccessWithStatus("Done")
        idle(1500)
        assertTrue("the result still shows", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Success, hud.state)
    }

    /**
     * Guard: a scenario bumps the generation, so an earlier delayed dismiss does not hide a scenario shown after it.
     */
    @Test
    fun aScenarioShownAfterADelayedDismissIsNotHiddenByIt() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(300)
        hud.dismissWithDelay(1.0)
        idle(300)
        hud.showScenario(CYLPlaceholderScenario.Success, null)
        idle(1500)
        assertTrue("the scenario still shows", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Custom, hud.state)
    }

    /**
     * Guard: a top bar that reaches 100 % bumps the generation, so an earlier delayed dismiss runs its completion at
     * its own
     * deadline (300 ms) while the bar still shows, not when the bar has faded (about 1.2 s with the fade set to 1 s
     * here).
     */
    @Test
    fun aTopBarEndingAt100PercentRunsAnEarlierDismissCompletionAtItsOwnTime() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
        hud.fadeOutAnimationDuration = 1.0
        hud.showProgress(0.5f)
        val start = SystemClock.uptimeMillis()
        var completedAfter = -1L
        var shownAtCompletion = false
        hud.dismissWithDelay(0.3, {
            completedAfter = SystemClock.uptimeMillis() - start
            shownAtCompletion = hud.visible
        })
        hud.showProgress(1.0f)
        idle(1500)
        assertEquals("the completion ran at its own deadline", 300L, completedAfter)
        assertTrue("the bar still shows when the completion runs", shownAtCompletion)
    }

    /** A dismiss and a progress in the same turn: the progress is a new show, so the queued dismiss is skipped. */
    @Test
    fun aDismissFollowedByAProgressInTheSameTurnKeepsTheProgress() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(300)
        hud.dismiss()
        hud.showProgress(0.5f)
        idle(1500)
        assertTrue("the progress still shows", hud.visible)
        assertEquals(CYLPlaceholderHUDState.Progress, hud.state)
    }

    /**
     * A show made while a box dismiss is still fading out stops the fade (iOS `present` clears `fadingOut`):
     * the HUD stays at full alpha, and the fade's end does not remove it. Dismiss at 0 ms, show at 50 ms, checks
     * at 350 ms and 1350 ms.
     */
    @Test
    fun aShowDuringTheBoxDismissFadeStaysAtFullAlpha() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(300)
        // Frames only as time passes (see aProgressShownWhileTheTopBarFadesSurvives), so the 150 ms fade runs
        // on the clock.
        // In steps: one idle of 50 ms would start the fade's first frame at its end, and the fade would still be at 1.
        org.robolectric.shadows.ShadowChoreographer.setPaused(true)
        hud.dismiss()
        repeat(5) { idle(10) }
        assertTrue("the fade is under way when the show comes", hud.alpha < 1f)
        hud.show()
        idle(300)
        assertTrue("the HUD stays on screen", hud.visible)
        assertEquals("the fade no longer dims the HUD", 1f, hud.alpha, 0.001f)
        assertEquals(CYLPlaceholderHUDState.Loading, hud.state)
        assertEquals(1, hud.activityCount)
        org.robolectric.shadows.ShadowChoreographer.setPaused(false)
        idle(1000)
        assertTrue("the fade's end does not remove the new HUD", hud.visible)
        assertEquals(1f, hud.alpha, 0.001f)
    }

    /**
     * A result (`showSuccessWithStatus`) shown while a box dismiss fades out takes the same path as a spinner:
     * it stops the fade and stays. Dismiss at 0 ms, result at 50 ms, checks at 350 ms and 550 ms.
     */
    @Test
    fun aResultShownDuringTheBoxDismissFadeStaysAtFullAlpha() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(300)
        org.robolectric.shadows.ShadowChoreographer.setPaused(true)
        hud.dismiss()
        repeat(5) { idle(10) }
        assertTrue("the fade is under way when the result comes", hud.alpha < 1f)
        hud.showSuccessWithStatus("Done")
        idle(300)
        assertTrue("the result stays on screen", hud.visible)
        assertEquals("the fade no longer dims the result", 1f, hud.alpha, 0.001f)
        assertEquals(CYLPlaceholderHUDState.Success, hud.state)
        org.robolectric.shadows.ShadowChoreographer.setPaused(false)
        idle(200)
        assertTrue("the fade's end does not remove the result", hud.visible)
        assertEquals(1f, hud.alpha, 0.001f)
    }

    /**
     * Two box dismisses during one fade (the first at 0 ms, the second at 50 ms, both while the fade is under way):
     * both completions run, each once, when the fade ends. The second dismiss must not replace the first completion.
     */
    @Test
    fun everyBoxDismissCompletionRunsOnceWhenASecondDismissComesDuringTheFade() {
        val hud = CYLPlaceholderHUD(activity, container)
        hud.show()
        idle(300)
        var firstRuns = 0
        var secondRuns = 0
        org.robolectric.shadows.ShadowChoreographer.setPaused(true)
        try {
            hud.dismissWithDelay(0.0) { firstRuns++ }
            repeat(5) { idle(10) }
            assertTrue("the fade is under way when the second dismiss comes", hud.alpha < 1f)
            hud.dismissWithDelay(0.0) { secondRuns++ }
            idle(10)
        } finally {
            org.robolectric.shadows.ShadowChoreographer.setPaused(false)
        }
        idle(1000)
        assertEquals("the first dismiss completion runs once", 1, firstRuns)
        assertEquals("the second dismiss completion runs once", 1, secondRuns)
        assertEquals("the HUD is hidden after the fade", CYLPlaceholderHUDState.Hidden, hud.state)
    }
}
