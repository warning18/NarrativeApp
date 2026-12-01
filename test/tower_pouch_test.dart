// The Tower's clan pouches (rules 7, lib/data/tower/tower_pouch.dart,
// docs/proposals/tower-clan-pouches.md): with the switch on (the test's
// override; towerPouchLive is off), a table is its pouches first, then the
// opened pouch's cards. The Level Up's clan pouches, the loot's Gear,
// Supplies, Purse and Gamble pouches, the stat card's caps, the pouch step
// saved and resumed, and the three switches.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/sim_growth.dart' show simSkillScore;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_clans.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  setUp(() => towerPouchOverride = true);
  tearDown(() {
    towerPouchOverride = null;
    towerPouchOathPaceOverride = null;
    towerGambleLayoutOverride = null;
    towerPouchBetterGiftFirstOverride = null;
  });

  TowerRun start(
          {int seed = 7,
          int rules = 7,
          List<String> pool = towerStartClanPool,
          String professionId = 'warrior'}) =>
      towerStart(
          seed: seed,
          raceId: 'human',
          professionId: professionId,
          clanPool: pool,
          events: towerEventsLive,
          rules: rules,
          data: data);

  TowerRun win(TowerRun run) {
    final hero = towerHeroOf(run, data);
    return towerAfterFight(run, data,
        won: true,
        healthLeft: hero.maxHealth,
        potionsLeft: run.potions,
        maxHealthBefore: hero.maxHealth);
  }

  /// [run] played on (fights won, the first pouch opened, its first card
  /// taken, gear equipped) to its first pouch step of [table] from floor
  /// [from]; null if none by floor 20.
  TowerRun? toStep(TowerRun run, TowerTableKind table, {int from = 1}) {
    for (var guard = 0; guard < 300 && !run.isOver; guard++) {
      if (run.floor > 20) return null;
      if (run.status == TowerStatus.climbing) {
        run = win(run.store != null ? run.copyWith(clearStore: true) : run);
        continue;
      }
      if (run.atPouchStep && run.table == table && run.floor >= from) {
        return run;
      }
      if (run.pendingGear != null) {
        run = towerEquip(run, data);
      } else if (run.atPouchStep) {
        run = towerOpenPouch(run, data, 0);
      } else {
        run = towerPick(run, data, run.offer.isEmpty ? null : 0);
      }
    }
    return null;
  }

  int indexOf(TowerRun run, TowerPouchKind kind) =>
      towerPouchesOf(run, data).indexWhere((p) => p.kind == kind);

  test('the switch: pouches on rules 7 only, read when the climb begins', () {
    expect(start().pouches, isTrue);
    expect(start(rules: 6).pouches, isFalse);
    towerPouchOverride = false;
    expect(start().pouches, isFalse);
  });

  group('the loot\'s pouches', () {
    test('Gear, Supplies, Purse; a Gamble in one\'s place on some tables', () {
      var gambles = 0, tables = 0;
      for (var seed = 1; seed <= 200; seed++) {
        final run = win(start(seed: seed));
        expect(run.atPouchStep, isTrue);
        expect(run.table, TowerTableKind.loot);
        expect(run.offer, isEmpty);
        final pouches = towerPouchesOf(run, data);
        expect(pouches, hasLength(3));
        expect(pouches.map((p) => p.id).toSet(), hasLength(3));
        tables++;
        if (pouches.any((p) => p.isGamble)) gambles++;
        expect(
            pouches.where((p) => !p.isGamble).map((p) => p.kind),
            everyElement(isIn(const [
              TowerPouchKind.gear,
              TowerPouchKind.supplies,
              TowerPouchKind.purse,
            ])));
        // Nothing is picked at the pouch step.
        expect(identical(towerPick(run, data, 0), run), isTrue);
        expect(identical(towerPick(run, data, null), run), isTrue);
      }
      expect(gambles / tables, closeTo(towerGambleLootChance, .07));
    });

    test('Gear: three pieces of different slots; Equip or Keep follows', () {
      final run = win(start());
      final gear = towerOpenPouch(run, data, indexOf(run, TowerPouchKind.gear));
      expect(gear.pouch, 'gear');
      expect(gear.offer, hasLength(3));
      expect(gear.offer.every((c) => c.kind == TowerRewardKind.gear), isTrue);
      final slots = {
        for (final c in gear.offer) (data.items[c.id] as Map)['equipSlot'],
      };
      expect(slots.length, greaterThanOrEqualTo(2),
          reason: 'different slots where possible');
      final taken = towerPick(gear, data, 0);
      expect(taken.pendingGear?.itemId, gear.offer[0].id);
      final equipped = towerEquip(taken, data);
      expect(equipped.pendingGear, isNull);
      expect(equipped.pouch, isNull);
      expect(towerHeroOf(equipped, data).equippedItemIds,
          contains(gear.offer[0].id));
    });

    test('Supplies: three bundles; Purse: three, the large one with a catch',
        () {
      final run = win(start());
      final supplies =
          towerOpenPouch(run, data, indexOf(run, TowerPouchKind.supplies));
      expect(supplies.offer.map((c) => c.kind),
          everyElement(TowerRewardKind.bundle));
      expect(supplies.offer.map((c) => c.id).toSet(), hasLength(3));
      final purse =
          towerOpenPouch(run, data, indexOf(run, TowerPouchKind.purse));
      expect(
          purse.offer.map((c) => c.kind), everyElement(TowerRewardKind.purse));
      expect(purse.offer.last.id, towerPurseCatchId);
      expect(purse.offer.last.amount, greaterThan(purse.offer[1].amount));
      final hero = towerHeroOf(purse, data);
      final large = towerPick(purse, data, 2);
      expect(large.coins, purse.coins + purse.offer.last.amount);
      expect(large.health,
          purse.health - (hero.maxHealth * towerPurseCatchShare).round());
    });

    TowerRun gambleStep() {
      for (var seed = 1;; seed++) {
        final run = win(start(seed: seed));
        if (towerPouchesOf(run, data).any((p) => p.isGamble)) return run;
      }
    }

    test('Gamble, one face down among two face up (the default)', () {
      expect(towerGambleLayout, TowerGambleLayout.oneAmongTwo);
      final run = gambleStep();
      final open =
          towerOpenPouch(run, data, indexOf(run, TowerPouchKind.gamble));
      expect(open.offer, hasLength(3));
      expect(open.offer.where((c) => c.kind == TowerRewardKind.gamble),
          hasLength(1));
      expect(open.gambleOutcome, isNotNull);
      expect(open.gambleOutcomes, isEmpty);
    });

    test('Gamble, three face down: each its own outcome, each read', () {
      towerGambleLayoutOverride = TowerGambleLayout.threeFaceDown;
      final run = gambleStep();
      final open =
          towerOpenPouch(run, data, indexOf(run, TowerPouchKind.gamble));
      expect(
          open.offer.map((c) => c.kind), everyElement(TowerRewardKind.gamble));
      expect(open.gambleOutcomes, hasLength(3));
      final hero = towerHeroOf(open, data)..perception = towerGambleHintKind;
      for (var i = 0; i < 3; i++) {
        expect(towerGambleHintAt(open, hero, i), TowerGambleHint.kind);
      }
      // A Hoard taken pays its coins, whichever card it lay under.
      final rigged = open.copyWith(gambleOutcomes: const [
        TowerGambleOutcome.dud,
        TowerGambleOutcome.hoard,
        TowerGambleOutcome.dud,
      ]);
      expect(towerPick(rigged, data, 1).coins, greaterThan(rigged.coins));
      expect(towerPick(rigged, data, 0).coins, rigged.coins);
      // Saved and read back.
      final back = TowerRun.fromJson(
          jsonDecode(jsonEncode(open.toJson())) as Map<String, dynamic>);
      expect(back.gambleOutcomes, open.gambleOutcomes);
    });
  });

  group('the Level Up\'s clan pouches', () {
    test('a pool of 3 or fewer: all its clans, in its order', () {
      final run = toStep(start(), TowerTableKind.levelUp)!;
      final pouches = towerPouchesOf(run, data);
      expect(pouches.map((p) => p.id), towerStartClanPool);
      expect(pouches.every((p) => p.kind == TowerPouchKind.clan), isTrue);
      final two =
          toStep(start(pool: const ['mire', 'vigil']), TowerTableKind.levelUp)!;
      expect(towerPouchesOf(two, data).map((p) => p.id), ['vigil', 'mire']);
    });

    test('a pool of 6: 3 drawn, a courted clan more often', () {
      var courted = 0, stranger = 0, n = 0;
      for (var seed = 1; seed <= 150; seed++) {
        final run = toStep(
            start(seed: seed, pool: towerClans), TowerTableKind.levelUp)!;
        // Court the Vigil: three of its cards taken before.
        final wooed = run.copyWith(levelUps: {
          ...run.levelUps,
          0: const [
            TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'vigil'),
            TowerReward(TowerRewardKind.statPick, id: 'y', clan: 'vigil'),
            TowerReward(TowerRewardKind.statPick, id: 'z', clan: 'vigil'),
          ],
        });
        final standing = towerStandingOf(wooed, data);
        expect(standing['vigil'], greaterThan(0));
        final pouches = towerPouchesOf(wooed, data);
        expect(pouches, hasLength(3));
        expect(pouches.map((p) => p.id).toSet(), hasLength(3));
        n++;
        if (pouches.any((p) => p.id == 'vigil')) courted++;
        // A clan with no standing (not an ally of the Vigil's).
        final cold = towerClans.firstWhere((c) => (standing[c] ?? 0) == 0);
        if (pouches.any((p) => p.id == cold)) stranger++;
      }
      expect(courted / n, greaterThan(stranger / n + .15));
    });

    test('each pouch: cards of its clan; a skill while it has a gift', () {
      final skillShare = <String, List<int>>{};
      for (var seed = 1; seed <= 60; seed++) {
        final run = toStep(
            start(seed: seed, pool: towerClans), TowerTableKind.levelUp)!;
        final pouches = towerPouchesOf(run, data);
        for (var i = 0; i < pouches.length; i++) {
          final open = towerOpenPouch(run, data, i);
          expect(open.pouch, pouches[i].id);
          expect(open.offer, isNotEmpty);
          expect(open.offer.length, lessThanOrEqualTo(3));
          expect(open.offer.every((c) => c.clan == pouches[i].id), isTrue);
          expect(open.offer.map((c) => c.id).toSet(),
              hasLength(open.offer.length));
          final skills = open.offer
              .where((c) =>
                  c.kind == TowerRewardKind.skill ||
                  c.kind == TowerRewardKind.rankUp ||
                  c.kind == TowerRewardKind.spell)
              .length;
          if (pouches[i].hasGift) {
            expect(skills, greaterThanOrEqualTo(1),
                reason: 'seed $seed ${pouches[i].id}');
          }
          (skillShare[pouches[i].id] ??= [0, 0])
            ..[0] += skills
            ..[1] += open.offer.length;
          // No gamble and no rules 4 stat pick on the Level Up.
          expect(
              open.offer.any((c) => c.kind == TowerRewardKind.gamble), isFalse);
          expect(open.gambleOutcome, isNull);
        }
      }
      double share(String clan) => skillShare[clan]![0] / skillShare[clan]![1];
      // Dominion (50% skills) deals more skills than the Compact (25%).
      expect(share('dominion'), greaterThan(share('compact')));
    });

    test('a gear card leans to the clan\'s slots; a stat card to its stats',
        () {
      final gear = <String, Map<String, int>>{};
      for (var seed = 1; seed <= 120; seed++) {
        final run = toStep(
            start(seed: seed, pool: towerClans), TowerTableKind.levelUp)!;
        final pouches = towerPouchesOf(run, data);
        for (var i = 0; i < pouches.length; i++) {
          final spec = towerClanPouchSpecs[pouches[i].id]!;
          for (final c in towerOpenPouch(run, data, i).offer) {
            if (c.kind == TowerRewardKind.statPick) {
              expect(spec.stats, contains(c.id));
            }
            if (c.kind == TowerRewardKind.gear) {
              final slot = (data.items[c.id] as Map)['equipSlot'] as String;
              (gear[c.clan] ??= {})[slot] =
                  ((gear[c.clan] ??= {})[slot] ?? 0) + 1;
            }
          }
        }
      }
      int of(String clan, String slot) => gear[clan]?[slot] ?? 0;
      int all(String clan) =>
          (gear[clan] ?? const {}).values.fold<int>(0, (n, v) => n + v);
      // The Mire leans to the feet, the Vigil does not.
      expect(of('mire', 'Foot') / all('mire'),
          greaterThan(of('vigil', 'Foot') / all('vigil')));
    });

    test('the clan\'s die from standing 5, about a quarter of the time', () {
      towerPouchOathPaceOverride = 1.0;
      var dies = 0, n = 0;
      for (var seed = 1; seed <= 200; seed++) {
        final run = toStep(start(seed: seed, professionId: 'warrior'),
            TowerTableKind.levelUp)!;
        final courted = run.copyWith(levelUps: {
          ...run.levelUps,
          0: const [
            TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'mire'),
            TowerReward(TowerRewardKind.statPick, id: 'y', clan: 'mire'),
            TowerReward(TowerRewardKind.statPick, id: 'z', clan: 'mire'),
          ],
        });
        if (courted.clanIds.isNotEmpty) continue;
        final at =
            towerPouchesOf(courted, data).indexWhere((p) => p.id == 'mire');
        final pouch = towerPouchesOf(courted, data)[at];
        expect(pouch.standing, greaterThanOrEqualTo(towerPouchDieStanding));
        final die = towerClanDieOf('mire', data.dice)!;
        final open = towerOpenPouch(courted, data, at);
        n++;
        if (open.offer.any((c) => c.kind == TowerRewardKind.die)) {
          dies++;
          expect(open.offer.last,
              TowerReward(TowerRewardKind.die, id: die, clan: 'mire'));
        }
        // Below standing 5: never.
        final cold = towerOpenPouch(run, data,
            towerPouchesOf(run, data).indexWhere((p) => p.id == 'mire'));
        expect(cold.offer.any((c) => c.kind == TowerRewardKind.die), isFalse);
      }
      expect(dies / n, closeTo(towerPouchDieChance, .1));
    });
  });

  group('the stat card', () {
    test('its stat\'s cap (3) only, never the climb\'s', () {
      final hero = towerHeroOf(start(), data);
      const card =
          TowerReward(TowerRewardKind.statPick, id: 'dexterity', clan: 'mire');
      final dex = hero.dexterity;
      for (var i = 0; i < 3; i++) {
        expect(towerNudgeOn(hero, card, data, rules: 7), 'dexterity');
      }
      expect(towerNudgeOn(hero, card, data, rules: 7), isNull);
      expect(hero.dexterity, dex + 3);
      expect(towerStatCardPointsOf(hero, 'dexterity'), 3);
      expect(hero.pickedPoints.values.fold<int>(0, (n, p) => n + p), 0,
          reason: 'not in the climb cap');
      // Given nothing by itself (towerApplyReward): its nudge is its point.
      final before = hero.dexterity;
      towerApplyReward(hero, card, data);
      expect(hero.dexterity, before);
    });

    test('at most 4 a climb; a capped stat is dealt as another card', () {
      final run = toStep(start(pool: towerClans), TowerTableKind.levelUp)!;
      final full = run.copyWith(levelUps: {
        ...run.levelUps,
        0: [
          for (final s in ['luck', 'luck', 'perception', 'perception'])
            TowerReward(TowerRewardKind.statPick, id: s, clan: 'compact'),
        ],
      });
      expect(towerStatCardsTaken(full), towerStatCardCap);
      for (var i = 0; i < towerPouchesOf(full, data).length; i++) {
        expect(
            towerOpenPouch(full, data, i)
                .offer
                .any((c) => c.kind == TowerRewardKind.statPick),
            isFalse);
      }
    });
  });

  group('the moves', () {
    test('open, pick (the clan\'s gift), Not now (a mark), reroll', () {
      final run = toStep(start(), TowerTableKind.levelUp)!;
      final open = towerOpenPouch(run, data, 0);
      final clan = towerPouchesOf(run, data)[0].id;
      // A second open does nothing.
      expect(identical(towerOpenPouch(open, data, 1), open), isTrue);
      final picked = towerPick(open, data, 0);
      expect(picked.levelUps[run.floor]!.last, open.offer[0]);
      expect(picked.pouch, isNull);
      expect(towerStandingOf(picked, data)[clan],
          greaterThan(towerStandingOf(run, data)[clan]!));
      // Not now: the level spent and a mark.
      final refused = towerPick(open, data, null);
      expect(refused.levelUps[run.floor]!.last, isNull);
      expect(refused.refused, contains(run.floor));
      // Reroll: the opened pouch's cards drawn again, the pouch kept.
      final paid = open.copyWith(coins: 20);
      final rerolled = towerReroll(paid, data);
      expect(rerolled.pouch, open.pouch);
      expect(rerolled.coins, lessThan(paid.coins));
      expect(rerolled.offer.every((c) => c.clan == clan), isTrue);
      // No reroll and no banish at the pouch step.
      expect(towerCanReroll(run.copyWith(coins: 20)), isFalse);
      expect(towerCanBanish(run.copyWith(coins: 20), 0), isFalse);
    });

    test('saved and resumed at the pouch step and at the card step', () {
      for (final table in [TowerTableKind.loot, TowerTableKind.levelUp]) {
        final run = toStep(start(), table)!;
        TowerRun reload(TowerRun r) => TowerRun.fromJson(
            jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>);
        final step = reload(run);
        expect(step.atPouchStep, isTrue);
        expect(towerPouchesOf(step, data), towerPouchesOf(run, data));
        final open = towerOpenPouch(run, data, 1);
        expect(towerOpenPouch(step, data, 1).offer, open.offer,
            reason: 'the same cards on a reload');
        final card = reload(open);
        expect(card.pouch, open.pouch);
        expect(card.offer, open.offer);
        expect(card.atPouchStep, isFalse);
        expect(towerPick(card, data, 0).toJson(),
            towerPick(open, data, 0).toJson());
      }
    });

    test('the bot climbs with pouches', () {
      for (var seed = 1; seed <= 6; seed++) {
        final run = playTowerRun(
            seed: seed,
            data: data,
            progress: towerAllUnlocked,
            events: towerEventsLive,
            rules: 7);
        expect(run.isOver, isTrue);
        expect(run.pouches, isTrue);
        expect(run.offer, isEmpty);
        expect(
            run.levelUps.values
                .expand((l) => l)
                .whereType<TowerReward>()
                .every((c) => c.clan.isNotEmpty),
            isTrue);
      }
    });
  });

  group('the switches', () {
    test('the oath\'s pace: a pouch card\'s standing ×towerPouchOathPace', () {
      final run = toStep(start(pool: const ['mire']), TowerTableKind.levelUp)!;
      final picked = towerPick(towerOpenPouch(run, data, 0), data, 0);
      int gained() =>
          towerStandingOf(picked, data)['mire']! -
          towerStandingOf(run, data)['mire']!;
      towerPouchOathPaceOverride = towerPouchOathPaceAsBuilt;
      expect(gained(), towerGiftStanding);
      // Two cards at .5 are one gift's standing.
      final twice = picked.copyWith(levelUps: {
        ...picked.levelUps,
        0: const [TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'mire')],
      });
      expect(
          towerStandingFrom(towerStandingCardsOf(twice), data.clans,
              scale: .5)['mire'],
          towerStandingFrom(towerStandingCardsOf(twice), data.clans)['mire']! ~/
              2);
      expect(towerPouchOathPace, lessThan(towerPouchOathPaceAsBuilt),
          reason: 'the user\'s call: slowed');
    });

    test('better gift first: the first skill card is the better', () {
      expect(towerPouchBetterGiftFirst, isFalse);
      towerPouchBetterGiftFirstOverride = true;
      var swapped = 0;
      for (var seed = 1; seed <= 60; seed++) {
        final run = toStep(start(seed: seed), TowerTableKind.levelUp)!;
        final pouches = towerPouchesOf(run, data);
        final hero = towerHeroOf(run, data);
        for (var i = 0; i < pouches.length; i++) {
          if (!pouches[i].hasGift) continue;
          final gifts = towerClanSkillsFor(pouches[i].id,
              raceId: run.raceId,
              professionId: run.professionId,
              standing: pouches[i].standing,
              unlocked: hero.unlockedSkillIds,
              skills: data.skills,
              tables: data.clans);
          final first = towerOpenPouch(run, data, i).offer.firstWhere(
              (c) => c.kind == TowerRewardKind.skill,
              orElse: () => const TowerReward(TowerRewardKind.die));
          if (first.kind != TowerRewardKind.skill || gifts.contains(first.id)) {
            continue;
          }
          swapped++;
          final worst = gifts
              .map(
                  (g) => simSkillScore(data.skills[g] as Map<String, dynamic>?))
              .reduce((a, b) => a < b ? a : b);
          expect(simSkillScore(data.skills[first.id] as Map<String, dynamic>?),
              greaterThan(worst));
        }
      }
      expect(swapped, greaterThan(0));
    });
  });
}
