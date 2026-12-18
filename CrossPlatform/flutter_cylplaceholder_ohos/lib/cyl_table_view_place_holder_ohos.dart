/// HarmonyOS NEXT implementation of `cyl_table_view_place_holder` (UNVERIFIED, static 2026-12-18). Only a HarmonyOS build
/// imports this library (`dartPluginClass`), so iOS and Android never compile `OhosView`.
library;

import 'package:cyl_table_view_place_holder/cyl_table_view_place_holder.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Registers the HarmonyOS platform view of the placeholder view and the placeholder stack at startup.
///
/// The refresh header and footer stay the Dart implementation on HarmonyOS (`CYLPlaceholderNative.refreshEnabled` is false
/// while a builder is registered): the ArkTS refresh wraps an ArkUI list and cannot wrap content that Flutter draws.
class FlutterCylplaceholderOhos {
  /// Called by the generated plugin registrant of a HarmonyOS build.
  static void registerWith() {
    CYLPlaceholderNative.platformViewBuilder = (viewType, creationParams, onCreated) => OhosView(
          viewType: viewType,
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: onCreated,
        );
  }
}
