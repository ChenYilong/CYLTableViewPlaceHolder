import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:cyl_tab_bar_controller/cyl_tab_bar_controller.dart';

import 'component.dart';
import 'native_refresh.dart';
import 'refresh_types.dart';

/// Describes a Rive file that draws a refresh indicator, with the names of the iOS and Android `CYLRefreshRiveStyle`.
///
/// The file is played by CYLTabBarController's `CYLAnimationView` (no Rive library here), so only what its contract can
/// express is applied: the file, [artboardName], [stateMachineName], [loadingBoolean] (as the `input` option) and
/// [releaseTrigger] (as `triggerInput`), plus scrubbing the file with the pull. The other inputs are kept as data and need
/// an upstream request (see docs/Refresh-Library-Parity.md).
class CYLRefreshRiveStyle {
  /// Creates a style for the Rive file [fileURL] (a file name in the app, a path or a URL).
  CYLRefreshRiveStyle({
    required this.fileURL,
    this.artboardName,
    this.stateMachineName,
    this.triggerOffset = 180,
    this.minimumHeight = 0,
    this.fitsWidth = false,
    this.pullInput,
    this.pullInputMinimum = 0,
    this.pullInputMaximum = 100,
    this.pullInputStart = 0,
    this.pullInputRefreshingValue = -1,
    this.releaseTrigger,
    this.finishTrigger,
    this.restartTrigger,
    this.finishTimeout = 1.5,
    this.loadingBoolean,
    this.loadingNumber,
    this.loadingNumberMaximum = 99,
    this.loadingNumberFinished = 100,
    this.loadingNumberDuration = 2,
    this.pullAnimation,
    this.triggerAnimation,
    this.loadingAnimation,
    this.idleAnimation,
    this.drawnTable,
  });

  /// The Rive file.
  final String fileURL;

  /// The artboard to draw, or null for the file's default.
  String? artboardName;

  /// The state machine to play, or null.
  String? stateMachineName;

  /// The pull, in logical pixels, that arms the refresh.
  double triggerOffset;

  /// The smallest height of the indicator.
  double minimumHeight;

  /// True: the artboard fits the width instead of covering the area (kept as data: upstream's view covers).
  bool fitsWidth;

  /// The number input the pull is written to (kept as data: needs an upstream request).
  String? pullInput;

  /// The pull input's value at no pull.
  double pullInputMinimum;

  /// The pull input's value at the full pull.
  double pullInputMaximum;

  /// The pull input's first value.
  double pullInputStart;

  /// The pull input's value while refreshing, -1 to keep the last.
  double pullInputRefreshingValue;

  /// The trigger fired on release; passed as the `triggerInput` option.
  String? releaseTrigger;

  /// The trigger fired when refreshing ends (kept as data).
  String? finishTrigger;

  /// The trigger fired to start over (kept as data).
  String? restartTrigger;

  /// The finish rule (docs/Refresh-Library-Parity.md): the longest the header stays at its refreshing height after the refresh ends, so the end of
  /// the animation ([finishTrigger] or the [loadingNumber] finished value) plays; also the default `finishDuration` of the Rive headers and footers,
  /// because Dart decides when the slot collapses.
  double finishTimeout;

  /// The boolean set while loading; passed as the `input` option.
  String? loadingBoolean;

  /// The number input that counts while loading (kept as data).
  String? loadingNumber;

  /// The loading number's value before the end (kept as data).
  double loadingNumberMaximum;

  /// The loading number's value at the end (kept as data).
  double loadingNumberFinished;

  /// How long the loading number counts, in seconds (kept as data).
  double loadingNumberDuration;

  /// The options of `CYLAnimationView` this style asks for.
  /// The linear animation scrubbed with the pull (for a file without a state machine).
  String? pullAnimation;

  /// The linear animation that plays when the pull passes the trigger offset.
  String? triggerAnimation;

  /// The linear animation that plays while refreshing.
  String? loadingAnimation;

  /// The linear animation shown at rest (and scrubbed with the pull when there is no [pullAnimation]).
  String? idleAnimation;

  /// The drawn-height table (`riveDrawnTable`, docs/Refresh-Library-Parity.md, "Rive drawn-height table"): `[pullInput, drawnFraction]` pairs sorted
  /// by input, where pullInput is the value sent to the state-machine input (after [pullInputMinimum], [pullInputMaximum] and [pullInputStart]) and
  /// drawnFraction (0..1) is the part of the header height, from the top, that shows the art; linear between pairs, the first or last fraction
  /// beyond them. Null or empty does not clip. Applied by the native `rive` style only (the Dart-drawn indicator keeps it as data).
  List<List<double>>? drawnTable;

  /// The options of the file for `CYLAnimationView` at rest; see [animationOptionsFor] while refreshing.
  Map<String, Object> get animationOptions => animationOptionsFor(refreshing: false);

  /// The options of the file: the linear animation to play (`animation`, upstream's Rive option) for the phase.
  Map<String, Object> animationOptionsFor({required bool refreshing}) => {
        'animation': ?(refreshing ? (loadingAnimation ?? idleAnimation ?? pullAnimation) : (idleAnimation ?? pullAnimation)),
        ..._stateMachineOptions,
      };

  /// The creation parameters of the native `rive` style (`style: 'rive'`; docs/Refresh-Library-Parity.md, "The rive style: creation
  /// parameters"): `riveFile` is [fileURL] and every other `rive...` key is this style's field of the same name. Only what the style sets is
  /// sent (numbers of an input group only with that input), so the native defaults stay for the rest. Lengths are logical pixels.
  Map<String, Object?> get nativeParameters => {
        'riveFile': fileURL,
        'riveArtboard': ?artboardName,
        'riveStateMachine': ?stateMachineName,
        'riveTriggerOffset': triggerOffset,
        if (minimumHeight > 0) 'riveMinimumHeight': minimumHeight,
        if (fitsWidth) 'riveFitsWidth': true,
        if (pullInput != null) ...{
          'rivePullInput': pullInput,
          'rivePullInputMinimum': pullInputMinimum,
          'rivePullInputMaximum': pullInputMaximum,
          'rivePullInputStart': pullInputStart,
          if (pullInputRefreshingValue >= 0) 'rivePullInputRefreshingValue': pullInputRefreshingValue,
        },
        'riveReleaseTrigger': ?releaseTrigger,
        'riveFinishTrigger': ?finishTrigger,
        'riveRestartTrigger': ?restartTrigger,
        if (finishTimeout != 1.5) 'riveFinishTimeout': finishTimeout,
        'riveLoadingBoolean': ?loadingBoolean,
        if (loadingNumber != null) ...{
          'riveLoadingNumber': loadingNumber,
          'riveLoadingNumberMaximum': loadingNumberMaximum,
          'riveLoadingNumberFinished': loadingNumberFinished,
          'riveLoadingNumberDuration': loadingNumberDuration,
        },
        'rivePullAnimation': ?pullAnimation,
        'riveTriggerAnimation': ?triggerAnimation,
        'riveLoadingAnimation': ?loadingAnimation,
        'riveIdleAnimation': ?idleAnimation,
        if (drawnTable != null && drawnTable!.isNotEmpty) 'riveDrawnTable': drawnTable,
      };

  Map<String, Object> get _stateMachineOptions => {
        'artboard': ?artboardName,
        'stateMachine': ?stateMachineName,
        'input': ?loadingBoolean,
        'triggerInput': ?releaseTrigger,
      };
}

/// The progress of the file for a pull: 0 at rest, 1 when the pull reaches the style's trigger offset.
double cylRefreshRiveProgress(CYLRefreshRiveStyle style, double dragOffset) =>
    style.triggerOffset <= 0 ? 0 : math.min(1, math.max(0, dragOffset / style.triggerOffset));

/// Draws a Rive style for a component: the file is scrubbed with the pull, then plays while refreshing.
class CYLRefreshRiveIndicator extends StatefulWidget {
  /// Creates an indicator for [component] with [style].
  const CYLRefreshRiveIndicator({super.key, required this.component, required this.style});

  /// The component the indicator draws for.
  final CYLRefreshComponent component;

  /// The Rive file and its inputs.
  final CYLRefreshRiveStyle style;

  @override
  State<CYLRefreshRiveIndicator> createState() => _CYLRefreshRiveIndicatorState();
}

class _CYLRefreshRiveIndicatorState extends State<CYLRefreshRiveIndicator> {
  final CYLAnimationController _controller = CYLAnimationController();
  CYLRefreshPhase? _lastPhase;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    widget.component.addListener(_changed);
  }

  @override
  void dispose() {
    widget.component.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final component = widget.component;
    final phase = component.phase;
    final refreshing = component.isRefreshing;
    if (refreshing != _refreshing && widget.style.loadingAnimation != null && mounted) {
      setState(() => _refreshing = refreshing);
    }
    if (phase == CYLRefreshPhase.refreshing && _lastPhase != CYLRefreshPhase.refreshing) {
      _controller.play();
    } else if (component.state == CYLRefreshState.pulling || phase == CYLRefreshPhase.idle) {
      _controller.stopAtProgress(cylRefreshRiveProgress(widget.style, component.dragOffset));
    }
    _lastPhase = phase;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        height: math.max(widget.style.minimumHeight, widget.component.expandHeight),
        child: CYLAnimationView(
          file: widget.style.fileURL,
          options: widget.style.animationOptionsFor(refreshing: _refreshing),
          drivesAnimationPlayback: false,
          controller: _controller,
        ),
      ),
    );
  }
}

/// The default `finishDuration` of a Rive header or footer: the style's [CYLRefreshRiveStyle.finishTimeout] (1.5 s), not the component's 600 ms, so the
/// end of the animation plays before Dart collapses the slot. A style with no [CYLRefreshRiveStyle.finishTrigger] and no
/// [CYLRefreshRiveStyle.loadingNumber] has no end part: the component's own default stays.
Duration _riveFinishDuration(CYLRefreshRiveStyle style) =>
    style.finishTrigger != null || style.loadingNumber != null ? Duration(milliseconds: (style.finishTimeout * 1000).round()) : const Duration(milliseconds: 600);

/// A header drawn by a Rive file (`CYLRefreshRiveHeader`).
class CYLRefreshRiveHeader extends CYLRefreshHeader {
  /// Creates a header for [style]; its [CYLRefreshRiveStyle.triggerOffset] is the expand height.
  CYLRefreshRiveHeader({required this.style, super.refreshingHandler, Duration? finishDuration, super.scrollMode, super.triggersWhenReached})
      : super(expandHeight: style.triggerOffset, finishDuration: finishDuration ?? _riveFinishDuration(style));

  /// The Rive file and its inputs.
  final CYLRefreshRiveStyle style;

  @override
  Widget buildIndicator(BuildContext context) => CYLRefreshRiveIndicator(component: this, style: style);
}

/// A footer drawn by a Rive file (`CYLRefreshDrawnFooter`).
class CYLRefreshDrawnFooter extends CYLRefreshBackFooter {
  /// Creates a footer for [style]; its [CYLRefreshRiveStyle.triggerOffset] is the expand height.
  CYLRefreshDrawnFooter({required this.style, super.refreshingHandler, Duration? finishDuration, super.scrollMode, super.loadsAfterNoMoreData})
      : super(expandHeight: style.triggerOffset, finishDuration: finishDuration ?? _riveFinishDuration(style));

  /// The Rive file and its inputs.
  final CYLRefreshRiveStyle style;

  @override
  Widget buildIndicator(BuildContext context) => CYLRefreshRiveIndicator(component: this, style: style);
}

/// A header drawn by the native `rive` style (creation parameter `style: 'rive'` and the `rive...` keys of
/// [CYLRefreshRiveStyle.nativeParameters]) when the native half is on; otherwise the Dart-drawn [CYLRefreshRiveHeader]. The native view is
/// classic with one log line when the optional Rive runtime, the file or a `riveFile` is missing. On iOS the native `rive` style is not available in
/// this release (no SwiftPM build contains it: `Package.swift` excludes `CYLRefresh/Custom/Rive`, and the `Rive` package trait does not add it), so the
/// classic header is shown; use the Dart-drawn [CYLRefreshRiveHeader] there (on iOS it needs the `Rive` trait of CYLTabBarController-Swift in the app, see the README). On Android it needs the `:merged-rive` module, which is not on Maven
/// Central in this release: build `:merged-rive` from the CYLTableViewPlaceHolder repository, `publishToMavenLocal`. [CYLRefreshRiveStyle.fileURL] is an absolute path or the name of an app asset (`Bow`, `Bow.riv` or
/// `assets/animations/Bow.riv` all find a Flutter asset of that name).
class CYLRefreshRiveNativeHeader extends CYLRefreshRiveHeader {
  /// Creates a header for [style].
  CYLRefreshRiveNativeHeader({required super.style, super.refreshingHandler, super.finishDuration, super.scrollMode, super.triggersWhenReached});

  @override
  Widget buildIndicator(BuildContext context) => CYLNativeRefreshIndicator.supports(this)
      ? CYLNativeRefreshIndicator(component: this, style: 'rive', riveParameters: style.nativeParameters)
      : super.buildIndicator(context);
}

/// A footer drawn by the native `rive` style, the footer of [CYLRefreshRiveNativeHeader] (the header drawn upside down). On iOS the native
/// `rive` style is not available in this release and the classic footer is shown; use the Dart-drawn [CYLRefreshDrawnFooter] there (on iOS it needs the `Rive` trait of CYLTabBarController-Swift in the app, see the README).
class CYLRefreshRiveNativeFooter extends CYLRefreshDrawnFooter {
  /// Creates a footer for [style].
  CYLRefreshRiveNativeFooter({required super.style, super.refreshingHandler, super.finishDuration, super.scrollMode, super.loadsAfterNoMoreData});

  @override
  Widget buildIndicator(BuildContext context) => CYLNativeRefreshIndicator.supports(this)
      ? CYLNativeRefreshIndicator(component: this, style: 'rive', riveParameters: style.nativeParameters)
      : super.buildIndicator(context);
}
