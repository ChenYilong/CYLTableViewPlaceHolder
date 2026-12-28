package com.cyl.refresh.merged.example

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.PopupMenu
import android.widget.TextView
import android.widget.Toast
import androidx.activity.OnBackPressedCallback
import androidx.appcompat.widget.SwitchCompat
import androidx.annotation.StringRes
import androidx.core.view.ViewCompat
import androidx.fragment.app.Fragment
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.cyl.placeholder.CYLPlaceholderAction
import com.cyl.placeholder.CYLPlaceholderComponent
import com.cyl.placeholder.CYLPlaceholderConfiguration_fromJSON
import com.cyl.placeholder.CYLPlaceholderLocalization
import com.cyl.placeholder.CYLPlaceholderPermission
import com.cyl.placeholder.CYLPlaceholderScenario
import com.cyl.placeholder.CYLPlaceholderScenarioCategory
import com.cyl.placeholder.CYLPlaceholderScenarioCatalog
import com.cyl.placeholder.CYLPlaceholderStackView
import com.cyl.placeholder.CYLPlaceholderView
import com.cyl.placeholder.CYLPlaceholderStyle
import com.cyl.placeholder.cyl_placeholderViewBlock
import com.cyl.placeholder.cyl_reloadData
import com.cyl.placeholder.fromConfiguration
import com.cyl.refresh.CYLRefreshConfig

/**
 * A text of the example in the language chosen with the language button (the iOS `CYLScenarioLocalizedString`).
 */
internal fun Context.t(@StringRes id: Int, vararg args: Any): String =
    CYLPlaceholderLocalization.localizedContext(this).getString(id, *args)

private fun Context.dp(value: Float) = (value * resources.displayMetrics.density).toInt()

/**
 * A tab with a stack of pages: [root] first, a row pushes a page, the bar's back button and the system back button pop
 * it (the iOS navigation controller of each tab).
 */
abstract class StackPage : Fragment() {

    internal lateinit var host: FrameLayout
    private val pages = ArrayList<View>()
    private val back = object : OnBackPressedCallback(false) {
        override fun handleOnBackPressed() = pop()
    }

    override fun onCreateView(inflater: LayoutInflater, container: ViewGroup?, savedInstanceState: Bundle?): View {
        host = FrameLayout(requireContext())
        requireActivity().onBackPressedDispatcher.addCallback(viewLifecycleOwner, back)
        pages.clear()
        push(root())
        return host
    }

    /**
     * Whether this tab's lists end at the tab bar's top, measured from the bar itself (the Refresh tab only, for every page pushed
     * in it). Each such list's bottom padding and the refresh footer of its layout rest at the bar's top.
     */
    protected open val listsEndAtBarTop: Boolean get() = false

    internal fun push(view: View) {
        pages.lastOrNull()?.visibility = View.GONE
        pages += view
        view.cylEndAboveTabBar(measuredFromBar = listsEndAtBarTop)
        host.addView(view, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        back.isEnabled = pages.size > 1
    }

    internal fun pop() {
        if (pages.size <= 1) return
        host.removeView(pages.removeAt(pages.size - 1))
        pages.last().visibility = View.VISIBLE
        back.isEnabled = pages.size > 1
    }

    /**
     * The tab's first page.
     */
    protected abstract fun root(): View

    internal fun row(context: Context, title: String, subtitle: String?, id: String, icon: String? = null, onClick: () -> Unit) = LinearLayout(context).apply {
        orientation = LinearLayout.HORIZONTAL
        setPadding(context.dp(16f), context.dp(10f), context.dp(16f), context.dp(10f))
        minimumHeight = context.dp(56f)
        gravity = Gravity.CENTER_VERTICAL
        tag = id
        contentDescription = listOfNotNull(title, subtitle).joinToString(", ")
        // The iOS rows' leading SF Symbol, as a teal text glyph (emoji where none fits), like the HarmonyOS example.
        icon?.let {
            addView(TextView(context).apply {
                text = it; textSize = 20f; setTextColor(Color.rgb(0x30, 0xB0, 0xC7)); gravity = Gravity.CENTER
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }, LinearLayout.LayoutParams(context.dp(40f), ViewGroup.LayoutParams.WRAP_CONTENT))
        }
        val texts = LinearLayout(context).apply { orientation = LinearLayout.VERTICAL }
        texts.addView(TextView(context).apply { text = title; textSize = 17f; importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO })
        subtitle?.let {
            texts.addView(TextView(context).apply { text = it; textSize = 13f; setTextColor(Color.GRAY); importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO })
        }
        addView(texts, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))
        isClickable = true
        isFocusable = true
        setBackgroundResource(android.R.drawable.list_selector_background)
        setOnClickListener { onClick() }
    }

    internal fun header(context: Context, text: String) = TextView(context).apply {
        this.text = text
        textSize = 13f
        setTextColor(Color.GRAY)
        setPadding(context.dp(16f), context.dp(18f), context.dp(16f), context.dp(6f))
        ViewCompat.setAccessibilityHeading(this, true)
    }

    internal fun bar(context: Context, title: String, vararg buttons: Button): View = LinearLayout(context).apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        setPadding(context.dp(8f), 0, context.dp(8f), 0)
        addView(Button(context).apply { text = "‹"; contentDescription = null; setOnClickListener { pop() } })
        addView(TextView(context).apply { text = title; textSize = 18f; ViewCompat.setAccessibilityHeading(this, true) }, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))
        buttons.forEach { addView(it) }
    }

    // The theme's page color: on a fixed white page the light text and icons of the dark theme cannot be seen.
    internal fun pageColor(context: Context): Int =
        TypedValue().also { context.theme.resolveAttribute(android.R.attr.colorBackground, it, true) }.data

    internal fun page(context: Context, bar: View, content: View): View = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        setBackgroundColor(pageColor(context))
        addView(bar)
        addView(content, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
    }
}

/**
 * The Scenarios tab (the iOS example's first tab): every scenario of the placeholder catalog in three sections, the
 * configuration files, and a language button. A row opens the scenario's page; the system back button returns.
 */
open class ScenariosPage : StackPage() {

    companion object {
        /**
         * The badge a scenario's page puts on its first icon, from the launch extra `cylBadge` ("dot" is a dot, else the
         * value, for example `adb shell am start -n <activity> --es cylBadge 120`); null, the default, shows none.
         */
        var launchBadge: String? = null

        /** The tag of the style switch. */
        const val STYLE_SWITCH_TAG = "styleSwitch"
    }

    override fun root(): View = list()

    // MARK: - The list

    private fun list(): View {
        val context = requireContext()
        val all = CYLPlaceholderScenarioCatalog.allScenarios
        val isPermission = { s: CYLPlaceholderScenario -> CYLPlaceholderScenarioCatalog.categoryForScenario(s) == CYLPlaceholderScenarioCategory.Permission }
        val hasScreenshots = { s: CYLPlaceholderScenario -> CYLPlaceholderScenarioCatalog.readmeScreenshotNumbersForScenario(s).isNotEmpty() }
        val groups = listOf(
            R.string.merged_section_readme to all.filter { hasScreenshots(it) && !isPermission(it) },
            R.string.merged_section_permissions to all.filter(isPermission),
            R.string.merged_section_business to all.filter { !hasScreenshots(it) && !isPermission(it) },
        )
        val sections = ArrayList<MenuSection>()
        sections += MenuSection(context.t(R.string.merged_language), listOf(languageItem(context)))
        for ((title, scenarios) in groups) {
            sections += MenuSection(context.t(title), scenarios.map { scenario ->
                val count = CYLPlaceholderScenarioCatalog.componentsForScenario(context, scenario).size
                var subtitle = context.t(R.string.merged_format_components, count)
                val numbers = CYLPlaceholderScenarioCatalog.readmeScreenshotNumbersForScenario(scenario)
                if (numbers.isNotEmpty()) subtitle = context.t(R.string.merged_format_readme_numbers, numbers.joinToString(", ") { "#%02d".format(it) }) + " · " + subtitle
                MenuItem(CYLPlaceholderScenarioCatalog.localizedNameForScenario(context, scenario), subtitle, symbolForScenario(context, scenario)) { push(detail(scenario)) }
            })
        }
        // The iOS main example (Examples/Example): pull to refresh with two custom placeholders, Auto, Styles.
        sections += MenuSection("Examples/Example", listOf(
            MenuItem("CYLTableViewPlaceHolder", "#2 #3 #6 · ${context.t(R.string.ex_action_auto)} #11", null) { push(mainExampleScreen()) },
        ))
        // The iOS issue reproductions Examples/Example-objc-01 and Example-objc-02.
        sections += MenuSection("Examples/Example-objc-01 · Example-objc-02", listOf(
            MenuItem("MJRefresh #1575", "Example-objc-01", null) { push(issue1575Page()) },
            MenuItem(context.t(R.string.o2_title_collection), "Example-objc-02 · MJRefresh #1523 #1506 #1483", null) { push(issue1523Page()) },
            MenuItem(context.t(R.string.o2_title_paging), "Example-objc-02 · MJRefresh #1430", null) { push(issue1430Page()) },
        ))
        sections += MenuSection(context.t(R.string.merged_section_configurations), context.assets.list("Configurations").orEmpty().sorted().map { name ->
            MenuItem(name, "CYLPlaceholderStackView.fromConfiguration · JSON", "📄") { push(configuration(name)) }
        })
        return tagMenu(context, sections).also { addStyleSwitch(it) }
    }

    /**
     * The example's one style switch, pinned at the top of the first tab: on at launch (Liquid Glass); off shows the tag
     * lists and the tab bar flat. The activity is recreated, as after a language change.
     */
    private fun addStyleSwitch(menu: FrameLayout) {
        val context = requireContext()
        val toggle = SwitchCompat(context).apply {
            text = context.t(R.string.merged_style_liquid_glass)
            textSize = 13f
            tag = STYLE_SWITCH_TAG
            isChecked = !ExampleStyle.isFlat
            setPadding(context.dp(16f), 0, context.dp(16f), 0)
            setOnCheckedChangeListener { _, checked ->
                ExampleStyle.isFlat = !checked
                // After the thumb has moved.
                postDelayed({ activity?.recreate() }, 250L)
            }
        }
        val height = context.dp(44f)
        (menu.getChildAt(1).layoutParams as FrameLayout.LayoutParams).topMargin = height
        menu.addView(toggle, FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, height, Gravity.TOP or Gravity.START))
    }

    /**
     * The Flows tab (iOS `CYLFlowListViewController`): every flow, then the status bar and the HUD, each with its icon.
     */
    internal fun flowsList(): View {
        val context = requireContext()
        return tagMenu(context, listOf(
            MenuSection(context.t(R.string.merged_section_flows), CYLFlow.values().map { flow ->
                MenuItem(context.t(flow.title), flow.detail, flow.icon) { push(flowPage(flow)) }
            }),
            MenuSection(context.t(R.string.merged_section_status_bar), listOf(
                MenuItem(context.t(R.string.merged_title_status_bar), "CYLPlaceholderStatusView · statusView", "!") {
                    startActivity(Intent(context, StatusBarActivity::class.java))
                },
            )),
            MenuSection(context.t(R.string.merged_section_hud), listOf(
                MenuItem(context.t(R.string.merged_title_hud), "CYLPlaceholderHUD", "⌛") { push(hudPage()) },
            )),
        ))
    }

    private fun languageItem(context: Context): MenuItem {
        val languages = listOf<String?>(null) + CYLPlaceholderLocalization.supportedLanguages
        val current = CYLPlaceholderLocalization.language
        val label = current?.let { java.util.Locale.forLanguageTag(it).getDisplayName(java.util.Locale.forLanguageTag(it)) } ?: context.t(R.string.merged_follow_system)
        return MenuItem(context.t(R.string.merged_language), label, null) {
            val menu = PopupMenu(context, host, Gravity.TOP or Gravity.END)
            languages.forEachIndexed { index, tag ->
                menu.menu.add(0, index, index, tag?.let { java.util.Locale.forLanguageTag(it).let { l -> l.getDisplayName(l) } } ?: context.t(R.string.merged_follow_system))
            }
            menu.setOnMenuItemClickListener { item ->
                val tag = languages[item.itemId]
                CYLPlaceholderLocalization.language = tag
                CYLRefreshConfig.defaultConfig.languageCode = tag
                // The whole interface is built again in the new language.
                requireActivity().recreate()
                true
            }
            menu.show()
        }
    }

    // MARK: - A scenario's page

    private class Rows(var count: Int = 0) : RecyclerView.Adapter<RecyclerView.ViewHolder>() {
        override fun getItemCount() = count

        override fun onCreateViewHolder(parent: ViewGroup, viewType: Int) = object : RecyclerView.ViewHolder(
            TextView(parent.context).apply {
                textSize = 17f
                gravity = Gravity.CENTER_VERTICAL
                minHeight = parent.context.dp(48f)
                setPadding(parent.context.dp(16f), 0, parent.context.dp(16f), 0)
                layoutParams = RecyclerView.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
            },
        ) {}

        override fun onBindViewHolder(holder: RecyclerView.ViewHolder, position: Int) {
            (holder.itemView as TextView).text = holder.itemView.context.t(R.string.merged_format_item, position + 1)
        }
    }

    private fun detail(scenario: CYLPlaceholderScenario): View {
        val context = requireContext()
        var isLoading = false
        var interactionEnabled = true
        val rows = Rows()
        val list = RecyclerView(context).apply { layoutManager = LinearLayoutManager(context); adapter = rows }
        val frame = FrameLayout(context).apply { addView(list, FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)) }
        val reload = { rows.notifyDataSetChanged(); list.cyl_reloadData() }
        lateinit var interaction: Button
        val retry = {
            isLoading = true
            reload()
            later {
                isLoading = false
                rows.count = 12
                reload()
                Toast.makeText(context, context.t(R.string.merged_feedback_retry), Toast.LENGTH_SHORT).show()
            }
        }
        fun placeholder(): View {
            if (isLoading) return CYLPlaceholderStackView(context, CYLPlaceholderScenario.Loading)
            val stack = CYLPlaceholderStackView(context, scenario, mapOf(
                CYLPlaceholderAction.Retry to { _: String -> retry() },
                CYLPlaceholderAction.ContactSupport to { _: String -> push(support()) },
                CYLPlaceholderAction.OpenSettings to { _: String ->
                    context.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${context.packageName}")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                },
                CYLPlaceholderAction.GoShopping to { _: String -> Toast.makeText(context, context.t(R.string.merged_feedback_go_shopping), Toast.LENGTH_SHORT).show() },
                CYLPlaceholderAction.ChooseManually to { _: String -> Toast.makeText(context, context.t(R.string.merged_feedback_choose_manually), Toast.LENGTH_SHORT).show() },
                CYLPlaceholderAction.Done to { _: String -> pop() },
            ))
            stack.componentViews.forEach { it.isClickable = it.isClickable && interactionEnabled; it.isEnabled = interactionEnabled || !it.isClickable }
            launchBadge?.let { badge ->
                stack.componentViews.filterIsInstance<CYLPlaceholderView>().firstOrNull()?.placeholderBadgeValue = if (badge == "dot") "" else badge
            }
            stack.setBackgroundColor(pageColor(context))
            return stack
        }
        list.cyl_placeholderViewBlock { placeholder() }
        interaction = Button(context).apply {
            tag = "interactionToggle"
            text = context.t(R.string.merged_interaction_on)
            setOnClickListener {
                interactionEnabled = !interactionEnabled
                text = context.t(if (interactionEnabled) R.string.merged_interaction_on else R.string.merged_interaction_off)
                reload()
                list.cyl_placeholderViewBlock { placeholder() }
            }
        }
        val clear = Button(context).apply {
            text = context.t(R.string.merged_action_clear)
            setOnClickListener { isLoading = false; rows.count = 0; reload() }
        }
        return page(context, bar(context, CYLPlaceholderScenarioCatalog.localizedNameForScenario(context, scenario), clear, interaction), frame).also { it.post { list.cyl_reloadData() } }
    }

    private fun support(): View {
        val context = requireContext()
        val stack = CYLPlaceholderStackView(context, listOf(
            CYLPlaceholderComponent.icon(com.cyl.placeholder.R.drawable.cyl_placeholder_help, context.t(R.string.merged_support_title), 120f),
            CYLPlaceholderComponent.hintComponentWithText(context.t(R.string.merged_support_text)),
        ))
        stack.tag = "supportPage"
        return page(context, bar(context, context.t(R.string.merged_support_title)), stack)
    }

    // MARK: - A configuration file's page

    private fun configuration(name: String): View {
        val context = requireContext()
        val json = context.assets.open("Configurations/$name").bufferedReader().use { it.readText() }
        @Suppress("UNCHECKED_CAST")
        val configuration = (CYLPlaceholderConfiguration_fromJSON(json) as? MutableMap<String, Any?>)
        // A file that uses the example's own texts marks them "exampleTitleKey"; the example resolves them.
        (configuration?.get("components") as? List<*>)?.forEach { entry ->
            @Suppress("UNCHECKED_CAST")
            val component = entry as? MutableMap<String, Any?> ?: return@forEach
            (component.remove("exampleTitleKey") as? String)?.let { key ->
                val id = context.resources.getIdentifier("merged_" + key.removePrefix("CYLScenario").replace(Regex("(?<=[a-z0-9])(?=[A-Z])"), "_").lowercase(), "string", context.packageName)
                if (id != 0) component["title"] = context.t(id)
            }
        }
        val actions = listOf(
            CYLPlaceholderAction.Retry, CYLPlaceholderAction.ContactSupport, CYLPlaceholderAction.OpenSettings,
            CYLPlaceholderAction.GoShopping, CYLPlaceholderAction.ChooseManually, CYLPlaceholderAction.Done,
        ).associateWith { action -> { _: String -> Toast.makeText(context, context.t(R.string.merged_format_action_tapped, action.removePrefix("CYLPlaceholderAction")), Toast.LENGTH_SHORT).show(); Unit } }
        var failure: String? = null
        val stack = CYLPlaceholderStackView.fromConfiguration(context, configuration, actions) { failure = it.message }
        val content: View = stack ?: TextView(context).apply { text = failure; setPadding(context.dp(16f), context.dp(16f), context.dp(16f), 0) }
        stack?.tag = "configurationPage"
        return page(context, bar(context, name), content)
    }
}

/**
 * The Flows tab (the iOS example's third tab): the flows, the status bar and the HUD of the Scenarios page's helpers.
 */
class FlowsPage : ScenariosPage() {
    override fun root(): View = flowsList()
}

/**
 * The list icon of a scenario (iOS `symbol(for:)`): its permission, else the action it offers, as a text glyph.
 */
internal fun symbolForScenario(context: Context, scenario: CYLPlaceholderScenario): String {
    when (CYLPlaceholderScenarioCatalog.permissionForScenario(scenario)) {
        CYLPlaceholderPermission.Location -> return "📍"
        CYLPlaceholderPermission.Camera -> return "📷"
        CYLPlaceholderPermission.PhotoLibrary -> return "🖼"
        CYLPlaceholderPermission.Microphone -> return "🎙"
        CYLPlaceholderPermission.Contacts -> return "👥"
        CYLPlaceholderPermission.Calendar -> return "📅"
        CYLPlaceholderPermission.Bluetooth -> return "📡"
        CYLPlaceholderPermission.Notifications -> return "🔕"
        else -> Unit
    }
    if (CYLPlaceholderScenarioCatalog.categoryForScenario(scenario) == CYLPlaceholderScenarioCategory.Permission) return "🔒"
    val actions = CYLPlaceholderScenarioCatalog.componentsForScenario(context, scenario).mapNotNull { it.action }
    return when {
        CYLPlaceholderAction.ContactSupport in actions -> "🎧"
        CYLPlaceholderAction.OpenSettings in actions -> "⚙"
        CYLPlaceholderAction.GoShopping in actions -> "🛒"
        CYLPlaceholderAction.Done in actions -> "✓"
        CYLPlaceholderAction.Retry in actions || CYLPlaceholderScenarioCatalog.backgroundActionForScenario(scenario) != null -> "↻"
        else -> "⬚"
    }
}

