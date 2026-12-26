package com.cyl.refresh.merged.example

import android.content.Context
import android.content.res.Configuration
import android.graphics.drawable.ColorDrawable
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import com.cyl.tabbar.CYLPlusButton
import com.cyl.tabbar.CYLTabBarConfiguration
import com.cyl.tabbar.CYLTabBarController
import com.cyl.tabbar.CYLTabBarPageRegistry

/**
 * The merged example (docs/Android-Port.md, step 3): CYLTabBarController's Android tab bar, made from the example's own
 * configuration file (`assets/cyl_tabbar_configuration.json`, tab titles translated through `assets/Localization`),
 * with one tab per library of `android/merged` and a raised plus button that has its own page.
 */
class MainActivity : AppCompatActivity() {

    private var tabs: CYLTabBarController? = null

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        tabs?.let { outState.putInt(SELECTED_TAB, it.selectedIndex) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        setTheme(R.style.CYLExampleTheme)
        super.onCreate(savedInstanceState)
        ExamplePages.registerOnce()
        ScenariosPage.launchBadge = intent.getStringExtra("cylBadge")
        CYLPlusButton.registerPlusButton(ExamplePlusButton.Provider)
        val controller =
            CYLTabBarController.tabBarControllerWithConfigurationFile(this, "cyl_tabbar_configuration.json")
        // The configuration file says Liquid Glass; the example's switch may have made it flat.
        controller.tabBarStyleType = ExampleStyle.tabBarStyle
        setContentView(controller.view)
        // A recreation (the system theme or the language changed) stays on the tab that was shown.
        savedInstanceState?.let { controller.selectedIndex = it.getInt(SELECTED_TAB, 0) }
        tabs = controller
        // The title bar takes the gradient's top color; its title follows the theme.
        val palette = ExampleStyle.palette(resources.configuration)
        supportActionBar?.setBackgroundDrawable(ColorDrawable(palette.start))
        supportActionBar?.elevation = 0f
        // Android 15 draws the app edge to edge: the status bar area shows the window background. Dark status bar
        // icons in the light theme, light icons in the dark one.
        val night =
            (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES
        WindowCompat.getInsetsController(window, window.decorView).isAppearanceLightStatusBars = !night
        // A cold start only: a recreated activity (rotation, theme or language change) shows its page at once.
        if (savedInstanceState == null) cylShowLaunchImage()
    }

    /**
     * The launch image over the whole window, scaled to fill it and centered, for a short time. A theme cannot draw it
     * so: a window background cannot crop-scale a bitmap, and Android 12+ draws only an icon on a color.
     */
    private fun cylShowLaunchImage() {
        val image = ImageView(this)
        image.setImageResource(R.drawable.cyl_launch_image)
        image.scaleType = ImageView.ScaleType.CENTER_CROP
        image.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
        // Touches must not reach the page under the image.
        image.isClickable = true
        val decor = window.decorView as ViewGroup
        decor.addView(
            image, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
        )
        image.postDelayed({ decor.removeView(image) }, 1000L)
    }
}

/** The saved state's key of the selected tab. */
private const val SELECTED_TAB = "cylSelectedTab"

/**
 * The example's pages, registered by the page IDs of its configuration file, and the icons of its "system:…" names.
 */
object ExamplePages {
    private var registered = false

    /**
     * The SF Symbol names of the configuration file mapped to the platform's drawables.
     */
    private val icons = mapOf(
        "tray" to android.R.drawable.ic_menu_agenda,
        "rectangle" to android.R.drawable.ic_menu_agenda,
        "arrow.triangle" to android.R.drawable.ic_menu_share,
        "arrow" to android.R.drawable.ic_menu_rotate,
        "sparkles" to android.R.drawable.btn_star,
        "bubble" to android.R.drawable.ic_menu_send,
    )

    /**
     * Registers the pages and the icon names once.
     */
    @Synchronized
    fun registerOnce() {
        if (registered) return
        registered = true
        CYLTabBarConfiguration.imageResolver = CYLTabBarConfiguration.CYLTabBarImageResolver { context: Context,
        name: String ->
            val symbol = name.removePrefix("system:")
            val drawable = icons[symbol.split('.').take(2).joinToString(".")] ?: icons[symbol.substringBefore('.')]
            ContextCompat.getDrawable(context, drawable ?: android.R.drawable.ic_menu_help)
        }
        val registry = CYLTabBarPageRegistry.sharedRegistry
        registry.registerPageProvider({ _, _ -> ScenariosPage() }, listOf("placeholder"))
        registry.registerPageProvider({ _, _ -> AnimationsPage() }, listOf("animations"))
        // The iOS example's Flows tab; the former Load more and StoreHouse tabs are in the Refresh tab's examples and
        // the refresh styles page.
        registry.registerPageProvider({ _, _ -> FlowsPage() }, listOf("flows"))
        registry.registerPageProvider({ _, _ -> RefreshExamplesPage() }, listOf("refresh"))
        registry.registerPageProvider({ _, _ -> FeedPage() }, listOf("feed"))
    }
}
