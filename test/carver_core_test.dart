// The Carver's core (carver_core.dart): the warrior carves 1 Fury as a
// striking face lands, a face rolled away keeps its notch, and the confirm
// adds none for the hit; at the top a notch is the round's overflow. Off,
// nothing changes (carverCoreLive is false until the sweeps say so).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/profession_cores.dart' show furyMax;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'skill_fight_harness.dart'
    show gamedata, pumpUntil, settle, shows, tapWhenEnabled;
import 'support/pump.dart';

/// A warrior with a one-face Slash die in a fight.
Future<void> _enterCarverFight(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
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
  await tester.pumpWidget(ProviderScope(
      overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
      child: const MyApp()));
  await settle(tester);
  final container =
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  await tester.runAsync(() => container
      .read(playerSessionProvider.notifier)
      .loadSession(PlayerSession.fromJson({
        'raceId': 'human',
        'professionId': 'warrior',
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
                modifiers: const EncounterModifiers(
                    forcedCondition: BattlefieldCondition.highGround,
                    forcedGoal: FightGoal.slay),
              )));
  await settle(tester);
  await tester.tap(find.text('Enter Battle'));
  await settle(tester);
  await pumpUntil(tester, () => shows('Roll Dice'));
}

void main() {
  group('the rules', () {
    test('a striking face carves; a guard, a heal or a ward does not', () {
      expect(carverFaceStrikes('Attack', null), isTrue);
      expect(carverFaceStrikes('Defend', null), isFalse);
      expect(carverFaceStrikes('Mana', null), isFalse);
      expect(
          carverFaceStrikes(
              'Skill', {'damageMultiplier': 1.0, 'healAmount': 0}),
          isTrue,
          reason: 'Shield Bash strikes');
      expect(
          carverFaceStrikes(
              'Skill', {'damageMultiplier': 1.0, 'healAmount': 3}),
          isFalse,
          reason: 'Iron Stance heals');
      expect(
          carverFaceStrikes(
              'Skill', {'damageMultiplier': 0.0, 'blockAmount': 2}),
          isFalse,
          reason: 'Thornwall blocks');
    });

    test('a notch at the top is overflow, and Fury never passes it', () {
      expect(carverCarve(0), (fury: 1, overflow: 0));
      expect(carverCarve(furyMax - 1), (fury: furyMax, overflow: 0));
      expect(carverCarve(furyMax), (fury: furyMax, overflow: 1));
    });

    test('only the warrior carves, and only when on', () {
      expect(carverCoreLive, isFalse, reason: 'off until the sweeps say so');
      expect(carverCoreFor('warrior'), isFalse);
      carverCoreOverride = true;
      addTearDown(() => carverCoreOverride = null);
      expect(carverCoreFor('warrior'), isTrue);
      expect(carverCoreFor('mage'), isFalse);
    });

    test('the levers the sweeps set', () {
      expect(carverStopFury, isFalse,
          reason: 'a blow stopped whole feeds no Fury (lever 1)');
      expect(carverThroughOnce, isTrue,
          reason: 'blows through feed Fury once a foes\' turn');
    });
  });

  testWidgets('on, a Slash carves as it lands and on every reroll',
      (tester) async {
    carverCoreOverride = true;
    addTearDown(() => carverCoreOverride = null);
    await _enterCarverFight(tester);
    final api = carverFuryApi!;
    expect(api.fury(), 0);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.fury(), 1, reason: 'carved as it landed');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.fury(), 2, reason: 'the face rolled away kept its notch');
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    // The confirm adds no notch for the hit; the foes' turn adds at most one
    // (blows through feed Fury once a turn).
    expect(api.fury(), inInclusiveRange(2, 3));
    await tester.pump(const Duration(seconds: 3));
  });
}
