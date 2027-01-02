// swift-tools-version: 5.9
// Flutter's Swift Package Manager layout for plugins (docs.flutter.dev, "Swift Package Manager for plugin authors"):
// the sources live in Sources/cyl_table_view_place_holder, the podspec points at the same files, so CocoaPods and
// SwiftPM build one copy.
import PackageDescription

let package = Package(
    name: "cyl_table_view_place_holder",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        // The plugin name contains "_": the library name uses "-".
        .library(name: "cyl-table-view-place-holder", targets: ["cyl_table_view_place_holder"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // The native library through SwiftPM, from the thin source mirror (docs/Swift-Package-Support.md), not the
        // whole repository. The mirror has engine traits since 2.0.1, all off by default, so no animation engine here.
        // 2.0.5, as the podspec: the plugin needs the HUD's top-bar progress style (2.0.4).
        .package(url: "https://github.com/ChenYilong/CYLTableViewPlaceHolder-Swift.git", from: "2.0.5")
    ],
    targets: [
        .target(
            name: "cyl_table_view_place_holder",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CYLTableViewPlaceHolder", package: "CYLTableViewPlaceHolder-Swift")
            ]
        )
    ]
)
