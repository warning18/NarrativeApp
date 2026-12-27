// An event's answers on a short screen (consistency PR 5, the user's rule of
// pinned buttons): at 360 x 640 a shortcut, a parley and a bargain keep both
// answers and their outcome lines on screen, the words above scroll under a
// fade; a tall screen shows the card whole, without the fade. With
// UX_SHOTS=<folder> it also saves the pictures.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart'
    show towerPouchOverride;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

Future<void> _settle(WidgetTester tester, [int n = 10]) =>
    settleRounds(tester, rounds: n, realMs: 40);

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  // Not about the pouches (on since v2.10.84): pinned off so the test keeps
  // what it checks; ux_tower_pouch_screen_test covers the pouch step.
  setUp(() => towerPouchOverride = false);
  tearDown(() => towerPouchOverride = null);
  final shots = Platform.environment['UX_SHOTS'];
  final shotKey = GlobalKey();
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  /// A landing whose store is a bargain (a scan of seeds, as the store cards'
  /// test does).
  TowerRun bargainLanding() {
    for (var seed = 1; seed < 400; seed++) {
      for (var floor = 2; floor < 29; floor++) {
        if (floor % 5 == 0) continue;
        final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          events: towerEventsLive,
          data: data,
        ).copyWith(floor: floor);
        final run = start.copyWith(health: towerHeroOf(start, data).maxHealth);
        final landed = towerPick(
          towerAfterFight(run, data, won: true, healthLeft: run.health),
          data,
          null,
        );
        if (towerStoreKindOf(landed) == TowerEventKind.bargain) return landed;
      }
    }
    throw StateError('no bargain landing');
  }

  /// The first floor, over the seeds, whose event is [kind].
  TowerRun floorOf(TowerEventKind kind) {
    if (kind == TowerEventKind.bargain) return bargainLanding();
    for (var seed = 1; seed < 400; seed++) {
      for (var floor = 2; floor < 28; floor++) {
        final run = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          events: towerEventsLive,
          rules: 4,
          data: data,
        ).copyWith(floor: floor);
        if (towerEventKindOf(run) == kind) {
          return run.copyWith(health: towerHeroOf(run, data).maxHealth);
        }
      }
    }
    throw StateError('no $kind floor');
  }

  Future<ProviderContainer> boot(
    WidgetTester tester,
    TowerRun run,
    double width,
    String lang, {
    double height = 860,
  }) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': lang,
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, Size(width, height));
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: shotKey,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerFloorScreen(),
          ),
        ),
      ),
    );
    await _settle(tester, 30);
    await dismissPopins(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(TowerFloorScreen)),
    );
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  for (final (kind, a, b, last) in [
    (
      TowerEventKind.shortcut,
      'tower_shortcut_take',
      'tower_shortcut_decline',
      'tower_shortcut_decline',
    ),
    (
      TowerEventKind.parley,
      'tower_parley_talk',
      'tower_parley_fight',
      'tower_parley_forgo',
    ),
    (
      TowerEventKind.bargain,
      'tower_bargain_accept',
      'tower_bargain_refuse',
      'tower_bargain_refuse',
    ),
  ]) {
    for (final lang in ['fr', 'en']) {
      testWidgets('${kind.name} at 360x640 ($lang): both answers pinned', (
        tester,
      ) async {
        await boot(tester, floorOf(kind), 360, lang, height: 640);
        final modal = tester.getRect(
          find.byKey(const Key('tower_event_modal')),
        );
        for (final k in [a, b, last]) {
          final r = tester.getRect(find.byKey(Key(k)).first);
          expect(
            r.top >= modal.top && r.bottom <= modal.bottom,
            isTrue,
            reason: '$k at $r, modal $modal',
          );
        }
        expect(
          find.byKey(const Key('tower_event_scroll_fade')),
          findsOneWidget,
        );
        await shot(tester, 'pin-${kind.name}-$lang-640');
      });
    }
  }

  testWidgets('a tall screen shows the card whole, without the fade', (
    tester,
  ) async {
    await boot(tester, floorOf(TowerEventKind.parley), 412, 'en');
    expect(find.byKey(const Key('tower_parley_fight')), findsOneWidget);
    expect(find.byKey(const Key('tower_event_scroll_fade')), findsNothing);
  });
}
