package com.cyl.placeholder

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertTrue
import org.junit.Assert.assertSame
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * The empty-category scenarios have the iOS components and texts (docs/Android-Port.md).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLPlaceholderStackViewTest {

    private val context: Context = ApplicationProvider.getApplicationContext()

    @Test
    fun noSearchResultsHasAnIconATitleAndAHint() {
        val view = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoSearchResults)
        assertEquals("No matching results", view.titleLabel.text.toString())
        assertEquals("Try different keywords", view.hintLabel?.text.toString())
        assertNull(view.button)
        assertNotNull(view.imageView.drawable)
        assertEquals("No search results", view.contentDescription)
    }

    /** A page that failed to load: the title, the caller's detail (left out when empty) and Retry. */
    @Test
    fun pageLoadFailedHasATitleTheCallersDetailAndRetry() {
        var action: String? = null
        val detail = "https://example.com/a (net::ERR_CONNECTION_REFUSED)"
        val components = CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, detail)
        val view = CYLPlaceholderStackView(
            context, components, mapOf(CYLPlaceholderAction.Retry to { a: String -> action = a })
        )
        assertEquals("This page couldn't be loaded", view.titleLabel.text.toString())
        assertEquals(detail, view.hintLabel?.text.toString())
        assertEquals("Retry", view.button?.text.toString())
        assertNotNull(view.imageView.drawable)
        view.button?.performClick()
        assertEquals(CYLPlaceholderAction.Retry, action)
        // The scenario alone, and an empty detail: no hint.
        val plain = CYLPlaceholderStackView(context, CYLPlaceholderScenario.PageLoadFailed)
        assertNull(plain.hintLabel)
        assertEquals("Retry", plain.button?.text.toString())
        assertEquals("Page load failed", plain.contentDescription)
        assertEquals(2, CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(context, "").size)
        assertEquals(
            CYLPlaceholderScenarioCategory.LoadFailed,
            CYLPlaceholderScenarioCatalog.categoryForScenario(CYLPlaceholderScenario.PageLoadFailed)
        )
        assertEquals(
            CYLPlaceholderScenario.PageLoadFailed, CYLPlaceholderScenarioCatalog.scenarioNamed("pageLoadFailed")
        )
    }

    @Test
    fun theButtonRunsItsAction() {
        var action: String? = null
        val view = CYLPlaceholderStackView(
            context, CYLPlaceholderScenario.EmptyCart,
            mapOf(CYLPlaceholderAction.GoShopping to { a: String -> action = a })
        )
        assertEquals("Go shopping", view.button?.text.toString())
        view.button?.performClick()
        assertEquals(CYLPlaceholderAction.GoShopping, action)
    }

    @Test
    fun successScenarioStillImageIsTheCheckMark() {
        // [EN] The Success scenario's still image is the check mark (shown once its animation ends), not the info icon.
        // [CN] Success 场景的静态图是对勾（动画结束后显示），不是信息图标。
        val icon = CYLPlaceholderScenarioCatalog.componentsForScenario(
            context, CYLPlaceholderScenario.Success
        ).first { it.image != 0 }
        assertEquals(R.drawable.cyl_placeholder_check_circle, icon.image)
        assertTrue("Success hands back to the still image", icon.showsImageWhenAnimationEnds)
        val others = CYLPlaceholderScenario.entries.filter { it != CYLPlaceholderScenario.Success }
            .flatMap { CYLPlaceholderScenarioCatalog.componentsForScenario(context, it) }
        assertTrue("only Success turns it on", others.none { it.showsImageWhenAnimationEnds })
    }

    @Test
    fun everyScenarioHasItsComponents() {
        // Every iOS scenario (35) and Android's PageLoadFailed, each with its components; every icon has its image and
        // every text is filled.
        assertEquals(36, CYLPlaceholderScenarioCatalog.allScenarios.size)
        for (scenario in CYLPlaceholderScenario.entries) {
            val components = CYLPlaceholderScenarioCatalog.componentsForScenario(context, scenario)
            assert(components.isNotEmpty()) { scenario.name }
            val view = CYLPlaceholderStackView(context, scenario)
            assertEquals(scenario.name, components.size, view.componentViews.size)
            components.filter { it.image != 0 }.forEach { assertNotNull(scenario.name, context.getDrawable(it.image)) }
            components.forEach { c -> c.title?.let { assert(it.isNotEmpty()) { scenario.name } } }
            val key =
                "cyl_placeholder_scenario_" + scenario.name.replace(Regex("(?<!^)(?=[A-Z])"), "_").lowercase() + "_name"
            assert(context.resources.getIdentifier(key, "string", context.packageName) != 0) {
                "localized name of ${scenario.name}"
            }
        }
    }

    @Test
    fun theCatalogMatchesIOS() {
        val catalog = CYLPlaceholderScenarioCatalog
        assertEquals(
            CYLPlaceholderScenarioCategory.Permission,
            catalog.categoryForScenario(CYLPlaceholderScenario.CameraPermissionDenied)
        )
        assertEquals(CYLPlaceholderScenarioCategory.Empty, catalog.categoryForScenario(CYLPlaceholderScenario.NoOrders))
        assertEquals(CYLPlaceholderScenarioCategory.Progress, catalog.categoryForScenario(CYLPlaceholderScenario.HUD))
        assertEquals(
            CYLPlaceholderScenarioCategory.LoadFailed, catalog.categoryForScenario(CYLPlaceholderScenario.ServerError)
        )
        assertEquals(
            CYLPlaceholderPermission.Bluetooth,
            catalog.permissionForScenario(CYLPlaceholderScenario.BluetoothPermissionDenied)
        )
        assertEquals(CYLPlaceholderScenario.NoPermission, catalog.scenarioForPermission(CYLPlaceholderPermission.None))
        assertEquals(CYLPlaceholderScenario.RetryButton, catalog.scenarioNamed("CYLPlaceholderScenarioRetryButton"))
        assertEquals(CYLPlaceholderScenario.RetryButton, catalog.scenarioNamed("retrybutton"))
        assertNull(catalog.scenarioNamed("nothing"))
        assertEquals(CYLPlaceholderAction.OpenSettings, catalog.actionNamed("openSettings"))
        assertEquals("custom", catalog.actionNamed("custom"))
        assertEquals(listOf(8), catalog.readmeScreenshotNumbersForScenario(CYLPlaceholderScenario.TapToReconnect))
        assertEquals(CYLPlaceholderAction.Retry, catalog.backgroundActionForScenario(CYLPlaceholderScenario.TextOnly))
        assertEquals(
            "CYLPlaceholderLoading.json", catalog.animationFileNamesForScenario(CYLPlaceholderScenario.Loading).first()
        )
        assertEquals("Retry", catalog.localizedTitleForAction(context, CYLPlaceholderAction.Retry))
    }

    @Test
    fun actionsRunThroughHandlers() {
        val ran = ArrayList<String>()
        val view = CYLPlaceholderStackView(context, CYLPlaceholderScenario.RetryOrContactSupport)
        assertEquals(4, view.componentViews.size)
        assertEquals(false, view.performAction(CYLPlaceholderAction.Retry))
        view.setHandler({ ran += it }, CYLPlaceholderAction.Retry)
        view.setHandler({ ran += it }, CYLPlaceholderAction.ContactSupport)
        view.componentViewForAction(CYLPlaceholderAction.ContactSupport)!!.performClick()
        view.button!!.performClick()
        assertEquals(listOf(CYLPlaceholderAction.ContactSupport, CYLPlaceholderAction.Retry), ran)

        val tapAnywhere = CYLPlaceholderStackView(
            context, CYLPlaceholderScenario.TapToReload,
            mapOf(CYLPlaceholderAction.Retry to { a: String -> ran += "bg:$a" })
        )
        assertEquals(CYLPlaceholderAction.Retry, tapAnywhere.backgroundAction)
        tapAnywhere.performClick()
        assertEquals("bg:" + CYLPlaceholderAction.Retry, ran.last())

        val own = CYLPlaceholderStackView(context, listOf(
            CYLPlaceholderComponent.hintComponentWithText("Hint"),
            CYLPlaceholderComponent.separatorComponentWithText("or"),
        ))
        assertNull(own.scenario)
        own.appendComponent(
            CYLPlaceholderComponent.buttonComponentWithTitle("Go", CYLPlaceholderButtonStyle.Capsule, "go")
        )
        assertEquals(3, own.componentViews.size)
        assertEquals("or", own.componentViews[1].contentDescription)
    }

    @Test
    @Config(qualifiers = "zh-rCN")
    fun textsAreLocalized() {
        val view = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoContent)
        assertEquals(
            context.getString(R.string.cyl_placeholder_scenario_no_content_title), view.titleLabel.text.toString()
        )
    }

    @Test
    fun withoutALottieAnimatorTheStillImageShows() {
        val view = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoContent)
        assertNull(view.animationView)
        assertEquals(android.view.View.VISIBLE, view.imageView.visibility)
        assertNotNull(view.imageView.drawable)
    }

    @Test
    fun theScenariosAnimationFilesAreInTheAssets() {
        val bundled = context.assets.list(CYLPlaceholderStackView.ANIMATION_FOLDER)!!.toSet()
        val played =
            CYLPlaceholderScenario.values().flatMap { CYLPlaceholderScenarioCatalog.animationFileNamesForScenario(it) }
            .filter { it.endsWith(".json") || it.endsWith(".gif") }.distinct()
        assertEquals(emptyList<String>(), played.filter { it.startsWith("CYLPlaceholder") && it !in bundled })
    }

    @Test
    fun everyIconItemIsACYLPlaceholderView() {
        // The one component that shows an icon with a title and plays every animation type.
        val view = CYLPlaceholderStackView(context, CYLPlaceholderScenario.NoSearchResults)
        val item = view.componentViews.first()
        assertTrue("the icon item is a CYLPlaceholderView", item is CYLPlaceholderView)
        assertSame((item as CYLPlaceholderView).imageView, view.imageView)
        assertSame(item.textLabel, view.titleLabel)
        val own = CYLPlaceholderStackView(
            context,
            listOf(CYLPlaceholderComponent.text("Only text"), CYLPlaceholderComponent.hintComponentWithText("hint"))
        )
        assertTrue(own.componentViews.first() is CYLPlaceholderView)
        assertEquals("Only text", own.titleLabel.text.toString())
        assertEquals("no visible icon", android.view.View.GONE, own.imageView.visibility)
    }

    /** iOS e8e9eb6: a scenario's bundled animation plays once by default, a spinner loops, a set count wins. */
    @Test
    fun scenarioAnimationsPlayOnceByDefaultAndSpinnersLoop() {
        val catalog = CYLPlaceholderScenarioCatalog
        assertEquals(1, catalog.scenarioAnimationRepeatCount("CYLPlaceholderEmpty.json", null))
        assertEquals(1, catalog.scenarioAnimationRepeatCount("CYLPlaceholderSuccess.riv", null))
        for (spinner in listOf("CYLPlaceholderLoading.pag", "CYLRefreshMaterialSpinner.json",
        "CYLPlaceholderProgress.pag",
                "CYLRefreshThrobber.gif", "CYLRefreshActivity.gif", "CYLRefreshRing.gif", "CYLRefreshDots.json",
                "CYLRefreshCycle.json", "CYLRefreshArc.json", "CYLRefreshClockwise.json", "CYLPlaceholderUploading.gif",
                "CYLPlaceholderLoadingInfinity.json")) {
            assertEquals(spinner, 0, catalog.scenarioAnimationRepeatCount(spinner, null))
        }
        val component = CYLPlaceholderComponent.icon(0, "Title")
        assertEquals(
            "not set: the default", 1, catalog.scenarioAnimationRepeatCount("CYLPlaceholderEmpty.json", component)
        )
        component.animationRepeatCount = 3
        assertEquals("set: wins", 3, catalog.scenarioAnimationRepeatCount("CYLPlaceholderLoading.pag", component))
        component.animationRepeatCount = 0
        assertEquals(
            "set to loop: wins", 0, catalog.scenarioAnimationRepeatCount("CYLPlaceholderEmpty.json", component)
        )
        // Every bundled scenario file is either a spinner or plays once.
        assertTrue(catalog.allAnimationFileNames().any { !catalog.animationLoopsByDefault(it) })
    }

    /** iOS `tapHighlightStyle`: a finger on a component with an action dims or shrinks it, None leaves it. */
    @Test
    fun componentTapHighlightStyles() {
        fun touch(view: android.view.View, action: Int) =
            view.dispatchTouchEvent(android.view.MotionEvent.obtain(0, 0, action, 1f, 1f, 0))
        for ((style, alpha, scale) in listOf(Triple(CYLPlaceholderTapHighlightStyle.Dim, 0.5f, 1f),
                Triple(CYLPlaceholderTapHighlightStyle.Shrink, 1f, 0.95f),
                Triple(CYLPlaceholderTapHighlightStyle.None, 1f, 1f))) {
            val button = CYLPlaceholderComponent.buttonComponentWithTitle(
                "Retry", CYLPlaceholderButtonStyle.Filled, CYLPlaceholderAction.Retry
            )
            button.tapHighlightStyle = style
            val stack = CYLPlaceholderStackView(context, listOf(button))
            val view = stack.componentViewForAction(CYLPlaceholderAction.Retry)!!
            touch(view, android.view.MotionEvent.ACTION_DOWN)
            assertEquals("$style alpha", alpha, view.alpha, 0.001f)
            assertEquals("$style scale", scale, view.scaleX, 0.001f)
            touch(view, android.view.MotionEvent.ACTION_UP)
            assertEquals(1f, view.alpha, 0.001f)
            assertEquals(1f, view.scaleX, 0.001f)
        }
    }
}
