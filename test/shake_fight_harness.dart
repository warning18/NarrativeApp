// A fight with a made-up accelerometer, for the shake-to-throw tests
// (v2.10.450; one fight per test file: the fight screen leaves state
// behind).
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
import 'package:narrative_data_app/providers/shake_sensor_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'skill_fight_harness.dart' show gamedata, pumpUntil, settle, shows;
import 'support/fake_shake_sensor.dart';
import 'support/pump.dart';

/// A fight ([tower]: a Tower fight) with [sensor] for the accelerometer and
/// shake to throw [on] (saved, as the setting), at its first "Roll Dice".
Future<void> enterShakeFight(WidgetTester tester, FakeShakeSensor sensor,
    {bool tower = true, bool on = true}) async {
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    if (on) 'tower_shake_to_throw': true,
    'gamedb_dice': jsonEncode({
      ...gamedata('dice.json'),
      'slash_die': {
        'diceName': 'slash_die',
        'numberOfFaces': 1,
        'faces': [
          {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
        ],
      },
    }),
  });
  usePhone(tester, const Size(600, 1600));
  await tester.pumpWidget(ProviderScope(overrides: [
    fightRandomProvider.overrideWithValue(() => Random(7)),
    shakeSensorProvider.overrideWithValue(sensor),
  ], child: const MyApp()));
  await settle(tester);
  final container =
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  await tester.runAsync(() => container
      .read(playerSessionProvider.notifier)
      .loadSession(PlayerSession.fromJson({
        'raceId': 'human',
        'professionId': 'rogue',
        'ownedDiceIds': ['slash_die'],
        'equippedDiceId': 'slash_die',
        'maxHealth': 400,
        'currentHealth': 400,
      })));
  final thug = {
    ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
    'skillMoves': <dynamic>[],
  };
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
                enemyId: 'slum_thug',
                enemy: thug,
                modifiers: EncounterModifiers(
                    forcedCondition: BattlefieldCondition.highGround,
                    forcedGoal: FightGoal.slay,
                    tower: tower),
              )));
  await settle(tester);
  await tester.tap(find.text('Enter Battle'));
  await settle(tester);
  await pumpUntil(tester, () => shows('Roll Dice'));
}

/// The Reroll button's label ("Reroll (2)"), or null when none shows.
String? rerollLabel() {
  final hits = find.textContaining('Reroll (');
  if (hits.evaluate().isEmpty) return null;
  return (hits.evaluate().first.widget as Text).data;
}
