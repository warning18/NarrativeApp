// The Green Descent before the first win (#1875): once a climb has been
// played, a small closed sign stands where its card will be, a padlock, its
// name and one line; a tap says how it opens. The very first visit stays
// bare, and the first win puts the card in its place. Stills with
// UX_SIGN_SHOTS=<dir>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

final _shots = Platform.environment['UX_SIGN_SHOTS'];

void main() {
  setUp(() {
    towerDiscoveryOn = true;
    descentOverride = true;
  });
  tearDown(() {
    towerDiscoveryOn = false;
    descentOverride = null;
  });

  testWidgets('a closed sign until the first win', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final frame = GlobalKey();
    Future<void> entry(
      TowerProgress p, {
      Size size = const Size(360, 800),
      String lang = 'en',
    }) async {
      SharedPreferences.setMockInitialValues({
        'tutorial_enabled': false,
        'app_language': lang,
        'tower_discovery_v1': '{"unlocked":["marks"]}',
        towerMarksPrefsKey: jsonEncode(p.toJson()),
      });
      usePhone(tester, size);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: RepaintBoundary(
            key: frame,
            child: const MaterialApp(home: TowerStartScreen()),
          ),
        ),
      );
      await settleRounds(tester, rounds: 24, realMs: 30);
    }

    Future<void> shot(String name) async {
      if (_shots == null) return;
      await tester.pump(const Duration(milliseconds: 100));
      final bytes = await tester.runAsync(() async {
        final b =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final im = await b.toImage(pixelRatio: 2);
        return im.toByteData(format: ui.ImageByteFormat.png);
      });
      Directory(_shots!).createSync(recursive: true);
      File('$_shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    Finder key(String k) => find.byKey(Key(k));

    // The very first visit: nothing of the Descent.
    await entry(const TowerProgress());
    expect(key('tower_descent_locked'), findsNothing);
    expect(key('tower_descent_card'), findsNothing);

    // After a climb lost: the sign, not the card; a tap gives one line.
    for (final lang in ['en', 'fr']) {
      for (final size in const [Size(360, 800), Size(360, 640)]) {
        await entry(
          const TowerProgress(runs: 1, bestFloor: 6),
          size: size,
          lang: lang,
        );
        expect(key('tower_descent_locked'), findsOneWidget);
        expect(key('tower_descent_card'), findsNothing);
        expect(
          key('tower_descent_locked').hitTestable(),
          findsOneWidget,
          reason: '$size $lang',
        );
        expect(tester.takeException(), isNull);
        await shot('sign_${lang}_${size.height.toInt()}');
      }
    }
    await tester.tap(key('tower_descent_locked'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('une autre voie'), findsOneWidget);
    await shot('sign_fr_640_tap');
    await tester.pump(const Duration(seconds: 6));

    // The first win: the card in its place.
    await entry(const TowerProgress(runs: 2, wins: 1, bestFloor: 30));
    expect(key('tower_descent_locked'), findsNothing);
    expect(key('tower_descent_card'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  });
}
