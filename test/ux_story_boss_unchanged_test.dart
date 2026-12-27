// Story fights stay as they were: a beaten boss's figure does not crumble
// and no ribbon is left (the Tower's celebration is Tower only).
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

import 'skill_fight_harness.dart'
    show gamedata, pumpUntil, settle, shows, tapWhenEnabled;
import 'support/pump.dart';

void main() {
  testWidgets('a story boss falls as before: no crumble, no ribbon', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'combat_dice_speed': 'quad',
      'gamedb_dice': jsonEncode({
        ...gamedata('dice.json'),
        'slash_die': {
          'diceName': 'slash_die',
          'numberOfFaces': 1,
          'faces': [
            {'faceName': 'Slash', 'type': 'Attack', 'value': 3},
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
              'professionId': 'warrior',
              'ownedDiceIds': ['slash_die'],
              'equippedDiceId': 'slash_die',
              'maxHealth': 400,
              'currentHealth': 400,
            }),
          ),
    );
    final boss = {
      ...gamedata('enemies.json')['dock_overseer'] as Map<String, dynamic>,
      'maxHealth': 1,
      'skillMoves': <dynamic>[],
    };
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<bool>(
            builder: (_) => FightScreen(
              enemyId: 'dock_overseer',
              enemy: boss,
              modifiers: const EncounterModifiers(
                forcedCondition: BattlefieldCondition.highGround,
                forcedGoal: FightGoal.slay,
              ),
            ),
          ),
        );
    await settle(tester);
    // A boss opens on its entrance card: a tap turns it away.
    await tester.pump(const Duration(seconds: 3));
    await tester.tapAt(const Offset(300, 800));
    await settle(tester);
    await tester.tap(find.text('Enter Battle'));
    await settle(tester);
    await pumpUntil(tester, () => shows('Roll Dice'));
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Confirm');
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('foe_crumble')), findsNothing);
      expect(find.byKey(const Key('boss_ribbon')), findsNothing);
    }
  });
}
