//
//  CYLRefreshStylesDemoViewController.swift
//  Example-Scenarios
//
//  The demo of the CYLRefresh styles (third-party refresh code, MIT, see LICENSE.refresh-third-party.txt; by
//  SCWANG), transcribed to Swift on this project's API: DemoViewController's list became the "CYLRefresh
//  styles" section of the Refresh tab, UIDemoHeaderController / UIDemoFooterController and the per-style controllers
//  became this page (one page, a method per style), and UIDeliveryController is the plain list of `styleDelivery`.
//  Only data, style parameters and taps live here; every header and footer comes from the core (CYLRefresh).
//
//  Differences from the original, each for a reason:
//  - "Classics" uses CYLRefreshNormalHeader / CYLRefreshBackNormalFooter, this project's classic controls (the
//    CYLRefresh styles API table maps UIRefreshClassicsHeader / Footer to them).
//  - The theme changes the navigation bar through UINavigationBarAppearance (barTintColor no longer colors the bar
//    on iOS 15 and later), and restores the appearance when the page goes away.
//  - Texts come from CYLScenarioExample.bundle in seven languages; style names are proper nouns and stay as they are.
//

import UIKit
import CYLTableViewPlaceHolder

final class CYLRefreshStylesDemoViewController: UITableViewController, CYLRefreshExampleRunning {

    var method = ""

    /// A row: its text, its detail text and what a tap does.
    private struct Row {
        let title: String
        var detail: String?
        var action: (() -> Void)?
    }

    private var sections: [(title: String?, rows: [Row])] = []
    private var header: CYLRefreshComponent?
    private var footer: CYLRefreshFooter?
    /// The control's own colors, restored by "Default theme".
    private var defaultAccent: UIColor?
    private var defaultPrimary: UIColor?
    private var savedAppearance: (standard: UINavigationBarAppearance, scrollEdge: UINavigationBarAppearance?,
                                  tint: UIColor?)?

    init() {
        super.init(style: .grouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.accessibilityIdentifier = "styleRefreshDemo"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "item")
        if method == "styleDelivery" {
            // UIDeliveryController: the header over a plain list of 20 rows, refreshing once on open.
            sections = [(nil, (1...20).map { Row(title: String(format: CYLScenarioLocalizedString(.refreshStyleTestDataRow), $0)) })]
            // The styles' way 1: create, attach and bind in one call.
            let delivery = CYLRefreshDeliveryHeader.attach(to: tableView, target: self, action: #selector(onRefresh))
            header = delivery
            delivery.beginRefreshing()
            return
        }
        sections = [(nil, themeRows()), (CYLScenarioLocalizedString(.refreshStyleTestData), testRows(count: 8))]
        if let loadMore = makeFooter() {
            loadMore.attach(to: tableView)
            loadMore.addTarget(self, action: #selector(onLoadMore))
            footer = loadMore
            defaultAccent = loadMore.colorAccent
            defaultPrimary = loadMore.colorPrimary
            return
        }
        // The styles' way 3: create first, then attach and bind.
        let control = makeHeader()
        control.attach(to: tableView)
        control.addTarget(self, action: #selector(onRefresh))
        header = control
        defaultAccent = control.colorAccent
        defaultPrimary = control.colorPrimary
        control.beginRefreshing()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let bar = navigationController?.navigationBar else { return }
        savedAppearance = (bar.standardAppearance.copy(), bar.scrollEdgeAppearance?.copy(), bar.tintColor)
        // UIFlyController and UIWaveSwipeController open in the style's own blue.
        if method == "styleFly" {
            applyTheme(primary: UIColor(red: 0.2, green: 0.6, blue: 1, alpha: 1), accent: .white)
        } else if method == "styleWaveSwipe" {
            defaultPrimary = .clear
            applyTheme(primary: .systemBlue, accent: .white)
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard let bar = navigationController?.navigationBar, let saved = savedAppearance else { return }
        bar.standardAppearance = saved.standard
        bar.scrollEdgeAppearance = saved.scrollEdge
        bar.tintColor = saved.tint
    }

    // MARK: - Data and styles

    /// The header of each style (the styles' per-style controllers).
    private func makeHeader() -> CYLRefreshHeader {
        switch method {
        case "styleDropBox": return CYLRefreshDropBoxHeader()
        case "stylePhoenix": return CYLRefreshPhoenixHeader()
        case "styleTaurus": return CYLRefreshTaurusHeader()
        case "styleBezierRadar": return CYLRefreshBezierRadarHeader()
        case "styleBezierCircle": return CYLRefreshBezierCircleHeader()
        case "styleStoreHouse": return CYLRefreshStoreHouseHeader()
        case "styleWaveSwipe": return CYLRefreshWaveSwipeHeader()
        case "styleOriginal": return CYLRefreshOriginalHeader()
        case "styleMaterial": return CYLRefreshMaterialHeader()
        case "styleGameHitBlock": return CYLRefreshGameHitBlockHeader()
        case "styleGameBattleCity": return CYLRefreshGameBattleCityHeader()
        case "styleFly": return CYLRefreshFlyHeader()
        case _ where method.hasPrefix("styleRive"):
            return riveStyle().flatMap { CYLRefreshRiveHeader(style: $0) } ?? CYLRefreshNormalHeader()
        case _ where method.hasPrefix("styleSvga"):
            return svgaScenePath().flatMap { CYLRefreshSVGASceneHeader(path: $0) } ?? CYLRefreshNormalHeader()
        default: return CYLRefreshNormalHeader()
        }
    }

    /// The footer pages: the classic footer, and flutter_easy_refresh's drawn footers.
    private func makeFooter() -> CYLRefreshFooter? {
        switch method {
        case "styleClassicsFooter": return CYLRefreshBackNormalFooter()
        case "styleBezierRadarFooter": return CYLRefreshBezierRadarFooter()
        case "styleMaterialFooter": return CYLRefreshMaterialFooter()
        case "styleDeliveryFooter": return CYLRefreshDeliveryFooter()
        case "stylePhoenixFooter": return CYLRefreshPhoenixFooter()
        case "styleTaurusFooter": return CYLRefreshTaurusFooter()
        case "styleSvgaSpaceFooter":
            guard let path = svgaScenePath(), let scene = CYLRefreshSVGASceneHeader(path: path) else { return nil }
            return CYLRefreshDrawnFooter(style: scene)
        case "styleRiveSpaceFooter":
            guard let style = riveStyle(), let rive = CYLRefreshRiveHeader(style: style) else { return nil }
            return CYLRefreshDrawnFooter(style: rive)
        default: return nil
        }
    }

    /// flutter_easy_refresh's Rive style packages: the file in this example's bundle and the names each package's
    /// indicator drives (packages/easy_refresh_*/lib/src/*_indicator.dart at dcdbb81).
    /// The SVGA twin of a Rive scene: the same subject, drawn by scripts/make_svga_scenes.py.
    private func svgaScenePath() -> String? {
        let file: String
        switch method {
        case "styleSvgaBow": file = "Bow"
        case "styleSvgaBubbles": file = "Bubbles"
        case "styleSvgaHalloween": file = "Halloween"
        case "styleSvgaSkating": file = "Skating"
        case "styleSvgaSpace", "styleSvgaSpaceFooter": file = "Space"
        case "styleSvgaSquats": file = "Squats"
        default: return nil
        }
        return CYLScenarioExampleResourceURL("Animations/CYLScenarioExampleRefresh\(file).svga")?.path
    }

    private func riveStyle() -> CYLRefreshRiveStyle? {
        let file: String
        switch method {
        case "styleRiveBow": file = "Bow"
        case "styleRiveBubbles": file = "Bubbles"
        case "styleRiveHalloween": file = "Halloween"
        case "styleRiveSkating": file = "Skating"
        case "styleRiveSpace", "styleRiveSpaceFooter": file = "Space"
        case "styleRiveSquats": file = "Squats"
        default: return nil
        }
        guard let url = CYLScenarioExampleResourceURL("Animations/CYLScenarioExampleRefresh\(file).riv") else { return nil }
        let style = CYLRefreshRiveStyle(fileURL: url)
        switch file {
        case "Bow":
            style.stateMachineName = "numberSimulation"
            style.triggerOffset = 200
            style.fitsWidth = true
            style.pullInput = "pull"
            style.pullInputMinimum = 10
            // [EN] What Bow draws of the header at a pull input (measured, docs/Refresh-Library-Parity.md); the rest is
            // black.
            // [CN] Bow 在各下拉输入下画出的刷新头比例（实测），其余为黑色。
            style.drawnTable = [[30, 0], [31.8, 0.14], [35.9, 0.43], [39.8, 0.66], [43.6, 0.82], [47.3, 0.94], [50, 1]]
            style.releaseTrigger = "advance"
            style.finishTrigger = "advance"
            style.restartTrigger = "restart"
        case "Bubbles":
            style.stateMachineName = "Motion"
            style.pullInput = "numDrag"
            style.pullInputStart = 4.0 / 7.0
            style.pullInputMaximum = 99
            style.pullInputRefreshingValue = 100
            style.loadingNumber = "numLoad"
        case "Halloween":
            style.triggerOffset = 200
            style.pullAnimation = "Pull"
            style.triggerAnimation = "Trigger"
            style.loadingAnimation = "Loading"
        case "Skating":
            style.stateMachineName = "Reload"
            style.minimumHeight = 140
            style.pullInput = "pullAmount"
            style.releaseTrigger = "pullRelease"
            style.finishTrigger = "loadFinished"
        case "Space":
            style.stateMachineName = "Reload"
            style.pullInput = "Pull Amount"
            style.loadingBoolean = "Start"
        default:
            style.triggerOffset = 190
            style.fitsWidth = true
            style.idleAnimation = "Idle"
            style.loadingAnimation = "Demo"
        }
        return style
    }

    private func themeRows() -> [Row] {
        let restore = CYLScenarioLocalizedString(.refreshStyleTapToRestore)
        let change = CYLScenarioLocalizedString(.refreshStyleTapToSwitch)
        return [
            Row(title: CYLScenarioLocalizedString(.refreshStyleThemeDefault), detail: restore) { [weak self] in
                guard let self = self else { return }
                self.applyTheme(primary: self.defaultPrimary, accent: self.defaultAccent)
            },
            Row(title: CYLScenarioLocalizedString(.refreshStyleThemeOrange), detail: change) { [weak self] in
                self?.applyTheme(primary: .systemOrange, accent: .white)
            },
            Row(title: CYLScenarioLocalizedString(.refreshStyleThemeRed), detail: change) { [weak self] in
                self?.applyTheme(primary: .systemRed, accent: .white)
            },
            Row(title: CYLScenarioLocalizedString(.refreshStyleThemeGreen), detail: change) { [weak self] in
                self?.applyTheme(primary: .systemGreen, accent: .white)
            },
            Row(title: CYLScenarioLocalizedString(.refreshStyleThemeBlue), detail: change) { [weak self] in
                self?.applyTheme(primary: .systemBlue, accent: .white)
            }
        ]
    }

    private func testRows(count: Int) -> [Row] {
        (1...count).map { Row(title: String(format: CYLScenarioLocalizedString(.refreshStyleTestDataRow), $0)) }
    }

    /// UIDemoHeaderController.changeTheme: colors the control and the navigation bar, and refreshes once.
    private func applyTheme(primary: UIColor?, accent: UIColor?) {
        let control: CYLRefreshComponent? = header ?? footer
        control?.colorAccent = accent
        control?.colorPrimary = primary
        if header != nil { header?.beginRefreshing() }
        guard let bar = navigationController?.navigationBar, let saved = savedAppearance else { return }
        let isDefault = primary == defaultPrimary && accent == defaultAccent
        if isDefault || primary == nil || primary == .clear {
            bar.standardAppearance = saved.standard
            bar.scrollEdgeAppearance = saved.scrollEdge
            bar.tintColor = saved.tint
            return
        }
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = primary
        appearance.shadowColor = .clear
        if let accent = accent {
            appearance.titleTextAttributes = [.foregroundColor: accent]
        }
        bar.standardAppearance = appearance
        bar.scrollEdgeAppearance = appearance
        bar.tintColor = accent
    }

    // MARK: - Taps

    /// UIDemoHeaderController.onRefresh: ends 2.5 seconds later.
    @objc private func onRefresh() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            self?.header?.endRefreshing()
        }
    }

    /// UIDemoFooterController.onLoadMore: doubles the test rows, then reports no more data past 16 rows.
    @objc private func onLoadMore() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            guard let self = self, let last = self.sections.indices.last else { return }
            self.sections[last].rows = self.testRows(count: self.sections[last].rows.count * 2)
            self.tableView.reloadData()
            if self.sections[last].rows.count <= 16 {
                self.footer?.endRefreshing()
            } else {
                self.footer?.endRefreshingWithNoMoreData()
            }
        }
    }

    // MARK: - Table

    override func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].rows.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "item", for: indexPath)
        let row = sections[indexPath.section].rows[indexPath.row]
        var content = UIListContentConfiguration.valueCell()
        content.text = row.title
        content.secondaryText = row.detail
        cell.contentConfiguration = content
        cell.accessibilityTraits = row.action == nil ? .staticText : .button
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        sections[indexPath.section].rows[indexPath.row].action?()
    }
}
