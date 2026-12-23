// The Green Descent's gate (v2.10.452, the user's option A): a new descent
// plays the callings' cores and quiet first depths whatever its rules (it
// keeps rules 16); a descent begun before keeps its own; the Hex makes the
// next fight's foes stronger, as in the Tower (#1757).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final descent = descentStart(
      seed: 6, raceId: 'human', professionId: 'ranger', data: data);

  test('a new descent plays the gate: the cores on rules 16', () {
    expect(descentGateOn, isTrue);
    expect(descent.rules, towerDescentRules);
    expect(descent.descentGate, isTrue);
    expect(towerCoresOf(descent), isTrue);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(descent.toJson())) as Map<String, dynamic>);
    expect(back.descentGate, isTrue);
    // A descent begun before: no gate, no cores on rules 16.
    final old = TowerRun.fromJson({...descent.toJson()}..remove('descentGate'));
    expect(old.descentGate, isFalse);
    expect(towerCoresOf(old), isFalse);
    // A Tower climb: the cores from rules 22, as before.
    TowerRun climb(int rules) => towerStart(
        seed: 6,
        raceId: 'human',
        professionId: 'ranger',
        rules: rules,
        data: data);
    expect(climb(towerRulesLive).descentGate, isFalse);
    expect(towerCoresOf(climb(towerRulesLive)), isTrue);
    expect(towerCoresOf(climb(16)), isFalse);
  });

  /// [run] standing on the first node of [depth] reachable on its map.
  TowerRun at(TowerRun run, int depth) {
    final map = descentMapOfRun(run);
    final path = <String>[map.entry.id];
    while (path.length < depth) {
      path.add(map.nextOf(path.last).first.id);
    }
    return run.copyWith(floor: depth, path: path, status: TowerStatus.climbing);
  }

  test('the first depths are quiet: no forced ambush, none rolled', () {
    var early = 0;
    for (var depth = 1; depth <= 6; depth++) {
      final floor = descentFloorOf(at(descent, depth), data);
      expect(floor.quietEarly, isTrue);
      expect(floor.ambush, isFalse, reason: 'depth $depth');
      if (floor.floor <= towerEarlyFloors) {
        early++;
        expect(floor.modifiersFor('ranger', raceId: 'human').noAmbush, isTrue,
            reason: 'depth $depth');
      }
    }
    expect(early, greaterThan(0));
    // A descent begun before: its first depths as rules 16 has them.
    final old = TowerRun.fromJson({...descent.toJson()}..remove('descentGate'));
    // (Depth 1 is the calm first fight either way: depth 2.)
    final second = descentFloorOf(at(old, 2), data);
    expect(second.quietEarly, isFalse);
    expect(second.ambush, towerForcedAmbushOf(second.rules, second.floor));
  });

  test('a Hex makes the next fight\'s foes stronger (#1757)', () {
    final run = at(descent, 4);
    final plain = towerFloorOf(run, data);
    final hexed = run.copyWith(gambles: {
      3: [towerHexMark],
    });
    expect(towerHexedOf(hexed), isTrue);
    expect(towerFloorOf(hexed, data).foeScale,
        closeTo(plain.foeScale * towerHexFoeScale, 1e-9));
  });
}
