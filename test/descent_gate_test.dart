// The Green Descent's gate (v2.10.452, the user's option A): a new descent
// plays the callings' cores and quiet first depths whatever its rules (it
// keeps rules 16); a descent begun before keeps its own; the Hex makes the
// next fight's foes stronger, as in the Tower (#1757).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final descent = descentStart(
    seed: 6,
    raceId: 'human',
    professionId: 'ranger',
    data: data,
  );

  test('a new descent plays the gate: the cores on rules 16', () {
    expect(descentGateOn, isTrue);
    expect(descent.rules, towerDescentRules);
    expect(descent.descentGate, isTrue);
    expect(towerCoresOf(descent), isTrue);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(descent.toJson())) as Map<String, dynamic>,
    );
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
          data: data,
        );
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
        expect(
          floor.modifiersFor('ranger', raceId: 'human').noAmbush,
          isTrue,
          reason: 'depth $depth',
        );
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

  test('the counterweight: foes 10% harder from depth 13, new descents', () {
    expect(descentLateFoeDamage, 1.10);
    final old = TowerRun.fromJson({...descent.toJson()}..remove('descentGate'));
    for (final depth in [6, 12, 13, 18, 24]) {
      final gated = descentFloorOf(at(descent, depth), data);
      final before = descentFloorOf(at(old, depth), data);
      final hits = gated.floor >= 11;
      expect(gated.lateDamage, descentLateFoeDamage, reason: 'depth $depth');
      expect(before.lateDamage, 1.0);
      // Same foes, the same rules otherwise: the damage differs by the step
      // only, from stand-in floor 11 (depth 13).
      expect(
        gated.damageFor('human', 'ranger', 0) /
            before.damageFor('human', 'ranger', 0),
        closeTo(hits ? descentLateFoeDamage : 1.0, 1e-9),
        reason: 'depth $depth',
      );
      expect(hits, depth >= 13, reason: 'depth $depth: floor ${gated.floor}');
    }
  });

  test('a Hex makes the next fight\'s foes stronger (#1757)', () {
    // A descent begun with the December fixes (the app sets them at the
    // start, v2.10.462): main's Hex rule.
    final run = at(descent, 4).copyWith(decFixes: true);
    final plain = towerFloorOf(run, data);
    final hexed = run.copyWith(
      gambles: {
        3: [towerHexMark],
      },
    );
    expect(towerHexedOf(hexed), isTrue);
    expect(
      towerFloorOf(hexed, data).foeScale,
      closeTo(plain.foeScale * towerHexFoeScale, 1e-9),
    );
  });

  test(
      "option A (v2.10.470): an Inker's Edge and a Tracker's Aim sleep in a "
      'gated descent; every other core plays, and a climb keeps them', () {
    TowerRun start(String calling) => descentStart(
          seed: 6,
          raceId: 'human',
          professionId: calling,
          data: data,
        );
    for (final calling in ['rogue', 'ranger']) {
      final run = start(calling);
      expect(towerCoreSleepsOf(run), isTrue, reason: calling);
      expect(towerCoreAwakeOf(run), isFalse, reason: calling);
      // A descent begun before plays no core at all (rules 16), and a climb
      // keeps the calling's core.
      final old = TowerRun.fromJson({...run.toJson()}..remove('descentGate'));
      expect(towerCoreSleepsOf(old), isFalse, reason: calling);
      final climb = towerStart(
        seed: 6,
        raceId: 'human',
        professionId: calling,
        rules: towerRulesLive,
        data: data,
      );
      expect(towerCoreAwakeOf(climb), isTrue, reason: calling);
    }
    for (final calling in ['warrior', 'mage', 'cleric']) {
      expect(towerCoreSleepsOf(start(calling)), isFalse, reason: calling);
      expect(towerCoreAwakeOf(start(calling)), isTrue, reason: calling);
    }
  });
}
