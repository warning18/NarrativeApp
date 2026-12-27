// A warrior with a one-face Slash die in a fight, for the Carver's tests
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
import 'support/fonts.dart';
import 'support/pump.dart';

/// A warrior with a die of [faces] (a one-face Slash die) in a fight under
/// [modifiers] (a Tower fight: the Carver plays in the Tower).
Future<void> enterCarverFight(
  WidgetTester tester, {
  List<Map<String, dynamic>> faces = const [
    {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
  ],
  EncounterModifiers modifiers = const EncounterModifiers(
    forcedCondition: BattlefieldCondition.highGround,
    forcedGoal: FightGoal.slay,
    tower: true,
  ),
  String professionId = 'warrior',
  List<String> items = const [],
  Map<String, dynamic> foe = const {},
  Size size = const Size(600, 1600),
}) async {
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'gamedb_dice': jsonEncode({
      ...gamedata('dice.json'),
      'slash_die': {
        'diceName': 'slash_die',
        'numberOfFaces': faces.length,
        'faces': faces,
      },
    }),
  });
  usePhone(tester, size);
  // The test font is far wider: a health of three figures leaves its line.
  await tester.runAsync(loadAppFonts);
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
            'professionId': professionId,
            'ownedDiceIds': ['slash_die'],
            'equippedDiceId': 'slash_die',
            if (items.isNotEmpty) ...{
              'inventoryItemIds': items,
              'equippedItemIds': items,
            },
            'maxHealth': 400,
            'currentHealth': 400,
          }),
        ),
  );
  final thug = {
    ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
    'skillMoves': <dynamic>[],
    ...foe,
  };
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: modifiers,
          ),
        ),
      );
  await settle(tester);
  // The page before the fight, while there is one (gone in v2.10.522).
  final enter = find.text('Enter Battle');
  if (enter.evaluate().isNotEmpty) await tester.tap(enter);
  await settle(tester);
  await pumpUntil(tester, () => shows('Roll Dice'));
}
