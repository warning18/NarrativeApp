// UX (2.10.571): weather never falls over cards, buttons or panels on the
// Level Up page (the user's rule, #1842 b; 2 January 2027: rain, dust and snow
// lay over Take, the cards' words and Change the hand). Every card, Take and
// Change the hand say where they stand (NoWeather), so the sky layers are cut
// round them.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerTableKind;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/screens/tower/tower_tarot_card.dart';
import 'package:narrative_data_app/widgets/weather_holes.dart' show NoWeather;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final fl in [5, 15, 25]) {
    testWidgets(
        'Level Up, floor $fl: cards, Take and Change the hand have no weather over them',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      final data = towerDataFromAssets();
      final at = towerStart(
              seed: 5,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
              events: 0,
              rules: 40)
          .copyWith(floor: fl);
      final offer = towerOfferFor(
        seed: at.seed,
        floor: fl,
        hero: towerHeroView(at, towerHeroOf(at, data)),
        clanPool: at.oathsLeft,
        items: data.items,
        dice: data.dice,
        skills: data.skills,
        spells: data.spells,
      );
      var run = at.copyWith(
          status: TowerStatus.choosing,
          table: TowerTableKind.levelUp,
          offer: offer);
      while (towerPendingPicks(run) > 0) {
        final picks =
            towerStatPickOffer(run, data, hero: towerHeroOf(run, data));
        if (picks.isEmpty) break;
        run = towerTakeStatPick(run, data, 0, offer: picks);
      }
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(384, 832);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      Future<void> settle([int n = 8]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      Future<void> tapKey(String k) async {
        final f = find.byKey(Key(k));
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first);
        await settle(10);
      }

      await settle(10);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      if (find.byKey(const Key('loot_sheet_take')).evaluate().isNotEmpty) {
        await tapKey('loot_sheet_take');
      }
      if (find.byKey(const Key('tower_arrival_ok')).evaluate().isNotEmpty) {
        await tapKey('tower_arrival_ok');
      }
      await settle(12);
      bool inNoWeather(Finder f) => find
          .ancestor(of: f, matching: find.byType(NoWeather))
          .evaluate()
          .isNotEmpty;
      final wrong = <String>[];
      final take = find.byKey(const Key('tower_take'));
      expect(take, findsWidgets, reason: 'the offer page is up');
      if (!inNoWeather(take.first)) wrong.add('Take has weather over it');
      final change = find.byKey(const Key('tower_hand_change'));
      if (change.evaluate().isNotEmpty && !inNoWeather(change.first)) {
        wrong.add('Change the hand has weather over it');
      }
      var cards = 0;
      for (final type in [TowerPrintCard, TowerStyledCard, TowerTarotCard]) {
        final f = find.byType(type);
        for (var i = 0; i < f.evaluate().length; i++) {
          cards++;
          if (!inNoWeather(f.at(i)) &&
              find
                  .descendant(of: f.at(i), matching: find.byType(NoWeather))
                  .evaluate()
                  .isEmpty) {
            wrong.add('a $type has weather over it');
          }
        }
      }
      expect(cards, greaterThan(0), reason: 'cards are on the page');
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    });
  }
}
