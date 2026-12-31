// Rules 36 (2.10.540, the user's yes of 28 December 2026): the encounter
// memory (tower_memory.dart; docs/simulation/encounter-memory.md, option
// (c)). The elements a player has not met for a while weigh more in the draw
// that chooses which of them a place holds, never in how many; no memory
// draws exactly as rules 35. With it, a rare merchant's stall in a Descent
// shows the rare merchant (towerKeeperOf asked him first).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_memory.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// [run]'s save without what rules 36 adds, to read two climbs as one.
  Map<String, dynamic> played(TowerRun run) => run.toJson()
    ..remove('rules')
    ..remove('memoryRule')
    ..remove('metIds');

  test('a climb or a descent begun on rules 36 keeps the memory, not before',
      () {
    expect(towerMemoryRules, 36);
    expect(towerRulesLive, 38);
    expect(towerRulesMax, 38);
    TowerRun climb(int rules) => towerStart(
        seed: 7,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        rules: rules);
    TowerRun descent(int rules) => descentStart(
        seed: 7,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data);
    expect(climb(36).memoryRule, isTrue);
    expect(climb(35).memoryRule, isFalse);
    expect(descent(36).memoryRule, isTrue);
    expect(descent(35).memoryRule, isFalse);
    // Saved with the run; a save from before reads none.
    final run = climb(36).copyWith(
        memory: const {'stranger': 2.5, 'bargain': .8}, seen: const {'trader'});
    final back = TowerRun.fromJson(run.toJson());
    expect(back.memoryRule, isTrue);
    expect(back.memory, {'stranger': 2.5, 'bargain': .8});
    expect(back.seen, {'trader'});
    final old = run.toJson()
      ..remove('memoryRule')
      ..remove('memory')
      ..remove('metIds');
    final read = TowerRun.fromJson(old);
    expect(read.memoryRule, isFalse);
    expect(read.memory, isEmpty);
    expect(read.seen, isEmpty);
  });

  test('no memory: a climb and a descent play exactly as on rules 35', () {
    for (var seed = 1; seed <= 12; seed++) {
      for (final descent in [false, true]) {
        final now =
            playTowerRun(seed: seed, data: data, rules: 36, descent: descent);
        final before =
            playTowerRun(seed: seed, data: data, rules: 35, descent: descent);
        expect(now.memory, isEmpty);
        expect(played(now), played(before),
            reason: 'seed $seed descent $descent');
      }
    }
  });

  test('every weight at 1 draws today: the keeper, the store, the doors', () {
    final r = Random(3);
    for (var i = 0; i < 200; i++) {
      final roll = r.nextDouble();
      expect(towerMemoryKeeperRoll(const {}, roll, 6 + i % 20), roll);
      expect(towerMemoryKeeperRoll(const {'rival': 3}, roll, 10), roll);
    }
    for (var seed = 1; seed <= 40; seed++) {
      for (var k = 0; k < towerForkFloors.length; k++) {
        expect(towerDoorDrawOf(seed, k, memory: const {'parley': 3.5}),
            towerDoorDrawOf(seed, k));
      }
    }
  });

  test('the weights: +0.5 a game unmet, at most 3.5, 0.8 just after', () {
    expect(towerMemoryWeight(0), 1);
    expect(towerMemoryWeight(1), 1.5);
    expect(towerMemoryWeight(5), 3.5);
    expect(towerMemoryWeight(40), 3.5);
    expect(towerMemoryWeight(0, justMet: true), .8);
    expect(const TowerProgress().memoryWeightsFor(descent: false), isEmpty);
    const progress = TowerProgress(memorySince: {
      'tower.stranger': 3,
      'tower.trader': 0,
      'descent.dice': 9
    }, memoryMet: {
      'tower.trader'
    });
    expect(progress.memoryWeightsFor(descent: false),
        {'stranger': 2.5, 'trader': .8});
    expect(progress.memoryWeightsFor(descent: true), {'dice': 3.5});
  });

  test('a run ended counts its mode once; a run going on counts nothing', () {
    final start = towerStart(
        seed: 11,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        rules: 36);
    final ended = start.copyWith(
        status: TowerStatus.dead,
        floor: 9,
        seen: const {'trader', 'door:market', 'door:rest'});
    const before = TowerProgress(
        memorySince: {'tower.stranger': 2, 'descent.dev:bridge': 4},
        memoryMet: {'tower.bargain'});
    // Not over: nothing counted.
    expect(before.afterRun(start).memorySince, before.memorySince);
    final after = before.afterRun(ended);
    expect(after.memorySince['tower.trader'], 0);
    expect(after.memorySince['tower.stranger'], 3);
    expect(after.memorySince['tower.bargain'], 1);
    expect(after.memoryMet,
        {'tower.trader', 'tower.door:market', 'tower.door:rest'});
    // Floor 9 reached: the Elite door (from 13) and the relic seller (22)
    // could not appear, so their counts stay; the skill and dice sellers'
    // (from 7) move.
    expect(after.memorySince.containsKey('tower.door:elite'), isFalse);
    expect(after.memorySince.containsKey('tower.relics'), isFalse);
    expect(after.memorySince['tower.skills'], 1);
    // The Descent's own counts are left alone.
    expect(after.memorySince['descent.dev:bridge'], 4);
    // Saved and read back, the same; a save from before reads no memory.
    final read = TowerProgress.fromJson(after.toJson());
    expect(read.memorySince, after.memorySince);
    expect(read.memoryMet, after.memoryMet);
    final old = after.toJson()
      ..remove('memorySince')
      ..remove('memoryMet');
    expect(
        TowerProgress.fromJson(old).memoryWeightsFor(descent: false), isEmpty);
    // A run of rules 35 changes no count.
    expect(
        before
            .afterRun(
                TowerRun.fromJson({...ended.toJson()}..remove('memoryRule')))
            .memorySince,
        before.memorySince);
  });

  test('a run saved and resumed counts what both halves showed, once', () {
    var progress = const TowerProgress();
    final run = playTowerRun(seed: 5, data: data, progress: progress);
    expect(run.memoryRule, isTrue);
    expect(run.seen, isNotEmpty);
    // The ended run read back from its save (as the end screen's banking
    // after a reload): its seen kept, counted once by the one afterRun.
    final resumed = TowerRun.fromJson(run.toJson());
    expect(resumed.seen, run.seen);
    progress = progress.afterRun(resumed);
    final counted = progress.memorySince;
    for (final id in run.seen) {
      if (towerMemoryTowerIds.contains(id)) {
        expect(counted['tower.$id'], 0, reason: id);
        expect(progress.memoryMet, contains('tower.$id'));
      }
    }
  });

  test('a series of climbs carries the memory: the next climb draws with it',
      () {
    var progress = const TowerProgress();
    for (var seed = 1; seed <= 6; seed++) {
      final run = playTowerRun(seed: seed, data: data, progress: progress);
      expect(run.memory, progress.memoryWeightsFor(descent: false),
          reason: 'frozen as it began');
      progress = progress.afterRun(run);
    }
    expect(progress.memorySince, isNotEmpty);
    expect(progress.memoryWeightsFor(descent: false), isNotEmpty);
  });

  test('the rare merchants weigh more, never above 20% of the hooded half', () {
    int skills(Map<String, double> memory) {
      var n = 0;
      for (var i = 0; i < 20000; i++) {
        final roll = towerMemoryKeeperRoll(memory, i / 20000, 10);
        if (towerRareKeeperOfRoll(roll, 10) == TowerRareKeeper.skills) n++;
      }
      return n;
    }

    // Today: 4% of the chance merchants (8% of the half).
    expect(skills(const {}), closeTo(800, 2));
    expect(skills(const {'skills': 2}), closeTo(1600, 2));
    // Any weight: at most 20% of the half, 10% of the chance merchants.
    expect(skills(const {'skills': 3.5}), closeTo(2000, 2));
    // The trader's half kept when only the rare merchants weigh.
    var trader = 0;
    for (var i = 0; i < 20000; i++) {
      if (towerMemoryKeeperRoll(const {'skills': 3.5}, i / 20000, 10) >=
          towerStrangerChance) {
        trader++;
      }
    }
    expect(trader, closeTo(10000, 2));
  });

  test('the doors: the one met least stays in more often', () {
    var restLeft = 0, restLeftToday = 0;
    for (var seed = 1; seed <= 600; seed++) {
      for (var k = towerDoorFirstEliteFork; k < towerForkFloors.length; k++) {
        if (!towerDoorDrawOf(seed, k).contains('rest')) restLeftToday++;
        if (!towerDoorDrawOf(seed, k,
                memory: const {'door:rest': 3.5, 'door:elite': .8})
            .contains('rest')) {
          restLeft++;
        }
      }
    }
    expect(restLeft, lessThan(restLeftToday ~/ 2));
  });

  test("a Descent's rare merchant shows his own picture (v2.10.540)", () {
    var found = 0;
    for (var seed = 1; seed <= 300 && found < 3; seed++) {
      final run = playTowerRun(seed: seed, data: data, descent: true);
      for (var f = 1; f <= run.floorReached; f++) {
        final rare = towerRareKeeperAt(run, f);
        if (rare == null) continue;
        found++;
        expect(run.rules, lessThan(towerStrangerRules),
            reason: 'a descent keeps its old rules');
        expect(
            towerKeeperOf(run, f),
            switch (rare) {
              TowerRareKeeper.skills => TowerKeeper.skillSeller,
              TowerRareKeeper.dice => TowerKeeper.diceSeller,
              TowerRareKeeper.relics => TowerKeeper.relicSeller,
            },
            reason: 'seed $seed depth $f');
        // The stall's name, lines and wares (TowerEventView.rareKeeper)
        // and its picture (TowerEventView.keeper) name the same merchant.
        final view = towerEventOf(
            run.copyWith(floor: f + 1, status: TowerStatus.climbing, store: f),
            data);
        expect(view?.storeOpen, isTrue, reason: 'seed $seed depth $f');
        expect(view!.rareKeeper, rare, reason: 'seed $seed depth $f');
        expect(view.keeper, towerKeeperOf(run, f));
      }
    }
    expect(found, greaterThan(0));
  });

  test("a Descent's plain stall is always the trader's (v2.10.540)", () {
    var plain = 0;
    for (var seed = 1; seed <= 60; seed++) {
      final run = playTowerRun(seed: seed, data: data, descent: true);
      for (var f = 1; f <= run.floorReached; f++) {
        if (towerRareKeeperAt(run, f) != null) continue;
        plain++;
        expect(towerKeeperOf(run, f), TowerKeeper.bearded,
            reason: 'seed $seed depth $f');
      }
    }
    expect(plain, greaterThan(100));
    // An old Tower climb (rules under 19) keeps v2.10.271's two looks.
    final old = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        rules: 18);
    final looks = {
      for (var f = 1; f < 30; f++) towerKeeperOf(old, f),
    };
    expect(looks, {TowerKeeper.bearded, TowerKeeper.hooded});
  });
}
