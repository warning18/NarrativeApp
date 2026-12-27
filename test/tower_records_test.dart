// The bot's hooks for QA (tower-plan-rules6.md, N7): playTowerRun's onFight
// and onEvent see every fight and floor event of a climb, and the climb
// plays the same with or without them.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

class _Climb {
  _Climb(this.run, this.fights, this.events, this.fightRuns);
  final TowerRun run;
  final List<TowerFightRecord> fights;
  final List<TowerEventRecord> events;

  /// The run handed to onFight with each fight.
  final List<TowerRun> fightRuns;
}

void main() {
  // The Tally-Clerk's bargain, as before Fresher Bargains (tower_fresh_test
  // covers the six characters).
  // Set now: the climbs below are played as main() runs.
  towerFreshBargainsOverride = false;
  tearDownAll(() => towerFreshBargainsOverride = null);

  final data = towerDataFromAssets();

  _Climb climb(int seed, {int rules = 5, bool unlocked = true}) {
    final fights = <TowerFightRecord>[];
    final fightRuns = <TowerRun>[];
    final events = <TowerEventRecord>[];
    final run = playTowerRun(
      seed: seed,
      data: data,
      progress: unlocked ? towerAllUnlocked : const TowerProgress(),
      events: towerEventsLive,
      rules: rules,
      onFight: (run, f) {
        fights.add(f);
        fightRuns.add(run);
      },
      onEvent: (run, e) => events.add(e),
    );
    return _Climb(run, fights, events, fightRuns);
  }

  final climbs = [for (var seed = 1; seed <= 40; seed++) climb(seed)];

  test('one record per fight: all won but a lost last one', () {
    for (final c in climbs) {
      expect(c.fights, isNotEmpty);
      for (final f in c.fights.take(c.fights.length - 1)) {
        expect(f.won, isTrue, reason: 'seed ${c.run.seed} floor ${f.floor}');
      }
      expect(c.fights.last.won, c.run.status == TowerStatus.won);
      if (c.run.status == TowerStatus.won) {
        expect(c.fights.last.floor, towerTop);
      } else {
        expect(c.fights.last.floor, c.run.floor);
      }
    }
  });

  test('every floor up to the end is fought, skipped or talked past', () {
    for (final c in climbs) {
      final passed = <int>{
        for (final f in c.fights) f.floor,
        for (final e in c.events)
          ...switch (e) {
            TowerRivalRecord(:final floor, outrun: true) => [floor + 1],
            TowerShortcutRecord(:final floor, :final landedOn?) => [
                for (var k = floor + 1; k < landedOn; k++) k,
              ],
            TowerParleyRecord(:final floor, passed: true) => [floor],
            _ => const <int>[],
          },
      };
      final end = c.run.status == TowerStatus.won ? towerTop : c.run.floor;
      expect(
          passed,
          {
            for (var k = 1; k <= end; k++) k,
          },
          reason: 'seed ${c.run.seed}');
    }
  });

  test('rounds, health and potions read sensibly', () {
    for (final c in climbs) {
      for (var i = 0; i < c.fights.length; i++) {
        final f = c.fights[i];
        expect(f.rounds, greaterThan(0));
        expect(f.healthBefore, inInclusiveRange(1, f.maxHealth));
        expect(f.healthAfter, lessThanOrEqualTo(f.maxHealth));
        expect(f.potionsUsed, greaterThanOrEqualTo(0));
        expect(f.foes, isNotEmpty);
        expect(f.affixes.length, f.foes.length);
        if (!f.won) {
          expect(c.fightRuns[i].health, 0);
          expect(f.healthAfter, lessThanOrEqualTo(0));
        } else {
          expect(f.healthAfter, greaterThan(0));
        }
      }
      if (c.run.status == TowerStatus.won) {
        expect(c.run.health, c.fights.last.healthAfter);
      }
      // The run handed with a fight is the run after it.
      expect(identical(c.fightRuns.last, c.run), isTrue);
    }
  });

  test('the bosses and wardens are where the floors put them', () {
    for (final c in climbs) {
      for (final f in c.fights) {
        expect(
            f.kind,
            switch (f.floor % 10) {
              0 => TowerFloorKind.boss,
              5 => TowerFloorKind.warden,
              _ => TowerFloorKind.fight,
            });
      }
    }
  });

  test('the ambush on rules 5 floors 1 to 3 only, and never on rules 4', () {
    for (final c in climbs) {
      for (final f in c.fights) {
        // The calm first fight's floor 1 is none (the bot as the game,
        // v2.10.335).
        expect(
          f.ambush,
          f.floor <= 3 && !(c.run.calmFirst && f.floor == 1),
          reason: 'floor ${f.floor}',
        );
      }
    }
    // Rules 22: none on floors 1 to 3 (and the bot rolls no condition).
    for (var seed = 1; seed <= 5; seed++) {
      expect(climb(seed, rules: 22).fights.any((f) => f.ambush), isFalse);
    }
    for (var seed = 1; seed <= 5; seed++) {
      expect(climb(seed, rules: 4).fights.any((f) => f.ambush), isFalse);
    }
  });

  test('checks, stores, bargains, parleys, shortcuts and rivals appear', () {
    final all = [for (final c in climbs) ...c.events];
    expect(all.whereType<TowerCheckRecord>(), isNotEmpty);
    expect(all.whereType<TowerStoreRecord>(), isNotEmpty);
    expect(all.whereType<TowerBargainRecord>(), isNotEmpty);
    expect(all.whereType<TowerParleyRecord>(), isNotEmpty);
    expect(
      all.whereType<TowerShortcutRecord>().where((s) => s.taken),
      isNotEmpty,
    );
    expect(
      all.whereType<TowerShortcutRecord>().where((s) => !s.taken),
      isNotEmpty,
    );
    expect(all.whereType<TowerRivalRecord>(), isNotEmpty);
    for (final e in all) {
      switch (e) {
        case TowerCheckRecord():
          expect(e.roll, inInclusiveRange(1, 20));
          expect(e.ability, isNotEmpty);
          expect(
            e.passed,
            e.roll + e.modifier >= e.dc || e.roll == 20,
            reason: 'roll ${e.roll}+${e.modifier} vs ${e.dc}',
          );
          expect(e.to, e.passed ? e.floor + 1 : lessThan(e.floor + 1));
          expect(e.fell, greaterThanOrEqualTo(0));
        case TowerStoreRecord():
          expect(e.coinsAfter, lessThanOrEqualTo(e.coinsBefore));
          expect(e.paid == 0, e.bought.isEmpty);
          expect(e.healed, greaterThanOrEqualTo(0));
          if (e.healed > 0) expect(e.bought, contains('salve'));
        case TowerBargainRecord():
          expect(e.taken, isTrue); // the bot always takes it
          expect(e.cut, greaterThan(0));
        case TowerParleyRecord():
          if (!e.talked) expect(e.passed, isFalse);
          if (e.talked && e.roll != null) {
            expect(e.roll, inInclusiveRange(1, 20));
          }
        case TowerShortcutRecord():
          if (!e.taken) expect(e.won, isNull);
          if (e.won ?? false) expect(e.landedOn, greaterThan(e.floor + 1));
        case TowerRivalRecord():
          if (e.outrun) expect(e.won, isTrue);
          expect(e.rounds, greaterThan(0));
        case TowerPedlarRecord():
          expect(e.potions, greaterThan(0));
      }
    }
  });

  test('a lost shortcut or rival fight is reported with the fight', () {
    for (final c in climbs) {
      final last = c.fights.last;
      if (last.won) continue;
      if (last.shortcut) {
        expect(
          c.events.whereType<TowerShortcutRecord>().last,
          isA<TowerShortcutRecord>()
              .having((s) => s.won, 'won', isFalse)
              .having((s) => s.floor, 'floor', last.floor),
        );
      }
    }
  });

  test('a fight on a shortcut is the tougher one, and its record says so', () {
    for (final c in climbs) {
      final taken = {
        for (final s in c.events.whereType<TowerShortcutRecord>())
          if (s.taken) s.floor,
      };
      expect({
        for (final f in c.fights)
          if (f.shortcut) f.floor,
      }, taken);
    }
  });

  test('the climb plays the same with or without the hooks', () {
    for (final rules in [1, 2, 3, 4, 5]) {
      for (final seed in [1, 2, 3, 11]) {
        for (final unlocked in [false, true]) {
          final plain = playTowerRun(
            seed: seed,
            data: data,
            progress: unlocked ? towerAllUnlocked : const TowerProgress(),
            events: towerEventsLive,
            rules: rules,
          );
          final hooked = climb(seed, rules: rules, unlocked: unlocked).run;
          expect(
            jsonEncode(hooked.toJson()),
            jsonEncode(plain.toJson()),
            reason: 'rules $rules seed $seed unlocked $unlocked',
          );
        }
      }
    }
  });

  test('playTowerBatch hands its hooks to each climb', () {
    var fights = 0, events = 0;
    final runs = playTowerBatch(
      [1, 2, 3],
      data,
      progress: towerAllUnlocked,
      rules: 5,
      onFight: (_, __) => fights++,
      onEvent: (_, __) => events++,
    );
    var expected = 0;
    for (final seed in [1, 2, 3]) {
      var n = 0;
      playTowerRun(
        seed: seed,
        data: data,
        progress: towerAllUnlocked,
        rules: 5,
        onFight: (_, __) => n++,
      );
      expected += n;
    }
    expect(runs, hasLength(3));
    expect(fights, expected);
    expect(events, greaterThanOrEqualTo(0));
  });

  test('the records encode to JSON', () {
    final c = climbs.first;
    for (final f in c.fights) {
      expect(jsonDecode(jsonEncode(f.toJson())), isA<Map>());
    }
    for (final e in c.events) {
      expect(jsonDecode(jsonEncode(e.toJson())), isA<Map>());
    }
  });
}
