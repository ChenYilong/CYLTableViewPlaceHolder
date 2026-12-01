// SwiftPM only: the Objective-C declarations and the animated item views come from modules of their own.
#if SWIFT_PACKAGE
@_exported import CYLTableViewPlaceHolderObjC
@_exported import CYLAnimatedItemViews
#endif

#if SWIFT_PACKAGE
// CYLRefreshMaterialHeader.h cannot sit in the C target (it imports headers that need the generated Swift header), so its enum is
// declared here, with the same raw values (the CocoaPods build uses the Objective-C declaration).
@objc public enum CYLRefreshMaterialSize: Int {
    case `default` = 0
    case large = 1
}
#endif

#if SWIFT_PACKAGE
import UIKit

// Block typedefs of the Objective-C headers that mention Swift classes: a C target cannot see those classes, so SwiftPM declares
// the typealiases here (the CocoaPods build takes them from the headers).
public typealias CYLPlaceholderActionHandler = (CYLPlaceholderStackView, CYLPlaceholderAction) -> Void
public typealias CYLRefreshComponentHandler = (CYLRefreshComponent) -> Void
public typealias CYLPlaceholderStatusViewTapHandler = (CYLPlaceholderStatusView) -> Void

/// The icon animation requirements of a refresh control (CYLRefreshIconView.h declares them for the CocoaPods build; the protocol
/// mentions the Swift class `CYLRefreshIconView`, so SwiftPM declares it in Swift).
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

// The three C functions of CYLPlaceholderLocalizationSupport.m, which calls a Swift class and so cannot be part of the C target.
private let cylSPMPlaceholderBundle: Bundle? = {
    guard let url = Bundle.module.url(forResource: "CYLTableViewPlaceHolder", withExtension: "bundle") else {
        NSLog("CYLTableViewPlaceHolder: placeholder resource bundle not found.")
        return nil
    }
    return Bundle(url: url)
}()

@_cdecl("CYLPlaceholderResourceBundle")
public func cylSPMResourceBundle() -> Bundle? { cylSPMPlaceholderBundle }

@_cdecl("CYLPlaceholderResourceURLForPath")
public func cylSPMResourceURL(_ path: String) -> URL? {
    guard !path.isEmpty, !path.hasPrefix("/"), !(path as NSString).pathComponents.contains(".."),
          let bundle = cylSPMPlaceholderBundle else { return nil }
    let url = bundle.bundleURL.appendingPathComponent(path)
    return FileManager.default.fileExists(atPath: url.path) ? url : nil
}

@_cdecl("CYLPlaceholderLocalizedStringForKey")
public func cylSPMLocalizedString(_ key: String, _ fallback: String?) -> String {
    CYLPlaceholderLocalization.localizedString(forKey: key, fallback: fallback)
}
#endif

#if SWIFT_PACKAGE
// CYLPlaceholderNetworkMonitor.h attaches the notification name to the Swift class with NS_SWIFT_NAME; a C target cannot extend a
// Swift class, so SwiftPM does it here. The same for CYLPlaceholderLocalization.
extension CYLPlaceholderNetworkMonitor {
    public static let statusDidChangeNotification = Notification.Name("CYLPlaceholderNetworkStatusDidChangeNotification")
}
extension CYLPlaceholderLocalization {
    public static let languageDidChangeNotification = Notification.Name("CYLPlaceholderLocalizationLanguageDidChangeNotification")
}
#endif
