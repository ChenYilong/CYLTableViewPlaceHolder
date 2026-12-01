// swift-tools-version:5.9
import PackageDescription

let tabBar = "CYLTabBarController"
let package = Package(
    name: "CYLTableViewPlaceHolder",
    platforms: [.iOS(.v15)],
    products: [.library(name: "CYLTableViewPlaceHolder", targets: ["CYLTableViewPlaceHolder"])],
    dependencies: [
        .package(url: "https://github.com/ChenYilong/CYLTabBarController.git", revision: "09e923ae40b684ad41b21622d07c9f3ace01a705")
    ],
    targets: [
        // C half: the Objective-C declarations Swift imports (enums, block typedefs, constants), through forwarding headers.
        .target(
            name: "CYLTableViewPlaceHolderObjC",
            dependencies: [.product(name: "CYLAnimatedItem", package: tabBar)],
            path: "CYLTableViewPlaceHolder",
            // The resources (the .lproj folders live INSIDE CYLTableViewPlaceHolder.bundle, which the Swift target copies whole) belong to
            // the Swift target only; without this the C target would also pick up the bundle's .lproj folders as flat resources.
            exclude: [
                "CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle",
                "CYLTableViewPlaceHolder/LICENSE.placeholder-third-party",
                "CYLRefresh/LICENSE.third-party",
                "CYLRefresh/LICENSE.refresh-third-party.txt",
                "CYLRefresh/PrivacyInfo.xcprivacy",
            ],
            sources: [
                "Package/ObjC/CYLTableViewPlaceHolderObjC.m",
                "Package/ObjC/CYLPlaceholderLocalizationConstants.m",
                "CYLRefresh/CYLRefreshConst.m",
                "CYLPlaceholderHUD/CYLPlaceholderHUDSupport.m",
                "CYLRefresh/UICollectionViewLayout+CYLRefreshSupport.m",
                "CYLRefresh/UIScrollView+CYLExtensionSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitorSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderScenarioSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderStatusViewSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderViewSupport.m",
                "CYLTableViewPlaceHolder/UIScrollView+CYLPlaceholderSupport.m",
            ],
            publicHeadersPath: "Package/ObjC/include",
            cSettings: [
                .headerSearchPath("CYLTableViewPlaceHolder"),
                .headerSearchPath("CYLPlaceholderHUD"),
                .headerSearchPath("CYLRefresh"),
                .headerSearchPath("CYLRefresh/Base"),
                .headerSearchPath("CYLRefresh/Custom/Drawn"),
            ]
        ),
        .target(
            name: "CYLTableViewPlaceHolder",
            dependencies: [
                "CYLTableViewPlaceHolderObjC",
                .product(name: "CYLTabBarController", package: tabBar),
                .product(name: "CYLAnimatedItem", package: tabBar),
                .product(name: "CYLBadge", package: tabBar),
                .product(name: "CYLUtilsKit", package: tabBar)
            ],
            path: "CYLTableViewPlaceHolder",
            exclude: [
                "CYLPlaceholderHUD/CYLPlaceholderHUDSupport.m",
                "CYLRefresh/Base/CYLRefreshComponentSupport.m",
                "CYLRefresh/Custom/Drawn/CYLRefreshDrawnHeaderSupport.m",
                "CYLRefresh/UICollectionViewLayout+CYLRefreshSupport.m",
                "CYLRefresh/UIScrollView+CYLExtensionSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderLocalizationSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitorSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderScenarioSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderStatusViewSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderViewSupport.m",
                "CYLTableViewPlaceHolder/UIScrollView+CYLPlaceholderSupport.m",
                "CYLRefresh/CYLRefreshConst.m",
                "CYLRefresh/Custom/Rive",
                "Package"
            ],
            resources: [
                // The core bundle keeps its layout (<language>.lproj, Animations/, images): copied whole, never flattened. The code reads it
                // through Bundle.module (CYLPlaceholderSPMImports.swift), as the podspec's `resources` does for CocoaPods.
                .copy("CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle"),
                .copy("CYLTableViewPlaceHolder/LICENSE.placeholder-third-party"),
                .copy("CYLRefresh/LICENSE.third-party"),
                .copy("CYLRefresh/LICENSE.refresh-third-party.txt"),
                .process("CYLRefresh/PrivacyInfo.xcprivacy"),
            ]
        )
    ]
)
