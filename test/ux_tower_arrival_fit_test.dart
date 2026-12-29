// The arrival pop-in fits (v2.10.161, issue #1376): under the header's chips,
// a panel of many rows (a late floor at Heat 5, French) scrolls, stays until
// "Got it", and shows its last row; a short one stays as it was.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/pump.dart';

List<TowerFloorEffect> _rows(int n) => [
      for (var i = 0; i < n; i++)
        const TowerFloorEffect(
            kind: TowerFloorEffectKind.heat,
            nameKey: 'tower_arrival_ambush',
            lineKey: 'tower_arrival_ambush_line',
            red: true),
    ];

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  final shots = Platform.environment['UX_SHOTS'];

  Future<GlobalKey> show(WidgetTester tester, int rows, AppLanguage lang,
      {required VoidCallback onClose}) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 740));
    final boundary = GlobalKey();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
        () => container.read(appLanguageProvider.notifier).setLanguage(lang));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
            key: boundary,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                home: Scaffold(
                    body: Stack(children: [
                  Positioned.fill(
                      child: TowerArrival(
                          floor: 15, effects: _rows(rows), onClose: onClose)),
                ]))))));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    return boundary;
  }

  Future<void> shot(WidgetTester t, GlobalKey b, String name) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final r = b.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await r.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  for (final lang in AppLanguage.values) {
    testWidgets('twelve rows scroll and wait for "Got it" (${lang.name})',
        (tester) async {
      var closed = false;
      final framed = await show(tester, 12, lang, onClose: () => closed = true);
      final panel =
          tester.getRect(find.byKey(const Key('tower_arrival_panel')));
      expect(panel.top, greaterThanOrEqualTo(towerArrivalTopInset));
      expect(panel.bottom, lessThanOrEqualTo(740));
      expect(find.byKey(const Key('tower_arrival_ok')), findsOneWidget);
      await shot(tester, framed, 'arrival_12_${lang.name}');
      // It stays past its usual time, and a tap on the dim does not close it.
      await tester.pump(towerArrivalStay + const Duration(seconds: 1));
      expect(find.byKey(const Key('tower_arrival')), findsOneWidget);
      await tester.drag(find.byKey(const Key('tower_arrival_scroll')),
          const Offset(0, -2000));
      await tester.pump();
      expect(closed, isFalse);
      await tester.tap(find.byKey(const Key('tower_arrival_ok')));
      await tester.pump(const Duration(seconds: 1));
      expect(closed, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a short panel needs no button and closes by itself',
      (tester) async {
    var closed = false;
    await show(tester, 2, AppLanguage.en, onClose: () => closed = true);
    expect(find.byKey(const Key('tower_arrival_ok')), findsNothing);
    await tester.pump(towerArrivalStay + const Duration(seconds: 1));
    expect(closed, isTrue);
  });
}
