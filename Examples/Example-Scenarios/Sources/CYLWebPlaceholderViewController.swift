//
//  CYLWebPlaceholderViewController.swift
//  Example-Scenarios
//
//  The web version of the placeholder view in a WKWebView: the page of CrossPlatform/web-cylplaceholder/example, which
//  loads ../src/cyl_placeholder.js. Both folders are folder references of the project, not copies. The page's texts and
//  icon are the core's own, in the language the core uses.
//

import UIKit
import WebKit
import CYLTableViewPlaceHolder

final class CYLWebPlaceholderViewController: UIViewController {

    init() {
        super.init(nibName: nil, bundle: nil)
        title = "cyl-placeholder"
        hidesBottomBarWhenPushed = true
        navigationItem.largeTitleDisplayMode = .never
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let configuration = WKWebViewConfiguration()
        configuration.userContentController.addUserScript(
            WKUserScript(source: "window.cylDemo = \(Self.demoValues());", injectionTime: .atDocumentStart,
                         forMainFrameOnly: true))
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.accessibilityIdentifier = "webPlaceholder"
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let root = Bundle.main.bundleURL
        webView.loadFileURL(root.appendingPathComponent("example/index.html"), allowingReadAccessTo: root)
    }

    /// The `window.cylDemo` object of the page, as JSON.
    private static func demoValues() -> String {
        func core(_ key: String, _ fallback: String) -> String {
            CYLPlaceholderLocalization.localizedString(forKey: key, fallback: fallback)
        }
        var values = [
            "lang": CYLPlaceholderLocalization.effectiveLanguage,
            "heading": core("CYLPlaceholderScenarioRetryWithHintTitle", "Your network isn't working well"),
            "hint": core("CYLPlaceholderScenarioRetryWithHintHint", "Check whether your phone is online"),
            "retry": core("CYLPlaceholderActionRetryTitle", "Retry"),
            "loading": core("CYLPlaceholderLoadingText", "Loading"),
            "clear": CYLScenarioLocalizedString(.actionClear)
        ]
        if let url = CYLPlaceholderResourceURLForPath("CYLPlaceholderCloudOff@2x.png"),
           let data = try? Data(contentsOf: url) {
            values["image"] = "data:image/png;base64," + data.base64EncodedString()
        }
        let json = (try? JSONSerialization.data(withJSONObject: values)) ?? Data("{}".utf8)
        return String(bytes: json, encoding: .utf8) ?? "{}"
    }
}

extension CYLWebPlaceholderViewController: WKNavigationDelegate {
    /// Only the bundled page: it needs no other address.
    func webView(_: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        let url = navigationAction.request.url?.standardizedFileURL
        let page = Bundle.main.bundleURL.appendingPathComponent("example/index.html").standardizedFileURL
        decisionHandler(url == page ? .allow : .cancel)
    }
}
