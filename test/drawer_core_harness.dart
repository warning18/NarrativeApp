// A mage with a one-face Mana die in a fight, for the Drawer's core tests
// (one fight per test file: the fight screen leaves state behind).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'skill_fight_harness.dart' show gamedata, pumpUntil, settle, shows;
import 'support/pump.dart';

/// A mage with a one-face Mana die ([faceValue] mana; Wisdom 1 adds none)
/// in a fight; the pool's size.
Future<int> enterDrawerFight(
  WidgetTester tester, {
  int faceValue = 1,
  Size size = const Size(600, 1600),
  int wisdom = 1,
}) async {
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'gamedb_dice': jsonEncode({
      ...gamedata('dice.json'),
      'pour_die': {
        'diceName': 'pour_die',
        'numberOfFaces': 1,
        'faces': [
          {
            'faceName': 'Spark',
            'type': 'Mana',
            'value': faceValue,
            'element': 'None',
          },
        ],
      },
    }),
  });
  usePhone(tester, size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
      child: const MyApp(),
    ),
  );
  await settle(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container
        .read(playerSessionProvider.notifier)
        .loadSession(
          PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': 'mage',
            'ownedDiceIds': ['pour_die'],
            'equippedDiceId': 'pour_die',
            'maxHealth': 400,
            'currentHealth': 400,
            'wisdom': wisdom,
          }),
        ),
  );
  final thug = {
    ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
    'skillMoves': <dynamic>[],
  };
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: const EncounterModifiers(
              forcedCondition: BattlefieldCondition.highGround,
              forcedGoal: FightGoal.slay,
            ),
          ),
        ),
      );
  await settle(tester);
  await tester.tap(find.text('Enter Battle'));
  await settle(tester);
  await pumpUntil(tester, () => shows('Roll Dice'));
  return container.read(playerSessionProvider).maxMana;
}

/// The mana meter reads [mana] out of [max].
bool meterReads(int mana, int max) =>
    find.text('$mana/$max').evaluate().isNotEmpty;
