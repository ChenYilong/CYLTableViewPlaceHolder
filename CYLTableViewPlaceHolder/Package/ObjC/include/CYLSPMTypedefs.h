// SwiftPM only. Declarations that the real headers (UITableView+CYLPlaceholder.h, UICollectionView+CYLPlaceholder.h,
// UIViewController+CYLPlaceholderStatus.h) hold next to category methods implemented in Swift; those headers cannot be part of
// the C target, so the types Swift needs are repeated here, with the same names and values.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef UIView * _Nullable (^CYLTablePlaceholderViewBlock)(UITableView *tableView);
typedef void (^CYLTablePlaceholderNormalBlock)(UITableView *tableView);
typedef UIView * _Nullable (^CYLCollectionPlaceholderViewBlock)(UICollectionView *collectionView);
typedef void (^CYLCollectionPlaceholderNormalBlock)(UICollectionView *collectionView);

typedef NS_OPTIONS(NSUInteger, CYLPlaceholderStatusDisplay) {
    CYLPlaceholderStatusDisplayNone = 0,
    CYLPlaceholderStatusDisplayStatusBar = 1 << 0,
    CYLPlaceholderStatusDisplayPlaceholder = 1 << 1,
    CYLPlaceholderStatusDisplayAll = CYLPlaceholderStatusDisplayStatusBar | CYLPlaceholderStatusDisplayPlaceholder,
};

NS_ASSUME_NONNULL_END
