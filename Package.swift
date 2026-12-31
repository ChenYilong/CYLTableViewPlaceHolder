// swift-tools-version:6.1
import PackageDescription

// The upstream tab bar package through the mirror repository (owner decision D1, 2026-12-02): one URL and one version
// for CYLTableViewPlaceHolder, CollectionViewClassifyMenu and CYLSearchViewController (the tag 1.100.6 of the mirror,
// whose Package.swift names the CYLDeallocBlockExecutor-Swift mirror, is the commit f72ee86), every engine trait off
// unless the consumer turns it on, so no animation engine is downloaded by default.
let tabBar = "CYLTabBarController-Swift"
let package = Package(
    name: "CYLTableViewPlaceHolder",
    platforms: [.iOS(.v15)],
    products: [.library(name: "CYLTableViewPlaceHolder", targets: ["CYLTableViewPlaceHolder"])],
    // Package traits (tools 6.1), forwarded to the tab bar package under the same names (its 1.100.6 manifest declares
    // exactly Lottie, Rive, PAG, SVGA). All off by default: a consumer that turns none on downloads no engine, as
    // before. A consumer writes `.package(url: <mirror>, from: "...", traits: ["Lottie"])`.
    traits: [
        .default(enabledTraits: []),
        .trait(name: "Lottie", description: "The Lottie player of the tab bar package (package lottie-spm)."),
        .trait(name: "Rive", description: "The Rive player of the tab bar package (package rive-ios)."),
        .trait(name: "PAG", description: "The PAG player of the tab bar package (package pag-ios, a 63 MB binary)."),
        .trait(name: "SVGA", description: "The SVGA player of the tab bar package (package SVGAPlayer-Lite).")
    ],
    dependencies: [
        .package(
            url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git",
            from: "1.100.6",
            traits: [
                .trait(name: "Lottie", condition: .when(traits: ["Lottie"])),
                .trait(name: "Rive", condition: .when(traits: ["Rive"])),
                .trait(name: "PAG", condition: .when(traits: ["PAG"])),
                .trait(name: "SVGA", condition: .when(traits: ["SVGA"]))
            ]
        ),
        // The tab bar package's own requirement; used only by the Rive trait.
        .package(url: "https://github.com/rive-app/rive-ios.git", from: "6.29.0")
    ],
    targets: [
        // C half: the Objective-C declarations Swift imports (enums, block typedefs, constants), through forwarding
        // headers.
        .target(
            name: "CYLTableViewPlaceHolderObjC",
            dependencies: [.product(name: "CYLAnimatedItem", package: tabBar)],
            path: "CYLTableViewPlaceHolder",
            // The resources (the .lproj folders live INSIDE CYLTableViewPlaceHolder.bundle, which the Swift target
            // copies whole) belong to the Swift target only; without this the C target would also pick up the bundle's
            // .lproj folders as flat resources.
            exclude: [
                "CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle",
                "CYLTableViewPlaceHolder/LICENSE.placeholder-third-party",
                "CYLRefresh/LICENSE.third-party",
                "CYLRefresh/LICENSE.refresh-third-party.txt",
                "CYLRefresh/PrivacyInfo.xcprivacy"
            ],
            sources: [
                "Package/ObjC/CYLTableViewPlaceHolderObjC.m",
                "Package/ObjC/CYLPlaceholderLocalizationConstants.m",
                "Package/ObjC/CYLPhaseListSPM.m",
                "CYLRefresh/CYLRefreshConst.m",
                "CYLPlaceholderHUD/CYLPlaceholderHUDSupport.m",
                "CYLRefresh/UICollectionViewLayout+CYLRefreshSupport.m",
                "CYLRefresh/UIScrollView+CYLExtensionSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderNetworkMonitorSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderScenarioSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderStatusViewSupport.m",
                "CYLTableViewPlaceHolder/CYLPlaceholderViewSupport.m",
                "CYLTableViewPlaceHolder/UIScrollView+CYLPlaceholderSupport.m"
            ],
            publicHeadersPath: "Package/ObjC/include",
            cSettings: [
                .headerSearchPath("CYLTableViewPlaceHolder"),
                .headerSearchPath("CYLPlaceholderHUD"),
                .headerSearchPath("CYLRefresh"),
                .headerSearchPath("CYLRefresh/Base"),
                .headerSearchPath("CYLRefresh/Custom/Drawn")
            ]
        ),
        .target(
            name: "CYLTableViewPlaceHolder",
            // No `CYLTabBarController` product on purpose: it links the Lottie engine, and with it the placeholder hid
            // both its image and its animation (2026-12-02, iOS 27.2). The CocoaPods Core subspec has CYLAnimatedItem,
            // CYLBadge, CYLUtils only.
            dependencies: [
                "CYLTableViewPlaceHolderObjC",
                .product(name: "CYLAnimatedItem", package: tabBar),
                .product(name: "CYLBadge", package: tabBar),
                .product(name: "CYLUtilsKit", package: tabBar),
                // The `rive` refresh style (CYLRefresh/Custom/Rive, guarded by `canImport(RiveRuntime)`),
                // only with the Rive trait.
                .product(name: "RiveRuntime", package: "rive-ios", condition: .when(traits: ["Rive"]))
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
                "CYLRefresh/Custom/Rive/instructions.md",
                "CYLRefresh/Custom/Rive/Rive.base",
                "Package"
            ],
            resources: [
                // The core bundle keeps its layout (<language>.lproj, Animations/, images): copied whole, never
                // flattened. The code reads it through Bundle.module (CYLPlaceholderSPMImports.swift), as the podspec's
                // `resources` does for CocoaPods.
                .copy("CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle"),
                .copy("CYLTableViewPlaceHolder/LICENSE.placeholder-third-party"),
                .copy("CYLRefresh/LICENSE.third-party"),
                .copy("CYLRefresh/LICENSE.refresh-third-party.txt"),
                .process("CYLRefresh/PrivacyInfo.xcprivacy")
            ],
            // Same as CYLTabBarController's own Package.swift: SwiftPM always builds the animation engine. Without the
            // flag the placeholder's engine code is compiled out and, with an engine linked, it hid both its image and
            // its animation.
            swiftSettings: [.define("CYL_ANIMATION_ENGINE_AVAILABLE")]
        ),
        // Tests of the SwiftPM build: the bundle (.lproj inside it) and a placeholder that shows its image and text.
        // The variadic Objective-C categories, called from Objective-C.
        .testTarget(name: "CYLTableViewPlaceHolderObjCTests",
                    dependencies: ["CYLTableViewPlaceHolder",
                                   "CYLTableViewPlaceHolderObjC"], path: "Tests/CYLTableViewPlaceHolderObjCTests"),
        .testTarget(name: "CYLTableViewPlaceHolderTests", dependencies: ["CYLTableViewPlaceHolder"],
                    path: "Tests/CYLTableViewPlaceHolderTests"),
        // Regression guard: the tab bar product and this package in one graph (one CYLTabBarController, one
        // CYLDeallocBlockExecutor).
        .testTarget(
            name: "CYLTableViewPlaceHolderConsumerTests",
            dependencies: ["CYLTableViewPlaceHolder", .product(name: "CYLTabBarController", package: tabBar)],
            path: "Tests/CYLTableViewPlaceHolderConsumerTests"
        )
    ],
    // The upstream package is built with tools 6.1 (for traits); this package keeps the Swift 5 language mode of its
    // sources.
    swiftLanguageModes: [.v5]
)
