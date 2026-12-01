// swift-tools-version:5.9
import PackageDescription

let tabBar = "CYLTabBarController"
let package = Package(
    name: "CYLTableViewPlaceHolder",
    defaultLocalization: "en",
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
            resources: [.copy("CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle")]
        )
    ]
)
