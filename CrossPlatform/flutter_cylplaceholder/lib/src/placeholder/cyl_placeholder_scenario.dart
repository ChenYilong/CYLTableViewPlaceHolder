import 'package:flutter/foundation.dart';

import 'cyl_placeholder_stack.dart';
import 'cyl_placeholder_view.dart';

/// Ready-made component lists, with the names of the Android and HarmonyOS `CYLPlaceholderScenarioCatalog`.
abstract final class CYLPlaceholderScenarioCatalog {
  /// The components of a page that failed to load: an icon with the title, the caller's [detail] under it (the address that
  /// failed or the error; left out when null or empty) and a filled button running [retry]. Show them with
  /// `CYLPlaceholderStackView(components: ...)`. This package has no localization, so pass [title] and [retryTitle] in the
  /// app's language; the defaults are the Android English texts.
  static List<CYLPlaceholderComponent> componentsForPageLoadFailed(
    String? detail, {
    VoidCallback? retry,
    String title = "This page couldn't be loaded",
    String retryTitle = 'Retry',
  }) =>
      [
        CYLPlaceholderComponent.icon(style: CYLPlaceholderStyle.publicOff, title: title),
        if (detail != null && detail.isNotEmpty) CYLPlaceholderComponent.hint(detail),
        CYLPlaceholderComponent.button(retryTitle, action: retry),
      ];
}
