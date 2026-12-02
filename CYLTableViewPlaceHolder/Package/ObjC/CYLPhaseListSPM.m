// SwiftPM only. See include/CYLPhaseListSPM.h.
#import "CYLPhaseListSPM.h"

static BOOL CYLPhaseListContains(NSInteger current, NSInteger first, va_list args) {
    if (first == 0) return NO;
    if (first == current) return YES;
    for (int next = va_arg(args, int); next != 0; next = va_arg(args, int)) {
        if (next == (int)current) return YES;
    }
    return NO;
}

@implementation NSObject (CYLPhaseListSPM)

- (BOOL)isInPhases:(CYLRefreshPhase)phase, ... {
    if (![self respondsToSelector:NSSelectorFromString(@"phase")]) return NO;
    NSInteger current = [[self valueForKey:@"phase"] integerValue];
    va_list args;
    va_start(args, phase);
    BOOL found = CYLPhaseListContains(current, phase, args);
    va_end(args);
    return found;
}

- (BOOL)inStatus:(CYLRefreshPhase)status, ... {
    if (![self respondsToSelector:NSSelectorFromString(@"status")]) return NO;
    NSInteger current = [[self valueForKey:@"status"] integerValue];
    va_list args;
    va_start(args, status);
    BOOL found = CYLPhaseListContains(current, status, args);
    va_end(args);
    return found;
}

@end
