import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cyl_tab_bar_controller/cyl_tab_bar_controller.dart';

import '../placeholder/cyl_placeholder_stack.dart';
import '../placeholder/native_backend.dart';

/// The look of the HUD, like the iOS and Android `CYLPlaceholderHUDStyle`.
enum CYLPlaceholderHUDStyle {
  /// Follows the theme's brightness.
  automatic,

  /// A light HUD with dark content.
  light,

  /// A dark HUD with light content.
  dark,

  /// Uses [CYLPlaceholderHUD.foregroundColor] and [CYLPlaceholderHUD.backgroundColor].
  custom,
}

/// What lies behind the HUD, like the iOS and Android `CYLPlaceholderHUDMaskType`.
enum CYLPlaceholderHUDMaskType {
  /// Nothing: touches reach the content below.
  none,

  /// A transparent mask that blocks touches.
  clear,

  /// A black translucent mask.
  black,

  /// A radial gradient mask.
  gradient,

  /// Uses [CYLPlaceholderHUD.maskColor].
  custom,
}

/// Where [CYLPlaceholderHUD.showProgress] shows, like the iOS and Android `CYLPlaceholderHUDProgressStyle`.
enum CYLPlaceholderHUDProgressStyle {
  /// A bar inside the box (the default).
  box,

  /// A thin bar along the top edge, without the box and the status text (the status is its accessibility label). At a
  /// progress of 1, or when dismissed, the bar fills and then hides; a progress of 1 while hidden shows nothing. The native
  /// HarmonyOS HUD does not read this style yet: it keeps the box, and at a progress of 1 it is dismissed.
  topBar,
}

/// What the HUD shows, like the iOS and Android `CYLPlaceholderHUDState`.
enum CYLPlaceholderHUDState {
  /// Not shown.
  hidden,

  /// A spinner.
  loading,

  /// A progress bar.
  progress,

  /// The success icon.
  success,

  /// The error icon.
  error,

  /// The info icon.
  info,

  /// A custom image.
  image,

  /// Your components.
  custom,
}

/// Called after the HUD hid.
typedef CYLPlaceholderHUDDismissCompletion = void Function();

/// The HUD, the Flutter form of the iOS and Android `CYLPlaceholderHUD` (the SVProgressHUD-style API): the model that holds
/// the configuration and the state. Draw it with a [CYLPlaceholderHUDHost] around your content, and call `dispose` with it.
class CYLPlaceholderHUD extends ChangeNotifier {
  /// Creates a hidden HUD.
  CYLPlaceholderHUD() {
    if (CYLPlaceholderNative.enabled) {
      CYLPlaceholderNative.hudChannel.setMethodCallHandler((call) async {
        if (call.method == 'onAction') _actions[call.arguments as String]?.call();
      });
    }
  }

  final Map<String, VoidCallback> _actions = {};

  /// Calls the native HUD (the Android `CYLPlaceholderHUD`) when the native half is on; the Dart state below stays in step, so
  /// `visible`, `state` and `status` mean the same with either.
  void _native(String method, [Map<String, Object?>? arguments]) {
    if (!CYLPlaceholderNative.enabled) return;
    CYLPlaceholderNative.hudChannel.invokeMethod<void>(method, arguments).ignore();
  }

  /// The look.
  CYLPlaceholderHUDStyle style = CYLPlaceholderHUDStyle.automatic;

  /// What lies behind the HUD.
  CYLPlaceholderHUDMaskType maskType = CYLPlaceholderHUDMaskType.none;

  /// The mask color for [CYLPlaceholderHUDMaskType.custom].
  Color maskColor = const Color(0x66000000);

  /// The content color for [CYLPlaceholderHUDStyle.custom].
  Color foregroundColor = Colors.white;

  /// The HUD color for [CYLPlaceholderHUDStyle.custom].
  Color backgroundColor = const Color(0xDD000000);

  /// Where [showProgress] shows: in the box, or as a thin bar along the top edge.
  CYLPlaceholderHUDProgressStyle progressStyle = CYLPlaceholderHUDProgressStyle.box;

  /// The height of the top bar in logical pixels.
  double topBarHeight = 3;

  /// What a screen reader calls the top bar when there is no status (the Dart drawing; this package has no localization).
  String topBarLabel = 'Loading';

  /// The text size.
  double fontSize = 15;

  /// The corner radius.
  double cornerRadius = 14;

  /// The smallest size of the HUD.
  Size minimumSize = const Size(100, 100);

  /// The side of the spinner, icon or animation.
  double animationSize = 56;

  /// The animation file shown while loading, or null for the spinner.
  String? loadingAnimationFileName;

  /// The animation file shown with progress, or null for the progress bar.
  String? progressAnimationFileName;

  /// The animation file shown on success, or null for the icon.
  String? successAnimationFileName;

  /// Replaces the success icon.
  Widget? successImage;

  /// Replaces the error icon.
  Widget? errorImage;

  /// Replaces the info icon.
  Widget? infoImage;

  /// How long [show] and [showProgress] wait before the HUD appears, in seconds; a shorter task never shows it. The native
  /// iOS HUD also waits before a success, error or info mark that follows while nothing is shown yet.
  double graceTimeInterval = 0;

  /// The shortest time a timed HUD stays, in seconds.
  double minimumDismissTimeInterval = 1.5;

  /// The longest time a timed HUD stays, in seconds.
  double maximumDismissTimeInterval = 5;

  /// The fade-in time, in seconds.
  double fadeInAnimationDuration = 0.15;

  /// The fade-out time, in seconds.
  double fadeOutAnimationDuration = 0.15;

  /// True: success and error vibrate.
  bool hapticsEnabled = false;

  CYLPlaceholderHUDState _state = CYLPlaceholderHUDState.hidden;
  String? _status;
  double _progress = 0;
  int _activityCount = 0;
  Widget? _image;
  List<CYLPlaceholderComponent> _components = const [];
  String? _animationFile;
  Timer? _graceTimer;
  Timer? _dismissTimer;
  bool _disposed = false;

  /// Whether [_graceTimer] waits to show a progress.
  bool _progressWaiting = false;

  /// Whether the last progress was shown as the top bar: a changed [progressStyle] counts from the next [showProgress].
  bool _topBarShown = false;

  /// While the top bar fills before it hides, and the dismiss completions waiting for that.
  bool _topBarEnding = false;
  final List<CYLPlaceholderHUDDismissCompletion> _endCompletions = [];

  /// What the HUD shows.
  CYLPlaceholderHUDState get state => _state;

  /// The status text, or null.
  String? get status => _status;

  /// The progress, 0 to 1.
  double get progress => _progress;

  /// Whether the HUD is shown.
  bool get visible => _state != CYLPlaceholderHUDState.hidden;

  bool get _showsTopBar => _state == CYLPlaceholderHUDState.progress && _topBarShown;

  /// How long the full top bar stays before it hides, as on Android.
  static const Duration _topBarFillDuration = Duration(milliseconds: 200);

  /// How many [show] calls are open; [popActivity] ends one.
  int get activityCount => _activityCount;

  /// The image of a timed HUD, or null.
  Widget? get image => _image;

  /// The components of a custom HUD.
  List<CYLPlaceholderComponent> get components => _components;

  /// The animation file in use, or null.
  String? get animationFile => _animationFile;

  /// Shows a spinner (`show`).
  void show() => showWithStatus(null);

  /// Shows a spinner with [status] (`showWithStatus`).
  void showWithStatus(String? status) {
    if (_disposed) return;
    _native('showWithStatus', {'status': status, 'graceTimeInterval': graceTimeInterval});
    _activityCount++;
    void start() {
      _graceTimer = null;
      _present(CYLPlaceholderHUDState.loading, status: status, animation: loadingAnimationFileName);
      _runEndCompletions();
    }

    if (graceTimeInterval > 0 && !visible) {
      _cancelGrace();
      _graceTimer = Timer(Duration(milliseconds: (graceTimeInterval * 1000).round()), start);
    } else {
      start();
    }
  }

  /// Shows a progress bar at [progress], 0 to 1, with [status] (`showProgress`).
  void showProgress(double progress, [String? status]) {
    if (_disposed) return;
    _native('showProgress', {
      'progress': progress,
      'status': status,
      'progressStyle': progressStyle.name,
      'topBarHeight': topBarHeight,
      'graceTimeInterval': graceTimeInterval,
    });
    final value = progress.clamp(0.0, 1.0);
    final topBar = progressStyle == CYLPlaceholderHUDProgressStyle.topBar;
    final ends = topBar && value >= 1;
    // HarmonyOS draws a box for every progress, a 1 included.
    final boxOnly = CYLPlaceholderNative.platformViewBuilder != null;
    // Android cancels a waiting HUD and replaces a box by itself, and a dismiss it posts would also end a HUD shown next.
    final iOS = defaultTargetPlatform == TargetPlatform.iOS;
    // Nothing to finish: a page that loaded before the bar was shown shows no bar.
    if (ends && !visible) {
      // iOS keeps a spinner or box that still waits for its grace time, and would show it later.
      if (boxOnly || (iOS && _graceTimer != null)) {
        _native('dismissWithDelay', {'delay': 0.0});
        _activityCount = 0;
      }
      _cancelGrace();
      _status = null;
      return;
    }
    // The iOS core ends a top bar only when one is shown, and HarmonyOS draws a box, so the box they would leave is dismissed.
    if (ends && (boxOnly || (iOS && !_topBarEnding && !_showsTopBar))) _native('dismissWithDelay', {'delay': 0.0});
    if (ends && _topBarEnding) return;
    _topBarShown = topBar;
    _progress = value;
    if (graceTimeInterval > 0 && !visible) {
      _status = status ?? _status;
      // Only the newest value is kept; the wait does not start again.
      if (_progressWaiting) return;
      _cancelGrace();
      _progressWaiting = true;
      _graceTimer = Timer(Duration(milliseconds: (graceTimeInterval * 1000).round()), () {
        _graceTimer = null;
        _progressWaiting = false;
        _present(CYLPlaceholderHUDState.progress, status: _status, animation: progressAnimationFileName);
        _runEndCompletions();
      });
      return;
    }
    _present(CYLPlaceholderHUDState.progress, status: status ?? _status, animation: progressAnimationFileName);
    if (ends) _dismissDart(0);
    _runEndCompletions();
  }

  /// Changes the status text in place (`setStatus`).
  void setStatus(String? status) {
    _native('setStatus', {'status': status});
    _status = status;
    notifyListeners();
  }

  /// Shows the info icon with [status], then hides (`showInfoWithStatus`).
  void showInfoWithStatus(String? status) => _showTimedNative('showInfoWithStatus', status, () => _showTimed(CYLPlaceholderHUDState.info, infoImage ?? _mark('info'), status));

  /// Shows the success icon with [status], then hides (`showSuccessWithStatus`).
  void showSuccessWithStatus(String? status) => _showTimedNative('showSuccessWithStatus', status,
      () => _showTimed(CYLPlaceholderHUDState.success, successImage ?? _mark('check_circle'), status, animation: successAnimationFileName));

  /// Shows the error icon with [status], then hides (`showErrorWithStatus`).
  void showErrorWithStatus(String? status) =>
      _showTimedNative('showErrorWithStatus', status, () => _showTimed(CYLPlaceholderHUDState.error, errorImage ?? _mark('error'), status));

  static Widget _mark(String name) => ImageIcon(AssetImage('assets/images/$name.png', package: 'cyl_table_view_place_holder'));

  void _showTimedNative(String method, String? status, VoidCallback show) {
    _native(method, {'status': status});
    show();
  }

  /// Shows [image] with [status], then hides (`showImage`).
  void showImage(Widget? image, String? status) => _showTimed(CYLPlaceholderHUDState.image, image, status);

  /// Shows your [components] until [dismiss] (`showComponents`).
  void showComponents(List<CYLPlaceholderComponent> components) {
    if (_disposed) return;
    _actions.clear();
    final maps = <Map<String, Object?>>[];
    for (var i = 0; i < components.length; i++) {
      final action = components[i].action;
      if (action != null) _actions['component-$i'] = action;
      maps.add(components[i].toConfiguration(actionName: 'component-$i'));
    }
    _native('showComponents', {'components': maps});
    _components = components;
    _present(CYLPlaceholderHUDState.custom, status: null, animation: null);
    _runEndCompletions();
  }

  /// Ends one [show]; the HUD hides once every one has ended (`popActivity`).
  void popActivity() {
    _native('popActivity');
    if (_activityCount > 0) _activityCount--;
    if (_activityCount == 0) _dismissDart(0);
  }

  /// Hides at once (`dismiss`).
  void dismiss() => dismissWithDelay(0);

  /// Hides, then calls [completion] (`dismissWithCompletion`).
  void dismissWithCompletion(CYLPlaceholderHUDDismissCompletion? completion) => dismissWithDelay(0, completion);

  /// Hides after [delay] seconds, then calls [completion] (`dismissWithDelay`).
  void dismissWithDelay(double delay, [CYLPlaceholderHUDDismissCompletion? completion]) {
    if (_disposed) return;
    _native('dismissWithDelay', {'delay': delay});
    _dismissDart(delay, completion);
  }

  /// The Dart state of a dismiss: the native HUD already hides itself (a timed one after its time, [popActivity] when the
  /// last activity ends), so it is not called again.
  void _dismissDart(double delay, [CYLPlaceholderHUDDismissCompletion? completion]) {
    if (_disposed) return;
    if (_topBarEnding) {
      if (completion != null) _endCompletions.add(completion);
      return;
    }
    _dismissTimer?.cancel();
    _cancelGrace();
    void hide() {
      _dismissTimer = null;
      _activityCount = 0;
      _state = CYLPlaceholderHUDState.hidden;
      _status = null;
      _image = null;
      notifyListeners();
    }

    _dismissTimer = Timer(Duration(milliseconds: (delay * 1000).round()), () {
      // The top bar fills to the end before it hides.
      if (!_showsTopBar) {
        hide();
        completion?.call();
        return;
      }
      _topBarEnding = true;
      if (completion != null) _endCompletions.add(completion);
      _progress = 1;
      notifyListeners();
      _dismissTimer = Timer(_topBarFillDuration, () {
        hide();
        _topBarEnding = false;
        _runEndCompletions();
      });
    });
  }

  /// Calls the completions of the dismiss that ended. A show calls this last, so a HUD that a completion shows is not
  /// overwritten.
  void _runEndCompletions() {
    final waiting = List.of(_endCompletions);
    _endCompletions.clear();
    for (final completion in waiting) {
      completion();
    }
  }

  void _cancelGrace() {
    _graceTimer?.cancel();
    _graceTimer = null;
    _progressWaiting = false;
  }

  /// How long a timed HUD with [string] stays, in seconds (`displayDurationForString`).
  double displayDurationForString(String? string) =>
      math.min(math.max((string?.length ?? 0) * 0.06 + 0.5, minimumDismissTimeInterval), maximumDismissTimeInterval);

  void _present(CYLPlaceholderHUDState state, {required String? status, required String? animation}) {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _cancelGrace();
    _state = state;
    _status = status;
    _animationFile = animation;
    _image = null;
    // A show during the fill ends that dismissal.
    _topBarEnding = false;
    notifyListeners();
  }

  void _showTimed(CYLPlaceholderHUDState state, Widget? image, String? status, {String? animation}) {
    if (_disposed) return;
    _activityCount = 0;
    _present(state, status: status, animation: animation);
    _image = image;
    notifyListeners();
    if (hapticsEnabled && (state == CYLPlaceholderHUDState.success || state == CYLPlaceholderHUDState.error)) {
      HapticFeedback.mediumImpact();
    }
    _dismissTimer = Timer(Duration(milliseconds: (displayDurationForString(status) * 1000).round()), () => _dismissDart(0));
    _runEndCompletions();
  }

  @override
  void dispose() {
    _disposed = true;
    _graceTimer?.cancel();
    _dismissTimer?.cancel();
    super.dispose();
  }
}

/// Draws a [CYLPlaceholderHUD] over [child]: the mask, then the HUD centered, faded in and out. The HUD is one
/// accessibility element read as its status and announced politely when it appears.
class CYLPlaceholderHUDHost extends StatelessWidget {
  /// Creates a host for [hud] around [child].
  const CYLPlaceholderHUDHost({super.key, required this.hud, required this.child});

  /// The HUD to draw.
  final CYLPlaceholderHUD hud;

  /// The content below the HUD.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The native HUD (the Android CYLPlaceholderHUD) draws itself over the activity: nothing to draw here.
    if (CYLPlaceholderNative.enabled) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        ListenableBuilder(
          listenable: hud,
          builder: (context, _) => _layer(context),
        ),
      ],
    );
  }

  Widget _layer(BuildContext context) {
    final visible = hud.visible;
    final dark = switch (hud.style) {
      CYLPlaceholderHUDStyle.dark => true,
      CYLPlaceholderHUDStyle.light => false,
      CYLPlaceholderHUDStyle.custom => false,
      CYLPlaceholderHUDStyle.automatic => Theme.of(context).brightness == Brightness.light,
    };
    final background = hud.style == CYLPlaceholderHUDStyle.custom ? hud.backgroundColor : (dark ? const Color(0xDD000000) : const Color(0xEEF2F2F7));
    final foreground = hud.style == CYLPlaceholderHUDStyle.custom ? hud.foregroundColor : (dark ? Colors.white : Colors.black87);
    final blocks = hud.maskType != CYLPlaceholderHUDMaskType.none;
    final fade = Duration(milliseconds: ((visible ? hud.fadeInAnimationDuration : hud.fadeOutAnimationDuration) * 1000).round());
    // The mask is the only layer that blocks touches, and only for a mask type other than none; the HUD itself stays in
    // the accessibility tree while it is shown.
    return Positioned.fill(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: fade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: !visible || !blocks, child: DecoratedBox(decoration: _mask())),
            if (visible && hud._showsTopBar)
              _topBar(context)
            else if (visible)
              Center(
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  excludeSemantics: true,
                  label: hud.status,
                  value: hud.state == CYLPlaceholderHUDState.progress ? '${(hud.progress * 100).round()}%' : null,
                  child: _hud(context, background, foreground),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Decoration _mask() => switch (hud.maskType) {
        CYLPlaceholderHUDMaskType.none || CYLPlaceholderHUDMaskType.clear => const BoxDecoration(),
        CYLPlaceholderHUDMaskType.black => const BoxDecoration(color: Color(0x66000000)),
        CYLPlaceholderHUDMaskType.gradient => const BoxDecoration(gradient: RadialGradient(colors: [Color(0x00000000), Color(0x99000000)], radius: 1)),
        CYLPlaceholderHUDMaskType.custom => BoxDecoration(color: hud.maskColor),
      };

  Widget _topBar(BuildContext context) => Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: hud.topBarHeight,
        child: IgnorePointer(
          // Not a live region: a page load would be read out at every step (iOS does not announce the top bar either).
          child: Semantics(
            container: true,
            excludeSemantics: true,
            label: hud.status?.isNotEmpty == true ? hud.status : hud.topBarLabel,
            value: '${(hud.progress * 100).round()}%',
            child: LinearProgressIndicator(
              value: hud.progress,
              minHeight: hud.topBarHeight,
              color: hud.style == CYLPlaceholderHUDStyle.custom ? hud.foregroundColor : Theme.of(context).colorScheme.primary,
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      );

  Widget _hud(BuildContext context, Color background, Color foreground) {
    if (hud.state == CYLPlaceholderHUDState.custom) {
      return Material(
        color: background,
        borderRadius: BorderRadius.circular(hud.cornerRadius),
        child: CYLPlaceholderStackView(components: hud.components),
      );
    }
    final side = hud.animationSize;
    Widget picture;
    final file = hud.animationFile;
    if (file != null) {
      picture = SizedBox(width: side, height: side, child: CYLAnimationView(file: file, playing: true, animationLoops: hud.state == CYLPlaceholderHUDState.loading));
    } else {
      picture = switch (hud.state) {
        CYLPlaceholderHUDState.loading => SizedBox(width: side * 0.6, height: side * 0.6, child: CircularProgressIndicator(color: foreground, strokeWidth: 3)),
        CYLPlaceholderHUDState.progress => SizedBox(width: side * 1.6, child: LinearProgressIndicator(value: hud.progress, color: foreground, backgroundColor: foreground.withValues(alpha: 0.25))),
        _ => IconTheme(data: IconThemeData(size: side * 0.8, color: foreground), child: hud.image ?? const SizedBox.shrink()),
      };
    }
    return Container(
      key: const ValueKey('cyl-hud-box'),
      constraints: BoxConstraints(minWidth: hud.minimumSize.width, minHeight: hud.minimumSize.height, maxWidth: 280),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(hud.cornerRadius)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          picture,
          if (hud.status != null && hud.status!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(hud.status!, textAlign: TextAlign.center, style: TextStyle(color: foreground, fontSize: hud.fontSize, decoration: TextDecoration.none)),
          ],
        ],
      ),
    );
  }
}
