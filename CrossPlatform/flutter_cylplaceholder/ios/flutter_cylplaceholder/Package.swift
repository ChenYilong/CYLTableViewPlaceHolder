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
        // The native library through SwiftPM (the root Package.swift of this repository, `traits: []` inside it: no animation
        // engine). `branch` is for development only: before a release the release script (scripts/release-flutter.sh when it
        // exists, see docs/Swift-Package-Support.md) replaces it with `from:` of the first tag that carries the root Package.swift.
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder.git", branch: "master")
    ],
    targets: [
        .target(
            name: "flutter_cylplaceholder",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder")
            ]
        )
    ]
)
