//
//  CYLFeedViewController.swift
//  Example-Scenarios
//
//  A feed with CYLRefresh: the Loading scenario on first load, then posts; every other pull to refresh fails and shows
//  the Retry Button scenario, whose "Retry" loads the first page again.
//

import UIKit
import CYLTableViewPlaceHolder

final class CYLFeedViewController: UITableViewController {

    private enum State {
        case loading, loaded, failed
    }

    private var state = State.loading
    private var rows = 0
    private var refreshCount = 0

    init() {
        super.init(style: .plain)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { CYLScenarioStyle.statusBarStyle(for: traitCollection) }

    override func viewDidLoad() {
        super.viewDidLoad()
        CYLScenarioStyle.applyPageLook(to: self)
        // Under an opaque tab bar (SE, flat style) the page ends above the drawn bar and the footer floats above it;
        // extending under opaque bars lets the footer sit in the bar area.
        extendedLayoutIncludesOpaqueBars = true
        tableView.backgroundView = CYLScenarioBackdropView()
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "feed")
        tableView.tableFooterView = UIView()
        tableView.cylPlaceholderViewBlock({ [weak self] _ in
            self?.makePlaceholder()
        })
        // The animated-image header and footer (MJRefresh's GIF controls, general names) draw refresh icons with the
        // library's icon component: a Lottie pull arrow, Lottie turning arrows while released, a PAG ring that fills
        // while refreshing; the footer loads with a GIF ring and shows a check when there is no more data. Layout and
        // texts stay CYLRefresh's own (CYLRefreshIconAnimating).
        let header = CYLRefreshAnimationHeader { [weak self] in
            self?.refresh()
        }
        header.setIconAnimation(bundled: "CYLRefreshPullArrow.json", size: CGSize(width: 28, height: 28), for: .idle)
        header.setIconAnimation(bundled: "CYLRefreshClockwise.json", size: CGSize(width: 28, height: 28), for: .pulling)
        header.setIconAnimation(bundled: "CYLPlaceholderProgress.pag", size: CGSize(width: 32, height: 32),
                                for: .refreshing)
        tableView.cylHeader = header
        let footer = CYLRefreshAutoAnimationFooter { [weak self] in
            self?.loadMore()
        }
        footer.setIconAnimation(bundled: "CYLRefreshRing.gif", size: CGSize(width: 28, height: 28), for: .refreshing)
        tableView.cylFooter = footer
        // Every refresh icon animation of the core bundle, each on its own page, and the ways to set one at init.
        let icons = UIBarButtonItem(image: UIImage(systemName: "arrow.clockwise.circle"), style: .plain, target: self,
                                    action: #selector(showRefreshIcons))
        icons.accessibilityLabel = CYLScenarioLocalizedString(.refreshIcons)
        icons.accessibilityIdentifier = "refreshIcons"
        navigationItem.rightBarButtonItem = icons
        loadFirstPage()
    }

    @objc private func showRefreshIcons() {
        navigationController?.pushViewController(CYLRefreshIconListViewController(), animated: true)
    }

    private func makePlaceholder() -> UIView {
        switch state {
        case .loading, .loaded:
            return CYLPlaceholderStackView(scenario: .loading, actions: nil)
        case .failed:
            return CYLPlaceholderStackView(scenario: .retryButton, actions: [
                .retry: { [weak self] _, _ in self?.loadFirstPage() }
            ])
        }
    }

    private func loadFirstPage() {
        state = .loading
        rows = 0
        tableView.reloadData()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self = self else { return }
            self.state = .loaded
            self.rows = 15
            self.tableView.cylFooter?.resetNoMoreData()
            self.tableView.reloadData()
        }
    }

    /// Every other refresh fails, to show the error placeholder replacing the list.
    private func refresh() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }
            self.refreshCount += 1
            let fails = self.refreshCount % 2 == 1
            self.state = fails ? .failed : .loaded
            self.rows = fails ? 0 : 15
            self.tableView.cylFooter?.resetNoMoreData()
            self.tableView.reloadData()
            self.tableView.cylHeader?.endRefreshing()
        }
    }

    private func loadMore() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self else { return }
            if self.rows >= 30 {
                self.tableView.cylFooter?.endRefreshingWithNoMoreData()
                return
            }
            self.rows += 15
            self.tableView.reloadData()
            self.tableView.cylFooter?.endRefreshing()
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "feed", for: indexPath)
        var content = UIListContentConfiguration.subtitleCell()
        content.text = CYLScenarioLocalizedFormat(.formatPost, indexPath.row + 1)
        content.secondaryText = CYLScenarioLocalizedString(.textFeedHint)
        // System image on a list cell: a row icon, not a placeholder, so CYLPlaceholderView does not apply.
        content.image = UIImage(systemName: "person.crop.circle")
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        return cell
    }
}
