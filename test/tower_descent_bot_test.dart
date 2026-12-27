// The bot down the Green Descent (tower_bot.dart's playTowerRun(descent:)
// and towerBotWayOf, Descent PR 4): it plays a descent to its end along the
// map's edges, choosing its ways by the hero's state.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('the bot plays a descent to its end along the edges', () {
    var won = 0;
    for (var seed = 1; seed <= 12; seed++) {
      final run = playTowerRun(seed: seed, data: data, descent: true);
      expect(run.isDescent, isTrue);
      expect(run.isOver, isTrue, reason: 'seed $seed');
      final map = descentMapOf(seed);
      expect(descentPathValid(map, run.path), isTrue, reason: 'seed $seed');
      expect(run.path.length, run.floor, reason: 'seed $seed');
      if (run.status == TowerStatus.won) {
        won++;
        expect(map.nodes[run.path.last]!.kind, DescentNodeKind.heart);
      }
    }
    // Same seed, same descent.
    final a = playTowerRun(seed: 5, data: data, descent: true);
    final b = playTowerRun(seed: 5, data: data, descent: true);
    expect(a.path, b.path);
    expect(a.status, b.status);
    expect(won, lessThan(12));
  });

  test('a hurt hero takes the rest; a healthy one the elite', () {
    final map = descentMapOf(3);
    TowerRun at(int health) {
      final start = descentStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      return start.copyWith(health: health);
    }

    // Find a fork with a rest and an elite below one node.
    for (final node in map.nodes.values) {
      final kinds = {for (final n in map.nextOf(node.id)) n.kind};
      if (!kinds.containsAll({DescentNodeKind.rest, DescentNodeKind.elite})) {
        continue;
      }
      final path = <String>[node.id];
      var up = node;
      while (up.depth > 1) {
        up = map.nodes.values.firstWhere(
          (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
        );
        path.insert(0, up.id);
      }
      final waiting = at(1).copyWith(
        floor: node.depth + 1,
        path: path,
        status: TowerStatus.climbing,
      );
      expect(towerBotWayOf(waiting, data).kind, DescentNodeKind.rest);
      final healthy = waiting.copyWith(health: 10000);
      expect(towerBotWayOf(healthy, data).kind, isNot(DescentNodeKind.rest));
      return;
    }
    fail('no fork with a rest and an elite on seed 3');
  });
}
