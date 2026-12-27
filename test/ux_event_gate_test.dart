// A setback's event never shows over the reward cards (v2.10.205, the user's
// bug: "the next event appears over the cards, it should only trigger after
// the final choice"): while a table or a pouch's cards are on the screen the
// floor's test is not drawn; it opens as the modal once the last choice is
// made (TowerRun.checkPending).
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
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerRunOfferFor;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_event_card.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchOverride = true;
  });
  tearDown(() => towerPouchOverride = null);

  testWidgets(
    'no setback card over the pouches, the opened pouch or the cards',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      late TowerRun won;
      for (var seed = 1; seed < 400; seed++) {
        for (var floor = 2; floor < 28; floor++) {
          final run = towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            events: towerEventsLive,
            rules: 7,
            data: data,
          ).copyWith(floor: floor);
          if (towerEventKindOf(run) != TowerEventKind.test) continue;
          final full = run.copyWith(health: towerHeroOf(run, data).maxHealth);
          final next = towerAfterFight(
            full,
            data,
            won: true,
            healthLeft: full.health,
          );
          if (next.atPouchStep) {
            won = next;
            seed = 400;
            break;
          }
        }
      }
      expect(towerEventKindOf(won), TowerEventKind.test);
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        towerRunPrefsKey: jsonEncode(won.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(412, 860));
      final shotKey = GlobalKey();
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
      await settleRounds(tester, rounds: 30, realMs: 40);
      final c = ProviderScope.containerOf(
        tester.element(find.byType(TowerFloorScreen)),
      );
      // The pouches face down: no event.
      expect(find.byKey(const Key('tower_pouch_0')), findsOneWidget);
      expect(find.byType(TowerEventCard), findsNothing);
      expect(find.byKey(const Key('tower_event_modal')), findsNothing);
      // A pouch opened: its cards, still no event over them.
      final opened = towerOpenPouch(won, data, 0);
      expect(opened.pouch, isNotNull);
      await c.read(towerProvider.notifier).setRun(opened);
      await settleRounds(tester, rounds: 20, realMs: 40);
      expect(find.byKey(const Key('tower_pouch_opened')), findsOneWidget);
      expect(find.byType(TowerEventCard), findsNothing);
      expect(find.byKey(const Key('tower_event_modal')), findsNothing);
      // The Level Up's table over a setback floor (the offer view's other
      // table layout): its cards, no event over them.
      towerPouchOverride = false;
      TowerRun? levelUp;
      for (var seed = 1; seed < 400 && levelUp == null; seed++) {
        for (var floor = 2; floor < 28 && levelUp == null; floor++) {
          final run = towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            events: towerEventsLive,
            rules: 4,
            data: data,
          ).copyWith(floor: floor);
          if (towerEventKindOf(run) != TowerEventKind.test) continue;
          final hero = towerHeroOf(run, data);
          final cards = towerRunOfferFor(run, data, floor, hero, levelUp: true);
          if (cards.isEmpty) continue;
          levelUp = run.copyWith(
            status: TowerStatus.choosing,
            health: hero.maxHealth,
            table: TowerTableKind.levelUp,
            offer: cards,
          );
        }
      }
      expect(
        levelUp,
        isNotNull,
        reason: 'a Level Up table over a setback floor',
      );
      await c.read(towerProvider.notifier).setRun(levelUp!);
      await settleRounds(tester, rounds: 20, realMs: 40);
      // The Level Up's own screen opens first: closed, the table shows.
      for (
        var i = 0;
        i < 4 && find.byKey(const Key('tower_card_0')).evaluate().isEmpty;
        i++
      ) {
        final level = find.byType(LevelUpScreen);
        if (level.evaluate().isNotEmpty) {
          Navigator.of(tester.element(level)).pop();
        }
        await settleRounds(tester, rounds: 20, realMs: 40);
      }
      expect(find.byKey(const Key('tower_card_0')), findsOneWidget);
      expect(find.byType(TowerEventCard), findsNothing);
      expect(find.byKey(const Key('tower_event_modal')), findsNothing);
      towerPouchOverride = true;
      final shots = Platform.environment['UX_SHOTS'];
      if (shots != null) {
        await tester.runAsync(() async {
          final b =
              shotKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/pouch-opened-no-event.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    },
  );
}
