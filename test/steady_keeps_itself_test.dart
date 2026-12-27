// A Steady face keeps itself (face_keywords.dart): on the fight screen it
// locks as it lands and can't be rolled away, so a hero with one die has no
// reroll left that round (the same die without Steady rerolls as any other).
// Story's rule; the Tower's Carver no longer gets a Steady face from its
// Tower Face (carver_bastion.dart, v2.10.439), so this rule stays story's.
import 'dart:convert';
import 'dart:io';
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

import 'support/mocks.dart';
import 'support/pump.dart';

final _warmed = Expando<bool>();

Future<void> _settle(WidgetTester tester) async {
  final first = _warmed[tester] == null;
  _warmed[tester] = true;
  for (var i = 0; i < (first ? 8 : 3); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: first ? 200 : 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 40 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool _shows(String text) =>
    find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

/// The fight's button whose label starts with [label], or null.
ButtonStyleButton? _button(String label) {
  final found = find.ancestor(
    of: find.textContaining(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  return found.evaluate().isEmpty
      ? null
      : found.evaluate().first.widget as ButtonStyleButton;
}

Map<String, dynamic> _gamedata(String name) =>
    jsonDecode(File('assets/gamedata/$name').readAsStringSync())
        as Map<String, dynamic>;

/// Plays the first roll of a fight with a one-face Guard die, Steady or
/// not, and answers whether Reroll is still enabled.
Future<bool> _rerollAfterFirstRoll(
  WidgetTester tester, {
  required bool steady,
}) async {
  mockTts();
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'gamedb_dice': jsonEncode({
      ..._gamedata('dice.json'),
      'guard_test_die': {
        'diceName': 'guard_test_die',
        'numberOfFaces': 1,
        'faces': [
          {
            'type': 'Defend',
            'value': 2,
            'element': 'None',
            if (steady) 'keywords': ['steady'],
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
  await _settle(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container
        .read(playerSessionProvider.notifier)
        .loadSession(
          PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': 'warrior',
            'ownedDiceIds': ['guard_test_die'],
            'equippedDiceId': 'guard_test_die',
            'maxHealth': 400,
            'currentHealth': 400,
          }),
        ),
  );
  final thug = {
    ..._gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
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
  await _pumpUntil(tester, () => _shows('Enter Battle'));
  await tester.tap(find.text('Enter Battle'));
  await _settle(tester);
  await _pumpUntil(tester, () => _button('Roll Dice')?.enabled ?? false);
  await tester.tap(find.text('Roll Dice'));
  await _pumpUntil(tester, () => _shows('Confirm'));
  await _settle(tester);
  final reroll = _button('Reroll');
  expect(reroll, isNotNull, reason: 'the Reroll button shows after a roll');
  final enabled = reroll!.enabled;
  expect(tester.takeException(), isNull);
  await tester.pump(const Duration(seconds: 3));
  return enabled;
}

void main() {
  testWidgets('a Steady face locks as it lands: no reroll with one die', (
    tester,
  ) async {
    expect(await _rerollAfterFirstRoll(tester, steady: true), isFalse);
  });
}
