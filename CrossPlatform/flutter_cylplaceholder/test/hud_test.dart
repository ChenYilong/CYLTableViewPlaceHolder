import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cyl_table_view_place_holder/cyl_table_view_place_holder.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(CYLPlaceholderHUD hud, {VoidCallback? onTap}) => MaterialApp(
      home: Scaffold(
        body: CYLPlaceholderHUDHost(
          hud: hud,
          child: Align(alignment: Alignment.topCenter, child: ElevatedButton(onPressed: onTap ?? () {}, child: const Text('below'))),
        ),
      ),
    );

void main() {
  group('CYLPlaceholderHUD model', () {
    test('show / showWithStatus count activities; popActivity hides after the last one', () async {
      final hud = CYLPlaceholderHUD();
      hud.show();
      hud.showWithStatus('Loading');
      expect(hud.state, CYLPlaceholderHUDState.loading);
      expect(hud.status, 'Loading');
      expect(hud.activityCount, 2);
      hud.popActivity();
      expect(hud.visible, isTrue);
      hud.popActivity();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(hud.visible, isFalse);
      hud.dispose();
    });

    test('showProgress clamps to 0...1 and keeps the status; setStatus changes it in place', () {
      final hud = CYLPlaceholderHUD();
      hud.showProgress(1.7, 'Uploading');
      expect(hud.state, CYLPlaceholderHUDState.progress);
      expect(hud.progress, 1);
      hud.showProgress(-1);
      expect(hud.progress, 0);
      expect(hud.status, 'Uploading');
      hud.setStatus('Almost');
      expect(hud.status, 'Almost');
      hud.dispose();
    });

    test('displayDurationForString follows the text length between the minimum and the maximum', () {
      final hud = CYLPlaceholderHUD();
      expect(hud.displayDurationForString(null), 1.5);
      expect(hud.displayDurationForString('x' * 40), closeTo(2.9, 1e-9));
      expect(hud.displayDurationForString('x' * 400), 5);
      hud.dispose();
    });

    test('graceTimeInterval keeps a short task from ever showing the HUD', () async {
      final hud = CYLPlaceholderHUD()..graceTimeInterval = 0.05;
      hud.show();
      expect(hud.visible, isFalse);
      hud.popActivity();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(hud.visible, isFalse);
      hud.show();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(hud.visible, isTrue);
      hud.dispose();
    });

    test('a timed HUD hides by itself; dismissWithCompletion calls the completion', () async {
      final hud = CYLPlaceholderHUD()
        ..minimumDismissTimeInterval = 0.05
        ..maximumDismissTimeInterval = 0.05;
      hud.showSuccessWithStatus('Done');
      expect(hud.state, CYLPlaceholderHUDState.success);
      expect(hud.image, isA<ImageIcon>());
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(hud.visible, isFalse);
      var completed = 0;
      hud.showErrorWithStatus('Oops');
      expect(hud.state, CYLPlaceholderHUDState.error);
      hud.dismissWithCompletion(() => completed++);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(completed, 1);
      expect(hud.visible, isFalse);
      hud.dispose();
    });

    test('a custom image replaces the icon', () {
      final hud = CYLPlaceholderHUD();
      const mine = SizedBox(key: ValueKey('mine'));
      hud.showImage(mine, 'Hi');
      expect(hud.state, CYLPlaceholderHUDState.image);
      expect(hud.image, mine);
      hud.dispose();
    });
  });

  group('CYLPlaceholderHUDHost', () {
    testWidgets('draws the spinner and the status, and is a live accessibility region', (tester) async {
      final semantics = tester.ensureSemantics();
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      hud.showWithStatus('Please wait');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Please wait'), findsOneWidget);
      expect(find.bySemanticsLabel('Please wait'), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel('Please wait')).getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      hud.dispose();
      semantics.dispose();
    });

    testWidgets('progress draws a bar at the progress', (tester) async {
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud));
      hud.showProgress(0.4, 'Uploading');
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.4);
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      hud.dispose();
    });

    testWidgets('success, error and info draw the packaged images', (tester) async {
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud));
      for (final (name, show) in [
        ('check_circle', hud.showSuccessWithStatus),
        ('error', hud.showErrorWithStatus),
        ('info', hud.showInfoWithStatus),
      ]) {
        show(name);
        await tester.pump(const Duration(milliseconds: 300));
        final image = AssetImage('assets/images/$name.png', package: 'cyl_table_view_place_holder');
        expect(tester.widget<ImageIcon>(find.byType(ImageIcon)).image, image);
        await tester.runAsync(() async => expect((await rootBundle.load(image.keyName)).lengthInBytes, greaterThan(0)));
      }
      // The control: a wrong name is not found, so the load above can fail.
      final missing = await tester.runAsync(() async {
        try {
          await rootBundle.load('packages/cyl_table_view_place_holder/assets/images/no_such.png');
          return false;
        } on FlutterError {
          return true;
        }
      });
      expect(missing, isTrue);
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      hud.dispose();
    });

    testWidgets('topBar: a thin bar along the top fills to the progress, without the box or the status text', (tester) async {
      final semantics = tester.ensureSemantics();
      final hud = CYLPlaceholderHUD()
        ..progressStyle = CYLPlaceholderHUDProgressStyle.topBar
        ..topBarHeight = 5;
      await tester.pumpWidget(_host(hud));
      hud.showProgress(0.4, 'Uploading');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final bar = find.byType(LinearProgressIndicator);
      expect(tester.widget<LinearProgressIndicator>(bar).value, 0.4);
      expect(tester.getRect(bar), Rect.fromLTWH(0, 0, tester.getSize(find.byType(Scaffold)).width, 5));
      expect(find.text('Uploading'), findsNothing, reason: 'no box');
      expect(find.byKey(const ValueKey('cyl-hud-box')), findsNothing);
      expect(find.bySemanticsLabel('Uploading'), findsOneWidget);
      hud.showProgress(0.7);
      await tester.pump();
      expect(tester.widget<LinearProgressIndicator>(bar).value, 0.7);
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 10));
      expect(tester.widget<LinearProgressIndicator>(bar).value, 1, reason: 'a dismiss fills the bar first');
      await tester.pump(const Duration(milliseconds: 400));
      expect(bar, findsNothing);
      expect(hud.visible, isFalse);
      hud.dispose();
      semantics.dispose();
    });

    testWidgets('topBar: progress 1 fills and hides; 1 while hidden shows nothing; a new progress keeps the bar', (tester) async {
      final hud = CYLPlaceholderHUD()..progressStyle = CYLPlaceholderHUDProgressStyle.topBar;
      await tester.pumpWidget(_host(hud));
      hud.showProgress(1);
      await tester.pump();
      expect(hud.visible, isFalse);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      hud.showProgress(0.5);
      hud.showProgress(1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(hud.visible, isTrue);
      hud.showProgress(0.2);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.2);
      hud.showProgress(1);
      await tester.pump(const Duration(milliseconds: 400));
      expect(hud.visible, isFalse);
      var completed = 0;
      hud.showProgress(0.3);
      hud.dismissWithCompletion(() => completed++);
      await tester.pump(const Duration(milliseconds: 10));
      expect(completed, 0, reason: 'the bar is still filling');
      await tester.pump(const Duration(milliseconds: 400));
      expect(completed, 1);
      hud.dispose();
    });

    testWidgets('topBar: every dismiss completion runs once, also with a second dismiss or a new progress during the fill', (tester) async {
      final hud = CYLPlaceholderHUD()..progressStyle = CYLPlaceholderHUDProgressStyle.topBar;
      await tester.pumpWidget(_host(hud));
      for (final again in <void Function()>[() => hud.dismiss(), () => hud.showProgress(1), () => hud.showProgress(0.2)]) {
        final done = <String>[];
        hud.showProgress(0.5);
        hud.dismissWithCompletion(() => done.add('first'));
        await tester.pump(const Duration(milliseconds: 50));
        again();
        hud.dismissWithCompletion(() => done.add('second'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(done, ['first', 'second']);
        expect(hud.visible, isFalse);
      }
      // A new progress during the fill ends that dismissal: its completion runs and the bar stays.
      var completed = 0;
      hud.showProgress(0.5);
      hud.dismissWithCompletion(() => completed++);
      await tester.pump(const Duration(milliseconds: 50));
      hud.showProgress(0.2);
      expect(completed, 1);
      await tester.pump(const Duration(milliseconds: 400));
      expect(hud.visible, isTrue);
      expect(completed, 1);
      hud.dispose();
    });

    testWidgets('graceTimeInterval delays the top bar, keeps the newest value and shows nothing for a quick page', (tester) async {
      final hud = CYLPlaceholderHUD()
        ..progressStyle = CYLPlaceholderHUDProgressStyle.topBar
        ..graceTimeInterval = 0.3;
      await tester.pumpWidget(_host(hud));
      hud.showProgress(0.1);
      await tester.pump(const Duration(milliseconds: 100));
      hud.showProgress(1);
      await tester.pump(const Duration(milliseconds: 400));
      expect(hud.visible, isFalse, reason: 'loaded within the grace time');
      hud.showProgress(0.1);
      await tester.pump(const Duration(milliseconds: 200));
      hud.showProgress(0.6, 'Loading page');
      expect(hud.visible, isFalse);
      await tester.pump(const Duration(milliseconds: 150));
      expect(hud.visible, isTrue, reason: 'the wait did not start again');
      expect((hud.progress, hud.status), (0.6, 'Loading page'));
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      // A spinner still waiting does not replace a bar asked for after it.
      hud.showWithStatus('Wait');
      hud.showProgress(0.4);
      await tester.pump(const Duration(milliseconds: 500));
      expect(hud.state, CYLPlaceholderHUDState.progress);
      hud.dispose();
    });

    testWidgets('a progress style changed while a box shows takes effect at the next showProgress', (tester) async {
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud));
      hud.showProgress(0.4);
      await tester.pump();
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.topBar;
      hud.setStatus('Still the box');
      await tester.pump();
      expect(find.byKey(const ValueKey('cyl-hud-box')), findsOneWidget);
      hud.showProgress(0.5);
      await tester.pump();
      expect(find.byKey(const ValueKey('cyl-hud-box')), findsNothing);
      hud.dispose();
    });

    testWidgets('topBar: a show made by an interrupted completion keeps its own mark and timer', (tester) async {
      final hud = CYLPlaceholderHUD()..progressStyle = CYLPlaceholderHUDProgressStyle.topBar;
      hud.showProgress(0.5);
      hud.dismissWithCompletion(() => hud.showSuccessWithStatus('Saved'));
      await tester.pump(const Duration(milliseconds: 20));
      hud.showErrorWithStatus('Offline');
      expect(hud.state, CYLPlaceholderHUDState.success);
      expect(hud.status, 'Saved');
      expect(((hud.image! as ImageIcon).image! as AssetImage).assetName, 'assets/images/check_circle.png');
      await tester.pump(const Duration(seconds: 6));
      expect(hud.visible, isFalse);

      hud.showProgress(0.5);
      hud.dismissWithCompletion(hud.show);
      await tester.pump(const Duration(milliseconds: 20));
      hud.showErrorWithStatus('Offline');
      expect(hud.state, CYLPlaceholderHUDState.loading);
      await tester.pump(const Duration(seconds: 6));
      expect(hud.visible, isTrue, reason: 'the timer of the error mark must not end the spinner');
      hud.dispose();
    });

    testWidgets('topBar: a hidden HUD forgets its status, so the next bar is read with topBarLabel', (tester) async {
      final handle = tester.ensureSemantics();
      final hud = CYLPlaceholderHUD()..progressStyle = CYLPlaceholderHUDProgressStyle.topBar;
      await tester.pumpWidget(_host(hud));
      hud.showSuccessWithStatus('Saved');
      await tester.pump(const Duration(seconds: 6));
      expect(hud.visible, isFalse);
      expect(hud.status, isNull);
      hud.showProgress(0.1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel('Saved'), findsNothing);
      expect(find.bySemanticsLabel(hud.topBarLabel), findsOneWidget);
      hud.dismiss();
      await tester.pump(const Duration(seconds: 1));

      // A progress that ends inside its grace time never reaches the hide.
      hud
        ..graceTimeInterval = 0.3
        ..showProgress(0.2, 'Old')
        ..showProgress(1);
      expect(hud.status, isNull);
      await tester.pump(const Duration(seconds: 1));
      hud.dispose();
      handle.dispose();
    });

    testWidgets('topBar: does not announce its changes, and its label can be set', (tester) async {
      final semantics = tester.ensureSemantics();
      final hud = CYLPlaceholderHUD()
        ..progressStyle = CYLPlaceholderHUDProgressStyle.topBar
        ..topBarLabel = 'Chargement';
      await tester.pumpWidget(_host(hud));
      hud.showProgress(0.4);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final node = tester.getSemantics(find.bySemanticsLabel('Chargement'));
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isFalse);
      hud.dispose();
      semantics.dispose();
    });

    testWidgets('a mask blocks touches below; maskType none lets them through', (tester) async {
      var taps = 0;
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud, onTap: () => taps++));
      hud.show();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('below'), warnIfMissed: false);
      expect(taps, 1, reason: 'maskType none: the touch reaches the content');
      hud.maskType = CYLPlaceholderHUDMaskType.black;
      hud.show();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('below'), warnIfMissed: false);
      expect(taps, 1, reason: 'a mask blocks the touch');
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      hud.dispose();
    });

    testWidgets('showComponents draws the components of a stack', (tester) async {
      final hud = CYLPlaceholderHUD();
      await tester.pumpWidget(_host(hud));
      hud.showComponents([CYLPlaceholderComponent.hint('Custom hint'), CYLPlaceholderComponent.button('OK')]);
      await tester.pump(const Duration(milliseconds: 300));
      expect(hud.state, CYLPlaceholderHUDState.custom);
      expect(find.text('Custom hint'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
      hud.dismiss();
      await tester.pump(const Duration(milliseconds: 400));
      hud.dispose();
    });
  });
}
