# flutter_cylplaceholder_example

A new Flutter project.

The example builds only from a clone of the repository (it uses the package by path).

- Android: builds only from a clone, because it needs `:merged-rive` in Maven Local.
- iOS: does not build with this pubspec, because `cyl_tab_bar_controller` has no podspec and SwiftPM is off here (`enable-swift-package-manager: false`). An app that depends on the package from pub.dev needs SwiftPM on.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
