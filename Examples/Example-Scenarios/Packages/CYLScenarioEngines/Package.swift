// swift-tools-version:6.1
// Turns on the animation engine traits for Example-Scenarios. An Xcode project file cannot name package traits on every
// Xcode that builds this example, so this local package does; SwiftPM unions the traits of every requirement.
import PackageDescription

let package = Package(
    name: "CYLScenarioEngines",
    platforms: [.iOS(.v15)],
    products: [.library(name: "CYLScenarioEngines", targets: ["CYLScenarioEngines"])],
    dependencies: [
        .package(name: "CYLTableViewPlaceHolder", path: "../../../..", traits: ["Lottie", "Rive", "PAG", "SVGA"]),
        .package(url: "https://github.com/ChenYilong/CYLTabBarController-Swift.git", from: "1.101.1",
                 traits: ["Lottie", "Rive", "PAG", "SVGA"]),
        // The engines again, with no trait condition: Xcode 26.6 failed to resolve this graph on CI, leaving rive-ios,
        // pag-ios and SVGAPlayer-Lite (the engines only the traits ask for) unresolved.
        // Same ranges as the tab bar package.
        .package(url: "https://github.com/airbnb/lottie-spm.git", from: "4.5.1"),
        .package(url: "https://github.com/rive-app/rive-ios.git", from: "6.29.0"),
        .package(url: "https://github.com/libpag/pag-ios.git", from: "4.5.106"),
        .package(url: "https://github.com/jfyGiveMeFive/SVGAPlayer-Lite.git", from: "1.0.8")
    ],
    targets: [
        .target(
            name: "CYLScenarioEngines",
            dependencies: [
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder"),
                .product(name: "CYLTabBarController", package: "CYLTabBarController-Swift"),
                .product(name: "Lottie", package: "lottie-spm"),
                .product(name: "RiveRuntime", package: "rive-ios"),
                .product(name: "libpag", package: "pag-ios"),
                .product(name: "SVGAPlayerLite", package: "SVGAPlayer-Lite")
            ]
        )
    ]
)
