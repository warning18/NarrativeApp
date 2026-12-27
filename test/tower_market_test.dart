// The Market (v2.10.275, tower_market.dart): a fixed shop's or a Market
// door's store is its own screen, three stalls in a row; the Hooded
// Stranger sits by the bonfire only.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_market.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(int seed) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );

  /// The climb of [seed] on the landing after [floor], its store open.
  TowerRun atStore(int seed, int floor) =>
      start(seed).copyWith(floor: floor + 1, store: floor, coins: 40);

  test('a fixed shop is a Market: the trader, the smith, a closed stall', () {
    for (final f in towerShopFloorsOf(towerRulesLive)) {
      final run = atStore(5, f);
      expect(towerIsMarketAt(run, f), isTrue);
      final market = towerMarketOf(run, data)!;
      expect(market.floor, f);
      expect(market.stalls.map((s) => s.keeper), [
        TowerStallKeeper.trader,
        TowerStallKeeper.smith,
        TowerStallKeeper.closed,
      ]);
      expect(market.stalls, hasLength(towerMarketStalls));
      final trader = market.stalls[0];
      expect(trader.open, isTrue);
      expect(trader.goods.map((g) => g.id), containsAll(['salve', 'potions']));
      // The smith opens from the stores of landing towerSmithFirstFloor.
      final smith = market.stalls[1];
      expect(
        smith.open,
        run.coinSink && run.floor >= towerSmithFirstFloor,
        reason: 'floor $f',
      );
      if (smith.open) {
        expect(smith.goods.single.kind, TowerStoreGoodKind.smith);
      }
      expect(market.stalls[2].open, isFalse);
      expect(market.stalls[2].soldOut, isFalse);
      // Every good of the store is on one stall.
      expect(
        [for (final s in market.stalls) ...s.goods].map((g) => g.id),
        towerStoreGoodsOf(run, data).map((g) => g.id),
      );
    }
  });

  test('buying empties the stall: sold out when all is bought', () {
    var run = atStore(5, 10).copyWith(coins: 200, health: 1, potions: 0);
    for (final id in ['salve', 'potions', 'boon']) {
      run = towerBuy(run, data, id);
      if (run.stallOffer.isNotEmpty) run = towerTakeStallBoon(run, 0);
    }
    final trader = towerMarketOf(run, data)!.stalls[0];
    expect(
      trader.goods.where((g) => g.id != 'boon2').every((g) => g.soldOut),
      isTrue,
    );
  });

  test('a merchant met by chance is the bonfire\'s, never a Market', () {
    var checked = 0;
    for (var seed = 1; seed <= 400 && checked < 20; seed++) {
      final run = start(seed);
      for (var f = 2; f < towerTop; f++) {
        if (towerIsMarketAt(run, f)) continue;
        if (towerFloorEventKindAt(run, f) != TowerEventKind.merchant) continue;
        expect(towerMarketOf(atStore(seed, f), data), isNull);
        checked++;
      }
    }
    expect(checked, greaterThan(0));
  });

  test('the Stranger never keeps a Market: no fixed shop, no Market door', () {
    for (var seed = 1; seed <= 2000; seed++) {
      final run = start(seed);
      for (var f = 1; f < towerTop; f++) {
        if (towerShopFloorsOf(run.rules).contains(f) ||
            (run.doorsOn && towerForkQuiet(f))) {
          expect(towerIsMarketAt(run, f), isTrue);
          expect(
            towerStrangerAt(run, f),
            isFalse,
            reason: 'seed $seed floor $f',
          );
        }
      }
    }
  });
}
