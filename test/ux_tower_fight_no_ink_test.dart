// The caster's "no Mana face" line under the floor's die buttons (#1861):
// with two dice or more, each "Fight with" button carries the line when the
// hero knows spells and that die has no Mana face; not for a die with one,
// and never for a hero without spells.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  // A clan's die, the Lantern die (no Mana face) and the Spare die besides
  // the starting one.
  TowerRun climb(String calling) {
    final at = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: calling,
      clanId: 'vigil',
      unlocksOwned: 0,
      events: towerEventsLive,
      data: data,
    );
    return at.copyWith(
      floor: 9,
      crest: 8,
      // The starting die stays in play: the others go to the bag.
      dieChoice: towerHeroOf(at, data).diceId,
      taken: {0: const TowerReward(TowerRewardKind.clanOath, id: 'vigil')},
      levelUps: {
        6: const [
          TowerReward(TowerRewardKind.rare, id: towerRareSpareDie),
          // The Lantern die: no Mana face.
          TowerReward(TowerRewardKind.die, id: 'lantern_die'),
        ],
      },
    );
  }

  final shown = <String, Set<String>>{};
  for (final calling in ['mage', 'warrior']) {
    testWidgets('$calling: the line under the dice without a Mana face', (
      tester,
    ) async {
      final run = climb(calling);
      final caster = towerHeroOf(run, data).knownSpells.isNotEmpty;
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
      });
      usePhone(tester, const Size(500, 2600));
      final container = ProviderContainer(
        overrides: [towerDataProvider.overrideWith((ref) async => data)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: TowerFloorScreen()),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 40);
      final dice = towerDiceOf(run, data);
      expect(dice.length, greaterThanOrEqualTo(2));
      shown[calling] = {};
      for (final d in dice) {
        expect(
          find.byKey(Key('tower_fight_${d.id}'), skipOffstage: false),
          findsOneWidget,
          reason: d.id,
        );
        final line = find.byKey(
          Key('tower_fight_no_ink_${d.id}'),
          skipOffstage: false,
        );
        final want = caster && !towerDieHasInk(d.id, data.dice);
        expect(
          line,
          want ? findsOneWidget : findsNothing,
          reason: '$calling ${d.id}',
        );
        if (want) {
          shown[calling]!.add(d.id);
          // Right under its own button.
          final button = tester.getRect(
            find.byKey(Key('tower_fight_${d.id}'), skipOffstage: false),
          );
          final r = tester.getRect(line);
          expect(r.top, greaterThanOrEqualTo(button.bottom), reason: d.id);
          expect(r.top - button.bottom, lessThan(16), reason: d.id);
        }
      }
      if (calling == 'mage') {
        expect(caster, isTrue);
        expect(
          shown['mage'],
          isNotEmpty,
          reason: 'a mage with a die without Mana: ${dice.map((d) => d.id)}',
        );
        expect(
          shown['mage']!.length,
          lessThan(dice.length),
          reason: 'a die with a Mana face shows no line',
        );
      } else {
        expect(shown[calling], isEmpty);
      }
    });
  }
}
