// SwiftPM only. The variadic Objective-C methods of CYLRefreshComponent+CYLPhaseList.h and CYLRefreshDrawnHeader+CYLStatusList.h
// cannot be declared on those classes here (they are Swift classes, invisible to a C target), so SwiftPM declares them on NSObject:
// the receiver must be a CYLRefreshComponent (or a CYLRefreshDrawnHeader for -inStatus:); any other object answers NO. The
// CocoaPods build keeps the category headers above, where each method is on its own class.
#import <UIKit/UIKit.h>
#import "../../../CYLRefresh/Base/CYLRefreshComponent.h"

NS_ASSUME_NONNULL_BEGIN

/*!
 * [EN] The variadic phase and status checks of the refresh components, declared on NSObject for SwiftPM.
 * [CN] 刷新组件的可变参数阶段与状态判断，SwiftPM 下声明在 NSObject 上。
 */
@interface NSObject (CYLPhaseListSPM)

/*!
 * [EN] YES when the refresh component's phase is one of the listed phases; end the list with 0. [CN] 刷新组件的阶段是所列阶段之一时为 YES；以 0 结束列表。
 */
- (BOOL)isInPhases:(CYLRefreshPhase)phase, ... NS_SWIFT_UNAVAILABLE("Use isIn(phases:)");

/*!
 * [EN] YES when the drawn header's status is one of the listed statuses; end the list with 0. [CN] 绘制头部的状态是所列状态之一时为 YES；以 0 结束列表。
 */
- (BOOL)inStatus:(CYLRefreshPhase)status, ... NS_SWIFT_UNAVAILABLE("Use isIn(statuses:)");

@end

NS_ASSUME_NONNULL_END
