// #1860: the Descent's map never says "Fight" for an Elite. A fight node
// whose stand-in floor rolled its Elite is one (descentNodeIsElite), so the
// map shows its skull; the helper matches the fight played.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('descentNodeIsElite is the fight played, on every node walked', () {
    var fights = 0, eliteFights = 0, checked = 0;
    for (var seed = 1; seed <= 30; seed++) {
      var run = descentStart(
          seed: seed, raceId: 'human', professionId: 'warrior', data: data);
      for (var guard = 0; guard < 400 && !run.isOver; guard++) {
        if (descentNeedsRoute(run)) {
          final ways = descentWaysOf(run);
          run = descentStep(run, ways[seed % ways.length].id);
          continue;
        }
        if (run.status == TowerStatus.climbing) {
          final node = descentNodeOf(run)!;
          final floor = descentFloorOf(run, data);
          expect(descentNodeIsElite(run, node, data),
              floor.elite || floor.elitePack,
              reason: 'seed $seed depth ${node.depth} ${node.kind.name}');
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
                  towerPick(run, data, run.offer.isEmpty ? null : 0,
                      hero: towerHeroOf(run, data)),
                  data);
        } else {
          break;
        }
      }
    }
    expect(checked, greaterThan(200));
    // Some plain fight nodes are Elites: the map must say so.
    expect(eliteFights, greaterThan(0), reason: 'of $fights fight nodes');
  });
}
