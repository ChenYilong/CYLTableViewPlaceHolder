//
//  CYLPlaceholderStackView.swift
//  CYLTableViewPlaceHolder
//
//  [EN] Swift since 2026-11-19 with the same Objective-C API (see `CYLPlaceholderStackView.h`); the action handler
//       block type stays in the header. It reads the internal members `kind` and `applyConfiguration(_:)` of
//       `CYLPlaceholderComponent` (`CYLPlaceholderScenario.swift`).
//  [CN] 自 2026-11-19 起用 Swift 编写，Objective-C API 不变（见 `CYLPlaceholderStackView.h`）；动作处理的 block 类型保留在头文件中。它读取
//       `CYLPlaceholderComponent` 的内部成员 `kind` 与 `applyConfiguration(_:)`（`CYLPlaceholderScenario.swift`）。
//

import UIKit
// [EN] The CYLAnimatedItem pod and framework; an older Carthage build compiled the component into CYLTabBarController.
// [CN] CYLAnimatedItem pod 与 framework；较早的 Carthage 构建把该组件编译进 CYLTabBarController。
#if canImport(CYLAnimatedItem)
import CYLAnimatedItem
#elseif canImport(CYLTabBarController)
import CYLTabBarController
#endif

// [EN] Side margin between the view and its components. [CN] 视图与组件之间的两侧边距。
private let placeholderStackMargin: CGFloat = 16

// [EN] `CYLPlaceholderActionHandler` as the Objective-C block it is (Swift imports the typedef as a closure).
// [CN] `CYLPlaceholderActionHandler` 的 Objective-C block 形式（Swift 把该 typedef 导入为闭包）。
private typealias CYLPlaceholderActionBlock = @convention(block) (CYLPlaceholderStackView, CYLPlaceholderAction) -> Void

private func CYLStackConfigurationError(_ description: String) -> NSError {
    NSError(domain: CYLPlaceholderConfigurationErrorDomain,
            code: CYLPlaceholderConfigurationError.Code.stackView.rawValue,
            userInfo: [NSLocalizedDescriptionKey: description])
}

/**
 * [EN] An empty-state view that stacks icon-and-title components (CYLPlaceholderView) vertically (see
 *      `CYLPlaceholderStackView.h`). The first component is reserved: the classic icon and title. Taps on components
 *      perform actions whose handlers are given when the view is created. Objective-C code imports the umbrella header.
 * [CN] 竖向堆叠图标加标题组件（CYLPlaceholderView）的空状态视图（见 `CYLPlaceholderStackView.h`）。第一个组件是保留组件，即经典的图标加
 *      标题。点击组件会执行动作，动作的处理在创建时指定。Objective-C 代码请导入总头文件。
 */
@objc(CYLPlaceholderStackView)
open class CYLPlaceholderStackView: UIView {

    // [EN] CYLTabBarController's CYLAnimatedItemStackView (CYLPlaceholderItemStackView), every element a
    //      CYLAnimatedItemView (each component is a CYLPlaceholderView): it lays the components out (centered vertical
    //      stack, side margins, spacing before each component, titles wrapped to the width), groups them for VoiceOver,
    //      and runs the background action, passing through every component whose own tap would not run. Item taps stay
    //      with the components (`tapHandler`, `tapInteractionEnabled`; `dispatchesItemTaps` is NO).
    // [CN] CYLTabBarController 的 CYLAnimatedItemStackView（CYLPlaceholderItemStackView），每个元素都是 CYLAnimatedItemView（每个组件是
    //      CYLPlaceholderView）：负责组件布局（居中的竖直堆叠、两侧边距、组件前的间距、标题按宽度换行）、为 VoiceOver 分组，并执行背景动作，
    //      穿过所有自己的点击不会执行的组件。条目点击仍由组件自己处理（`tapHandler`、`tapInteractionEnabled`；`dispatchesItemTaps` 为 NO）。
    private let itemStack = CYLPlaceholderItemStackView(frame: .zero)
    // [EN] Holds the item stack as its content. It centers the items in the part of this view that the bars leave
    //      clear, and scrolls them only when they are taller than that part (the largest text sizes, many components).
    // [CN] 以条目堆叠为内容。它把条目放在本视图未被栏遮住的部分中央，只有条目比该部分高时（最大的字体、组件很多）才滚动。
    private let scrollView = CYLPlaceholderStackScrollView()
    private var componentViewList = [CYLPlaceholderView]()
    // [EN] Parallel to `componentViewList`: each component's action, or nil.
    // [CN] 与 `componentViewList` 对应：每个组件的动作或 nil。
    private var componentActions = [CYLPlaceholderAction?]()
    // [EN] Each component view's kind ("item", "hint", "button", "separator"), for `hintLabel` and `button`.
    // [CN] 每个组件视图的种类，供 `hintLabel` 与 `button` 使用。
    private var componentKinds: NSMapTable<CYLPlaceholderView, NSString>?
    private var handlers = [CYLPlaceholderAction: CYLPlaceholderActionHandler]()

    /**
     * [EN] The scenario the view was created from; `CYLPlaceholderScenarioCount` when it was created from components.
     * [CN] 创建视图所用的场景；由组件创建时为 `CYLPlaceholderScenarioCount`。
     */
    @objc public private(set) var scenario: CYLPlaceholderScenario = .count

    // MARK: - Creating

    /**
     * [EN] Custom components; the first is the reserved one (a default icon and title when the array is empty or the
     *      first component's attributes are invalid).
     * [CN] 自定义组件；第一个是保留组件（数组为空或第一个组件的属性无效时为默认的图标和标题）。
     */
    @nonobjc
    public init(components: [CYLPlaceholderComponent], actions: [CYLPlaceholderAction: CYLPlaceholderActionHandler]?) {
        super.init(frame: .zero)
        handlers = actions ?? [:]
        itemStack.contentMargin = placeholderStackMargin
        itemStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        // [EN] The item stack is the scroll view's content: the scroll view centers it and scrolls it when it is taller.
        // [CN] 条目堆叠是滚动视图的内容：滚动视图使其居中，并在其更高时滚动。
        scrollView.setContent(itemStack)
        // [EN] VoiceOver reads the components together, top to bottom, before what is behind the placeholder.
        // [CN] VoiceOver 自上而下连续朗读这些组件，再朗读占位视图后面的内容。
        shouldGroupAccessibilityChildren = true

        for component in components {
            let view = append(component)
            if view == nil && componentViewList.isEmpty {
                // [EN] The reserved component must exist: fall back to the default icon and title.
                // [CN] 保留组件必须存在：回退为默认的图标和标题。
                append(CYLPlaceholderView(frame: .zero), action: nil, spacingBefore: 0)
            }
        }
        if componentViewList.isEmpty {
            append(CYLPlaceholderView(frame: .zero), action: nil, spacingBefore: 0)
        }
    }

    /**
     * [EN] The scenario's components, with handlers for its actions (for example `CYLPlaceholderActionRetry` and
     *      `CYLPlaceholderActionContactSupport`). An action without a handler does nothing.
     * [CN] 场景的组件，以及其动作的处理（例如 `CYLPlaceholderActionRetry` 与 `CYLPlaceholderActionContactSupport`）。没有处理的动作什么也不做。
     */
    @nonobjc
    public convenience init(scenario: CYLPlaceholderScenario,
                            actions: [CYLPlaceholderAction: CYLPlaceholderActionHandler]?) {
        self.init(components: CYLPlaceholderScenarioCatalog.components(for: scenario), actions: actions)
        self.scenario = scenario
        backgroundAction = CYLPlaceholderScenarioCatalog.backgroundAction(for: scenario)
        accessibilityIdentifier = "CYLPlaceholderScenario\(scenario.rawValue)"
    }

    /**
     * [EN] A placeholder from a configuration dictionary (JSON or property list), as described in
     *      docs/Placeholder-Scenarios.md: "scenario", "components", "overrides" and "backgroundAction" (an action name, or
     *      "" for none). Handlers come from `actions`, keyed by action. Throws when the configuration is invalid.
     * [CN] 根据配置字典（JSON 或属性列表）创建占位视图，见 docs/Placeholder-Scenarios.md："scenario"、"components"、"overrides" 与
     *      "backgroundAction"（动作名，"" 表示无）。处理来自 `actions`，以动作为键。配置无效时抛出错误。
     */
    @nonobjc
    public convenience init(configuration: [String: Any],
                            actions: [CYLPlaceholderAction: CYLPlaceholderActionHandler]?) throws {
        var scenario = CYLPlaceholderScenario.count
        if let scenarioName = configuration["scenario"] {
            if let name = scenarioName as? String { scenario = CYLPlaceholderScenarioCatalog.scenario(named: name) }
            if scenario == .count { throw CYLStackConfigurationError("Unknown scenario \(scenarioName).") }
        }
        var components = [CYLPlaceholderComponent]()
        if let componentList = configuration["components"] {
            guard let list = componentList as? [Any], !list.isEmpty else {
                throw CYLStackConfigurationError("\"components\" must be a non-empty array.")
            }
            for item in list {
                guard let dictionary = item as? [String: Any] else {
                    // [EN] The error `+componentWithDictionary:error:` gives for anything but a dictionary.
                    // [CN] 与 `+componentWithDictionary:error:` 对非字典给出的错误相同。
                    throw NSError(domain: CYLPlaceholderConfigurationErrorDomain,
                                  code: CYLPlaceholderConfigurationError.Code.component.rawValue,
                                  userInfo: [NSLocalizedDescriptionKey: "A component must be a dictionary."])
                }
                components.append(try CYLPlaceholderComponent(dictionary: dictionary))
            }
        } else if scenario != .count {
            for component in CYLPlaceholderScenarioCatalog.components(for: scenario) {
                // swiftlint:disable:next force_cast - NSCopying returns Any
                components.append(component.copy() as! CYLPlaceholderComponent)
            }
        } else {
            throw CYLStackConfigurationError("The configuration needs a \"scenario\" or \"components\".")
        }
        let overrides = configuration["overrides"]
        if let overrides = overrides, !(overrides is [Any]) {
            throw CYLStackConfigurationError("\"overrides\" must be an array.")
        }
        for override in (overrides as? [Any]) ?? [] {
            let fields = override as? [String: Any]
            guard let index = (fields?["index"] as? NSNumber)?.intValue, var fields = fields,
                  index >= 0, index < components.count else {
                throw CYLStackConfigurationError("Each override needs the \"index\" of an existing component.")
            }
            fields.removeValue(forKey: "index")
            try components[index].applyConfiguration(fields)
        }
        let background = configuration["backgroundAction"]
        if let background = background, !(background is String) {
            throw CYLStackConfigurationError("\"backgroundAction\" must be an action name.")
        }
        self.init(components: components, actions: actions)
        self.scenario = scenario
        if let background = background as? String {
            backgroundAction = background.isEmpty ? nil : CYLPlaceholderScenarioCatalog.action(named: background)
        } else if scenario != .count {
            backgroundAction = CYLPlaceholderScenarioCatalog.backgroundAction(for: scenario)
        }
        if let identifier = configuration["accessibilityIdentifier"] as? String { accessibilityIdentifier = identifier }
    }

    /**
     * [EN] The configuration in a local ".json" or ".plist" file. [CN] 本地 ".json" 或 ".plist" 文件中的配置。
     */
    @nonobjc
    public convenience init(contentsOf url: URL, actions: [CYLPlaceholderAction: CYLPlaceholderActionHandler]?) throws {
        guard url.isFileURL else { throw CYLStackConfigurationError("The configuration URL must be a local file.") }
        let data = try Data(contentsOf: url)
        let object: Any = url.pathExtension.lowercased() == "json" ?
            try JSONSerialization.jsonObject(with: data, options: []) :
            try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        guard let configuration = object as? [String: Any] else {
            throw CYLStackConfigurationError("The configuration must be a dictionary.")
        }
        try self.init(configuration: configuration, actions: actions)
    }

    // MARK: - Creating from Objective-C

    /**
     * [EN] Objective-C: `-initWithComponents:actions:`, the actions an `NSDictionary` of actions to blocks. Swift
     *      cannot represent a dictionary of blocks in an Objective-C signature, so each block is converted here.
     * [CN] Objective-C：`-initWithComponents:actions:`，actions 是动作到 block 的 `NSDictionary`。Swift 无法在 Objective-C 签名中表示
     *      block 字典，因此在这里逐个转换 block。
     */
    @objc(initWithComponents:actions:)
    @available(swift, obsoleted: 1, message: "Use init(components:actions:)")
    public convenience init(objcComponents components: [CYLPlaceholderComponent], actions: NSDictionary?) {
        self.init(components: components, actions: CYLPlaceholderStackView.handlers(from: actions))
    }

    /**
     * [EN] Objective-C: `-initWithScenario:actions:`. [CN] Objective-C：`-initWithScenario:actions:`。
     */
    @objc(initWithScenario:actions:)
    @available(swift, obsoleted: 1, message: "Use init(scenario:actions:)")
    public convenience init(objcScenario scenario: CYLPlaceholderScenario, actions: NSDictionary?) {
        self.init(scenario: scenario, actions: CYLPlaceholderStackView.handlers(from: actions))
    }

    /**
     * [EN] Objective-C: `-initWithConfiguration:actions:error:`.
     * [CN] Objective-C：`-initWithConfiguration:actions:error:`。
     */
    @objc(initWithConfiguration:actions:error:)
    @available(swift, obsoleted: 1, message: "Use init(configuration:actions:)")
    public convenience init(objcConfiguration configuration: Any, actions: NSDictionary?) throws {
        // [EN] Any object, as the Objective-C initializer took: anything but a dictionary is a configuration error, not
        //      a crash in the Swift bridge. [CN] 与原 Objective-C 初始化方法一样接受任意对象：不是字典时返回配置错误，而不是在 Swift 桥接时崩溃。
        guard let dictionary = configuration as? [String: Any] else {
            throw CYLStackConfigurationError("The configuration must be a dictionary.")
        }
        try self.init(configuration: dictionary, actions: CYLPlaceholderStackView.handlers(from: actions))
    }

    /**
     * [EN] Objective-C: `-initWithContentsOfURL:actions:error:`.
     * [CN] Objective-C：`-initWithContentsOfURL:actions:error:`。
     */
    @objc(initWithContentsOfURL:actions:error:)
    @available(swift, obsoleted: 1, message: "Use init(contentsOf:actions:)")
    public convenience init(objcContentsOf url: URL, actions: NSDictionary?) throws {
        try self.init(contentsOf: url, actions: CYLPlaceholderStackView.handlers(from: actions))
    }

    // [EN] The blocks of an Objective-C actions dictionary, keyed by action (also used by CYLPlaceholderHUD).
    // [CN] Objective-C 动作字典中的 block，以动作为键（CYLPlaceholderHUD 也使用）。
    static func handlers(from actions: NSDictionary?) -> [CYLPlaceholderAction: CYLPlaceholderActionHandler]? {
        guard let actions = actions else { return nil }
        var handlers = [CYLPlaceholderAction: CYLPlaceholderActionHandler]()
        for (key, value) in actions {
            guard let action = key as? String else { continue }
            // [EN] The value is an Objective-C block: read it as one, then use it as a Swift closure.
            // [CN] 值是 Objective-C block：先按 block 读取，再作为 Swift 闭包使用。
            let block = unsafeBitCast(value as AnyObject, to: CYLPlaceholderActionBlock.self)
            handlers[CYLPlaceholderAction(rawValue: action)] = { placeholder, action in block(placeholder, action) }
        }
        return handlers
    }

    /**
     * [EN] Not available: use `init(components:actions:)`. [CN] 不可用：请使用 `init(components:actions:)`。
     */
    @available(*, unavailable)
    public override convenience init(frame: CGRect) {
        self.init(components: [], actions: nil)
    }

    /**
     * [EN] Not available: the view is made in code. [CN] 不可用：只在代码中创建。
     */
    @available(*, unavailable)
    public required convenience init?(coder: NSCoder) {
        self.init(components: [], actions: nil)
    }

    // MARK: - Components

    /**
     * [EN] The vertical stack holding the components: centered, sized by its components.
     * [CN] 容纳组件的竖直堆叠视图：居中，大小由组件决定。
     */
    @objc open var stackView: UIStackView { itemStack.stackView }

    /**
     * [EN] The reserved first component: the icon and title. [CN] 保留的第一个组件：图标和标题。
     */
    @objc open var placeholderView: CYLPlaceholderView { componentViewList[0] }

    /**
     * [EN] Every component, the reserved one first. [CN] 全部组件，保留组件在最前。
     */
    @objc open var componentViews: [CYLPlaceholderView] { componentViewList }

    /**
     * [EN] Plays every component's animation again from progress 0 (the examples' "Play all"), as each component's
     *      `restartAnimation()` does.
     * [CN] 让每个组件的动画从进度 0 重新播放（示例中的“全部播放”），与各组件的 `restartAnimation()` 相同。
     */
    @objc open func restartAnimation() {
        componentViewList.forEach { $0.restartAnimation() }
    }

    /**
     * [EN] The first icon of the components (the reserved component's image view when none shows one); the same as
     *      Android's `CYLPlaceholderStackView.imageView`.
     * [CN] 组件中的第一个图标（都没有图标时为保留组件的图片视图）；与 Android 的 `CYLPlaceholderStackView.imageView` 相同。
     */
    @objc open var imageView: UIImageView {
        for view in componentViewList where view.imageView.image != nil && !view.imageView.isHidden {
            return view.imageView
        }
        return placeholderView.imageView
    }

    /**
     * [EN] The first title that is not a hint, a button or a separator (the reserved component's label when there is
     *      none); the same as Android's `titleLabel`.
     * [CN] 第一个不是提示、按钮或分隔符的标题（没有时为保留组件的标签）；与 Android 的 `titleLabel` 相同。
     */
    @objc open var titleLabel: UILabel {
        for view in componentViewList where kind(of: view) == "item" && !(view.textLabel.text ?? "").isEmpty {
            return view.textLabel
        }
        return placeholderView.textLabel
    }

    /**
     * [EN] The label of the first hint component (`hintComponentWithText:`), or nil; the same as Android's `hintLabel`.
     * [CN] 第一个提示组件（`hintComponentWithText:`）的标签，没有则为 nil；与 Android 的 `hintLabel` 相同。
     */
    @objc open var hintLabel: UILabel? {
        componentViewList.first { kind(of: $0) == "hint" }?.textLabel
    }

    /**
     * [EN] The first button component (`buttonComponentWithTitle:style:action:`), or nil; `performTap` taps it. The
     *      same as Android's `button`.
     * [CN] 第一个按钮组件（`buttonComponentWithTitle:style:action:`），没有则为 nil；`performTap` 可点击它。与 Android 的 `button` 相同。
     */
    @objc open var button: CYLPlaceholderView? {
        componentViewList.first { kind(of: $0) == "button" }
    }

    /**
     * [EN] Appends a component under the last one and returns its view; nil, with a log, when its attributes are
     * invalid.
     * [CN] 在最后一个组件下追加组件并返回其视图；属性无效时返回 nil 并打印日志。
     */
    @objc(appendComponent:)
    @discardableResult
    open func append(_ component: CYLPlaceholderComponent) -> CYLPlaceholderView? {
        let view: CYLPlaceholderView
        do {
            view = try CYLPlaceholderView(itemAttributes: component.attributes, imageBundle: component.imageBundle)
        } catch {
            NSLog("CYLTableViewPlaceHolder: component not added: %@", error.localizedDescription)
            return nil
        }
        view.showsImageWhenAnimationEnds = component.showsImageWhenAnimationEnds
        append(view, action: component.action, spacingBefore: component.spacingBefore)
        let kinds = componentKinds ?? NSMapTable.weakToStrongObjects()
        componentKinds = kinds
        kinds.setObject(component.kind as NSString, forKey: view)
        return view
    }

    private func kind(of view: CYLPlaceholderView) -> String {
        (componentKinds?.object(forKey: view) as String?) ?? "item"
    }

    /**
     * [EN] Appends a view the app made itself; a tap on it performs `action` when that is not nil.
     * [CN] 追加应用自己创建的视图；`action` 不为 nil 时点击它会执行该动作。
     */
    @objc(appendComponentView:action:spacingBefore:)
    open func append(_ view: CYLPlaceholderView, action: CYLPlaceholderAction?, spacingBefore: CGFloat) {
        if componentViewList.contains(where: { $0 === view }) { return }
        view.reportsContentSize = true
        view.preferredMaxLayoutWidth = componentMaxWidth
        view.setContentCompressionResistancePriority(.required, for: .vertical)
        view.setContentHuggingPriority(.required, for: .vertical)
        itemStack.append(view, action: action?.rawValue, spacingBefore: spacingBefore)
        componentViewList.append(view)
        componentActions.append(action)
        if let action = action {
            // [EN] The component's own tap event performs the action; whether it runs, and whether the tap highlights,
            //      is the component's `tapInteractionEnabled` (`CYLPlaceholderItemInteractionEnabled`).
            // [CN] 由组件自己的点击事件执行动作；是否执行、点击是否高亮，取决于组件的 `tapInteractionEnabled`
            //      （`CYLPlaceholderItemInteractionEnabled`）。
            view.tapHandler = { [weak self] _ in
                self?.performAction(action)
            }
        }
        updateAccessibility(of: view)
    }

    // [EN] Decorative components (an icon or illustration with no title, label or tap event) are hidden from VoiceOver,
    //      so it reads only text and controls; every component speaks the language the core texts use.
    // [CN] 装饰性组件（没有标题、无障碍标签或点击事件的图标、插图）对 VoiceOver 隐藏，只朗读文字与控件；所有组件都使用核心文案的语言朗读。
    private func updateAccessibility(of view: CYLPlaceholderView) {
        if CYLPlaceholderLocalization.language != nil {
            view.accessibilityLanguage = CYLPlaceholderLocalization.effectiveLanguage
        }
        let speaks = !(view.textLabel.text ?? "").isEmpty && !view.textLabel.isHidden
        let labeled = !(view.accessibilityLabel ?? "").isEmpty || speaks
        let actsOnBackground = view === componentViewList.first && backgroundAction != nil
        if view.tapHandler == nil && !labeled && !actsOnBackground {
            view.isAccessibilityElement = false
            view.accessibilityElementsHidden = true
        }
    }

    /**
     * [EN] The first component whose tap performs `action`. [CN] 第一个点击会执行 `action` 的组件。
     */
    @objc(componentViewForAction:)
    open func componentView(for action: CYLPlaceholderAction) -> CYLPlaceholderView? {
        guard let index = componentActions.firstIndex(where: { $0 == action }) else { return nil }
        return componentViewList[index]
    }

    // MARK: - Actions

    /**
     * [EN] Sets or, with nil, removes the handler of an action. [CN] 设置动作的处理；传 nil 时移除。
     */
    @objc(setHandler:forAction:)
    open func setHandler(_ handler: CYLPlaceholderActionHandler?, for action: CYLPlaceholderAction) {
        handlers[action] = handler
    }

    /**
     * [EN] Runs the handler of `action`; NO when it has none. [CN] 执行 `action` 的处理；没有处理时返回 NO。
     */
    @objc(performAction:)
    @discardableResult
    open func performAction(_ action: CYLPlaceholderAction) -> Bool {
        guard let handler = handlers[action] else { return false }
        handler(self, action)
        return true
    }

    /**
     * [EN] The action of a tap anywhere outside a tappable component; nil turns that off. Set from the scenario.
     * [CN] 点击可点击组件以外任意位置时执行的动作；nil 表示关闭。由场景设置。
     */
    @objc open var backgroundAction: CYLPlaceholderAction? {
        get { storedBackgroundAction }
        // [EN] A computed property: a stored one's observers would not run when the initializers set it.
        // [CN] 计算属性：存储属性的观察者在初始化方法中赋值时不会执行。
        set {
            storedBackgroundAction = newValue
            applyBackgroundAction()
        }
    }

    private var storedBackgroundAction: CYLPlaceholderAction?

    private func applyBackgroundAction() {
        // [EN] The inner stack runs the background tap (passing through components whose own tap would not run) and
        //      keeps the reserved component a button; its handler performs this view's handler for the action.
        // [CN] 内部堆叠视图执行背景点击（穿过自己的点击不会执行的组件）并让保留组件保持按钮角色；其处理调用本视图对该动作的处理。
        itemStack.backgroundAction = backgroundAction?.rawValue
        if let action = backgroundAction {
            itemStack.setHandler({ [weak self] _, name in
                self?.performAction(CYLPlaceholderAction(rawValue: name))
            }, for: action.rawValue)
        }
        // [EN] VoiceOver users reach the background action through the reserved component.
        // [CN] VoiceOver 用户通过保留组件触发背景点击动作。
        guard let reserved = componentViewList.first, !reserved.isTapInteractive else { return }
        if let action = backgroundAction {
            reserved.isAccessibilityElement = true
            reserved.accessibilityElementsHidden = false
            reserved.accessibilityTraits.insert(.button)
            // [EN] An icon-only reserved component is named after the action. [CN] 只有图标的保留组件以动作名称命名。
            if (reserved.accessibilityLabel ?? "").isEmpty {
                reserved.accessibilityLabel = CYLPlaceholderScenarioCatalog.localizedTitle(for: action)
            }
        } else {
            reserved.accessibilityTraits.remove(.button)
            updateAccessibility(of: reserved)
        }
    }

    open override func accessibilityActivate() -> Bool {
        guard let action = backgroundAction else { return false }
        return performAction(action)
    }

    // MARK: - Layout

    private var componentMaxWidth: CGFloat {
        let width = bounds.width
        return width > 0 ? max(0, width - 2 * placeholderStackMargin) : 0
    }

    open override func layoutSubviews() {
        let maxWidth = componentMaxWidth
        for view in componentViewList {
            view.preferredMaxLayoutWidth = maxWidth
        }
        super.layoutSubviews()
    }
}

/**
 * [EN] The scroll view of CYLPlaceholderStackView. Its content is the item stack: the items are centered in the part
 *      of the view that the bars of the host (its safe area) leave clear, and they scroll only when they are taller than
 *      that part. A downward drag at the top belongs to the host (pull to refresh). A drag that starts on a button
 *      scrolls the stack.
 * [CN] CYLPlaceholderStackView 的滚动视图。内容是条目堆叠：条目在宿主的栏（安全区）未遮住的部分中央，只有条目比该部分高时才滚动。
 *      在顶部向下拖动属于宿主（下拉刷新）。从按钮开始的拖动会滚动堆叠。
 */
private final class CYLPlaceholderStackScrollView: UIScrollView {

    // [EN] The item stack, whose height is the content's height. Weak: the view hierarchy owns it.
    // [CN] 条目堆叠，其高度即内容高度。弱引用：由视图层级持有。
    private weak var items: UIView?
    // [EN] Required: the content is at least as tall as the clear part. Its constant is minus the covered top and bottom.
    // [CN] 必需：内容至少与清晰部分等高。常量为被遮住的顶部与底部之和的负值。
    private var minimumHeight: NSLayoutConstraint?
    // [EN] Low priority: the content follows the clear part when the items are shorter. A host with no other height
    //      constraint then takes the height of the items (the fitting height). [CN] 低优先级：条目较短时内容跟随清晰部分。
    //      没有其他高度约束的宿主因此得到条目的高度（适应高度）。
    private var fillHeight: NSLayoutConstraint?
    // [EN] The width the items were last laid out at; their height depends on it. [CN] 条目上次布局时的宽度；条目高度依赖它。
    private var laidOutWidth: CGFloat = -1

    /**
     * [EN] Makes `items` the content: as wide as this view, and at least as tall as its clear part.
     * [CN] 把 `items` 设为内容：与本视图等宽，且至少与本视图的清晰部分等高。
     */
    func setContent(_ items: UIView) {
        contentInsetAdjustmentBehavior = .never
        self.items = items
        items.translatesAutoresizingMaskIntoConstraints = false
        addSubview(items)
        // [EN] Hugging below the fill priority: the height may grow past the items' size when this view is taller.
        // [CN] 贴合优先级低于填充优先级：本视图较高时，高度可以超过条目的尺寸。
        items.setContentHuggingPriority(UILayoutPriority(rawValue: 249), for: .vertical)
        let contentGuide = contentLayoutGuide, frameGuide = frameLayoutGuide
        let minimum = items.heightAnchor.constraint(greaterThanOrEqualTo: frameGuide.heightAnchor)
        let fill = items.heightAnchor.constraint(equalTo: frameGuide.heightAnchor)
        fill.priority = .defaultLow
        minimumHeight = minimum
        fillHeight = fill
        NSLayoutConstraint.activate([
            items.leadingAnchor.constraint(equalTo: contentGuide.leadingAnchor),
            items.trailingAnchor.constraint(equalTo: contentGuide.trailingAnchor),
            items.topAnchor.constraint(equalTo: contentGuide.topAnchor),
            items.bottomAnchor.constraint(equalTo: contentGuide.bottomAnchor),
            items.widthAnchor.constraint(equalTo: frameGuide.widthAnchor),
            minimum,
            fill
        ])
    }

    // [EN] The top and bottom of this view that the host's bars cover, in this view's coordinates. The host is the scroll view
    //      that directly holds the placeholder (a table or collection view). It is measured with the host at rest, so the
    //      host's scroll position changes nothing: a placeholder pinned to the host's visible area (the automatic path)
    //      moves with the bars, and one framed in the host's content (the reload path) keeps its frame and is covered where
    //      the bars reach it at rest. Outside such a host, see `plainCoveredInsets`.
    // [CN] 本视图顶部与底部被宿主的栏遮住的部分（以本视图坐标表示）。宿主是直接容纳占位图的滚动视图（表格或集合视图）。
    //      在静止位置测量，因此宿主的滚动位置不改变任何值：钉在宿主可见区域的占位图（自动路径）随栏移动；放在宿主内容中的占位图
    //      （刷新路径）保持其 frame，并在静止时栏所及的部分被遮住。在这样的宿主之外见 `plainCoveredInsets`。
    private var coveredInsets: UIEdgeInsets {
        guard let placeholder = superview else { return .zero }
        guard let host = placeholder.superview as? UIScrollView else { return plainCoveredInsets }
        // [EN] The host at rest: its top is minus its adjusted inset, whatever its scroll position.
        // [CN] 静止位置的宿主：顶部为负的调整后内缩量，与其滚动位置无关。
        let rest = -host.adjustedContentInset.top
        let visible = CGRect(x: host.bounds.minX, y: rest, width: host.bounds.width, height: host.bounds.height)
        let clear = visible.inset(by: host.safeAreaInsets)
        // [EN] A placeholder pinned to the visible area is where the host shows it; any other keeps its frame.
        // [CN] 钉在可见区域的占位图位于宿主显示它的位置；其他占位图保持其 frame。
        let pinned = !placeholder.translatesAutoresizingMaskIntoConstraints
        let frame = pinned ? visible : placeholder.frame
        return UIEdgeInsets(top: max(0, clear.minY - frame.minY), left: 0,
                            bottom: max(0, frame.maxY - clear.maxY), right: 0)
    }

    // [EN] Outside a direct host, the bars are the safe area, and they cover the items only when the items, centered in the
    //      whole view, would reach them. A short stack therefore stays centered in the whole view, as on master.
    // [CN] 在直接宿主之外，栏即安全区；只有条目在整个视图中居中、会碰到栏时，栏才遮住它们。因此较短的堆叠仍在整个视图中居中，与 master 相同。
    private var plainCoveredInsets: UIEdgeInsets {
        let safe = safeAreaInsets
        let itemsHeight = items?.intrinsicContentSize.height ?? 0
        let gap = (bounds.height - itemsHeight) / 2
        guard gap < max(safe.top, safe.bottom) else { return .zero }
        return UIEdgeInsets(top: safe.top, left: 0, bottom: safe.bottom, right: 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.width != laidOutWidth {
            laidOutWidth = bounds.width
            // [EN] The items' height depends on their width, and Auto Layout does not learn of a width change from
            //      them, so the cached height is dropped. [CN] 条目的高度取决于宽度，而 Auto Layout 不会因宽度变化而从条目得知，
            //      因此丢弃缓存的高度。
            items?.invalidateIntrinsicContentSize()
            setNeedsLayout()
        }
        updateScrolling()
    }

    override var contentSize: CGSize {
        didSet { updateScrolling() }
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    /**
     * [EN] Sets the insets for the bars, the height constants, whether the content scrolls, and keeps the offset between
     *      the top (below the bars) and the end of the content. A real change of the insets keeps the distance from the top.
     * [CN] 设置栏的内缩、高度常量、内容是否可以滚动，并把偏移保持在顶部（栏之下）与内容末端之间。内缩量真正改变时，保持离顶部的距离。
     */
    private func updateScrolling() {
        let covered = coveredInsets
        // [EN] Under half a point is rounding, not a change: the offset must not move for it.
        // [CN] 不到半个点是舍入，不是改变：偏移不得因此移动。
        if abs(contentInset.top - covered.top) >= 0.5 || abs(contentInset.bottom - covered.bottom) >= 0.5 {
            let fromTop = max(0, contentOffset.y + contentInset.top)
            contentInset = UIEdgeInsets(top: covered.top, left: 0, bottom: covered.bottom, right: 0)
            // [EN] The first item starts below the bars; a scrolled stack keeps its distance from the top.
            // [CN] 第一个条目从栏之下开始；已滚动的堆叠保持离顶部的距离。
            contentOffset = CGPoint(x: 0, y: fromTop - contentInset.top)
        }
        // [EN] The applied insets, not the measured ones, so that the constants and the offset range agree with them.
        // [CN] 采用实际应用的内缩量（而非测得的值），使常量与偏移范围与之一致。
        let applied = contentInset
        let constant = -(applied.top + applied.bottom)
        if minimumHeight?.constant != constant { minimumHeight?.constant = constant }
        if fillHeight?.constant != constant { fillHeight?.constant = constant }
        let clearHeight = bounds.height - applied.top - applied.bottom
        isScrollEnabled = contentSize.height > clearHeight + 0.5
        let top = -applied.top
        let bottom = max(top, contentSize.height - clearHeight - applied.top)
        let y = min(max(contentOffset.y, top), bottom)
        // [EN] While the user drags or decelerates, an overshoot past an end is a bounce: it is clamped only at rest.
        // [CN] 用户拖动或减速时，越过两端的超出是回弹：只在静止时钳制。
        if y != contentOffset.y && !isDragging && !isDecelerating { contentOffset = CGPoint(x: 0, y: y) }
    }

    // [EN] At the top, a downward drag belongs to the host (pull to refresh): this pan fails, and the host's pan gets
    //      it. [CN] 在顶部向下拖动属于宿主（下拉刷新）：本视图的拖动失败，由宿主的拖动接管。
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer === panGestureRecognizer,
           contentOffset.y <= -adjustedContentInset.top,
           panGestureRecognizer.velocity(in: self).y > 0 {
            return false
        }
        return super.gestureRecognizerShouldBegin(gestureRecognizer)
    }

    // [EN] A drag that starts on a button scrolls the stack, and the button gives up its touch. Its tap is unchanged.
    // [CN] 从按钮开始的拖动会滚动堆叠，按钮放弃该触摸。按钮的点击不变。
    override func touchesShouldCancel(in view: UIView) -> Bool {
        true
    }
}
