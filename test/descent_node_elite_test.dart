// #1860: the Descent's map never says "Fight" for an Elite. A fight node
// whose foe is an Elite, by its stand-in floor or by the fight's own chance,
// is one (descentNodeIsElite), so the map shows its skull; the fight opens as
// told, on the bot and on the screen, and rolls no Elite of its own.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show isRandomDrawEnemy;
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_numbers.dart' show eliteChance;
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// Every chance falls (nextDouble 0), the rest as [Random].
class _EveryChance implements Random {
  final _random = Random(1);
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => _random.nextInt(max);
  @override
  bool nextBool() => _random.nextBool();
}

void main() {
  final data = towerDataFromAssets();

  test('descentNodeIsElite is the fight played, on every node walked', () {
    var fights = 0, eliteFights = 0, checked = 0;
    for (var seed = 1; seed <= 30; seed++) {
      var run = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      for (var guard = 0; guard < 400 && !run.isOver; guard++) {
        if (descentNeedsRoute(run)) {
          final ways = descentWaysOf(run);
          run = descentStep(run, ways[seed % ways.length].id);
          continue;
        }
        if (run.status == TowerStatus.climbing) {
          final node = descentNodeOf(run)!;
          final floor = descentFloorOf(run, data);
          expect(
            descentNodeIsElite(run, node, data),
            floor.elite || floor.elitePack,
            reason: 'seed $seed depth ${node.depth} ${node.kind.name}',
          );
          checked++;
          if (node.kind == DescentNodeKind.fight) {
            fights++;
            if (floor.elite) eliteFights++;
          }
          run = towerAfterFight(run, data, won: true, healthLeft: run.health);
        } else if (run.status == TowerStatus.choosing) {
          run = run.atPouchStep
              ? towerBotOpenPouch(run, data)
              : towerBotGear(
                  towerPick(
                    run,
                    data,
                    run.offer.isEmpty ? null : 0,
                    hero: towerHeroOf(run, data),
                  ),
                  data,
                );
        } else {
          break;
        }
      }
    }
    expect(checked, greaterThan(200));
    // Some plain fight nodes are Elites: the map must say so.
    expect(eliteFights, greaterThan(0), reason: 'of $fights fight nodes');
  });

  test('a Fight node opens as its map told, its Elites as often as before', () {
    var fights = 0, elites = 0, lone = 0, loneElites = 0;
    for (var seed = 1; seed <= 60; seed++) {
      final start = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      final hero = towerHeroOf(start, data);
      for (final node in descentMapOfRun(start).nodes.values) {
        if (node.kind != DescentNodeKind.fight || node.depth == 1) continue;
        final run = start.copyWith(
          floor: node.depth,
          path: [for (var d = 1; d < node.depth; d++) '', node.id],
        );
        final floor = descentFloorOf(run, data);
        final told = descentNodeIsElite(run, node, data);
        expect(floor.eliteTold, isTrue);
        expect(floor.modifiersFor('warrior').eliteTold, isTrue);
        fights++;
        if (told) elites++;
        // What the fight's own chance settles: a lone foe, nothing forced.
        final standIn =
            floor.enemyIds.length == 1 &&
            floor.affixes.isEmpty &&
            isRandomDrawEnemy(floor.enemyIds.first);
        if (standIn) {
          lone++;
          if (told) loneElites++;
        }
        if (seed > 6) continue;
        bool? played;
        towerBotFight(
          run: run,
          floor: floor,
          hero: hero.copy(),
          data: data,
          random: _EveryChance(),
          onRolled: (elite, _) => played = elite,
        );
        expect(played, told, reason: 'seed $seed, depth ${node.depth}');
      }
    }
    expect(fights, greaterThan(500));
    expect(elites, greaterThan(0));
    // The stand-in's Elite or the fight's own chance, one after the other.
    expect(
      loneElites / lone,
      inInclusiveRange(eliteChance, 1 - pow(1 - eliteChance, 2) + .06),
    );
  });

  testWidgets('the fight screen rolls no Elite once it is told', (
    tester,
  ) async {
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(384, 832));
    for (final told in [false, true]) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      bool? elite;
      final heard = container
          .read(fightEventsProvider)
          .rolled
          .listen((e) => elite = e.elite);
      addTearDown(heard.cancel);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: UniqueKey(),
          container: container,
          child: MaterialApp(
            home: FightScreen(
              enemyId: 'descent_jaguar',
              enemy: data.enemies['descent_jaguar'] as Map<String, dynamic>,
              modifiers: EncounterModifiers(tower: true, eliteTold: told),
              random: _EveryChance(),
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 6, realMs: 40);
      expect(elite, !told, reason: 'told $told');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
