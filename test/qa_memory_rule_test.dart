// QA guards for the encounter memory (rules 36, 2.10.540, option (c) of
// docs/simulation/encounter-memory.md): whatever a player has or has not met,
// it changes WHICH, never HOW MANY.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/memory_draws.dart';
import 'support/memory_seam.dart';
import 'support/tower_data.dart';

const _tower = [
  'parley', 'bargain', 'trader', 'stranger', 'skills', 'dice', 'relics', //
  'door:market', 'door:rest', 'door:elite',
];
const _descent = [
  'skills', 'dice', 'relics', //
  'dev:lostPath', 'dev:collapse', 'dev:inscription', 'dev:figFruit', //
  'dev:bridge', 'dev:den', 'dev:camp', 'dev:pool', 'dev:seed', 'dev:diary',
];
const _least = 0.8, _most = 3.5;

void main() {
  final data = towerDataFromAssets();
  TowerRun climb(int seed) => towerStart(
      seed: seed, raceId: 'human', professionId: 'warrior', data: data);
  TowerRun descent(int seed) => descentStart(
      seed: seed, raceId: 'human', professionId: 'warrior', data: data);

  /// Any player's memory: each weight at an end or between.
  Map<String, double> anyMemory(List<String> ids, Random random) {
    final w = {
      for (final id in ids)
        id: switch (random.nextInt(3)) {
          0 => _least,
          1 => _most,
          _ => 1 + random.nextInt(5) * .5,
        }
    };
    if (w['trader'] case final trader?) {
      w['merchant'] = (trader + w['stranger']!) / 2;
    }
    return w;
  }

  test('Tower: the same number of events, stores and doors, floor by floor',
      () {
    final random = Random(36);
    var changed = 0;
    for (var seed = 1; seed <= 2000; seed++) {
      final run = climb(seed);
      final today = towerDrawsOf(run);
      final now = withMemory(run, anyMemory(_tower, random), towerDrawsOf);
      Map<String, String> of(Map<String, String> d, String kind) => {
            for (final e in d.entries)
              if (e.key.startsWith(kind)) e.key: e.value
          };
      // Option (c): the floor's own events are left as they are, the parley
      // keeps its share.
      expect(of(now, 'event'), of(today, 'event'), reason: 'seed $seed');
      expect(of(now, 'store').keys, of(today, 'store').keys,
          reason: 'seed $seed: a store on the same landings');
      for (final MapEntry(:key, :value) in of(now, 'doors').entries) {
        final doors = value.split(' ');
        expect(doors, hasLength(3), reason: 'seed $seed $key: $value');
        expect(doors.toSet(), hasLength(3), reason: 'seed $seed $key: $value');
      }
      if ('$now' != '$today') changed++;
    }
    expect(changed, greaterThan(1000), reason: 'the memory does something');
  });

  test('Descent: every event stop still holds one event', () {
    final random = Random(36);
    var changed = 0;
    for (var seed = 1; seed <= 1000; seed++) {
      final run = descent(seed);
      final today = descentDrawsOf(run);
      final now = withMemory(run, anyMemory(_descent, random), descentDrawsOf);
      expect(now.keys, today.keys, reason: 'seed $seed');
      if ('$now' != '$today') changed++;
    }
    expect(changed, greaterThan(500), reason: 'the memory does something');
  });

  /// The share of the chance merchants on floors [first] to [last] each keeper
  /// has, for a player with [memory].
  Map<String, double> keepers(
      Map<String, double>? memory, int first, int last) {
    final n = <String, int>{};
    var all = 0;
    for (var seed = 1; seed <= 12000; seed++) {
      final draws = withMemory(climb(seed), memory, towerDrawsOf);
      for (var f = first; f <= last; f++) {
        final k = draws['keeper:$f'];
        if (k == null) continue;
        all++;
        n[k] = (n[k] ?? 0) + 1;
      }
    }
    return {for (final e in n.entries) e.key: e.value / all};
  }

  test('a rare merchant never takes more than 20 % of the Stranger\'s half',
      () {
    // Nobody met for years, but the trader and the Stranger met last game.
    final memory = {
      for (final id in _tower) id: _most,
      'trader': _least,
      'stranger': _least,
      'merchant': _least,
    };
    for (final (first, last) in [(6, 9), (11, 17), (21, 24), (25, 28)]) {
      final share = keepers(memory, first, last);
      final half = 1 - share['bearded']!;
      expect(half, closeTo(.5, .03), reason: 'floors $first to $last');
      for (final rare in ['skillSeller', 'diceSeller', 'relicSeller']) {
        expect((share[rare] ?? 0) / half, lessThan(.20 + .025),
            reason: '$rare, floors $first to $last: $share');
      }
      expect(share['hooded'] ?? 0, greaterThan(.25),
          reason: 'the Stranger keeps the rest: $share');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
