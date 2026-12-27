// Tower rules 10's Spare die in the app's fight (tower_rare_cards.dart's
// towerOpeningDieOf, EncounterModifiers.openingDieFaces, fight_rounds.dart's
// _spareDieOpens): the Tower's fight launcher hands the fight the die the
// climb's Spare die rolls, and the fight plays it once as it opens, before
// the player's first roll. Without the card, nothing.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'fight_qa694_harness.dart' show loadApp;
import 'skill_fight_harness.dart' show gamedata, pumpUntil, settle, shows;
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

void main() {
  test('the launcher hands the fight the Spare die only when it is held', () {
    final data = towerDataFromAssets();
    // A warrior with a die in the bag (the oath's clan die).
    final bagged =
        towerStart(
          seed: 7,
          raceId: 'human',
          professionId: 'warrior',
          rules: 10,
          data: data,
        ).copyWith(
          taken: {0: const TowerReward(TowerRewardKind.clanOath, id: 'vigil')},
        );
    final held = bagged.copyWith(
      levelUps: {
        6: [const TowerReward(TowerRewardKind.rare, id: towerRareSpareDie)],
      },
    );
    final floor = towerFloorOf(held, data);
    final records = {
      for (final id in floor.enemyIds) id: <String, dynamic>{'id': id},
    };
    final hero = towerHeroOf(held, data);
    final spare = towerSpareDieOf(held, hero, data);
    expect(spare, isNotNull);

    final modifiers = towerFightScreen(
      held,
      floor,
      records,
      data: data,
    ).modifiers;
    expect(modifiers.openingDieFaces, hero.ownedDice[spare]);
    expect(
      modifiers.openingDieAssignments,
      towerSpareDiePlaced(hero, spare!, data),
    );
    expect(modifiers.tower, isTrue);
    // Not held, or no data handed: no opening die.
    expect(
      towerFightScreen(
        bagged,
        floor,
        records,
        data: data,
      ).modifiers.openingDieFaces,
      isEmpty,
    );
    expect(
      towerFightScreen(held, floor, records).modifiers.openingDieFaces,
      isEmpty,
    );
    expect(towerOpeningDieOf(bagged, data), isNull);
  });

  // The app's fight: a hero whose own die only defends, a spare die that
  // only strikes. Struck before the first roll means the spare die played.
  // One app, two fights in turn (with the die, then without).
  testWidgets('the spare die strikes as the fight opens; without it, nothing', (
    tester,
  ) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'combat_dice_speed': 'quad',
      'gamedb_dice': jsonEncode({
        ...gamedata('dice.json'),
        'guard_die': {
          'diceName': 'guard_die',
          'numberOfFaces': 1,
          'faces': [
            {
              'faceName': 'Guard',
              'type': 'Defend',
              'value': 3,
              'element': 'None',
              'linkedSkillID': '',
            },
          ],
        },
      }),
    });
    usePhone(tester, const Size(600, 1600));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp(),
      ),
    );
    await loadApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    Future<void> loadHero() => tester.runAsync(
      () => container
          .read(playerSessionProvider.notifier)
          .loadSession(
            PlayerSession.fromJson({
              'raceId': 'human',
              'professionId': 'warrior',
              'ownedDiceIds': ['guard_die'],
              'equippedDiceId': 'guard_die',
              'maxHealth': 400,
              'currentHealth': 400,
            }),
          ),
    );
    final hits = <FightHitEvent>[];
    final sub = container.read(fightEventsProvider).hits.listen(hits.add);
    addTearDown(sub.cancel);
    final thug = {
      ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
      'maxHealth': 900,
    };
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );

    Future<void> openFight({required bool spare}) async {
      await loadHero();
      hits.clear();
      navigator.push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: EncounterModifiers(
              forcedCondition: BattlefieldCondition.highGround,
              forcedGoal: FightGoal.slay,
              openingDieFaces: spare
                  ? const [
                      {
                        'faceName': 'Strike',
                        'type': 'Attack',
                        'value': 9,
                        'element': 'None',
                        'linkedSkillID': '',
                      },
                    ]
                  : const [],
            ),
          ),
        ),
      );
      await loadApp(tester);
      await tester.tap(find.text('Enter Battle'));
      await settle(tester);
      await pumpUntil(tester, () => shows('Roll Dice'));
    }

    // Held: one strike, the player's, in round 1, before any roll.
    await openFight(spare: true);
    expect(hits, hasLength(1));
    final strike = hits.single;
    expect(strike.kind, FightHitKind.strike);
    expect(strike.source, const FightTarget(FightSide.party, 0, 'player'));
    expect(strike.target.isFoe, isTrue);
    expect(strike.amount, greaterThan(0));
    expect(strike.round, 1);

    // Not held: nothing strikes before the first roll.
    navigator.pop();
    await settle(tester);
    await openFight(spare: false);
    expect(hits, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
