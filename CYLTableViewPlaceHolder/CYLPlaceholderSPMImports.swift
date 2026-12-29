// SwiftPM only: the Objective-C declarations and the animated item views come from modules of their own.
#if SWIFT_PACKAGE
@_exported import CYLTableViewPlaceHolderObjC
@_exported import CYLAnimatedItemViews
#endif

#if SWIFT_PACKAGE
// CYLRefreshMaterialHeader.h cannot sit in the C target (it imports headers that need the generated Swift header), so
// its enum is declared here, with the same raw values (the CocoaPods build uses the Objective-C declaration).
/**
 * [EN] The Material spinner's size (Android MaterialProgressDrawable's `DEFAULT` and `LARGE`).
 * [CN] Material 加载圈的尺寸（对应 Android MaterialProgressDrawable 的 `DEFAULT` 与 `LARGE`）。
 */
@objc public enum CYLRefreshMaterialSize: Int {
    /**
     * [EN] A 40-point circle (default).
     * [CN] 40 点的圆（默认）。
     */
    case `default` = 0
    /**
     * [EN] A 56-point circle.
     * [CN] 56 点的圆。
     */
    case large = 1
}
#endif

#if SWIFT_PACKAGE
import UIKit

// Block typedefs of the Objective-C headers that mention Swift classes: a C target cannot see those classes, so SwiftPM
// declares the typealiases here (the CocoaPods build takes them from the headers).
/**
 * [EN] Runs on the main thread when a component's action is performed.
 * [CN] 组件的操作被执行时在主线程运行。
 */
public typealias CYLPlaceholderActionHandler = (CYLPlaceholderStackView, CYLPlaceholderAction) -> Void
/**
 * [EN] A refreshing callback that receives the control (the CYLRefresh styles' `RefreshBlock`).
 * [CN] 带控件参数的刷新回调（对应 CYLRefresh styles 的 `RefreshBlock`）。
 */
public typealias CYLRefreshComponentHandler = (CYLRefreshComponent) -> Void
/**
 * [EN] Runs on the main thread when the bar is tapped.
 * [CN] 状态条被点击时在主线程执行。
 */
public typealias CYLPlaceholderStatusViewTapHandler = (CYLPlaceholderStatusView) -> Void

/**
 * [EN] The icon animation requirements of a refresh control (CYLRefreshIconView.h declares them for the CocoaPods
 *      build; the protocol mentions the Swift class `CYLRefreshIconView`, so SwiftPM declares it in Swift).
 * [CN] 刷新控件对图标动画的要求（CocoaPods 构建由 CYLRefreshIconView.h 声明；协议提到 Swift 类 `CYLRefreshIconView`，所以 SwiftPM 在 Swift 中声明）。
 */
@objc public protocol CYLRefreshIconAnimating: NSObjectProtocol {
    var iconView: CYLRefreshIconView { get }
    var usesIconView: Bool { get }
    @objc(setIconAnimationAttributes:forState:) @discardableResult
    func setIconAnimation(attributes: [String: Any]?, for state: CYLRefreshState) -> Self
    @objc(setIconAnimationFilePath:size:forState:) @discardableResult
    func setIconAnimation(filePath: String, size: CGSize, for state: CYLRefreshState) -> Self
    @objc(setBundledIconAnimation:size:forState:) @discardableResult
    func setIconAnimation(bundled fileName: String, size: CGSize, for state: CYLRefreshState) -> Self
    static var bundledIconAnimationFileNames: [String] { get }
}

// The three C functions of CYLPlaceholderLocalizationSupport.m, which calls a Swift class and so cannot be part of the
// C target.
private let cylSPMPlaceholderBundle: Bundle? = {
    guard let url = Bundle.module.url(forResource: "CYLTableViewPlaceHolder", withExtension: "bundle") else {
        NSLog("CYLTableViewPlaceHolder: placeholder resource bundle not found.")
        return nil
    }
    return Bundle(url: url)
}()

/**
 * [EN] The core resource bundle, CYLTableViewPlaceHolder.bundle (placeholder icons and animations, the refresh arrows,
 * the core strings); nil, with a log, when the app does not ship it.
 * [CN] 核心资源 bundle CYLTableViewPlaceHolder.bundle（占位图标与动画、刷新箭头、核心字符串）；应用没有携带时为 nil，并打印日志。
 */
@_cdecl("CYLPlaceholderResourceBundle")
public func cylSPMResourceBundle() -> Bundle? { cylSPMPlaceholderBundle }

/**
 * [EN] The URL of a file inside the core resource bundle; nil for an empty, absolute or `..` path, or when the file
 * does not exist.
 * [CN] 核心资源 bundle 内文件的 URL；路径为空、为绝对路径或含 `..`，或文件不存在时为 nil。
 */
@_cdecl("CYLPlaceholderResourceURLForPath")
public func cylSPMResourceURL(_ path: String) -> URL? {
    guard !path.isEmpty, !path.hasPrefix("/"), !(path as NSString).pathComponents.contains(".."),
          let bundle = cylSPMPlaceholderBundle else { return nil }
    let url = bundle.bundleURL.appendingPathComponent(path)
    return FileManager.default.fileExists(atPath: url.path) ? url : nil
}

/**
 * [EN] The function the core lookup macro expands to; Swift, which cannot call function-like macros, calls it.
 * [CN] 核心查找宏展开成的函数；Swift 不能调用函数式宏，所以调用它。
 */
@_cdecl("CYLPlaceholderLocalizedStringForKey")
public func cylSPMLocalizedString(_ key: String, _ fallback: String?) -> String {
    CYLPlaceholderLocalization.localizedString(forKey: key, fallback: fallback)
}
#endif

#if SWIFT_PACKAGE
// CYLPlaceholderNetworkMonitor.h attaches the notification name to the Swift class with NS_SWIFT_NAME; a C target
// cannot extend a Swift class, so SwiftPM does it here. The same for CYLPlaceholderLocalization.
extension CYLPlaceholderNetworkMonitor {
    /**
     * [EN] Posted on the main queue when `networkStatus` changes; `object` is the monitor.
     * [CN] 网络状态变化时在主队列发送；`object` 是监视器。
     */
    public static let statusDidChangeNotification = Notification.Name("CYLPlaceholderNetworkStatusDidChangeNotification")
}
extension CYLPlaceholderLocalization {
    /**
     * [EN] Posted on the main thread after `CYLPlaceholderLocalization.language` changes.
     * [CN] `CYLPlaceholderLocalization.language` 变化后在主线程发送。
     */
    public static let languageDidChangeNotification = Notification.Name("CYLPlaceholderLocalizationLanguageDidChangeNotification")
}
#endif
