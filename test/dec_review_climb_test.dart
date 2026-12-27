// The December review's climb bugs (batch 2): #1801, #1805, #1808, #1837 and
// #1838, on the live rules, one group an issue.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_worn.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb({int seed = 3, int floor = 1, int crest = 0}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        clanId: 'vigil',
        unlocksOwned: 0,
        events: towerEventsLive,
        data: data,
      ).copyWith(floor: floor, crest: crest);

  TowerRun brimming(TowerRun run) => run.copyWith(
        levelUps: {
          6: const [TowerReward(TowerRewardKind.rare, id: towerRareOverflow)],
        },
      );

  group('#1801 the first win at a Heat', () {
    TowerRun won(TowerMode mode, int heat) =>
        TowerRun.fromJson({...climb().toJson(), 'heat': heat})
            .copyWith(mode: mode, status: TowerStatus.won);

    test('is paid in the Tower after a Descent won at it', () {
      final opened = const TowerProgress().afterRun(won(TowerMode.tower, 0));
      final down = opened.afterRun(won(TowerMode.descent, 1));
      expect(down.heatWon, 1, reason: 'the Heat opens the next in both');
      final up = won(TowerMode.tower, 1);
      for (final read in [down, TowerProgress.fromJson(down.toJson())]) {
        expect(read.firstWinBonusOf(up), towerFirstHeatWinMarks);
        expect(read.afterRun(up).firstWinBonusOf(up), 0, reason: 'once');
      }
    });

    test('an older save reads its one record for the Tower', () {
      final old = TowerProgress.fromJson(const {'wins': 3, 'heatWon': 2});
      expect(old.firstWinBonusOf(won(TowerMode.tower, 2)), 0);
      expect(
        old.firstWinBonusOf(won(TowerMode.tower, 3)),
        towerFirstHeatWinMarks,
      );
    });
  });

  group('#1805 the trader', () {
    TowerRun stall({required int health, required int potions}) => climb(
          floor: 11,
          crest: 0,
        ).copyWith(store: 10, coins: 60, potions: potions, health: health);

    test('sells no salve at full health', () {
      final full = towerHeroOf(stall(health: 9, potions: 0), data).maxHealth;
      final well = stall(health: full, potions: 0);
      expect(identical(towerBuy(well, data, 'salve'), well), isTrue);
      final good = towerStoreGoodsOf(
        well,
        data,
      ).firstWhere((g) => g.id == 'salve');
      expect(good.affordable, isFalse);
      final hurt = stall(health: full - 1, potions: 0);
      expect(towerBuy(hurt, data, 'salve').health, full);
      expect(
        towerStoreGoodsOf(
          hurt,
          data,
        ).firstWhere((g) => g.id == 'salve').affordable,
        isTrue,
      );
    });

    test('a bundle with one place: one to the bag, one drunk', () {
      final cap = towerBagCapOf(climb());
      final run = stall(health: 10, potions: cap - 1);
      final price = run.coins - towerBuy(run, data, 'potions').coins;
      final bought = towerBuy(run, data, 'potions');
      expect(bought.potions, cap);
      expect(bought.health - run.health, towerOverflowHealOf(run, 1));
      final brim = brimming(run);
      final paid = towerBuy(brim, data, 'potions');
      expect(paid.health - brim.health, towerOverflowHealOf(brim, 1));
      expect(brim.coins - paid.coins, price - 1);
      expect(paid.coinsEarned - brim.coinsEarned, 1);
    });
  });

  /// The first climb whose floor [floor] holds [kind].
  TowerRun holding(TowerEventKind kind, int floor) {
    for (var seed = 1; seed < 4000; seed++) {
      final run = climb(seed: seed, floor: floor, crest: floor - 1);
      if (towerEventOf(run, data)?.kind == kind) return run;
    }
    fail('no seed holds ${kind.name} on floor $floor');
  }

  /// [run]'s floor won, its tables refused, any check left waiting.
  TowerRun winFloor(TowerRun run) {
    var next = towerAfterFight(run, data, won: true, healthLeft: 20, rounds: 9);
    for (var i = 0;
        i < 60 && next.status == TowerStatus.choosing && !next.checkPending;
        i++) {
      if (next.atPouchStep) {
        next = towerOpenPouch(next, data, 0);
      } else if (next.pendingGear != null) {
        next = towerDiscard(next, data);
      } else {
        next = towerPick(next, data, null);
      }
    }
    return next;
  }

  test('#1837 the potion of a passed check, drunk with Brimming, pays', () {
    // The check waits for its roll, as in the app (the suite's config).
    towerEventModalOverride = true;
    addTearDown(() => towerEventModalOverride = false);
    for (var seed = 1; seed < 4000; seed++) {
      final run = climb(seed: seed, floor: 9, crest: 8);
      if (towerEventOf(run, data)?.kind != TowerEventKind.test) continue;
      final cap = towerBagCapOf(run);
      final waiting = winFloor(run.copyWith(potions: cap, health: 10));
      if (!waiting.checkPending || waiting.potions < cap) continue;
      final held = brimming(waiting).copyWith(health: 5);
      final plain = towerResolveCheck(waiting.copyWith(health: 5), data);
      if (!plain.lastEvent!.passed) continue;
      final brim = towerResolveCheck(held, data);
      expect(plain.health - 5, towerOverflowHealOf(waiting, 1));
      expect(brim.health - 5, towerOverflowHealOf(held, 1));
      expect(brim.coins - held.coins, 1);
      expect(brim.coinsEarned - held.coinsEarned, 1);
      return;
    }
    fail('no check passed');
  });

  group('#1838 a floor skipped, then reached by a fall', () {
    test('pays its coins and its table, once', () {
      final run = climb(floor: 7, crest: 7).copyWith(skippedFloors: const [7]);
      expect(towerEventOf(run, data)?.revisit ?? false, isFalse);
      final won = towerAfterFight(run, data, won: true, healthLeft: 20);
      expect(won.coins - run.coins, towerFloorCoinsOf(run, data));
      expect(won.coins, greaterThan(run.coins));
      expect(won.heightCleared, run.heightCleared, reason: 'no height twice');
      final on = winFloor(run);
      expect((on.status, on.floor), (TowerStatus.climbing, 8));
      // Fallen to again: paid already.
      final again = on.copyWith(floor: 7);
      expect(towerEventOf(again, data)!.revisit, isTrue);
      expect(
        towerAfterFight(again, data, won: true, healthLeft: 20).coins,
        on.coins,
      );
    });

    test('a floor met again still pays nothing', () {
      final run = climb(floor: 7, crest: 7);
      expect(towerEventOf(run, data)!.revisit, isTrue);
      expect(
        towerAfterFight(run, data, won: true, healthLeft: 20).coins,
        run.coins,
      );
    });
  });

  group('#1808 floor 19\'s merchant', () {
    test('is there after its guardian is talked past', () {
      var talked = 0;
      for (var seed = 1; seed < 4000 && talked < 3; seed++) {
        final run = climb(seed: seed, floor: 19, crest: 18);
        if (towerEventOf(run, data)?.kind != TowerEventKind.parley) continue;
        final next = towerChooseParley(run, data, true);
        if (next.floor != 20) continue;
        talked++;
        expect(next.store, 19);
        expect(towerStoreGoodsOf(next, data), isNotEmpty);
      }
      expect(talked, greaterThan(0));
    });

    test('is there once the climb is back from a failed check', () {
      final run = holding(TowerEventKind.test, 19);
      // Fallen from 19 and climbed back to it.
      final back = run.copyWith(crest: 19, setbacks: 1);
      final next = winFloor(back);
      expect(next.floor, 20);
      expect(next.store, 19);
      expect(towerStoreGoodsOf(next, data), isNotEmpty);
    });
  });

  group('#1835 a banished card is gone for the climb', () {
    test('at the skill seller and the dice seller', () {
      final run = climb(floor: 13, crest: 0);
      final hero = towerHeroOf(run, data);
      final skills = towerRareFreshCards(run, hero, data, 12);
      final dice = towerRareClanDiceCards(run, hero, data, 12);
      expect(skills, isNotEmpty);
      expect(dice, isNotEmpty);
      final banned = run.copyWith(
        banished: {1: skills.first.id, 2: dice.first.id},
      );
      for (var floor = 6; floor <= 18; floor++) {
        expect([
          for (final c in towerRareFreshCards(banned, hero, data, floor)) c.id,
        ], isNot(contains(skills.first.id)));
        expect([
          for (final c in towerRareClanDiceCards(banned, hero, data, floor))
            c.id,
        ], isNot(contains(dice.first.id)));
      }
    });

    test('in its clan\'s pouch', () {
      var dealt = 0;
      for (var seed = 1; seed <= 300 && dealt < 3; seed++) {
        // A Level Up's pouches, the clan courted past its die's standing.
        final run = climb(seed: seed, floor: 7, crest: 6).copyWith(
          status: TowerStatus.choosing,
          table: TowerTableKind.levelUp,
          levelUps: {
            0: [
              for (var i = 0; i < 9; i++)
                TowerReward(TowerRewardKind.statPick, id: 'x$i', clan: 'mire'),
            ],
          },
        );
        TowerRun? opened(TowerRun run) {
          final at = towerPouchesOf(
            run,
            data,
          ).indexWhere((p) => p.id == 'mire');
          return at < 0 ? null : towerOpenPouch(run, data, at);
        }

        final open = opened(run);
        final die = open?.offer
            .where((c) => c.kind == TowerRewardKind.die && c.clan == 'mire')
            .firstOrNull;
        if (die == null) continue;
        dealt++;
        final again = opened(run.copyWith(banished: {3: die.id}))!;
        expect([for (final c in again.offer) c.id], isNot(contains(die.id)));
      }
      expect(dealt, greaterThan(0));
    });
  });

  group('#1832 a die not in play keeps the skills placed on it', () {
    // Power Strike on the first Attack face of the starting die, then a
    // clan's die in play, Spare die held.
    TowerRun held() {
      final bagged = climb(floor: 9, crest: 8).copyWith(
        taken: {0: const TowerReward(TowerRewardKind.clanOath, id: 'vigil')},
        levelUps: {
          6: const [
            TowerReward(TowerRewardKind.rare, id: towerRareSpareDie),
            TowerReward(TowerRewardKind.skill, id: 'power_strike'),
          ],
        },
      );
      final hero = towerHeroOf(bagged, data);
      final first = hero.diceId;
      final face = hero.diceFaces.indexWhere((f) => f['type'] == 'Attack');
      return bagged.copyWith(
        skillPlaced: [
          TowerSkillPlacement(first, face, 'power_strike', '').encode(),
        ],
        dieChoice: hero.ownedDice.keys.firstWhere((d) => d != first),
      );
    }

    test('Spare die rolls it with them', () {
      final run = held();
      final hero = towerHeroOf(run, data);
      final spare = towerSpareDieOf(run, hero, data)!;
      final opening = towerOpeningDieOf(run, data)!;
      expect(opening.faces, hero.ownedDice[spare]);
      expect(opening.placed, towerDieAssignmentsOf(run, data, spare));
      expect(opening.placed.values, contains('power_strike'));
    });

    testWidgets('the fight\'s list and the Dice tab show them', (tester) async {
      final run = held();
      final first = towerHeroOf(climb(), data).diceId;
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
      });
      usePhone(tester, const Size(500, 2200));
      final container = ProviderContainer(
        overrides: [towerDataProvider.overrideWith((ref) async => data)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: TowerFloorScreen()),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 40);
      final row = tester.widget<TowerFaceRow>(
        find.byKey(Key('tower_fight_faces_$first'), skipOffstage: false),
      );
      expect(row.assigned.values, contains('power_strike'));

      await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
      await settleRounds(tester, rounds: 10, realMs: 40);
      await tester.tap(find.byKey(Key('tower_die_$first')));
      await settleRounds(tester, rounds: 5, realMs: 40);
      expect(
        find.descendant(
          of: find.byKey(const Key('tower_bookmark_panel_dice')),
          matching: find.byWidgetPredicate(
            (w) => w is SkillPixelIcon && w.skillId == 'power_strike',
          ),
        ),
        findsWidgets,
      );
    });
  });

  group('#1822 a Twin of two pieces of gear asks for both', () {
    test('each answer kept, the second against what the first left', () {
      var asked = 0, sameSlot = 0;
      final gear = [
        for (final id in ['sword_t2', 'sword_t3', 'helm_t2'])
          if (data.items.containsKey(id)) id,
      ];
      expect(gear.length, greaterThanOrEqualTo(2));
      for (var seed = 1; seed <= 40; seed++) {
        final table = towerAfterFight(
          climb(seed: seed, floor: 7, crest: 6),
          data,
          won: true,
          healthLeft: 20,
        );
        if (table.table != TowerTableKind.loot) continue;
        final run = towerAllWorn(table, data).copyWith(
          offer: [
            const TowerReward(TowerRewardKind.gamble),
            TowerReward(TowerRewardKind.gear, id: gear[0]),
            TowerReward(TowerRewardKind.gear, id: gear[1]),
          ],
          pouch: 'gamble',
          gambleOutcomes: const [TowerGambleOutcome.twin],
          gambleOutcome: TowerGambleOutcome.twin,
        );
        final first = towerPick(run, data, 0);
        if (first.pendingGear == null ||
            !(first.gambles[7] ?? const []).any(
              (c) => c.kind == TowerRewardKind.gear,
            )) {
          continue;
        }
        final one = first.loot[7]!.id;
        final two = first.gambles[7]!.last.id;
        final slot = data.items[one]['equipSlot'];
        for (final (a, b) in [
          (true, true),
          (true, false),
          (false, true),
          (false, false),
        ]) {
          TowerRun answer(TowerRun r, bool yes) => TowerRun.fromJson(
                (yes ? towerEquip(r, data) : towerDiscard(r, data)).toJson(),
              );
          final worn = towerHeroOf(first, data).equippedBySlot[slot];
          final second = answer(first, a);
          expect(
            second.pendingGear,
            TowerPendingGear(floor: 7, itemId: two, twin: true),
          );
          expect(
            towerHeroOf(second, data).equippedBySlot[slot],
            a ? one : worn,
            reason: 'the second is not worn before its answer',
          );
          final done = answer(second, b);
          expect(done.pendingGear, isNull);
          asked++;
          if (data.items[two]['equipSlot'] == slot) {
            sameSlot++;
            expect(
              towerHeroOf(done, data).equippedBySlot[slot],
              b
                  ? two
                  : a
                      ? one
                      : worn,
            );
          }
        }
        // The bot answers both.
        expect(towerBotGear(first, data).pendingGear, isNull);
        if (sameSlot > 0) break;
      }
      expect(asked, greaterThan(0));
      expect(sameSlot, greaterThan(0));
    });
  });

  test('#1817 a parley passed earns its clan favour', () {
    for (var seed = 1; seed < 4000; seed++) {
      final run = climb(seed: seed, floor: 6, crest: 5);
      final clan = towerParleyClanOf(run);
      if (clan == null || run.clanIds.contains(clan)) continue;
      final next = towerChooseParley(run, data, true);
      if (next.floor != 7) {
        expect(next.parleyClans, isEmpty, reason: 'a talk that failed');
        continue;
      }
      final ended = TowerRun.fromJson(towerAbandon(next).toJson());
      final before = towerFavourOf(towerAbandon(run))[clan] ?? 0;
      expect(towerFavourOf(ended)[clan], before + towerFavourPerParley);
      return;
    }
    fail('no parley passed');
  });

  test('#1809 the strangler-fig feeds seven times in ten, and hexes', () {
    var fed = 0, hexed = 0;
    for (var seed = 1; seed <= 150; seed++) {
      final map = descentMapOf(seed);
      final start = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      for (final node in map.nodes.values) {
        if (node.kind != DescentNodeKind.event ||
            descentEventAt(start, node) != DescentEvent.figFruit) {
          continue;
        }
        final path = <String>[node.id];
        for (var up = node; up.depth > 1;) {
          up = map.nodes.values.firstWhere(
            (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
          );
          path.insert(0, up.id);
        }
        final run = start.copyWith(
          floor: node.depth,
          path: path,
          status: TowerStatus.climbing,
          health: 5,
        );
        final after = descentChooseStop(run.copyWith(decFixes: true), data, 0);
        after.health > 5 ? fed++ : hexed++;
        expect(
          after.gambles[node.depth]?.contains(towerHexMark) ?? false,
          after.health <= 5,
        );
        // A descent begun before keeps its draw.
        expect(
          descentChooseStop(run.copyWith(decFixes: false), data, 0).health,
          greaterThan(5),
        );
      }
    }
    expect(fed + hexed, greaterThan(60));
    expect(fed / (fed + hexed), closeTo(.7, .12));
  });
}
