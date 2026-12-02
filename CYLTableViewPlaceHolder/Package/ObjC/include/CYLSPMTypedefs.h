// SwiftPM only. Declarations that the real headers (UITableView+CYLPlaceholder.h, UICollectionView+CYLPlaceholder.h,
// UIViewController+CYLPlaceholderStatus.h) hold next to category methods implemented in Swift; those headers cannot be part of
// the C target, so the types Swift needs are repeated here, with the same names and values.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/*!
 * [EN] Returns the placeholder view to show while the table view is empty, or nil to show none; called on the main queue after each reload or update that leaves it empty.
 * [CN] 返回表格视图为空时显示的占位视图，返回 nil 则不显示；每次刷新或更新后视图为空时在主队列调用。
 */
typedef UIView * _Nullable (^CYLTablePlaceholderViewBlock)(UITableView *tableView);
/*!
 * [EN] Called when the placeholder is removed because the table view has content again (or the placeholder is turned off), to restore the normal state.
 * [CN] 表格视图重新有内容（或关闭占位图）、占位图被移除时调用，用于恢复正常状态。
 */
typedef void (^CYLTablePlaceholderNormalBlock)(UITableView *tableView);
/*!
 * [EN] Returns the placeholder view to show while the collection view is empty, or nil to show none; called on the main queue after each reload or update that leaves it empty.
 * [CN] 返回集合视图为空时显示的占位视图，返回 nil 则不显示；每次刷新或更新后视图为空时在主队列调用。
 */
typedef UIView * _Nullable (^CYLCollectionPlaceholderViewBlock)(UICollectionView *collectionView);
/*!
 * [EN] Called when the placeholder is removed because the collection view has content again (or the placeholder is turned off), to restore the normal state.
 * [CN] 集合视图重新有内容（或关闭占位图）、占位图被移除时调用，用于恢复正常状态。
 */
typedef void (^CYLCollectionPlaceholderNormalBlock)(UICollectionView *collectionView);

/*!
 * [EN] What a view controller shows; combine the options.
 * [CN] 视图控制器显示的内容；可以组合。
 */
typedef NS_OPTIONS(NSUInteger, CYLPlaceholderStatusDisplay) {
    /*!
     * [EN] Neither the bar nor the placeholder.
     * [CN] 都不显示。
     */
    CYLPlaceholderStatusDisplayNone = 0,
    /*!
     * [EN] The status bar at the top.
     * [CN] 顶部状态条。
     */
    CYLPlaceholderStatusDisplayStatusBar = 1 << 0,
    /*!
     * [EN] The placeholder of `cyl_placeholderScrollView` when it is empty (the default).
     * [CN] 列表为空时的占位图（默认）。
     */
    CYLPlaceholderStatusDisplayPlaceholder = 1 << 1,
    /*!
     * [EN] Both.
     * [CN] 两者都显示。
     */
    CYLPlaceholderStatusDisplayAll = CYLPlaceholderStatusDisplayStatusBar | CYLPlaceholderStatusDisplayPlaceholder,
};

NS_ASSUME_NONNULL_END
