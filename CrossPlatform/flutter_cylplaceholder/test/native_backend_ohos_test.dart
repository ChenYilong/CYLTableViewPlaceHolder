import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cyl_table_view_place_holder/cyl_table_view_place_holder.dart';
import 'package:flutter_test/flutter_test.dart';

/// The hook that `cyl_table_view_place_holder_ohos` (HarmonyOS, UNVERIFIED) fills: a `platformViewBuilder` gives the placeholder view and
/// the placeholder stack their native platform view on a platform this package has no view class for, and keeps the refresh in Dart.
/// The builder here stands in for `OhosView`, which only the Flutter of HarmonyOS has.
void main() {
  late List<String> viewTypes;
  late List<Map<String, Object?>> params;

  setUp(() {
    viewTypes = [];
    params = [];
    CYLPlaceholderNative.override = true;
    CYLPlaceholderNative.platformViewBuilder = (viewType, creationParams, onCreated) {
      viewTypes.add(viewType);
      params.add(creationParams);
      return SizedBox(key: ValueKey(viewType));
    };
  });

  tearDown(() {
    CYLPlaceholderNative.platformViewBuilder = null;
    CYLPlaceholderNative.override = null;
  });

  testWidgets('the placeholder view and the stack use the builder on a platform with no view class of its own', (tester) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    await tester.pumpWidget(MaterialApp(
      home: Column(children: [
        SizedBox(height: 200, child: CYLPlaceholderView(style: CYLPlaceholderStyle.error, title: 'Failed')),
        SizedBox(height: 300, child: CYLPlaceholderStackView(components: [CYLPlaceholderComponent.hint('Hi')])),
      ]),
    ));
    expect(viewTypes, contains(CYLPlaceholderNative.viewType));
    expect(viewTypes, contains('flutter_cylplaceholder/CYLPlaceholderStackView'));
    final view = params[viewTypes.indexOf(CYLPlaceholderNative.viewType)];
    expect(view['tappable'], isFalse);
    expect(view.containsKey('animationLoops'), isTrue);
    expect((params[viewTypes.indexOf('flutter_cylplaceholder/CYLPlaceholderStackView')]['components'] as List).length, 1);
    // Reset here too: Flutter 3.47 checks the debug variables before the tear-downs run.
    debugDefaultTargetPlatformOverride = null;
  });

  test('the builder makes the native half count as on, and keeps the refresh in Dart', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    CYLPlaceholderNative.override = null;
    // flutter test sets FLUTTER_TEST, so the native half is off here whatever the platform; the override below stands in for a real run.
    expect(CYLPlaceholderNative.enabled, isFalse);
    CYLPlaceholderNative.override = true;
    expect(CYLPlaceholderNative.enabled, isTrue);
    expect(CYLPlaceholderNative.refreshEnabled, isFalse, reason: 'the ArkTS refresh cannot wrap content Flutter draws');
    CYLPlaceholderNative.platformViewBuilder = null;
    expect(CYLPlaceholderNative.refreshEnabled, isTrue, reason: 'without a builder the old rule holds');
  });

  testWidgets('Android and iOS keep their own platform views even with a builder registered', (tester) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      debugDefaultTargetPlatformOverride = platform;
      await tester.pumpWidget(MaterialApp(home: SizedBox(height: 200, child: CYLPlaceholderView(style: CYLPlaceholderStyle.error, title: 'x'))));
      expect(viewTypes, isEmpty, reason: '$platform');
    }
    // Reset here too: Flutter 3.47 checks the debug variables before the tear-downs run.
    debugDefaultTargetPlatformOverride = null;
  });
}
