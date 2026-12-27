// Tower rules 10 (tower_rare_cards.dart, docs/proposals/tower-rare-cards.md):
// the four rare rule cards, the fuse card and the filler cut, each behind
// its own switch, all on for new climbs (the user's go of 2 December 2026).
// A climb saves which were on when it began; a save from before reads them
// off; with none on, rules 10 plays as rules 9. Each test below starts with
// the three switches pinned off and turns on the ones it is about.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/loot_box.dart' show ChestTier;
import 'package:narrative_data_app/combat/fight_numbers.dart'
    show potionHealAmount;
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  setUp(() {
    towerRareCardsOverride = false;
    towerFuseCardOverride = false;
    towerFillerCutOverride = false;
    // The rules as they were before the merges' rules (v2.10.449,
    // tower_merge_rules_test.dart).
    towerMergeRulesOverride = false;
  });

  tearDown(() {
    towerRareCardsOverride = null;
    towerFuseCardOverride = null;
    towerFillerCutOverride = null;
    towerMergeRulesOverride = null;
    towerPoolTrimOverride = null;
    towerPouchOverride = null;
  });

  TowerRun start({
    int seed = 7,
    int rules = 10,
    String raceId = 'human',
    String professionId = 'rogue',
  }) =>
      towerStart(
        seed: seed,
        raceId: raceId,
        professionId: professionId,
        rules: rules,
        data: data,
      );

  TowerReward rare(String id) => TowerReward(TowerRewardKind.rare, id: id);

  test('rules 10 is known; its switches are on for a new live climb', () {
    // The app's switches, not this file's pins.
    towerRareCardsOverride = null;
    towerFuseCardOverride = null;
    towerFillerCutOverride = null;
    expect(towerRulesMax, 33);
    expect(towerRareRules, 10);
    expect(towerRulesLive, greaterThanOrEqualTo(towerRareRules));
    expect(towerRareCardsLive, isTrue);
    expect(towerFuseCardLive, isTrue);
    expect(towerFillerCutLive, isTrue);
    expect(
      [towerRareCardsOn, towerFuseCardOn, towerFillerCutOn],
      [true, true, true],
    );
    // A new climb on the live rules (11, the calling pass) plays all three.
    final live = start(rules: towerRulesLive);
    expect(live.rules, towerRulesLive);
    expect(
      [live.rareCards, live.fuseCards, live.fillerCut],
      [true, true, true],
    );
    expect(start().rareCards, isTrue);
    // Rules 9 and before never do.
    final nine = start(rules: 9);
    expect(
      [nine.rareCards, nine.fuseCards, nine.fillerCut],
      [false, false, false],
    );
    // A climb saved before the flip (no flags) reads all three off, and
    // keeps them off when saved again.
    final old = live.toJson()
      ..remove('rareCards')
      ..remove('fuseCards')
      ..remove('fillerCut');
    final read = TowerRun.fromJson(old);
    expect(
      [read.rareCards, read.fuseCards, read.fillerCut],
      [false, false, false],
    );
    final again = TowerRun.fromJson(
      jsonDecode(jsonEncode(read.toJson())) as Map<String, dynamic>,
    );
    expect(
      [again.rareCards, again.fuseCards, again.fillerCut],
      [false, false, false],
    );
  });

  test('a rare-card climb\'s foes: the calling\'s touch-up, on those only', () {
    for (final calling in ['cleric', 'mage', 'ranger', 'rogue', 'warrior']) {
      TowerRun on(bool rare) {
        towerRareCardsOverride = rare;
        return start(
          rules: towerRulesLive,
          professionId: calling,
        ).copyWith(floor: 6);
      }

      final withCards = on(true);
      expect(withCards.rareCards, isTrue, reason: calling);
      expect(
        towerFloorOf(withCards, data).foeScale,
        closeTo(
          towerFloorOf(on(false), data).foeScale *
              (towerRareCallingScale[calling] ?? 1),
          1e-12,
        ),
        reason: calling,
      );
    }
    // The warrior's foes eased, the cleric's and the mage's raised.
    expect(towerRareCallingScale['warrior'], lessThan(1));
    expect(towerRareCallingScale['cleric'], greaterThan(1));
    expect(towerRareCallingScale['mage'], greaterThan(1));
    expect(towerRareCallingScale['rogue'], isNull);
  });

  test('a climb saves its switches as it begins, on rules 10 only', () {
    towerRareCardsOverride = true;
    towerFuseCardOverride = true;
    towerFillerCutOverride = true;
    final on = start();
    expect([on.rareCards, on.fuseCards, on.fillerCut], [true, true, true]);
    final nine = start(rules: 9);
    expect(
      [nine.rareCards, nine.fuseCards, nine.fillerCut],
      [false, false, false],
    );
    // Saved and read back; the switches turned off after: the climb keeps them.
    towerRareCardsOverride = false;
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>,
    );
    expect(
      [back.rareCards, back.fuseCards, back.fillerCut],
      [true, true, true],
    );
    // A save from before the fields: all off.
    final old = on.toJson()
      ..remove('rareCards')
      ..remove('fuseCards')
      ..remove('fillerCut');
    final read = TowerRun.fromJson(old);
    expect(
      [read.rareCards, read.fuseCards, read.fillerCut],
      [false, false, false],
    );
    expect(start().toJson().containsKey('rareCards'), isFalse);
  });

  test('with its switches off, rules 10 plays as rules 9', () {
    for (var seed = 1; seed <= 6; seed++) {
      final nine = playTowerRun(
        seed: seed,
        data: data,
        progress: towerAllUnlocked,
        rules: 9,
      );
      final ten = playTowerRun(
        seed: seed,
        data: data,
        progress: towerAllUnlocked,
        rules: 10,
      );
      expect(
        {...ten.toJson(), 'rules': 9},
        nine.toJson(),
        reason: 'seed $seed',
      );
    }
  });

  group('the rare rule cards', () {
    test('dealt from floor 6, last on a Level Up table, one taken a climb', () {
      towerRareCardsOverride = true;
      var dealt = 0;
      for (var seed = 1; seed <= 40; seed++) {
        final taken = <String>[];
        playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 10,
          // Always the rare card when there is one, else the first.
          choice: (run) {
            final i = run.offer.indexWhere(towerIsRareCard);
            if (i < 0) return run.offer.isEmpty ? null : 0;
            expect(run.table, TowerTableKind.levelUp);
            expect(run.floor, greaterThanOrEqualTo(towerRareFirstFloor));
            expect(towerRareCardIds, contains(run.offer[i].id));
            expect(run.offer.sublist(i).every(towerIsRareCard), isTrue);
            expect(
              towerRareTakenOf(run),
              isNull,
              reason: 'seed $seed: a second rare card dealt',
            );
            dealt++;
            taken.add(run.offer[i].id);
            return i;
          },
        );
        expect(taken.length, lessThanOrEqualTo(1));
      }
      expect(dealt, greaterThan(0));
    });

    test('with the pouches off, dealt on the plain Level Up table', () {
      towerPouchOverride = false;
      towerRareCardsOverride = true;
      var dealt = 0;
      for (var seed = 1; seed <= 20; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 10,
          onTable: (run, _) {
            expect(run.pouch, isNull);
            if (run.offer.any(towerIsRareCard)) dealt++;
          },
        );
      }
      expect(dealt, greaterThan(0));
    });

    // The user's option A (1 December 2026): with the pouches on, the rare
    // and fuse cards come last in whichever clan pouch is opened, rolled
    // once for the Level Up table, not per pouch.
    test(
      'with the pouches on: the same card in every clan pouch of a table',
      () {
        towerPouchOverride = true;
        towerRareCardsOverride = true;
        towerFuseCardOverride = true;
        var tables = 0;
        var withRare = 0;
        var taken = 0;
        for (var seed = 1; seed <= 30; seed++) {
          final end = playTowerRun(
            seed: seed,
            data: data,
            progress: towerAllUnlocked,
            rules: 10,
            pouchChoice: (run, pouches, bot) {
              if (run.table != TowerTableKind.levelUp) return bot;
              tables++;
              expect(run.atPouchStep, isTrue);
              List<TowerReward> rareOf(TowerRun opened) => [
                    for (final c in opened.offer)
                      if (towerIsRareCard(c)) c,
                  ];
              final opened = [
                for (var i = 0; i < pouches.length; i++)
                  towerOpenPouch(run, data, i),
              ];
              final first = rareOf(opened.first);
              for (final o in opened) {
                // The clan pouch's own cards as ever, the rare ones after.
                expect(
                  o.offer.sublist(0, o.offer.length - first.length),
                  isNot(contains(predicate<TowerReward>(towerIsRareCard))),
                );
                expect(
                  rareOf(o),
                  first,
                  reason: 'seed $seed floor ${run.floor}',
                );
                expect(o.offer.sublist(o.offer.length - first.length), first);
              }
              if (first.isEmpty) return bot;
              withRare++;
              // Saved at the pouch step and resumed: the same card.
              final back = TowerRun.fromJson(
                jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
              );
              expect(back.atPouchStep, isTrue);
              for (var i = 0; i < pouches.length; i++) {
                expect(towerOpenPouch(back, data, i).offer, opened[i].offer);
              }
              // Saved at the card step and resumed: the table as it was.
              final card = TowerRun.fromJson(
                jsonDecode(jsonEncode(opened[bot].toJson()))
                    as Map<String, dynamic>,
              );
              expect(card.offer, opened[bot].offer);
              return bot;
            },
          );
          taken += end.levelUps.values
              .expand((c) => c)
              .where((c) => c != null && towerIsRareCard(c))
              .length;
        }
        expect(tables, greaterThan(0));
        expect(withRare, greaterThan(0));
        expect(taken, greaterThan(0));
      },
    );

    test('with the pouches on: a reroll of the pouch keeps the card', () {
      towerPouchOverride = true;
      towerRareCardsOverride = true;
      var checked = 0;
      for (var seed = 1; seed <= 30 && checked == 0; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 10,
          choice: (run) {
            final i = run.offer.indexWhere(towerIsRareCard);
            if (i >= 0 && run.pouch != null) {
              final rich = run.copyWith(coins: 999);
              final rolled = towerReroll(rich, data);
              if (!identical(rolled, rich)) {
                expect(rolled.offer.last, run.offer[i]);
                expect(rolled.offer.where(towerIsRareCard), hasLength(1));
                checked++;
              }
            }
            return run.offer.isEmpty ? null : 0;
          },
        );
      }
      expect(checked, greaterThan(0));
    });

    test('none is dealt with the switch off', () {
      for (var seed = 1; seed <= 20; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 10,
          onTable: (run, _) => expect(run.offer.any(towerIsRareCard), isFalse),
        );
      }
    });

    test(
      'Overflow: the potions drunk past the bag heal double, a coin each',
      () {
        final base = start().copyWith(
          floor: 8,
          status: TowerStatus.choosing,
          potions: 5,
          levelUps: {
            6: [rare(towerRareGrudge)],
          },
        );
        final over = base.copyWith(
          levelUps: {
            6: [rare(towerRareOverflow)],
          },
        );
        const bundle = TowerReward(TowerRewardKind.bundle, id: 'p3a0');
        SimCharacter hurt(TowerRun run) {
          final hero = towerHeroOf(run, data);
          hero.currentHealth = 1;
          return hero;
        }

        final plainHero = hurt(base);
        final plain = towerTakeLoot(base, bundle, plainHero, data);
        final overHero = hurt(over);
        final taken = towerTakeLoot(over, bundle, overHero, data);
        final drunk = 5 + 3 - towerBagCapOf(base);
        expect(plain.potions, towerBagCapOf(base));
        expect(plainHero.currentHealth, 1 + drunk * potionHealAmount);
        expect(
          overHero.currentHealth,
          min(overHero.maxHealth, 1 + 2 * drunk * potionHealAmount),
        );
        expect(taken.coins - over.coins, drunk);
        expect(plain.coins, base.coins);
      },
    );

    test(
      'Grudge: a point to the damage stat a setback and a bargain taken',
      () {
        final run = start().copyWith(
          floor: 9,
          setbacks: 1,
          bargains: {3: 5, 5: 0, 7: 4},
          levelUps: {
            6: [rare(towerRareGrudge)],
          },
        );
        final without = run.copyWith(
          levelUps: {
            6: [rare(towerRareOverflow)],
          },
        );
        expect(towerGrudgePointsOf(run), 3);
        expect(towerGrudgePointsOf(without), 0);
        final stat = towerHeroOf(run, data).preferredStat;
        int of(SimCharacter h) => switch (stat) {
              'strength' => h.strength,
              'dexterity' => h.dexterity,
              'intelligence' => h.intelligence,
              'wisdom' => h.wisdom,
              _ => h.perception,
            };
        expect(of(towerHeroOf(run, data)) - of(towerHeroOf(without, data)), 3);
      },
    );

    test('Hexborn: a Wound or a Spill is a Hex; a hexed floor pays more', () {
      final run = start().copyWith(
        floor: 9,
        levelUps: {
          6: [rare(towerRareHexborn)],
        },
      );
      final plain = start().copyWith(floor: 9);
      for (final o in [TowerGambleOutcome.wound, TowerGambleOutcome.spill]) {
        expect(towerHexbornOutcome(run, o), TowerGambleOutcome.hex);
        expect(towerHexbornOutcome(plain, o), o);
      }
      expect(
        towerHexbornOutcome(run, TowerGambleOutcome.twin),
        TowerGambleOutcome.twin,
      );
      expect(towerHexbornTiersOf(run), 0);
      final hexed = run.copyWith(
        gambles: {
          8: [towerHexMark],
        },
      );
      expect(towerHexedOf(hexed), isTrue);
      expect(towerHexbornTiersOf(hexed), 1);
      expect(towerHexbornCoinsOf(hexed), 1);
      expect(
        towerHexbornTiersOf(
          plain.copyWith(
            gambles: {
              8: [towerHexMark],
            },
          ),
        ),
        0,
      );
      // A loot gamble turned Hex marks the next floor.
      final hero = towerHeroOf(run, data);
      final after = towerTakeLootGamble(
        run,
        TowerGambleOutcome.hex,
        hero,
        data,
      );
      expect(after.gambles[9], contains(towerHexMark));
    });

    test(
      'Spare die: the best die of the bag, played once as a fight opens',
      () {
        var run = start(professionId: 'warrior');
        // A die in the bag (the oath's clan die).
        run = run.copyWith(
          levelUps: {
            6: [rare(towerRareSpareDie)],
          },
          taken: {0: const TowerReward(TowerRewardKind.clanOath, id: 'vigil')},
        );
        final hero = towerHeroOf(run, data);
        final bag = hero.ownedDice.keys.where((d) => d != hero.diceId).toList();
        expect(bag, isNotEmpty);
        final spare = towerSpareDieOf(run, hero, data);
        expect(bag, contains(spare));
        expect(
          towerSpareDieOf(run.copyWith(levelUps: const {}), hero, data),
          isNull,
        );
        // The fight with it plays differently on some seed, never breaks.
        final floor = towerFloorsFor(run.seed, data.enemies, rules: 10)[0];
        var differs = false;
        for (var s = 0; s < 12; s++) {
          SimFightOutcome fight(bool withSpare) {
            final h = towerHeroOf(run, data);
            return simulateSimFight(
              character: h,
              enemies: [
                for (final id in floor.enemyIds)
                  MapEntry(id, data.enemies[id] as Map<String, dynamic>),
              ],
              chapter: floor.chapter,
              skills: data.skills,
              items: data.items,
              random: Random(s),
              spareFaces: withSpare ? h.ownedDice[spare]! : const [],
              spareAssignments:
                  withSpare ? towerSpareDiePlaced(h, spare!, data) : const {},
            );
          }

          final a = fight(false), b = fight(true);
          if (a.rounds != b.rounds || a.won != b.won) differs = true;
        }
        expect(differs, isTrue);
      },
    );
  });

  group('the fuse card', () {
    // A rogue knows its backstab from the start; the poison blade taken.
    TowerRun rogue({int floor = 8}) => start(professionId: 'rogue').copyWith(
          floor: floor,
          status: TowerStatus.choosing,
          levelUps: {
            2: [
              const TowerReward(TowerRewardKind.skill, id: 'rogue_poison_blade')
            ],
          },
        );

    test('holding both inputs, a Level Up table deals it (from floor 6)', () {
      towerFuseCardOverride = true;
      final run = TowerRun.fromJson({...rogue().toJson(), 'fuseCards': true});
      final hero = towerHeroOf(run, data);
      expect(
        hero.unlockedSkillIds,
        containsAll(['rogue_backstab', 'rogue_poison_blade']),
      );
      expect(towerFuseRecipesFor(hero, data).map((r) => r.id), [
        'venomous_ambush',
      ]);
      var dealt = 0;
      for (var n = 0; n < 7; n++) {
        final at = run.copyWith(
          levelUps: {
            ...run.levelUps,
            for (var i = 0; i < n; i++) 100 + i: const [null],
          },
        );
        final offer = towerDealRareCards(at, const [], hero, data);
        if (offer.isNotEmpty) {
          expect(
            offer.single,
            const TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush'),
          );
          dealt++;
        }
      }
      expect(dealt, greaterThan(0));
      // Below floor 6, without the switch, or without an input: none.
      for (var n = 0; n < 7; n++) {
        final low = TowerRun.fromJson({
          ...rogue(floor: 5).toJson(),
          'fuseCards': true,
        });
        expect(towerDealRareCards(low, const [], hero, data), isEmpty);
      }
      expect(towerDealRareCards(rogue(), const [], hero, data), isEmpty);
      final bare = towerHeroOf(start(professionId: 'rogue'), data);
      expect(towerFuseRecipesFor(bare, data), isEmpty);
    });

    test('taken, it replaces both skills with the result (ranks lost)', () {
      final ranked = rogue().copyWith(
        levelUps: {
          ...rogue().levelUps,
          4: [const TowerReward(TowerRewardKind.rankUp, id: 'rogue_backstab')],
        },
      );
      final before = towerHeroOf(ranked, data);
      expect(before.skillTiers['rogue_backstab'], 1);
      final fused = ranked.copyWith(
        levelUps: {
          ...ranked.levelUps,
          7: [const TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush')],
        },
      );
      final hero = towerHeroOf(fused, data);
      expect(hero.unlockedSkillIds, contains('venomous_ambush'));
      expect(hero.unlockedSkillIds, isNot(contains('rogue_backstab')));
      expect(hero.unlockedSkillIds, isNot(contains('rogue_poison_blade')));
      expect(hero.skillTiers.containsKey('rogue_backstab'), isFalse);
      expect(hero.skillTiers['venomous_ambush'] ?? 0, 0);
      // Never dealt again: the inputs and the result.
      final view = towerHeroView(fused, hero);
      expect(
        view.takenIds,
        containsAll([
          'rogue_backstab',
          'rogue_poison_blade',
          'venomous_ambush',
        ]),
      );
      expect(towerFuseRecipesFor(hero, data), isEmpty);
      // Saved and read back, the same hero.
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(fused.toJson())) as Map<String, dynamic>,
      );
      expect(towerHeroOf(back, data).unlockedSkillIds, hero.unlockedSkillIds);
    });
  });

  group('the filler cut', () {
    bool filler(TowerReward c) =>
        (c.kind == TowerRewardKind.bundle &&
            towerFillerDeadBundles.contains(c.id)) ||
        (c.kind == TowerRewardKind.gear && towerFillerGear.contains(c.id));

    test(
      'the loot: its filler never drawn, live cards in its places (cut B)',
      () {
        var refilled = 0;
        var fillerBefore = 0;
        var fillerAfter = 0;
        for (var seed = 1; seed <= 60; seed++) {
          final floors = towerFloorsFor(seed, data.enemies, rules: 10);
          for (final floor in floors) {
            final plain = towerLootFor(
              seed: seed,
              floor: floor,
              items: data.items,
            );
            final cards = towerLootFor(
              seed: seed,
              floor: floor,
              items: data.items,
              fillerCut: true,
            );
            // Always as many cards as without the cut; filler only to fill
            // a table with nothing else left.
            expect(
              cards,
              hasLength(plain.length),
              reason: 'seed $seed floor ${floor.floor}',
            );
            expect(
              cards.where(filler).length,
              lessThanOrEqualTo(plain.where(filler).length),
              reason: 'seed $seed floor ${floor.floor}',
            );
            fillerBefore += plain.where(filler).length;
            fillerAfter += cards.where(filler).length;
            if (cards.where(filler).length < plain.where(filler).length) {
              refilled++;
            }
          }
        }
        expect(refilled, greaterThan(0));
        expect(fillerAfter, lessThan(fillerBefore ~/ 10));
        expect(towerFillerDeadBundles, {'p0a1', 'p2a1', 'p3a1'});
        expect(towerFillerGear, hasLength(7));
      },
    );

    test('the pouches: the same rule, each keeps its count', () {
      final plain = start(professionId: 'warrior');
      expect(plain.fillerCut, isFalse);
      towerFillerCutOverride = true;
      final cut = start(professionId: 'warrior');
      expect(cut.fillerCut, isTrue);
      var refilled = 0;
      var fillerBefore = 0;
      var fillerAfter = 0;
      for (final tier in ChestTier.values) {
        for (final kind in [
          TowerPouchKind.gear,
          TowerPouchKind.supplies,
          TowerPouchKind.purse,
        ]) {
          for (var floor = 1; floor <= 30; floor++) {
            List<TowerReward> deal(TowerRun run) {
              final at = run.copyWith(floor: floor);
              return towerDealPouch(
                at,
                data,
                towerHeroOf(at, data),
                TowerPouch(kind: kind, id: kind.name, tier: tier.index),
                random: Random(floor * 31 + tier.index),
              ).offer;
            }

            final before = deal(plain);
            final after = deal(cut);
            expect(
              after,
              hasLength(before.length),
              reason: '${kind.name} ${tier.name} floor $floor',
            );
            // A dead bundle only when no piece of gear can take its place;
            // filler gear only with nothing else left.
            if (after.any((c) => c.kind == TowerRewardKind.gear)) {
              expect(
                after.where(
                  (c) => c.kind == TowerRewardKind.bundle && filler(c),
                ),
                isEmpty,
                reason: '${kind.name} ${tier.name} floor $floor',
              );
            }
            expect(
              after.where(filler).length,
              lessThanOrEqualTo(before.where(filler).length),
              reason: '${kind.name} ${tier.name} floor $floor',
            );
            fillerBefore += before.where(filler).length;
            fillerAfter += after.where(filler).length;
            if (after.where(filler).length < before.where(filler).length) {
              refilled++;
            }
          }
        }
      }
      expect(refilled, greaterThan(0));
      // (Every tier on every floor: some tiers hold no other gear there.)
      expect(fillerAfter, lessThan(fillerBefore));
      // The Supplies pouch: the dead bundle's place goes to the tier's
      // third bundle, the gear piece after it.
      final at = cut.copyWith(floor: 3);
      expect(towerSuppliesOf(at, ChestTier.wooden), ['p1a0', 'p0a2']);
      expect(towerSuppliesOf(plain.copyWith(floor: 3), ChestTier.wooden), [
        'p1a0',
        'p0a1',
        'p0a2',
      ]);
    });

    test('the pool: the trimmed skills, with the trim on, are never dealt', () {
      towerFillerCutOverride = true;
      final run = start(professionId: 'cleric');
      expect(run.fillerCut, isTrue);
      expect(towerPoolTrimLive, isFalse);
      final off = towerHeroView(run, towerHeroOf(run, data));
      expect(off.takenIds.intersection(towerPoolTrim), isEmpty);
      towerPoolTrimOverride = true;
      final view = towerHeroView(run, towerHeroOf(run, data));
      expect(view.takenIds, containsAll(towerPoolTrim));
      // No trimmed skill is a fuse recipe's, nor needed by another skill.
      for (final r in data.merges.values) {
        for (final id in [...(r as Map)['inputSkillIDs'], r['resultSkillID']]) {
          expect(towerPoolTrim, isNot(contains(id)));
        }
      }
      for (final s in data.skills.values) {
        expect(
          towerPoolTrim,
          isNot(contains((s as Map)['requiredSkillID'] ?? '')),
        );
      }
      for (var seed = 1; seed <= 12; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 10,
          onTable: (run, _) {
            for (final c in run.offer) {
              if (c.kind == TowerRewardKind.skill) {
                expect(towerPoolTrim, isNot(contains(c.id)));
              }
            }
          },
        );
      }
    });
  });
}
