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
                 traits: ["Lottie", "Rive", "PAG", "SVGA"])
    ],
    targets: [
        .target(
            name: "CYLScenarioEngines",
            dependencies: [
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder"),
                .product(name: "CYLTabBarController", package: "CYLTabBarController-Swift")
            ]
        )
    ]
)
