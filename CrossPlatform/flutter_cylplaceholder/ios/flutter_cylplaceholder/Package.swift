// swift-tools-version: 5.9
// Flutter's Swift Package Manager layout for plugins (docs.flutter.dev, "Swift Package Manager for plugin authors"): the
// sources live in Sources/flutter_cylplaceholder, the podspec points at the same files, so CocoaPods and SwiftPM build one copy.
import PackageDescription

let package = Package(
    name: "flutter_cylplaceholder",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        // The plugin name contains "_": the library name uses "-".
        .library(name: "flutter-cylplaceholder", targets: ["flutter_cylplaceholder"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // The native library through SwiftPM, from the thin source mirror (docs/Swift-Package-Support.md), not the whole repository.
        // Its tag 2.0.0 is the only one; it has no engine traits (they come with a later tag), so no animation engine here.
        // Written on Windows, never built.
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.0")
    ],
    targets: [
        .target(
            name: "flutter_cylplaceholder",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift")
            ]
        )
    ]
)
