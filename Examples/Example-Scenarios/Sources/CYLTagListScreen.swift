//
//  CYLTagListScreen.swift
//  Example-Scenarios
//
//  A sectioned index screen drawn with CollectionViewClassifyMenu's tag list (`CYLTagListView`) instead of a grouped
//  table (docs/instructions/examples.md, "Sectioned lists in demos use the tag list"): one tag list, one section per
//  group, the section title is the header, a tag shows the main title and the icon only, a long section folds behind
//  the core's tail fold control: the last tag of the section is the expand / collapse button (`.tail`, `.icon`: a
//  circle with the chevron, no text; expanded, the chevron turned; sections that fit show none), a tap does what the
//  replaced row did and leaves nothing selected, and a long press shows the secondary line in the tag list's own
//  callout (`menuSubtitleForItem`, `CYLTagLongPressActions.callout`). Examples only: the library itself does not depend
//  on CollectionViewClassifyMenu.
//

import UIKit
import CollectionViewClassifyMenu

/// One tag of a sectioned index screen: its title, the secondary line shown in the callout, the row icon and the tap.
struct CYLTagEntry {
    let title: String
    /// Shown only by a long press, in the tag list's callout; nil shows no callout.
    var subtitle: String?
    /// An SF Symbol name; nil draws no icon.
    var symbol: String?
    /// The text color of the appearance reads on both gradients; teal did not on the earlier one (checked 2026-11-30).
    var tint: UIColor = .label
    var accessibilityIdentifier: String?
    let action: () -> Void
}

/// One group of tags; `title` is the section header and is never empty.
struct CYLTagSection {
    let title: String
    let entries: [CYLTagEntry]
}

/// Base class of the sectioned index screens: set `sections` (before the view loads or later, then `reloadSections()`).
class CYLTagListScreenViewController: UIViewController, CYLMenuDataSource, CYLMenuDelegate {

    /// Rows of tags a section shows before the core's More control; a longer section folds.
    static let defaultVisibleRows = 3
    /// The most lines a tag title wraps onto, the app's choice (the placeholder example uses 3).
    static let titleMaxLines = 3
    /// The most lines a section header title wraps onto (`CYLMenuStyle.headerMaxLines`).
    static let headerMaxLines = 2

    var sections: [CYLTagSection] = []
    /// Shown instead of the list while there is no section, should the bundle be missing.
    var emptyView: UIView?

    let tagList = CYLTagListView(foldControl: CYLMenuFoldControl(position: .tail, content: .icon))

    /// Follows the appearance, as the gradient does. The navigation controller (`CYLScenarioNavigationController`)
    /// forwards to this page and the tab bar controller to the shown tab.
    override var preferredStatusBarStyle: UIStatusBarStyle { CYLScenarioStyle.statusBarStyle(for: traitCollection) }

    /// The tag icon colors are static per appearance, so the tags are styled again when it changes.
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        guard previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle else { return }
        setNeedsStatusBarAppearanceUpdate()
        reloadSections()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        CYLScenarioStyle.applyPageLook(to: self)
        // Glass shows what is behind it, so the page is the demo's gradient (examples only; the tag list itself stays
        // transparent). The plate behind each section is the library's own section card (`sectionStyle` insetGrouped,
        // the default).
        CYLScenarioBackdropView.install(in: view)
        let style = tagList.style
        // 0 items per row: a tag is as wide as its content and a row holds as many tags as fit.
        style.numberOfItemsPerRow = 0
        style.titleMaxLines = Self.titleMaxLines
        // A long section header wraps onto at most two lines instead of ending in an ellipsis.
        style.headerMaxLines = Self.headerMaxLines
        // Liquid Glass unless the demo's switch chose flat. The one Liquid Glass parameter (docs/tag-liquid-glass.md of
        // CollectionViewClassifyMenu): glass where the system draws it (iOS 27 and later, iOS 26 without
        // `UIDesignRequiresCompatibility`), the flat tag elsewhere.
        style.backgroundStyle = CYLScenarioStyle.tagBackgroundStyle
        style.backgroundColor = .clear
        // The card behind each section's tags is the library's (docs/tag-section-style.md): Liquid Glass too, so the
        // gradient page shows through it; flat where the system cannot draw glass.
        style.sectionBackgroundStyle = CYLScenarioStyle.tagBackgroundStyle
        tagList.style = style
        tagList.defaultVisibleRows = Self.defaultVisibleRows
        // A tap reports through the delegate and leaves the tag unselected.
        tagList.selectionMode = .none
        // A long press shows the secondary line in the list's callout with an arrow.
        tagList.longPressAction = CYLTagLongPressActions.callout
        tagList.menuDataSource = self
        tagList.menuDelegate = self
        tagList.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tagList)
        // The list fills the whole screen, under the navigation bar and the tab bar: it scrolls, and the safe area
        // (which includes the tab bar) becomes its content inset, so the last row still ends above the bar. Shortening
        // the list's frame instead cut the rows off in a straight line above the tab bar.
        NSLayoutConstraint.activate([
            tagList.topAnchor.constraint(equalTo: view.topAnchor),
            tagList.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tagList.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tagList.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        // The list is not the first subview (the backdrop is), so tell the bars which scroll view to follow: without
        // this the large title stays expanded on top of the scrolled rows.
        if let scrollView = Self.scrollView(in: tagList) {
            setContentScrollView(scrollView, for: .top)
            setContentScrollView(scrollView, for: .bottom)
        }
        reloadSections()
    }

    private static func scrollView(in view: UIView) -> UIScrollView? {
        (view as? UIScrollView) ?? view.subviews.lazy.compactMap { scrollView(in: $0) }.first
    }

    private var itemStyles: [IndexPath: CYLMenuStyle] = [:]

    /// Reloads the tag list after `sections` changed, and swaps in `emptyView` while there is nothing to list.
    func reloadSections() {
        itemStyles.removeAll()
        tagList.reloadMenuData()
        guard let emptyView = emptyView else { return }
        if sections.isEmpty, emptyView.superview == nil {
            emptyView.frame = view.bounds
            emptyView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(emptyView)
        } else if !sections.isEmpty {
            emptyView.removeFromSuperview()
        }
    }

    // MARK: - CYLMenuDataSource

    func numberOfSectionsInMenu() -> Int {
        sections.count
    }

    func menuNumberOfItems(inSection section: Int) -> Int {
        sections[section].entries.count
    }

    func menuTitle(forSection section: Int) -> String {
        sections[section].title
    }

    func menuTitleForItem(at indexPath: IndexPath) -> String {
        entry(at: indexPath).title
    }

    func menuSubtitleForItem(at indexPath: IndexPath) -> String? {
        entry(at: indexPath).subtitle
    }

    func menuImageForItem(at indexPath: IndexPath) -> UIImage? {
        // System image on a tag: a row icon, not a placeholder, so CYLPlaceholderView does not apply. A template image:
        // the colour comes from the tag style (`menuStyleForItem`), so the core can adapt it to the glass (dark mode).
        entry(at: indexPath).symbol.flatMap { UIImage(systemName: $0) }?.withRenderingMode(.alwaysTemplate)
    }

    /// The list style with the entry's icon colour; one copy per tag, kept until the next reload (the core asks for the
    /// same object while nothing changes).
    func menuStyleForItem(at indexPath: IndexPath) -> CYLMenuStyle? {
        if let style = itemStyles[indexPath] { return style }
        // swiftlint:disable:next force_cast - NSCopying returns Any
        let style = tagList.style.copy() as! CYLMenuStyle
        // The lists use selection mode none, so the normal state is the only one drawn.
        // A STATIC colour (the current appearance's value): the core adjusts only explicit static colours under dark
        // glass; a dynamic system colour is left as it is (CYLIconContrast).
        style.setIconColor(entry(at: indexPath).tint.resolvedColor(with: traitCollection), for: .normal)
        itemStyles[indexPath] = style
        return style
    }

    func menuIdentifierForItem(at indexPath: IndexPath) -> String {
        entry(at: indexPath).accessibilityIdentifier ?? "tag-\(indexPath.section)-\(indexPath.item)"
    }

    // MARK: - CYLMenuDelegate

    func menu(_ menu: Any, didSelectItemAt indexPath: IndexPath) {
        entry(at: indexPath).action()
    }

    private func entry(at indexPath: IndexPath) -> CYLTagEntry {
        sections[indexPath.section].entries[indexPath.item]
    }
}
