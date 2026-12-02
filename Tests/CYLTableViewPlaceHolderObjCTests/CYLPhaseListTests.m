// Runs under Swift Package Manager: the variadic categories are called from Objective-C, as the CocoaPods users do.
// (The calls sit outside the XCTAssert macros: their commas would split the macro arguments.)
#import <XCTest/XCTest.h>
@import CYLTableViewPlaceHolderObjC;
@import CYLTableViewPlaceHolder;

@interface CYLPhaseListTests : XCTestCase
@end

@implementation CYLPhaseListTests

- (void)testIsInPhases {
    CYLRefreshNormalHeader *header = [[CYLRefreshNormalHeader alloc] init];
    XCTAssertEqual(header.phase, CYLRefreshPhaseIdle);
    BOOL idle = [header isInPhases:CYLRefreshPhaseIdle, 0];
    BOOL listed = [header isInPhases:CYLRefreshPhaseRefreshing, CYLRefreshPhaseIdle, 0];
    BOOL notListed = [header isInPhases:CYLRefreshPhaseRefreshing, CYLRefreshPhaseReleasing, 0];
    BOOL empty = [header isInPhases:0];
    BOOL other = [(NSObject *)@"not a component" isInPhases:CYLRefreshPhaseIdle, 0];
    XCTAssertTrue(idle);
    XCTAssertTrue(listed);
    XCTAssertFalse(notListed);
    XCTAssertFalse(empty);
    XCTAssertFalse(other);
}

- (void)testInStatus {
    CYLRefreshOriginalHeader *header = [[CYLRefreshOriginalHeader alloc] init];
    BOOL own = [header inStatus:header.status, 0];
    BOOL differentOnly = [header inStatus:CYLRefreshPhaseRefreshing, 0];
    XCTAssertTrue(own);
    XCTAssertEqual(differentOnly, header.status == CYLRefreshPhaseRefreshing);
}

@end
