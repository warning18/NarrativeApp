// Armour as a fight meter on the fight screen (combat/armour_meter.dart): a
// story fight opened with the switch on plays rounds with the meter (the
// opening fill, the block folded in, the blows drained) to the foes' blows
// and the next round, without a fault. The rules are armour_meter_test's.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/pump.dart';
import 'support/mocks.dart';

Future<void> _settle(WidgetTester tester) =>
    settleRounds(tester, rounds: 8, realMs: 30);

/// Pumps until [done] holds (or ~12 s of real time pass): the enemy turn
/// waits on real async work before its own delay, so a busy machine needs
/// longer than a fixed number of pumps.
Future<void> _pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 40 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool _logShows(String text) =>
    find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

Map<String, dynamic> _enemy(String id) {
  for (final path in [
    'assets/gamedata/enemies.json',
    '../assets/gamedata/enemies.json',
  ]) {
    final file = File(path);
    if (file.existsSync()) {
      return (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)[id]
          as Map<String, dynamic>;
    }
  }
  throw StateError('Cannot find enemies.json');
}

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({'combat_dice_speed': 'quad'}),
  );
  tearDown(() => armourMeterOverride = null);

  testWidgets('a fight with the armour meter plays its rounds', (tester) async {
    armourMeterOverride = true;
    mockTts();
    usePhone(tester, const Size(390, 844));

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
              'professionId': 'rogue',
              'ownedDiceIds': ['starter_die'],
              'equippedDiceId': 'starter_die',
              'ownedItemIds': ['shield_t10'],
              'equippedItemIds': ['shield_t10'],
              'gold': 100,
            }),
          ),
    );
    // A thug that only strikes, and lives through the rounds.
    final thug = {..._enemy('slum_thug'), 'maxHealth': 400};
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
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
    await _settle(tester);
    await tester.tap(find.text('Enter Battle'));
    await _settle(tester);

    await tester.tap(find.text('Roll Dice'));
    await _pumpUntil(tester, () => find.text('Confirm').evaluate().isNotEmpty);
    await tester.tap(find.text('Confirm'));
    // The foes' turn strikes the meter, then the party's next round opens.
    await _pumpUntil(tester, () => _logShows('damage'));
    await _pumpUntil(
      tester,
      () => find.text('Roll Dice').evaluate().isNotEmpty,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Roll Dice'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
