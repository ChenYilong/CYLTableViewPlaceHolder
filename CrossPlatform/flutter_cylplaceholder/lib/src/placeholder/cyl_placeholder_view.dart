import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cyl_tab_bar_controller/cyl_tab_bar_controller.dart';

import 'native_backend.dart';

/// The built-in icon styles of a placeholder, in the order of iOS `CYLPlaceholderStyle` (the first twenty).
enum CYLPlaceholderStyle {
  /// An empty tray: nothing here yet.
  empty(Icons.inbox_outlined),

  /// A struck magnifier: a search without results.
  noResults(Icons.search_off),

  /// An exclamation mark in a circle: a general error.
  error(Icons.error_outline),

  /// A crossed Wi-Fi symbol.
  wifiOff(Icons.wifi_off),

  /// A crossed signal symbol.
  signalWifiOff(Icons.signal_wifi_off),

  /// No Internet connection.
  noInternet(Icons.signal_wifi_connected_no_internet_4),

  /// A crossed cloud.
  cloudOff(Icons.cloud_off),

  /// A sync problem.
  syncProblem(Icons.sync_problem),

  /// Sync turned off.
  syncDisabled(Icons.sync_disabled),

  /// A locked network.
  networkLocked(Icons.network_locked),

  /// Bluetooth turned off.
  bluetoothDisabled(Icons.bluetooth_disabled),

  /// Location turned off.
  locationOff(Icons.location_off),

  /// A crossed globe.
  publicOff(Icons.public_off),

  /// An exclamation mark in a circle, outline.
  errorOutline(Icons.error_outline),

  /// A warning triangle.
  warning(Icons.warning_amber),

  /// A report-problem triangle.
  reportProblem(Icons.report_problem_outlined),

  /// A blocked sign.
  blocked(Icons.block),

  /// A question mark.
  help(Icons.help_outline),

  /// An hourglass.
  hourglass(Icons.hourglass_empty),

  /// A padlock.
  locked(Icons.lock_outline);

  const CYLPlaceholderStyle(this.icon);

  /// A Material symbol with the same meaning. The view draws [assetName], not this.
  final IconData icon;

  /// The asset of the style's icon in this package: the iOS core bundle's image, copied by
  /// `scripts/check_resources.py`.
  String get assetName =>
      'assets/images/${name.replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]!.toLowerCase()}')}.png';
}

/// The item keys shared with the iOS and Android placeholder (the values of the `CYLPlaceholderItem...` constants).
abstract final class CYLPlaceholderItemKey {
  /// The title (`CYLPlaceholderItemTitle`).
  static const String title = 'CYLTabBarItemTitle';

  /// The message below the title (`CYLPlaceholderItemMessage`).
  static const String message = 'CYLPlaceholderItemMessage';

  /// The icon style, by index or by name (`CYLPlaceholderItemStyle`).
  static const String style = 'CYLPlaceholderItemStyle';

  /// The animation file (`CYLPlaceholderItemAnimationURL`).
  static const String animationURL = 'CYLTabBarAnimationURL';

  /// The animation's width and height (`CYLPlaceholderItemAnimationSize`).
  static const String animationSize = 'CYLTabBarAnimationSize';

  /// The title color, `#RRGGBB` or `#AARRGGBB` (`CYLPlaceholderItemTitleColor`).
  static const String titleColor = 'CYLTabBarItemTitleColor';

  /// The icon color, `#RRGGBB` or `#AARRGGBB` (`CYLPlaceholderItemIconColor`).
  static const String iconColor = 'CYLTabBarItemIconColor';

  /// The background color, `#RRGGBB` or `#AARRGGBB` (`CYLPlaceholderItemBackgroundColor`).
  static const String backgroundColor = 'CYLTabBarItemBackgroundColor';
}

/// An error or empty placeholder: an icon (or an animation played by CYLTabBarController's `CYLAnimationView`), a
/// title and a message, with an optional tap, like iOS and Android `CYLPlaceholderView`.
class CYLPlaceholderView extends StatelessWidget {
  /// Creates a placeholder of an icon [style] and a [title] / [message]. An [animationFile] replaces the icon.
  const CYLPlaceholderView({
    super.key,
    this.style = CYLPlaceholderStyle.empty,
    this.title,
    this.message,
    this.image,
    this.animationFile,
    this.animationOptions = const {},
    this.animationSize = const Size(120, 120),
    this.animationPlaying = true,
    this.animationLoops = false,
    this.animationSpeed = 1,
    this.animationRestartToken = 0,
    this.titleColor,
    this.iconColor,
    this.backgroundColor,
    this.titleStyle,
    this.imageSize = 96,
    this.tapHandler,
    this.tapInteractionEnabled = true,
  });

  /// Reads the item keys of [CYLPlaceholderItemKey] from [attributes]; unknown keys are ignored.
  factory CYLPlaceholderView.fromItemAttributes(
    Map<String, Object?> attributes, {
    VoidCallback? tapHandler,
  }) {
    Color? color(String key) {
      final value = attributes[key];
      if (value is int) return Color(value);
      if (value is String) {
        final hex = value.replaceFirst('#', '');
        final parsed = int.tryParse(hex, radix: 16);
        if (parsed == null) return null;
        return Color(hex.length <= 6 ? 0xFF000000 | parsed : parsed);
      }
      return null;
    }

    final rawStyle = attributes[CYLPlaceholderItemKey.style];
    var style = CYLPlaceholderStyle.empty;
    if (rawStyle is int && rawStyle >= 0 && rawStyle < CYLPlaceholderStyle.values.length) {
      style = CYLPlaceholderStyle.values[rawStyle];
    } else if (rawStyle is String) {
      style = CYLPlaceholderStyle.values.where((value) => value.name == rawStyle).firstOrNull ?? style;
    }
    final rawSize = attributes[CYLPlaceholderItemKey.animationSize];
    var size = const Size(120, 120);
    if (rawSize is List && rawSize.length == 2) size = Size((rawSize[0] as num).toDouble(), (rawSize[1] as num).toDouble());
    return CYLPlaceholderView(
      style: style,
      title: attributes[CYLPlaceholderItemKey.title] as String?,
      message: attributes[CYLPlaceholderItemKey.message] as String?,
      animationFile: attributes[CYLPlaceholderItemKey.animationURL] as String?,
      animationSize: size,
      titleColor: color(CYLPlaceholderItemKey.titleColor),
      iconColor: color(CYLPlaceholderItemKey.iconColor),
      backgroundColor: color(CYLPlaceholderItemKey.backgroundColor),
      tapHandler: tapHandler,
    );
  }

  /// The built-in icon, used when [image] and [animationFile] are null.
  final CYLPlaceholderStyle style;

  /// The title, or null for none.
  final String? title;

  /// The message below the title, or null for none.
  final String? message;

  /// Replaces the icon.
  final Widget? image;

  /// An animation file played by `CYLAnimationView` (Rive, Lottie, PAG, GIF, SVGA); replaces the icon.
  final String? animationFile;

  /// The options of [animationFile], e.g. Rive's `artboard`, `stateMachine`, `input`.
  final Map<String, Object> animationOptions;

  /// The size of the animation.
  final Size animationSize;

  /// Whether the animation plays.
  final bool animationPlaying;

  /// Whether the animation plays again after each pass (upstream's `animationLoops`).
  final bool animationLoops;

  /// The playback rate, 1 is the file's own speed (upstream's `animationSpeed`).
  final double animationSpeed;

  /// Plays the animation again from the start when it changes (upstream's `animationRestartToken`).
  final int animationRestartToken;

  /// The color of the title and the message, or null for the theme's.
  final Color? titleColor;

  /// The color of the built-in icon, or null for the theme's.
  final Color? iconColor;

  /// The background color, or null for none.
  final Color? backgroundColor;

  /// The style of the title.
  final TextStyle? titleStyle;

  /// The size of the built-in icon.
  final double imageSize;

  /// Called when the placeholder is tapped (retry).
  final VoidCallback? tapHandler;

  /// False: [tapHandler] is ignored.
  final bool tapInteractionEnabled;

  /// The item keys this placeholder was made from, like `itemAttributes` on iOS and Android.
  Map<String, Object> get itemAttributes => {
        CYLPlaceholderItemKey.style: style.name,
        CYLPlaceholderItemKey.title: ?title,
        CYLPlaceholderItemKey.message: ?message,
        CYLPlaceholderItemKey.animationURL: ?animationFile,
      };

  /// Whether the native component draws this view: the native half is on, and nothing asks for what only Flutter can draw
  /// (a Flutter [image], a Flutter [titleStyle] or an [imageSize], a Flutter [backgroundColor] around it).
  bool get _usesNative => CYLPlaceholderNative.enabled && image == null && titleStyle == null;

  /// [color] in sRGB, which the native views read. Converted here: `Color.withValues(colorSpace:)` leaves a Display P3
  /// color's numbers unchanged on some Flutter versions (seen on 3.50.0).
  static Color _sRGB(Color color) {
    if (color.colorSpace != ui.ColorSpace.displayP3) return color;
    double linear(double v) => v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    double encoded(double v) {
      final clamped = v.clamp(0.0, 1.0);
      return clamped <= 0.0031308 ? clamped * 12.92 : 1.055 * math.pow(clamped, 1 / 2.4) - 0.055;
    }

    final r = linear(color.r), g = linear(color.g), b = linear(color.b);
    return Color.from(
      alpha: color.a,
      red: encoded(1.2249401763 * r - 0.2249401763 * g),
      green: encoded(-0.0420569547 * r + 1.0420569547 * g),
      blue: encoded(-0.0196375546 * r - 0.0786360456 * g + 1.0982736001 * b),
    );
  }

  /// [color] as the native views read a hex string: `#RRGGBB` when opaque; with alpha, `#RRGGBBAA` on iOS and `#AARRGGBB`
  /// on Android and HarmonyOS.
  static String _nativeColor(Color color) {
    String hex(int value, int digits) => value.toRadixString(16).padLeft(digits, '0');
    final argb = _sRGB(color).toARGB32();
    final alpha = argb >>> 24;
    final rgb = hex(argb & 0xFFFFFF, 6);
    if (alpha == 0xFF) return '#$rgb';
    return defaultTargetPlatform == TargetPlatform.iOS ? '#$rgb${hex(alpha, 2)}' : '#${hex(alpha, 2)}$rgb';
  }

  @override
  Widget build(BuildContext context) {
    if (_usesNative) {
      return CYLNativePlaceholderView(
        // The native side reads the colors only when the view is created.
        key: ValueKey((titleColor, iconColor)),
        params: {
          ...itemAttributes,
          CYLPlaceholderItemKey.animationSize: [animationSize.width, animationSize.height],
          if (titleColor != null) CYLPlaceholderItemKey.titleColor: _nativeColor(titleColor!),
          if (iconColor != null) CYLPlaceholderItemKey.iconColor: _nativeColor(iconColor!),
          // [EN] The native view plays the animation file of this key, an Android asset (the example copies it into its android/ project).
          // [CN] 原生视图播放此键指定的动画文件，它是 Android 的 asset（示例把它复制进自己的 android/ 工程）。
          if (animationFile != null) 'CYLPlaceholderItemAnimationFilePath': 'asset:$animationFile',
        },
        animationLoops: animationLoops,
        animationSpeed: animationSpeed,
        animationRestartToken: animationRestartToken,
        onTap: tapHandler != null && tapInteractionEnabled ? tapHandler : null,
      );
    }
    final theme = Theme.of(context);
    final textColor = titleColor ?? theme.colorScheme.onSurfaceVariant;
    Widget picture;
    if (animationFile != null) {
      picture = SizedBox(
        width: animationSize.width,
        height: animationSize.height,
        child: CYLAnimationView(
          file: animationFile!,
          options: animationOptions,
          playing: animationPlaying,
          animationLoops: animationLoops,
          animationSpeed: animationSpeed,
          animationRestartToken: animationRestartToken,
        ),
      );
    } else {
      // As on iOS, every style's image is a template tinted by the icon color, except `empty`, which keeps its colors.
      picture = image ??
          (style == CYLPlaceholderStyle.empty
              ? Image.asset(style.assetName, package: 'cyl_table_view_place_holder', width: imageSize, height: imageSize, fit: BoxFit.contain)
              : ImageIcon(AssetImage(style.assetName, package: 'cyl_table_view_place_holder'),
                  size: imageSize, color: iconColor ?? theme.colorScheme.outline));
    }
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        picture,
        if (title != null) ...[
          const SizedBox(height: 16),
          Text(title!, textAlign: TextAlign.center, style: titleStyle ?? theme.textTheme.titleMedium?.copyWith(color: textColor)),
        ],
        if (message != null) ...[
          const SizedBox(height: 8),
          Text(message!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: textColor)),
        ],
      ],
    );
    if (tapHandler != null && tapInteractionEnabled) {
      content = GestureDetector(behavior: HitTestBehavior.opaque, onTap: tapHandler, child: content);
    }
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: content,
    );
  }
}
