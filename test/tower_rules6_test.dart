// The Tower's rules 6 (docs/proposals/tower-plan-rules6.md, "Now", N1 to
// N6, the user's yes): the peoples' health an unlock, the wall of floor 4
// and the mage's and rogue's first floors, the callings' peaks, the Heat
// ladder, a spell in the Level Up table's third place, marks ×1.25. A new
// climb plays rules 6; a climb begun on rules 1 to 5 keeps its numbers.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final unlocks = towerAllUnlocked.unlocksOwned;
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];

  TowerRun start({
    int seed = 7,
    int rules = 6,
    int heat = 0,
    int unlocksOwned = 0,
    String raceId = 'human',
    String professionId = 'warrior',
  }) =>
      towerStart(
        seed: seed,
        raceId: raceId,
        professionId: professionId,
        unlocksOwned: unlocksOwned,
        events: towerEventsLive,
        heat: heat,
        rules: rules,
        data: data,
      );

  test('a climb begun on rules 6 stays on rules 6 (rules 8 is live)', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerRetuneRules, 6);
    expect(start(rules: 6).rules, 6);
    expect(start(rules: 99).rules, towerRulesMax);
    for (final rules in [1, 2, 3, 4, 5]) {
      expect(start(rules: rules).rules, rules);
    }
  });

  group('N1 the peoples\' health an unlock', () {
    test('elf, dwarf, human .025, orc .0325, voidkin .03 on rules 6', () {
      const six = {
        'elf': .025,
        'dwarf': .025,
        'human': .025,
        'orc': .0325,
        'voidkin': .03,
      };
      const five = {
        'elf': .01,
        'dwarf': .015,
        'human': .03,
        'orc': .03,
        'voidkin': .03,
      };
      for (final race in six.keys) {
        for (final p in callings) {
          final share = towerSurvivalHealthPerUnlockScale *
              (towerSurvivalProfessionHealthPerUnlock[p] ?? 1.0);
          expect(
            towerHealthPerUnlockFor(race, p, rules: 6),
            closeTo(six[race]! * share, 1e-12),
            reason: '$race $p',
          );
          expect(
            towerHealthPerUnlockFor(race, p, rules: 5),
            closeTo(five[race]! * share, 1e-12),
            reason: '$race $p',
          );
          // Rules 1 and 2 keep the flat trim.
          expect(towerHealthPerUnlockFor(race, p, rules: 2), five[race]);
        }
      }
    });

    test('the hero\'s health and the early floors\' damage follow it', () {
      for (final race in ['elf', 'dwarf', 'human', 'orc', 'voidkin']) {
        final bare = towerFreshHero(race, 'warrior', const [], data);
        for (final rules in [5, 6]) {
          final hero = towerFreshHero(
            race,
            'warrior',
            const [],
            data,
            unlocksOwned: unlocks,
            rules: rules,
          );
          final factor =
              1 + towerHealthPerUnlockFor(race, 'warrior', rules: rules) * 10;
          expect(
            hero.maxHealth,
            (bare.maxHealth * factor).round(),
            reason: '$race rules $rules',
          );
          expect(
            towerEarlyDamageFor(
              rules,
              2,
              raceId: race,
              professionId: 'warrior',
              unlocksOwned: 10,
            ),
            closeTo(pow(factor, towerEarlyUnlockDamage), 1e-12),
          );
        }
      }
      // An elf warrior with all ten: ×2.13 of health (was ×1.45).
      expect(
        1 + towerHealthPerUnlockFor('elf', 'warrior', rules: 6) * 10,
        closeTo(2.133, .001),
      );
    });
  });

  group('N2 the first floors', () {
    test('floor 4 at 2.4; the mage ×.80 and the rogue ×.90 on floors 1-4', () {
      for (final p in callings) {
        for (var floor = 0; floor <= towerTop; floor++) {
          final five = towerRulesScaleOf(5, p, floor: floor);
          final early = floor >= 1 && floor <= 4
              ? (p == 'mage' ? .80 : (p == 'rogue' ? .90 : 1.0))
              : 1.0;
          final wall = floor == 4 ? 2.4 / 3.0 : 1.0;
          // v2.10.238: the ranger 1.03 and the cleric 1.00 (were 1.00 and
          // .95) on the calling pass.
          final ranger = p == 'ranger' ? 1.03 / .96 : 1.0;
          final cleric = p == 'cleric' ? 1.00 / .95 : 1.0;
          // v2.10.221: the mage 1.00 (was .96) on the calling pass.
          final mage = p == 'mage' ? 1.00 / .96 : 1.0;
          expect(
            towerRulesScaleOf(6, p, floor: floor),
            closeTo(five * early * wall * ranger * cleric * mage, 1e-12),
            reason: '$p floor $floor',
          );
        }
      }
      expect(towerRetuneSurvivalScale, {4: 2.4});
      expect(towerSurvivalScale[3], 3.0, reason: 'rules 3 to 5 keep 3.0');
    });

    test('the floor\'s fight reads them (a mage on floor 4)', () {
      for (final seed in [1, 7, 42]) {
        TowerFloor f(int rules) => towerFloorOf(
              start(
                seed: seed,
                rules: rules,
                professionId: 'mage',
              ).copyWith(floor: 4),
              data,
            );
        expect(f(6).enemyIds, f(5).enemyIds);
        expect(
          f(6).extraFor('mage') / f(5).extraFor('mage'),
          closeTo(.80 * 2.4 / 3.0 * 1.00 / .96, 1e-9),
        );
      }
    });
  });

  group('N3 the callings', () {
    test('peaks: rogue .94, ranger .84, cleric 1.03; others as before', () {
      for (final p in callings) {
        for (final events in [0, 1, 2]) {
          final want = switch (p) {
            'rogue' => .94,
            'ranger' => .84,
            'cleric' => 1.03,
            _ => towerProfessionScale[p]!,
          };
          final base = towerProfessionScaleOf(p, events: events);
          expect(
            towerProfessionScaleOf(p, events: events, peak: true, rules: 6),
            closeTo(base / towerProfessionScale[p]! * want, 1e-12),
            reason: '$p $events',
          );
          // Off the peaks and on rules 5, as before.
          expect(towerProfessionScaleOf(p, events: events, rules: 6), base);
          expect(
            towerProfessionScaleOf(p, events: events, peak: true, rules: 5),
            towerProfessionScaleOf(p, events: events, peak: true),
          );
        }
      }
      expect(
        towerProfessionScaleOf('cleric', peak: true, rules: 5),
        closeTo(1.08 * towerFoeScale, 1e-12),
      );
    });

    test('the ranger 1.03 on the calling pass (was .96, then 1.00)', () {
      // v2.10.238 (every calling open, the 2% cap): the ranger 1.03, the
      // cleric 1.00 (was .95).
      expect(towerRetuneSurvivalProfessionScale['ranger'], 1.03);
      expect(towerSurvivalProfessionScale['ranger'], .96);
      expect(towerRetuneSurvivalProfessionScale['cleric'], 1.00);
      expect(towerSurvivalProfessionScale['cleric'], .95);
      // v2.10.221: the mage 1.00 (was .96), the no-unlocks cap.
      expect(towerRetuneSurvivalProfessionScale['mage'], 1.00);
      expect(towerSurvivalProfessionScale['mage'], .96);
      for (final p in ['rogue', 'warrior']) {
        expect(
          towerRetuneSurvivalProfessionScale[p],
          towerSurvivalProfessionScale[p],
        );
      }
    });
  });

  group('N4 the Heat ladder', () {
    test('the factors on rules 6, rules 5 as before', () {
      for (var floor = 1; floor <= towerTop; floor++) {
        final upper = floor >= towerHeatUpperFloor;
        final six = [
          1.0,
          1.02,
          1.02,
          1.02,
          upper ? 1.02 * 1.03 : 1.02,
          upper ? 1.09 * 1.03 : 1.02,
        ];
        final five = [
          1.0,
          1.05,
          1.05,
          1.05,
          upper ? 1.05 * 1.04 : 1.05,
          upper ? 1.12 * 1.04 : 1.05,
        ];
        for (var heat = 0; heat <= towerHeatMax; heat++) {
          expect(
            towerHeatScaleOf(heat, floor, rules: 6),
            closeTo(six[heat], 1e-12),
          );
          expect(
            towerHeatScaleOf(heat, floor, rules: 5),
            closeTo(five[heat], 1e-12),
          );
          expect(
            towerHeatScaleOf(heat, floor),
            towerHeatScaleOf(heat, floor, rules: 5),
          );
        }
      }
    });

    test('Smoke +2 affixes, Flame\'s Elite +.10 on rules 6', () {
      for (final kind in TowerFloorKind.values) {
        final peak = kind != TowerFloorKind.fight;
        expect(towerHeatAffixesOf(2, kind, rules: 6), peak ? 2 : 0);
        expect(towerHeatAffixesOf(2, kind, rules: 5), peak ? 1 : 0);
        expect(towerHeatAffixesOf(1, kind, rules: 6), 0);
      }
      expect(towerEliteChanceOf(3, 12, .12, rules: 6), closeTo(.22, 1e-12));
      expect(towerEliteChanceOf(3, 12, .12, rules: 5), closeTo(.17, 1e-12));
      expect(towerEliteChanceOf(3, 10, .12, rules: 6), .12);
      expect(towerEliteChanceOf(2, 12, .12, rules: 6), .12);
    });

    test('the floors carry them: a boss at Smoke two affixes more', () {
      for (final seed in [1, 5, 9]) {
        final plain = towerFloorsFor(seed, data.enemies, rules: 6);
        final smoke = towerFloorsFor(seed, data.enemies, heat: 2, rules: 6);
        final old = towerFloorsFor(seed, data.enemies, heat: 2, rules: 5);
        for (var i = 0; i < towerTop; i++) {
          expect(smoke[i].enemyIds, plain[i].enemyIds);
          if (plain[i].kind == TowerFloorKind.boss) {
            expect(smoke[i].affixes.length, plain[i].affixes.length + 2);
            expect(old[i].affixes.length, plain[i].affixes.length + 1);
          }
          expect(smoke[i].extra / plain[i].extra, closeTo(1.02, 1e-9));
        }
      }
    });
  });

  group('N5 the Level Up table\'s third place', () {
    List<TowerReward> table(
      int seed,
      int rules, {
      Set<String> spellsKnown = const {},
    }) =>
        towerOfferFor(
          seed: seed,
          floor: 6,
          hero: TowerHeroView(
            raceId: 'human',
            professionId: 'mage',
            health: 30,
            maxHealth: 30,
            knownSpellIds: spellsKnown,
          ),
          items: data.items,
          dice: data.dice,
          skills: data.skills,
          spells: data.spells,
          random: Random(seed),
          levelUp: true,
          rules: rules,
        );

    test('a spell, never a die, on rules 6; a die now and then on 5', () {
      var dice5 = 0, spells6 = 0;
      for (var seed = 1; seed <= 60; seed++) {
        final six = table(seed, 6);
        expect(six, hasLength(towerLevelUpCards), reason: 'seed $seed');
        expect(
          six.where((c) => c.kind == TowerRewardKind.die),
          isEmpty,
          reason: 'seed $seed',
        );
        spells6 += six.where((c) => c.kind == TowerRewardKind.spell).length;
        final five = table(seed, 5);
        expect(five, hasLength(towerLevelUpCards));
        dice5 += five.where((c) => c.kind == TowerRewardKind.die).length;
      }
      expect(spells6, 60);
      expect(dice5, greaterThan(10));
    });

    test('no spell left: still three, a skill in its place, no die', () {
      final all = {
        for (final MapEntry(:key, :value) in data.spells.entries)
          if (value is Map && value['professionID'] == 'mage') key,
      };
      expect(all, isNotEmpty);
      for (var seed = 1; seed <= 30; seed++) {
        final six = table(seed, 6, spellsKnown: all);
        expect(six, hasLength(towerLevelUpCards), reason: 'seed $seed');
        expect(six.map((c) => c.id).toSet(), hasLength(towerLevelUpCards));
        expect(
          six.where(
            (c) =>
                c.kind == TowerRewardKind.die ||
                c.kind == TowerRewardKind.spell,
          ),
          isEmpty,
          reason: 'seed $seed',
        );
      }
    });
  });

  group('N6 marks ×1.25', () {
    test('rules 6 banks 1.25 times, rounded down once with Heat', () {
      for (var cleared = 0; cleared <= towerTop; cleared++) {
        for (var heat = 0; heat <= towerHeatMax; heat++) {
          final five = towerMarksOf(cleared, 1, heat: heat, rules: 5);
          final plain = towerMarksOf(cleared, 1);
          expect(towerMarksOf(cleared, 1, heat: heat), five);
          expect(
            towerMarksOf(cleared, 1, heat: heat, rules: 6),
            (plain * towerHeatMarksFactor(heat) * 1.25).floor(),
          );
        }
      }
      expect(towerMarksOf(towerTop, 0, rules: 6), 76); // 61 × 1.25
      expect(towerMarksOf(towerTop, 0, heat: 5, rules: 6), 171);
    });

    test('a climb\'s marks read its rules', () {
      final six = start().copyWith(floor: 12);
      final five = start(rules: 5).copyWith(floor: 12);
      expect(five.marksEarned, towerMarksOf(11, 0));
      expect(six.marksEarned, (towerMarksOf(11, 0) * 1.25).floor());
    });
  });

  test('a rules-6 climb saves and loads with its numbers', () {
    for (final raceId in ['elf', 'orc']) {
      final run = start(
        raceId: raceId,
        professionId: 'rogue',
        unlocksOwned: unlocks,
        heat: 3,
      );
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
      );
      expect(back.rules, 6);
      expect(
        towerHeroOf(back, data).maxHealth,
        towerHeroOf(run, data).maxHealth,
      );
      for (final floor in [2, 4, 10, 15]) {
        final a = towerFloorOf(run.copyWith(floor: floor), data);
        final b = towerFloorOf(back.copyWith(floor: floor), data);
        expect(b.extraFor('rogue'), a.extraFor('rogue'));
        expect(b.affixes, a.affixes);
        expect(b.rules, 6);
      }
    }
  });

  test('the bot plays rules 6 to an end, rules 5 as its own', () {
    for (final rules in [5, 6]) {
      final run = playTowerRun(
        seed: 3,
        data: data,
        progress: towerAllUnlocked,
        events: towerEventsLive,
        heat: 2,
        rules: rules,
      );
      expect(run.isOver, isTrue);
      expect(run.rules, rules);
    }
  });
}
