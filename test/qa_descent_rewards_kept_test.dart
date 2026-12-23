// QA guard: what a stop of the Green Descent gives is not lost.
// - A store (the trader, the camp's trade, the pool's word) stays open when
//   the next node is a stop too.
// - Training (a rest, the inscription read) is on top of the Level Ups the
//   hero has earned, not in place of the next one.
// Both fail on 2.10.435, so both are skipped: the fix's PR drops the skip. (If
// the fix shows the store before the way down is picked, the first test's
// last lines go with it.)
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart'
    show towerStoreKindOf;
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(int seed) => descentStart(
      seed: seed, raceId: 'human', professionId: 'warrior', data: data);

  /// The run standing on [node], reached by any path of its map.
  TowerRun? standOn(int seed, bool Function(DescentNode n, DescentMap m) want) {
    final run = start(seed);
    final map = descentMapOfRun(run);
    final path = <String>[map.entry.id];
    TowerRun? found;
    void walk() {
      if (found != null) return;
      final node = map.nodes[path.last]!;
      if (path.length > 1 && want(node, map)) {
        found = run.copyWith(floor: path.length, path: [...path]);
        return;
      }
      for (final next in map.nextOf(path.last)) {
        path.add(next.id);
        walk();
        path.removeLast();
        if (found != null) return;
      }
    }

    walk();
    return found;
  }

  test('a trader met before another stop still sells', () {
    var seen = 0;
    for (var seed = 1; seed <= 60 && seen < 5; seed++) {
      final at = standOn(
          seed,
          (n, m) =>
              n.kind == DescentNodeKind.shop &&
              m.nextOf(n.id).any((x) => descentStopKindOf(x) != null));
      if (at == null) continue;
      seen++;
      var run = descentChooseStop(at, data, 0);
      expect(towerStoreKindOf(run), isNotNull, reason: 'seed $seed: opened');
      final next =
          descentWaysOf(run).firstWhere((n) => descentStopKindOf(n) != null);
      run = descentStep(run, next.id);
      // The next stop waits: the store must have been offered before it, or
      // be there after it.
      final pending = descentStopPending(run);
      run = descentChooseStop(run, data, descentStopOf(run)!.options - 1);
      expect(!pending || towerStoreKindOf(run) != null, isTrue,
          reason: 'seed $seed: the store is gone after the next stop');
    }
    expect(seen, greaterThan(0));
  }, skip: '#1770: the store is lost before another stop');

  test('training does not use up the next Level Up', () {
    var seen = 0;
    for (var seed = 1; seed <= 60 && seen < 5; seed++) {
      final at = standOn(seed, (n, m) => n.kind == DescentNodeKind.rest);
      if (at == null) continue;
      seen++;
      final slept = descentChooseStop(at, data, 0);
      final trained = descentChooseStop(at, data, 1);
      int due(TowerRun r) =>
          towerLevelUpsPending(r.copyWith(xp: {...r.xp, r.floor: 1000}));
      expect(due(trained), due(slept),
          reason: 'seed $seed: Level Ups due after the same fights');
    }
    expect(seen, greaterThan(0));
  }, skip: '#1771: training counts as a Level Up dealt');
}
