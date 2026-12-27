// The Tower's clan pouches (rules 7, lib/data/tower/tower_pouch.dart,
// docs/proposals/tower-clan-pouches.md): with the switch on (the test's
// override; towerPouchLive is off), a table is its pouches first, then the
// opened pouch's cards. The Level Up's clan pouches, the loot's Gear,
// Supplies, Purse and Gamble pouches, the stat card's caps, the pouch step
// saved and resumed, and the three switches.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/loot_box.dart'
    show ChestTier, gearRaritiesFor;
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
import 'support/tower_defaults.dart';
import 'support/tower_worn.dart';

void main() {
  // The rules as v2.10.161 played them (support/tower_defaults.dart).
  towerPlayV161Defaults();
  tearDownAll(towerPlayLiveDefaults);

  final data = towerDataFromAssets();

  setUp(() => towerPouchOverride = true);
  tearDown(() {
    towerPouchOverride = null;
    towerPouchOathPaceOverride = null;
    towerGambleLayoutOverride = null;
    towerPouchBetterGiftFirstOverride = null;
    towerGearPouchOverride = null;
  });

  TowerRun start({
    int seed = 7,
    int rules = 7,
    List<String> pool = towerStartClanPool,
    String professionId = 'warrior',
  }) =>
      towerStart(
        seed: seed,
        raceId: 'human',
        professionId: professionId,
        clanPool: pool,
        events: towerEventsLive,
        rules: rules,
        data: data,
      );

  TowerRun win(TowerRun run) {
    final hero = towerHeroOf(run, data);
    return towerAfterFight(
      run,
      data,
      won: true,
      healthLeft: hero.maxHealth,
      potionsLeft: run.potions,
      maxHealthBefore: hero.maxHealth,
    );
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
          everyElement(
            isIn(const [
              TowerPouchKind.gear,
              TowerPouchKind.supplies,
              TowerPouchKind.purse,
            ]),
          ),
        );
        // Nothing is picked at the pouch step.
        expect(identical(towerPick(run, data, 0), run), isTrue);
        expect(identical(towerPick(run, data, null), run), isTrue);
      }
      expect(gambles / tables, closeTo(towerGambleLootChance, .07));
    });

    test('Gear: two pieces of different slots; Equip or Keep follows', () {
      // A mage: no calling pass on its Gear pouch (the calling pass below).
      final run = win(start(professionId: 'mage'));
      final gear = towerOpenPouch(run, data, indexOf(run, TowerPouchKind.gear));
      expect(gear.pouch, 'gear');
      expect(towerGearPouchFewer, 1);
      expect(
        gear.offer,
        hasLength(towerLootCardsOf(run) - towerGearPouchFewer),
      );
      expect(gear.offer, hasLength(2));
      expect(gear.offer.every((c) => c.kind == TowerRewardKind.gear), isTrue);
      expect(gear.offer.map((c) => c.id).toSet(), hasLength(2));
      final slots = {
        for (final c in gear.offer) (data.items[c.id] as Map)['equipSlot'],
      };
      expect(slots, hasLength(2), reason: 'different slots where possible');
      final taken = towerPick(towerAllWorn(gear, data), data, 0);
      expect(taken.pendingGear?.itemId, gear.offer[0].id);
      final equipped = towerEquip(taken, data);
      expect(equipped.pendingGear, isNull);
      expect(equipped.pouch, isNull);
      expect(
        towerHeroOf(equipped, data).equippedItemIds,
        contains(gear.offer[0].id),
      );
    });

    test(
      'Gear: the first piece at the table\'s tier, the next a tier under',
      () {
        String rarity(String id) =>
            (data.items[id] as Map)['rarity']?.toString() ?? 'Common';
        var under = 0, dealt = 0;
        for (var seed = 1; seed <= 40; seed++) {
          TowerRun? run = start(seed: seed, professionId: 'mage');
          for (var from = 1; from <= 13; from += 4) {
            run = toStep(run!, TowerTableKind.loot, from: from);
            if (run == null) break;
            final at = indexOf(run, TowerPouchKind.gear);
            // A Gamble pouch in the Gear pouch's place.
            if (at < 0) continue;
            final tier = towerPouchesOf(run, data)[at].tier;
            final lower = (tier - towerGearPouchTierDrop).clamp(0, tier);
            final offer = towerOpenPouch(run, data, at).offer;
            // An iron table up high may have no common left to deal (as
            // built too: the chest's age-out); nothing to read then.
            if (offer.isEmpty) continue;
            dealt++;
            expect(
              gearRaritiesFor(ChestTier.values[tier]),
              contains(rarity(offer.first.id)),
              reason: 'seed $seed floor ${run.floor}',
            );
            for (final c in offer.skip(1)) {
              expect(
                gearRaritiesFor(ChestTier.values[lower]),
                contains(rarity(c.id)),
                reason: 'seed $seed floor ${run.floor}',
              );
              if (lower < tier) under++;
            }
          }
        }
        expect(dealt, greaterThan(60));
        expect(under, greaterThan(0), reason: 'some tables above wooden');
      },
    );

    test('the Gear pouch switched off: Supplies and Purse only', () {
      expect(towerGearPouchLive, isTrue);
      towerGearPouchOverride = false;
      for (var seed = 1; seed <= 40; seed++) {
        final run = win(start(seed: seed));
        final pouches = towerPouchesOf(run, data);
        expect(pouches, hasLength(2));
        expect(pouches.any((p) => p.kind == TowerPouchKind.gear), isFalse);
        expect(towerOpenPouch(run, data, 0).offer, isNotEmpty);
      }
      towerGearPouchOverride = true;
      expect(
        indexOf(win(start()), TowerPouchKind.gear),
        greaterThanOrEqualTo(0),
      );
    });

    test(
        'Supplies: two bundles and a piece of gear; Purse: two pieces and the '
        'large purse with its catch', () {
      expect(towerSuppliesGear, isTrue);
      expect(towerPursePieces, 2);
      final run = win(start(professionId: 'mage'));
      final supplies = towerOpenPouch(
        run,
        data,
        indexOf(run, TowerPouchKind.supplies),
      );
      expect(supplies.offer, hasLength(3));
      expect(
        supplies.offer.take(2).map((c) => c.kind),
        everyElement(TowerRewardKind.bundle),
      );
      expect(supplies.offer.take(2).map((c) => c.id).toSet(), hasLength(2));
      expect(supplies.offer.last.kind, TowerRewardKind.gear);
      final purse = towerOpenPouch(
        run,
        data,
        indexOf(run, TowerPouchKind.purse),
      );
      expect(purse.offer, hasLength(3));
      expect(
        purse.offer.take(2).map((c) => c.kind),
        everyElement(TowerRewardKind.gear),
      );
      expect(purse.offer.take(2).map((c) => c.id).toSet(), hasLength(2));
      expect(purse.offer.last.kind, TowerRewardKind.purse);
      expect(purse.offer.last.id, towerPurseCatchId);
      final hero = towerHeroOf(purse, data);
      final large = towerPick(purse, data, 2);
      expect(large.coins, purse.coins + purse.offer.last.amount);
      expect(
        large.health,
        purse.health - (hero.maxHealth * towerPurseCatchShare).round(),
      );
      // A piece taken from the Purse waits to be equipped, as the Gear
      // pouch's.
      final piece = towerPick(towerAllWorn(purse, data), data, 0);
      expect(piece.pendingGear?.itemId, purse.offer[0].id);
    });

    test(
        'the Supplies\' piece at the table\'s tier, the Purse\'s a tier '
        'under', () {
      String rarity(String id) =>
          (data.items[id] as Map)['rarity']?.toString() ?? 'Common';
      var under = 0;
      for (var seed = 1; seed <= 40; seed++) {
        TowerRun? run = start(seed: seed, professionId: 'mage');
        for (var from = 1; from <= 13; from += 4) {
          run = toStep(run!, TowerTableKind.loot, from: from);
          if (run == null) break;
          final s = indexOf(run, TowerPouchKind.supplies);
          final p = indexOf(run, TowerPouchKind.purse);
          if (s < 0 || p < 0) continue;
          final tier = towerPouchesOf(run, data)[s].tier;
          final lower = (tier - towerPurseGearDrop).clamp(0, tier);
          final piece = towerOpenPouch(
            run,
            data,
            s,
          ).offer.where((c) => c.kind == TowerRewardKind.gear);
          for (final c in piece) {
            expect(
              gearRaritiesFor(ChestTier.values[tier]),
              contains(rarity(c.id)),
              reason: 'seed $seed floor ${run.floor}',
            );
          }
          for (final c in towerOpenPouch(
            run,
            data,
            p,
          ).offer.where((c) => c.kind == TowerRewardKind.gear)) {
            expect(
              gearRaritiesFor(ChestTier.values[lower]),
              contains(rarity(c.id)),
              reason: 'seed $seed floor ${run.floor}',
            );
            if (lower < tier) under++;
          }
        }
      }
      expect(under, greaterThan(0), reason: 'a table above wooden is read');
    });

    test('the bot takes the Purse\'s piece when it is an upgrade', () {
      final run = win(start(professionId: 'mage'));
      final purse = towerOpenPouch(
        run,
        data,
        indexOf(run, TowerPouchKind.purse),
      );
      final hero = towerHeroOf(purse, data);
      final i = towerBotPurseChoice(purse, hero, data: data)!;
      final loot = towerBotLootChoice(purse, hero, data);
      if (loot != null && purse.offer[loot].kind == TowerRewardKind.gear) {
        expect(i, loot);
      } else {
        expect(purse.offer[i].kind, TowerRewardKind.purse);
      }
      // Without the data, a purse as before.
      expect(
        purse.offer[towerBotPurseChoice(purse, hero)!].kind,
        TowerRewardKind.purse,
      );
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
      final open = towerOpenPouch(
        run,
        data,
        indexOf(run, TowerPouchKind.gamble),
      );
      expect(open.offer, hasLength(3));
      expect(
        open.offer.where((c) => c.kind == TowerRewardKind.gamble),
        hasLength(1),
      );
      expect(open.gambleOutcome, isNotNull);
      expect(open.gambleOutcomes, isEmpty);
    });

    test('Gamble, three face down: each its own outcome, each read', () {
      towerGambleLayoutOverride = TowerGambleLayout.threeFaceDown;
      final run = gambleStep();
      final open = towerOpenPouch(
        run,
        data,
        indexOf(run, TowerPouchKind.gamble),
      );
      expect(
        open.offer.map((c) => c.kind),
        everyElement(TowerRewardKind.gamble),
      );
      expect(open.gambleOutcomes, hasLength(3));
      final hero = towerHeroOf(open, data)..perception = towerGambleHintKind;
      for (var i = 0; i < 3; i++) {
        expect(towerGambleHintAt(open, hero, i), TowerGambleHint.kind);
      }
      // A Hoard taken pays its coins, whichever card it lay under.
      final rigged = open.copyWith(
        gambleOutcomes: const [
          TowerGambleOutcome.dud,
          TowerGambleOutcome.hoard,
          TowerGambleOutcome.dud,
        ],
      );
      expect(towerPick(rigged, data, 1).coins, greaterThan(rigged.coins));
      expect(towerPick(rigged, data, 0).coins, rigged.coins);
      // Saved and read back.
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(open.toJson())) as Map<String, dynamic>,
      );
      expect(back.gambleOutcomes, open.gambleOutcomes);
    });
  });

  group('the Level Up\'s clan pouches', () {
    test('a pool of 3 or fewer: all its clans, in its order', () {
      final run = toStep(start(), TowerTableKind.levelUp)!;
      final pouches = towerPouchesOf(run, data);
      expect(pouches.map((p) => p.id), towerStartClanPool);
      expect(pouches.every((p) => p.kind == TowerPouchKind.clan), isTrue);
      final two = toStep(
        start(pool: const ['mire', 'vigil']),
        TowerTableKind.levelUp,
      )!;
      expect(towerPouchesOf(two, data).map((p) => p.id), ['vigil', 'mire']);
    });

    test('a pool of 6: 3 drawn, a courted clan more often', () {
      var courted = 0, stranger = 0, n = 0;
      for (var seed = 1; seed <= 150; seed++) {
        final run = toStep(
          start(seed: seed, pool: towerClans),
          TowerTableKind.levelUp,
        )!;
        // Court the Vigil: three of its cards taken before.
        final wooed = run.copyWith(
          levelUps: {
            ...run.levelUps,
            0: const [
              TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'vigil'),
              TowerReward(TowerRewardKind.statPick, id: 'y', clan: 'vigil'),
              TowerReward(TowerRewardKind.statPick, id: 'z', clan: 'vigil'),
            ],
          },
        );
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
          start(seed: seed, pool: towerClans),
          TowerTableKind.levelUp,
        )!;
        final pouches = towerPouchesOf(run, data);
        for (var i = 0; i < pouches.length; i++) {
          final open = towerOpenPouch(run, data, i);
          expect(open.pouch, pouches[i].id);
          expect(open.offer, isNotEmpty);
          expect(open.offer.length, lessThanOrEqualTo(3));
          expect(open.offer.every((c) => c.clan == pouches[i].id), isTrue);
          expect(
            open.offer.map((c) => c.id).toSet(),
            hasLength(open.offer.length),
          );
          final skills = open.offer
              .where(
                (c) =>
                    c.kind == TowerRewardKind.skill ||
                    c.kind == TowerRewardKind.rankUp ||
                    c.kind == TowerRewardKind.spell,
              )
              .length;
          if (pouches[i].hasGift) {
            expect(
              skills,
              greaterThanOrEqualTo(1),
              reason: 'seed $seed ${pouches[i].id}',
            );
          }
          (skillShare[pouches[i].id] ??= [0, 0])
            ..[0] += skills
            ..[1] += open.offer.length;
          // No gamble and no rules 4 stat pick on the Level Up.
          expect(
            open.offer.any((c) => c.kind == TowerRewardKind.gamble),
            isFalse,
          );
          expect(open.gambleOutcome, isNull);
        }
      }
      double share(String clan) => skillShare[clan]![0] / skillShare[clan]![1];
      // Dominion (50% skills) deals more skills than the Compact (25%).
      expect(share('dominion'), greaterThan(share('compact')));
    });

    test(
      'a stat card of the clan\'s stats; a gear card only when none else',
      () {
        expect(towerPouchGearCard, isFalse);
        var gear = 0, cards = 0;
        for (var seed = 1; seed <= 120; seed++) {
          final run = toStep(
            start(seed: seed, pool: towerClans),
            TowerTableKind.levelUp,
          )!;
          final pouches = towerPouchesOf(run, data);
          for (var i = 0; i < pouches.length; i++) {
            final spec = towerClanPouchSpecs[pouches[i].id]!;
            for (final c in towerOpenPouch(run, data, i).offer) {
              cards++;
              if (c.kind == TowerRewardKind.statPick) {
                expect(spec.stats, contains(c.id));
              }
              if (c.kind == TowerRewardKind.gear) gear++;
            }
          }
        }
        expect(cards, greaterThan(0));
        // A gear card only when the pouch has no skill and no stat card left
        // to deal (as built, by its weight: about a third of the cards).
        expect(
          gear,
          lessThan(cards / 50),
          reason: 'the gear is the loot\'s Gear pouch',
        );
      },
    );

    test('the clan\'s die from standing 5, about a quarter of the time', () {
      towerPouchOathPaceOverride = 1.0;
      var dies = 0, n = 0;
      for (var seed = 1; seed <= 200; seed++) {
        final run = toStep(
          start(seed: seed, professionId: 'warrior'),
          TowerTableKind.levelUp,
        )!;
        final courted = run.copyWith(
          levelUps: {
            ...run.levelUps,
            0: const [
              TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'mire'),
              TowerReward(TowerRewardKind.statPick, id: 'y', clan: 'mire'),
              TowerReward(TowerRewardKind.statPick, id: 'z', clan: 'mire'),
            ],
          },
        );
        if (courted.clanIds.isNotEmpty) continue;
        final at = towerPouchesOf(
          courted,
          data,
        ).indexWhere((p) => p.id == 'mire');
        final pouch = towerPouchesOf(courted, data)[at];
        expect(pouch.standing, greaterThanOrEqualTo(towerPouchDieStanding));
        final die = towerClanDieOf('mire', data.dice)!;
        final open = towerOpenPouch(courted, data, at);
        n++;
        if (open.offer.any((c) => c.kind == TowerRewardKind.die)) {
          dies++;
          expect(
            open.offer.last,
            TowerReward(TowerRewardKind.die, id: die, clan: 'mire'),
          );
        }
        // Below standing 5: never.
        final cold = towerOpenPouch(
          run,
          data,
          towerPouchesOf(run, data).indexWhere((p) => p.id == 'mire'),
        );
        expect(cold.offer.any((c) => c.kind == TowerRewardKind.die), isFalse);
      }
      expect(dies / n, closeTo(towerPouchDieChance, .1));
    });
  });

  group('the stat card', () {
    test('its stat\'s cap (3) only, never the climb\'s', () {
      final hero = towerHeroOf(start(), data);
      const card = TowerReward(
        TowerRewardKind.statPick,
        id: 'dexterity',
        clan: 'mire',
      );
      final dex = hero.dexterity;
      for (var i = 0; i < 3; i++) {
        expect(towerNudgeOn(hero, card, data, rules: 7), 'dexterity');
      }
      expect(towerNudgeOn(hero, card, data, rules: 7), isNull);
      expect(hero.dexterity, dex + 3);
      expect(towerStatCardPointsOf(hero, 'dexterity'), 3);
      expect(
        hero.pickedPoints.values.fold<int>(0, (n, p) => n + p),
        0,
        reason: 'not in the climb cap',
      );
      // Given nothing by itself (towerApplyReward): its nudge is its point.
      final before = hero.dexterity;
      towerApplyReward(hero, card, data);
      expect(hero.dexterity, before);
    });

    test('at most 4 a climb; a capped stat is dealt as another card', () {
      final run = toStep(start(pool: towerClans), TowerTableKind.levelUp)!;
      final full = run.copyWith(
        levelUps: {
          ...run.levelUps,
          0: [
            for (final s in ['luck', 'luck', 'perception', 'perception'])
              TowerReward(TowerRewardKind.statPick, id: s, clan: 'compact'),
          ],
        },
      );
      expect(towerStatCardsTaken(full), towerStatCardCap);
      for (var i = 0; i < towerPouchesOf(full, data).length; i++) {
        expect(
          towerOpenPouch(
            full,
            data,
            i,
          ).offer.any((c) => c.kind == TowerRewardKind.statPick),
          isFalse,
        );
      }
    });
  });

  group('the calling pass', () {
    test(
      'Gear: a rogue\'s and a warrior\'s pouch three pieces, the others two',
      () {
        for (final (calling, fewer) in const [
          ('cleric', 1),
          ('mage', 1),
          ('ranger', 1),
          ('rogue', 0),
          ('warrior', 0),
        ]) {
          expect(towerGearPouchFewerOf(calling), fewer, reason: calling);
          final run = win(start(professionId: calling));
          final gear = towerOpenPouch(
            run,
            data,
            indexOf(run, TowerPouchKind.gear),
          );
          expect(
            gear.offer,
            hasLength(towerLootCardsOf(run) - fewer),
            reason: calling,
          );
          expect(
            gear.offer.map((c) => c.id).toSet(),
            hasLength(gear.offer.length),
            reason: calling,
          );
        }
      },
    );

    test('Gear: a warrior\'s first piece a tier under the table\'s too', () {
      expect(towerGearPouchFirstDropOf('warrior'), 1);
      expect(towerGearPouchFirstDropOf('rogue'), 0);
      String rarity(String id) =>
          (data.items[id] as Map)['rarity']?.toString() ?? 'Common';
      var under = 0;
      for (var seed = 1; seed <= 40; seed++) {
        TowerRun? run = start(seed: seed);
        for (var from = 1; from <= 13; from += 4) {
          run = toStep(run!, TowerTableKind.loot, from: from);
          if (run == null) break;
          final at = indexOf(run, TowerPouchKind.gear);
          if (at < 0) continue;
          final tier = towerPouchesOf(run, data)[at].tier;
          final lower = (tier - 1).clamp(0, tier);
          final offer = towerOpenPouch(run, data, at).offer;
          for (final c in offer) {
            expect(
              gearRaritiesFor(ChestTier.values[lower]),
              contains(rarity(c.id)),
              reason: 'seed $seed floor ${run.floor}',
            );
          }
          if (lower < tier && offer.isNotEmpty) under++;
        }
      }
      expect(under, greaterThan(0), reason: 'a table above wooden is read');
    });

    test(
      'a cleric\'s, a mage\'s, a ranger\'s stat card: never its damage stat',
      () {
        expect(towerStatCardOffDamageStat, {'cleric', 'mage', 'ranger'});
        final dealt = <String, Set<String>>{};
        for (final calling in towerStatCardOffDamageStat.followedBy(const [
          'rogue',
          'warrior',
        ])) {
          for (var seed = 1; seed <= 40; seed++) {
            final run = toStep(
              start(seed: seed, pool: towerClans, professionId: calling),
              TowerTableKind.levelUp,
            );
            if (run == null) continue;
            final damage = towerHeroOf(run, data).preferredStat;
            final pouches = towerPouchesOf(run, data);
            for (var i = 0; i < pouches.length; i++) {
              for (final c in towerOpenPouch(run, data, i).offer) {
                if (c.kind != TowerRewardKind.statPick) continue;
                (dealt[calling] ??= {}).add(c.id);
                expect(
                  towerStatCardGives(calling, damage, c.id),
                  isTrue,
                  reason: '$calling seed $seed',
                );
                if (towerStatCardOffDamageStat.contains(calling)) {
                  expect(c.id, isNot(damage), reason: '$calling seed $seed');
                }
              }
            }
          }
        }
        // The others keep theirs: a rogue's Dexterity, a warrior's Strength.
        expect(dealt['rogue'], contains('dexterity'));
        expect(dealt['warrior'], contains('strength'));
        // The three still find the clans' other stats.
        for (final calling in towerStatCardOffDamageStat) {
          expect(dealt[calling], isNotEmpty, reason: calling);
        }
      },
    );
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
      expect(
        towerStandingOf(picked, data)[clan],
        greaterThan(towerStandingOf(run, data)[clan]!),
      );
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
              jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
            );
        final step = reload(run);
        expect(step.atPouchStep, isTrue);
        expect(towerPouchesOf(step, data), towerPouchesOf(run, data));
        final open = towerOpenPouch(run, data, 1);
        expect(
          towerOpenPouch(step, data, 1).offer,
          open.offer,
          reason: 'the same cards on a reload',
        );
        final card = reload(open);
        expect(card.pouch, open.pouch);
        expect(card.offer, open.offer);
        expect(card.atPouchStep, isFalse);
        expect(
          towerPick(card, data, 0).toJson(),
          towerPick(open, data, 0).toJson(),
        );
      }
    });

    test('the bot climbs with pouches', () {
      for (var seed = 1; seed <= 6; seed++) {
        final run = playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          events: towerEventsLive,
          rules: 7,
        );
        expect(run.isOver, isTrue);
        expect(run.pouches, isTrue);
        expect(run.offer, isEmpty);
        expect(
          run.levelUps.values
              .expand((l) => l)
              .whereType<TowerReward>()
              .every((c) => c.clan.isNotEmpty),
          isTrue,
        );
      }
    });
  });

  group('the bot and QA\'s hooks', () {
    test(
      'K6: the bot opens the pouch of the best card, then lower standing',
      () {
        var ties = 0;
        for (var seed = 1; seed <= 60; seed++) {
          final run = toStep(
            start(seed: seed, pool: towerClans),
            TowerTableKind.levelUp,
          )!;
          final hero = towerHeroOf(run, data);
          final pouches = towerPouchesOf(run, data, hero: hero);
          final ranks = <int>[], values = <double>[];
          for (var i = 0; i < pouches.length; i++) {
            final open = towerOpenPouch(run, data, i, hero: hero);
            final c = towerBotPouchCardChoice(open, hero, data)!;
            ranks.add(towerBotPouchRank(open.offer[c], hero, data, run.rules));
            values.add(towerBotPouchCardValue(open.offer[c], data));
          }
          final bot = towerBotPouchIndex(run, data)!;
          final best = ranks.reduce((a, b) => a < b ? a : b);
          expect(ranks[bot], best, reason: 'seed $seed');
          final tied = [
            for (var i = 0; i < ranks.length; i++)
              if (ranks[i] == best) i,
          ];
          if (tied.length > 1) ties++;
          for (final i in tied) {
            expect(values[bot], greaterThanOrEqualTo(values[i]));
            if (values[i] == values[bot]) {
              expect(
                pouches[bot].standing,
                lessThanOrEqualTo(pouches[i].standing),
              );
            }
          }
          expect(towerBotOpenPouch(run, data).pouch, pouches[bot].id);
        }
        expect(ties, greaterThan(0));
      },
    );

    test(
      'pouchChoice: told each pouch step; the bot\'s index plays the same',
      () {
        for (var seed = 1; seed <= 3; seed++) {
          var steps = 0;
          TowerRun play({TowerPouchChoice? pouchChoice}) => playTowerRun(
                seed: seed,
                data: data,
                progress: towerAllUnlocked,
                events: towerEventsLive,
                rules: 7,
                pouchChoice: pouchChoice,
              );
          final mine = play(
            pouchChoice: (run, pouches, bot) {
              steps++;
              expect(run.atPouchStep, isTrue);
              expect(pouches, towerPouchesOf(run, data));
              expect(bot, towerBotPouchIndex(run, data));
              return bot;
            },
          );
          expect(steps, greaterThan(0));
          expect(jsonEncode(mine.toJson()), jsonEncode(play().toJson()));
        }
      },
    );

    test('pouchChoice forces the pouch opened: never the Gear pouch', () {
      for (var seed = 1; seed <= 3; seed++) {
        final opened = <TowerPouchKind>[];
        final run = playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          events: towerEventsLive,
          rules: 7,
          pouchChoice: (run, pouches, bot) {
            final purse = pouches.indexWhere(
              (p) => p.kind == TowerPouchKind.purse,
            );
            final i = purse >= 0
                ? purse
                : pouches.indexWhere((p) => p.kind == TowerPouchKind.supplies);
            if (i >= 0) opened.add(pouches[i].kind);
            return i;
          },
        );
        expect(run.isOver, isTrue);
        expect(run.loot, isNotEmpty);
        expect(opened, isNotEmpty);
        expect(opened, isNot(contains(TowerPouchKind.gear)));
        // No Gear pouch, still gear: the Purse's and the Supplies' pieces
        // (towerPursePieces, towerSuppliesGear), and purses.
        expect(
          run.loot.values.map((c) => c.kind),
          everyElement(
            isIn(const [
              TowerRewardKind.purse,
              TowerRewardKind.bundle,
              TowerRewardKind.gear,
            ]),
          ),
        );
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
      final twice = picked.copyWith(
        levelUps: {
          ...picked.levelUps,
          0: const [
            TowerReward(TowerRewardKind.statPick, id: 'x', clan: 'mire'),
          ],
        },
      );
      expect(
        towerStandingFrom(
          towerStandingCardsOf(twice),
          data.clans,
          scale: .5,
        )['mire'],
        towerStandingFrom(towerStandingCardsOf(twice), data.clans)['mire']! ~/
            2,
      );
      expect(
        towerPouchOathPace,
        lessThan(towerPouchOathPaceAsBuilt),
        reason: 'the user\'s call: slowed',
      );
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
          final gifts = towerClanSkillsFor(
            pouches[i].id,
            raceId: run.raceId,
            professionId: run.professionId,
            standing: pouches[i].standing,
            unlocked: hero.unlockedSkillIds,
            skills: data.skills,
            tables: data.clans,
          );
          final first = towerOpenPouch(run, data, i).offer.firstWhere(
                (c) => c.kind == TowerRewardKind.skill,
                orElse: () => const TowerReward(TowerRewardKind.die),
              );
          if (first.kind != TowerRewardKind.skill || gifts.contains(first.id)) {
            continue;
          }
          swapped++;
          final worst = gifts
              .map(
                (g) => simSkillScore(data.skills[g] as Map<String, dynamic>?),
              )
              .reduce((a, b) => a < b ? a : b);
          expect(
            simSkillScore(data.skills[first.id] as Map<String, dynamic>?),
            greaterThan(worst),
          );
        }
      }
      expect(swapped, greaterThan(0));
    });
  });
}
