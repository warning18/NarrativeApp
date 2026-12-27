// Rules 25 (the user's go of 24 December 2026): a failed skill test sends
// the hero back ONE floor, the one failed, to replay; a climb begun on rules
// 24 keeps the fall it drew (1 to towerSetbackMaxFall). And a floor met
// again rolls afresh (#1858, every climb): the setbacks are in its seed.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('rules 25 was live (26 since the giants)', () {
    expect(towerRulesLive, greaterThanOrEqualTo(25));
    expect(towerRulesMax, greaterThanOrEqualTo(25));
    expect(towerReplayOneRules, 25);
  });

  test('a failed test falls one floor on rules 25, as drawn on rules 24', () {
    TowerRun start(int rules) => towerStart(
          seed: 4,
          raceId: 'human',
          professionId: 'mage',
          data: data,
          rules: rules,
        );
    expect(start(towerRulesLive).rules, greaterThanOrEqualTo(25));
    for (var fall = 1; fall <= towerSetbackMaxFall; fall++) {
      expect(towerSetbackFallOf(start(25), fall), 1);
      expect(towerSetbackFallOf(start(24), fall), fall);
    }
  });

  test(
    "the bot's climbs: every failed test lands on the floor it failed on",
    () {
      var failed = 0;
      for (var seed = 1; seed <= 60; seed++) {
        void check(TowerRun run) {
          final e = run.lastEvent;
          if (e == null || e.kind != TowerEventKind.test || e.passed) return;
          expect(e.to, e.from, reason: 'seed $seed: ${e.from} -> ${e.to}');
          failed++;
        }

        playTowerRun(seed: seed, data: data, onEvent: (run, _) => check(run));
      }
      expect(failed, greaterThan(0));
    },
  );

  test('a floor met again after a setback rolls new dice (#1858)', () {
    final run = towerStart(
      seed: 9,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 7, crest: 8);
    final once = towerFightSeedOf(run.copyWith(setbacks: 1));
    final twice = towerFightSeedOf(run.copyWith(setbacks: 2));
    expect(once, isNot(towerFightSeedOf(run)));
    expect(twice, isNot(once));
    // The same fight opened again rolls the same (no gain in restarting).
    expect(towerFightSeedOf(run.copyWith(setbacks: 1)), once);
    // A floor above the crest: as before, whatever the setbacks.
    final fresh = run.copyWith(floor: 9);
    expect(
      towerFightSeedOf(fresh.copyWith(setbacks: 2)),
      towerFightSeedOf(fresh),
    );
  });
}
