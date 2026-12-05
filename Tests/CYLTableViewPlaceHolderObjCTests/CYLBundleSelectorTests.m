// Runs under Swift Package Manager: the NSBundle+CYLRefresh selectors, declared in Swift with @objc, called from Objective-C.
// UNVERIFIED: written statically on 2026-12-04, never built (docs/Swift-Package-Support.md, "Static, not built").
#import <XCTest/XCTest.h>
@import CYLTableViewPlaceHolderObjC;
@import CYLTableViewPlaceHolder;

@interface CYLBundleSelectorTests : XCTestCase
@end

@implementation CYLBundleSelectorTests

- (void)testRefreshBundleAndArrowImages {
    XCTAssertNotNil([NSBundle cyl_refreshBundle]);
    XCTAssertNotNil([NSBundle cyl_arrowImage]);
    XCTAssertNotNil([NSBundle cyl_trailArrowImage]);
}

- (void)testLocalizedStringSelectors {
    NSString *withValue = [NSBundle cyl_localizedStringForKey:@"cyl.test.missing.key" value:@"FALLBACK"];
    XCTAssertEqualObjects(withValue, @"FALLBACK");
    NSString *withoutValue = [NSBundle cyl_localizedStringForKey:@"cyl.test.missing.key"];
    XCTAssertNotNil(withoutValue);
}

@end
