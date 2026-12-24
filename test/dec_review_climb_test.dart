// The December review's climb bugs (batch 2): #1801, #1805, #1808, #1837 and
// #1838, on the live rules, one group an issue.
import 'package:flutter_test/flutter_test.dart';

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

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb({int seed = 3, int floor = 1, int crest = 0}) => towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          clanId: 'vigil',
          unlocksOwned: 0,
          events: towerEventsLive,
          data: data)
      .copyWith(floor: floor, crest: crest);

  TowerRun brimming(TowerRun run) => run.copyWith(levelUps: {
        6: const [TowerReward(TowerRewardKind.rare, id: towerRareOverflow)]
      });

  group('#1801 the first win at a Heat', () {
    TowerRun won(TowerMode mode, int heat) => TowerRun.fromJson({
          ...climb().toJson(),
          'heat': heat,
        }).copyWith(mode: mode, status: TowerStatus.won);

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
          old.firstWinBonusOf(won(TowerMode.tower, 3)), towerFirstHeatWinMarks);
    });
  });

  group('#1805 the trader', () {
    TowerRun stall({required int health, required int potions}) =>
        climb(floor: 11, crest: 0)
            .copyWith(store: 10, coins: 60, potions: potions, health: health);

    test('sells no salve at full health, and says so', () {
      final full = towerHeroOf(stall(health: 9, potions: 0), data).maxHealth;
      final well = stall(health: full, potions: 0);
      expect(identical(towerBuy(well, data, 'salve'), well), isTrue);
      final good =
          towerStoreGoodsOf(well, data).firstWhere((g) => g.id == 'salve');
      expect((good.affordable, good.noUse), (false, true));
      final hurt = stall(health: full - 1, potions: 0);
      expect(towerBuy(hurt, data, 'salve').health, full);
      expect(
          towerStoreGoodsOf(hurt, data)
              .firstWhere((g) => g.id == 'salve')
              .affordable,
          isTrue);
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
      expect(towerAfterFight(again, data, won: true, healthLeft: 20).coins,
          on.coins);
    });

    test('a floor met again still pays nothing', () {
      final run = climb(floor: 7, crest: 7);
      expect(towerEventOf(run, data)!.revisit, isTrue);
      expect(towerAfterFight(run, data, won: true, healthLeft: 20).coins,
          run.coins);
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
}
