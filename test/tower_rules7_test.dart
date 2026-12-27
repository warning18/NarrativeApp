// The Tower's rules 7 (docs/proposals/tower-clan-pouches.md, "The knobs"):
// K1 the survival curve of floors 6 to 10, K2 the floor-10 boss for the
// rogue and the ranger, K3 the elf's first floors, the bot's K4 (a spell
// before a skill) and K5 (a bargain refused when it would leave it under
// half its health), and Free hand's reroll and the banish counted by table.
// A new climb plays rules 7; a climb begun on rules 1 to 6 keeps its
// numbers. The pouches (tower_pouch.dart) are on for new climbs since
// v2.10.82; with them off rules 7 deals rules 6's tables (their own test is
// tower_pouch_test.dart).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  // The Tally-Clerk's bargain, as before Fresher Bargains (tower_fresh_test
  // covers the six characters).
  setUpAll(() => towerFreshBargainsOverride = false);
  tearDownAll(() => towerFreshBargainsOverride = null);

  final data = towerDataFromAssets();
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];

  TowerRun start({
    int seed = 7,
    int rules = 7,
    List<String> perks = const [],
    String raceId = 'human',
    String professionId = 'warrior',
  }) =>
      towerStart(
        seed: seed,
        raceId: raceId,
        professionId: professionId,
        perks: perks,
        events: towerEventsLive,
        rules: rules,
        data: data,
      );

  /// [run] read back as if it had begun on [rules] (the same state).
  TowerRun asRules(TowerRun run, int rules) =>
      TowerRun.fromJson({...run.toJson(), 'rules': rules});

  test(
    'a climb begun on rules 7 stays; older rules stay; the pouches are on',
    () {
      expect(towerRulesLive, 33);
      expect(towerRulesMax, 33);
      expect(towerKnobRules, 7);
      // On since v2.10.82 (the user's call, docs/qa/tower-pouch-2.10.81.md).
      expect(towerPouchLive, isTrue);
      expect(start(rules: 7).rules, 7);
      expect(start(rules: 99).rules, towerRulesMax);
      expect(start().pouches, isTrue);
      // A climb saved before the pouches (no 'pouches' nor 'lootPouches')
      // keeps them off.
      final saved = start().toJson()
        ..remove('pouches')
        ..remove('lootPouches');
      final old = TowerRun.fromJson(saved);
      expect(old.pouches, isFalse);
      expect(old.lootPouches, isFalse);
      for (final rules in [1, 2, 3, 4, 5, 6]) {
        expect(start(rules: rules).rules, rules);
      }
    },
  );

  group('K1 and K2: the curve of floors 6 to 10', () {
    test(
      'floors 6 to 10 by towerR7SurvivalScale on rules 7, as 6 elsewhere',
      () {
        for (final p in callings) {
          for (var floor = 1; floor <= towerTop; floor++) {
            final six = towerRulesScaleOf(6, p, floor: floor);
            final seven = towerRulesScaleOf(7, p, floor: floor);
            final knob = towerR7SurvivalScale[floor];
            final boss =
                (floor == towerR7BossFloor ? towerR7BossScale[p] ?? 1.0 : 1.0) *
                    (towerR7ProfessionScale[p] ?? 1.0);
            final expected = knob == null
                ? six * boss
                : six / towerSurvivalScale[floor - 1] * knob * boss;
            expect(seven, closeTo(expected, 1e-9), reason: '$p floor $floor');
          }
        }
        expect(towerR7SurvivalScale.keys, [6, 7, 8, 9, 10]);
      },
    );

    test(
      'the floor-10 boss: warrior and rogue ×.90, ranger ×.84, the others ×1',
      () {
        // The warrior since v2.10.344 (#1617).
        expect(towerR7BossScale, {'warrior': .90, 'rogue': .90, 'ranger': .84});
        for (final p in callings) {
          final ten = towerRulesScaleOf(7, p, floor: 10) /
              towerRulesScaleOf(6, p, floor: 10) /
              (towerR7SurvivalScale[10]! / towerSurvivalScale[9]) /
              (towerR7ProfessionScale[p] ?? 1.0);
          expect(ten, closeTo(towerR7BossScale[p] ?? 1.0, 1e-9), reason: p);
        }
      },
    );

    test('K6: the ranger ×1.05 on every floor, the others ×1', () {
      expect(towerR7ProfessionScale, {'ranger': 1.05});
    });
  });

  test('K3: the foes\' damage against an elf ×.85 on floors 1 to 4', () {
    for (final seed in [3, 11]) {
      final six = towerFloorsFor(seed, data.enemies, events: 2, rules: 6);
      final seven = towerFloorsFor(seed, data.enemies, events: 2, rules: 7);
      for (var f = 0; f < 6; f++) {
        for (final unlocks in [0, 10]) {
          final elf = seven[f].damageFor('elf', 'warrior', unlocks) /
              six[f].damageFor('elf', 'warrior', unlocks);
          expect(elf, closeTo(f < 4 ? .85 : 1.0, 1e-9), reason: 'floor $f');
          expect(
            seven[f].damageFor('human', 'warrior', unlocks),
            six[f].damageFor('human', 'warrior', unlocks),
          );
        }
      }
    }
    expect(towerR7EarlyRaceDamageOf(6, 1, 'elf'), 1.0);
  });

  group('the bot on rules 7 only', () {
    const offer = [
      TowerReward(TowerRewardKind.skill, id: 'a', clan: 'mire'),
      TowerReward(TowerRewardKind.skill, id: 'b'),
      TowerReward(TowerRewardKind.spell, id: 'c'),
    ];

    test('K4: a spell before a skill while it knows fewer than 2', () {
      for (final rules in [6, 7]) {
        final run = start(rules: rules).copyWith(offer: offer);
        final hero = towerHeroOf(run, data);
        expect(hero.knownSpells.length, lessThan(towerBotSpellsWanted));
        expect(towerBotSpellFirst(run, hero, 0), rules == 7 ? 2 : 0);
        expect(towerBotSpellFirst(run, hero, 1), rules == 7 ? 2 : 1);
        // A card that is not a skill stays.
        expect(towerBotSpellFirst(run, hero, null), isNull);
      }
      final mage = start(professionId: 'mage').copyWith(offer: offer);
      final hero = towerHeroOf(mage, data);
      if (hero.knownSpells.length >= towerBotSpellsWanted) {
        expect(towerBotSpellFirst(mage, hero, 0), 0);
      }
    });

    test('K5: a bargain refused when it would leave it under half health', () {
      for (final rules in [6, 7]) {
        final run = start(rules: rules);
        final max = towerHeroOf(run, data).maxHealth;
        expect(towerBotTakesBargain(run, data), isTrue);
        final hurt = run.copyWith(health: (max * .4).round());
        expect(towerBotTakesBargain(hurt, data), rules == 6);
      }
    });

    test('the bot\'s rules 1 to 6 climbs are unchanged by K4 and K5', () {
      // The batch of rules 6 plays no spell first and takes every bargain.
      for (var seed = 1; seed <= 6; seed++) {
        final run = playTowerRun(
          seed: seed,
          data: data,
          events: towerEventsLive,
          rules: 6,
        );
        expect(run.bargains.values.every((cut) => cut > 0), isTrue);
      }
    });
  });

  test('a rules-7 climb saves and loads as it was', () {
    for (var seed = 1; seed <= 4; seed++) {
      var run = playTowerRun(
        seed: seed,
        data: data,
        events: towerEventsLive,
        rules: 7,
      );
      expect(run.rules, 7);
      run = run.copyWith(
        tableKey: '4:levelUp:1',
        tableRerolls: 2,
        tableBanished: true,
      );
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
      );
      expect(back.toJson(), run.toJson());
      expect(back.rules, 7);
      expect(back.tableKey, '4:levelUp:1');
      expect(back.tableRerolls, 2);
      expect(back.tableBanished, isTrue);
    }
    // A save from before the fields reads none.
    final old = TowerRun.fromJson(start(rules: 6).toJson());
    expect(old.tableKey, isNull);
    expect(old.tableRerolls, 0);
    expect(old.tableBanished, isFalse);
    expect(old.pouches, isFalse);
  });

  group('Free hand and the banish, by table on rules 7', () {
    const skills = [
      TowerReward(TowerRewardKind.skill, id: 'skill_a'),
      TowerReward(TowerRewardKind.skill, id: 'skill_b'),
      TowerReward(TowerRewardKind.skill, id: 'skill_c'),
    ];

    /// [rules]'s climb on floor 4 at its loot table, Free hand worn.
    TowerRun lootTable(int rules) {
      final run = start(rules: rules, perks: const [towerPerkFreeHand]);
      final hero = towerHeroOf(run, data);
      final at = run.copyWith(
        floor: 4,
        status: TowerStatus.choosing,
        coins: 30,
        health: 999,
      );
      return at.copyWith(
        offer: towerRunLootFor(at, data, hero),
        table: TowerTableKind.loot,
      );
    }

    test(
      'a free loot reroll, then the Level Up\'s first is free too (5 on 6)',
      () {
        for (final rules in [6, 7]) {
          final loot = lootTable(rules);
          expect(towerRerollPriceOf(loot), 0);
          final rerolled = towerReroll(loot, data);
          expect(rerolled.coins, loot.coins, reason: 'rules $rules: free');
          expect(rerolled.rerolls[4], 1);
          // The floor's Level Up table, on the same floor.
          final levelUp = rerolled.copyWith(
            table: TowerTableKind.levelUp,
            offer: towerRunOfferFor(
              rerolled,
              data,
              4,
              towerHeroOf(rerolled, data),
              levelUp: true,
            ),
            loot: {4: rerolled.offer.first},
          );
          expect(
            towerRerollPriceOf(levelUp),
            rules == 7 ? 0 : 5,
            reason: 'rules $rules',
          );
          final again = towerReroll(levelUp, data);
          expect(levelUp.coins - again.coins, rules == 7 ? 0 : 5);
          // The table's second reroll is paid on both.
          expect(
            towerRerollPriceOf(again),
            rules == 7
                ? towerRerollPrice + towerRerollStep
                : towerRerollPrice + 2 * towerRerollStep,
          );
        }
      },
    );

    test('one banish a table: a second Level Up on a floor can banish too', () {
      for (final rules in [6, 7]) {
        final run = start(rules: rules).copyWith(
          floor: 6,
          status: TowerStatus.choosing,
          coins: 30,
          table: TowerTableKind.levelUp,
          offer: skills,
        );
        expect(towerCanBanish(run, 0), isTrue);
        final once = towerBanish(run, 0);
        expect(once.banished.values, ['skill_a']);
        expect(towerCanBanish(once, 0), isFalse, reason: 'one a table');
        // The floor's next Level Up table (the first one dealt).
        final next = once.copyWith(
          levelUps: {
            6: [skills[1]],
          },
          offer: const [
            TowerReward(TowerRewardKind.skill, id: 'skill_d'),
            TowerReward(TowerRewardKind.skill, id: 'skill_e'),
          ],
        );
        expect(towerCanBanish(next, 0), rules == 7, reason: 'rules $rules');
        if (rules == 7) {
          final twice = towerBanish(next, 0);
          expect(twice.banished.values.toSet(), {'skill_a', 'skill_d'});
          expect(twice.banishedIds, containsAll(['skill_a', 'skill_d']));
          expect(twice.coins, run.coins - 2 * towerBanishPrice);
        }
      }
    });
  });

  test('with the pouches off, rules 7 deals rules 6\'s tables', () {
    for (var seed = 1; seed <= 12; seed++) {
      var run = start(seed: seed, professionId: callings[seed % 3]);
      for (var guard = 0; guard < 80 && !run.isOver; guard++) {
        if (run.status == TowerStatus.climbing) {
          final hero = towerHeroOf(run, data);
          run = towerAfterFight(
            run,
            data,
            won: true,
            healthLeft: hero.maxHealth,
            maxHealthBefore: hero.maxHealth,
          );
          continue;
        }
        if (run.offer.isNotEmpty && run.table != TowerTableKind.oath) {
          final six = asRules(run, 6);
          final hero = towerHeroOf(run, data);
          final redrawn = run.table == TowerTableKind.loot
              ? (
                  towerRunLootFor(run, data, hero),
                  towerRunLootFor(six, data, towerHeroOf(six, data)),
                )
              : (
                  towerRunOfferFor(run, data, run.floor, hero, levelUp: true),
                  towerRunOfferFor(
                    six,
                    data,
                    six.floor,
                    towerHeroOf(six, data),
                    levelUp: true,
                  ),
                );
          expect(redrawn.$1, redrawn.$2, reason: 'seed $seed ${run.floor}');
        }
        if (run.floor >= 12) break;
        run = towerPick(run, data, run.offer.isEmpty ? null : 0);
        run = towerBotGearOrSelf(run, data);
      }
    }
  });
}

/// [run] with its waiting gear (if any) equipped, as the bot would.
TowerRun towerBotGearOrSelf(TowerRun run, TowerData data) =>
    run.pendingGear == null ? run : towerBotGear(run, data);
