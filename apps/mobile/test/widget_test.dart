import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprig/experiment.dart';
import 'package:sprig/main.dart';
import 'package:sprig/journal.dart';
import 'package:sprig/dock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Observation> rows;
  setUpAll(() async {
    rows = readFixture(await rootBundle.loadString(fixtureAsset));
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    for (final family in ['fraunces', 'manrope', 'inter', 'jetbrainsmono']) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family/$family.ttf'))).load();
    }
  });

  Future<void> open(
    WidgetTester t,
    double width, {
    ThemeMode mode = ThemeMode.light,
    double scale = 1,
    bool reduce = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 820);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: reduce);
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
      t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });
    await t.pumpWidget(
      RepaintBoundary(
        key: const Key('capture'),
        child: Sprig(rows: rows, mode: mode, book: Journal()),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target.first);
    await t.tap(target.first);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> capture(WidgetTester t, String name) async {
    final dir = Platform.environment['SPRIG_SCREENSHOTS'];
    if (dir == null) return;
    await t.runAsync(() async {
      final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('capture')),
      );
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(dir).createSync(recursive: true);
      await File('$dir/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final width in [360, 390, 768]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('complete offline lesson at $width in ${mode.name}', (
        t,
      ) async {
        await open(t, width.toDouble(), mode: mode, reduce: true);
        final label = '$width-${mode.name}';
        expect(find.text('Can you predict the next hour?'), findsOneWidget);
        await capture(t, '$label-opening');
        await tap(t, find.text('Try the forecast'));
        await tap(t, find.text('09:00 · Due'));
        expect(find.text('Available at 10:00'), findsNWidgets(2));
        await tap(t, find.text('Casual'));
        expect(
          find.textContaining(' = ${rows[56].total} rentals'),
          findsOneWidget,
        );
        await tap(t, find.text('Close'));
        await tap(t, find.text('10:00 · End'));
        expect(find.text('${rows[56].casual} rentals'), findsOneWidget);
        await tap(t, find.text('Make a prediction'));
        await tap(t, find.text('Rise'));
        await tap(t, find.text('Keep prediction'));
        await tap(t, find.text('Remove both late inputs'));
        expect(
          t
              .widgetList<SwitchListTile>(find.byType(SwitchListTile))
              .every((s) => !s.value),
          isTrue,
        );
        await tap(t, find.text('Undo'));
        expect(
          t
              .widgetList<SwitchListTile>(find.byType(SwitchListTile))
              .every((s) => s.value),
          isTrue,
        );
        await tap(t, find.text('Remove both late inputs'));
        await tap(t, find.text('Run variation locally'));
        expect(find.textContaining('rose by 5.86'), findsOneWidget);
        await capture(t, '$label-comparison');
        await tap(t, find.byTooltip('Next observation'));
        expect(find.textContaining(rows[57].dateLabel), findsOneWidget);
        expect(find.textContaining('counts: Rise.'), findsOneWidget);
        expect(find.text('0.00 rentals/hour'), findsOneWidget);
      });
    }
  }
  testWidgets('keyboard clock, dragging and skip at 200% text size', (t) async {
    await open(t, 360, scale: 2, reduce: true);
    await tap(t, find.text('Try the forecast'));
    final slider = find.byType(Slider);
    await t.ensureVisible(slider);
    await t.drag(slider, const Offset(-100, 0));
    await t.pumpAndSettle();
    expect(t.widget<DockFigure>(find.byType(DockFigure)).minutes, lessThan(60));
    for (
      var i = 0;
      i < 15 &&
          FocusManager.instance.primaryFocus?.context
                  ?.findAncestorWidgetOfExactType<Slider>() ==
              null;
      i++
    ) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }
    final before = t.widget<DockFigure>(find.byType(DockFigure)).minutes;
    await t.sendKeyEvent(
      before > 0 ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
    );
    await t.pumpAndSettle();
    expect(
      t.widget<DockFigure>(find.byType(DockFigure)).minutes,
      isNot(before),
    );
    await tap(t, find.text('Make a prediction'));
    await tap(t, find.text('Skip prediction'));
    await tap(t, find.text('Run variation locally'));
    expect(find.text('Prediction skipped.'), findsOneWidget);
    await tap(t, find.byTooltip('Calculation & source'));
    expect(find.textContaining('QR decomposition'), findsOneWidget);
  });
  testWidgets('finish a variation with keyboard alone', (t) async {
    await open(t, 390);
    Future<void> activate(String label) async {
      for (var moves = 0; moves < 32; moves++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        final focus = FocusManager.instance.primaryFocus?.context;
        if (focus == null) continue;
        var matches = false;
        focus.visitAncestorElements((element) {
          if (element.widget is! ButtonStyleButton) return true;
          matches = find
              .descendant(
                of: find.byWidget(element.widget),
                matching: find.text(label),
              )
              .evaluate()
              .isNotEmpty;
          return false;
        });
        if (!matches) continue;
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        return;
      }
      fail('Keyboard traversal could not activate $label');
    }

    for (final label in [
      'Try the forecast',
      '09:00 · Due',
      'Make a prediction',
      'Rise',
      'Keep prediction',
      'Remove both late inputs',
      'Run variation locally',
    ]) {
      await activate(label);
    }
    expect(find.textContaining('rose by 5.86'), findsOneWidget);
    expect(find.textContaining('counts: Rise.'), findsOneWidget);
  });
  testWidgets('evidence and history remain usable at 200% text', (t) async {
    await open(t, 360, scale: 2, reduce: true);
    await tap(t, find.text('Try the forecast'));
    await tap(t, find.text('Make a prediction'));
    await tap(t, find.text('Rise'));
    await tap(t, find.text('Keep prediction'));
    await tap(t, find.text('Remove both late inputs'));
    await tap(t, find.text('Run variation locally'));
    await tap(t, find.text('Local evidence summary'));
    final rationale = find.byKey(const ValueKey('reason-2'));
    await t.ensureVisible(rationale);
    await t.enterText(rationale, 'Only calendar data is available.');
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Branch history'));
    await tap(t, find.text('Revision 1 · Weekend + casual + registered'));
    expect(find.text('Open saved comparison'), findsNothing);
    await tap(t, find.byTooltip('Branch history'));
    await tap(t, find.text('Revision 2 · Weekend'));
    await tap(t, find.text('Local evidence summary'));
    expect(find.text('Only calendar data is available.'), findsOneWidget);
    await capture(t, 'm2-evidence-large-text');
    expect(t.takeException(), isNull);
  });
}
