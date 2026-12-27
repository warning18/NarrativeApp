// The fight's snapshot for the in-app feedback note (fight_snapshot.dart):
// the labelled lines, the hub a fight lends its reader to, and an open fight
// read through fightSnapshotProvider (gone once the fight closes).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'fight_qa694_harness.dart' show loadApp;
import 'skill_fight_harness.dart' show gamedata, pumpUntil, settle, shows;
import 'support/pump.dart';
import 'support/mocks.dart';

void main() {
  test('the lines, in order, "none" where the fight has none', () {
    final lines = fightSnapshotOf(
      round: 3,
      foes: const [
        FightSnapshotFoe('slum_thug', 12, 40),
        FightSnapshotFoe('rat', 0, 9),
      ],
      heroHealth: 31,
      heroMaxHealth: 50,
      mana: 2,
      maxMana: 5,
      dice: const [
        FightSnapshotDie('player', 'Strike', held: true),
        FightSnapshotDie('kael', null),
      ],
      modifiers: const EncounterModifiers(
        tower: true,
        difficultyMultiplier: 1.045,
        forcedAffixes: [EnemyAffix.armored],
      ),
      anomaly: 'thunderstorm',
      weather: 'rain',
      stage: 'fields',
      contextRule: 'tide',
    );
    expect(lines.keys, [
      'round', 'foes', 'hero', 'mana', 'dice', //
      'anomaly', 'weather', 'ground', 'modifiers',
    ]);
    expect(lines['round'], '3');
    expect(lines['foes'], 'slum_thug 12/40, rat 0/9');
    expect(lines['hero'], '31/50');
    expect(lines['mana'], '2/5');
    expect(lines['dice'], 'player Strike (held), kael -');
    expect(lines['anomaly'], 'thunderstorm');
    expect(lines['weather'], 'rain');
    expect(lines['ground'], 'stage fields, rule tide');
    expect(lines['modifiers'], 'tower, foes ×1.045, affixes armored');
    expect(fightModifiersSnapshotOf(EncounterModifiers.none), 'none');
    final empty = fightSnapshotOf(
      round: 0,
      foes: const [],
      heroHealth: 0,
      heroMaxHealth: 0,
      mana: 0,
      maxMana: 0,
      dice: const [],
      modifiers: EncounterModifiers.none,
    );
    expect(
      [empty['foes'], empty['dice'], empty['anomaly'], empty['ground']],
      ['none', 'none', 'none', 'none'],
    );
  });

  test('the hub: the last fight opened lends, and only its owner detaches', () {
    final hub = FightSnapshotHub();
    expect(hub.read(), isNull);
    final a = Object(), b = Object();
    hub.attach(a, () => {'round': '1'});
    hub.attach(b, () => {'round': '2'});
    hub.detach(a);
    expect(hub.read(), {'round': '2'});
    hub.detach(b);
    expect(hub.read(), isNull);
  });

  testWidgets('an open fight lends its snapshot; closed, none', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'combat_dice_speed': 'quad',
      'gamedb_dice': jsonEncode(gamedata('dice.json')),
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
    await tester.runAsync(
      () => container
          .read(playerSessionProvider.notifier)
          .loadSession(
            PlayerSession.fromJson({
              'raceId': 'human',
              'professionId': 'warrior',
              'maxHealth': 400,
              'currentHealth': 400,
            }),
          ),
    );
    final hub = container.read(fightSnapshotProvider);
    expect(hub.read(), isNull);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => FightScreen(
          enemyId: 'slum_thug',
          enemy: gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
          modifiers: const EncounterModifiers(
            forcedCondition: BattlefieldCondition.highGround,
            forcedGoal: FightGoal.slay,
            difficultyMultiplier: 1.2,
          ),
        ),
      ),
    );
    await loadApp(tester);
    await tester.tap(find.text('Enter Battle'));
    await settle(tester);
    await pumpUntil(tester, () => shows('Roll Dice'));

    final lines = hub.read()!;
    expect(lines['foes'], startsWith('slum_thug '));
    expect(lines['hero'], '400/400');
    expect(lines['dice'], startsWith('player'));
    // The hero's odds, as the fight rolls them (hero_combat_odds.dart).
    expect(
      lines['odds'],
      matches(RegExp(r'^dodge \d+%, crit \d+%, block \d+%, nudges \d+$')),
    );
    expect(
      lines['modifiers'],
      allOf(
        contains('foes ×1.200'),
        contains('condition highGround'),
        contains('goal slay'),
      ),
    );

    navigator.pop();
    await settle(tester);
    expect(hub.read(), isNull);
  });
}
