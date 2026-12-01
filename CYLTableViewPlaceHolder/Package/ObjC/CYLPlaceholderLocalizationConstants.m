// SwiftPM only: the notification constant that CYLPlaceholderLocalizationSupport.m defines in the CocoaPods build. That file calls
// the Swift class, which a C target cannot see, so under SwiftPM the Swift side defines the three C functions (@_cdecl) and this
// file keeps the constant.
#import "CYLPlaceholderLocalization.h"

NSNotificationName const CYLPlaceholderLocalizationLanguageDidChangeNotification =
    @"CYLPlaceholderLocalizationLanguageDidChangeNotification";
