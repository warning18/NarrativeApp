// The merchant of floor 9 (#1241, tower_floor9_stall.dart): a fixed shop
// before the floor-10 boss, on climbs begun with it, never on a descent.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_market.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(int seed, {bool stall = true}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'rogue',
        data: data,
      ).copyWith(floor9Stall: stall);

  TowerRun atNine(int seed, {bool stall = true}) =>
      start(seed, stall: stall).copyWith(floor: 10, store: 9, coins: 8);

  test('its floor joins the fixed shops, for a climb that has it', () {
    expect(towerShopFloorsOf(towerRulesLive), {10, 19, 20});
    expect(towerShopFloorsOf(towerRulesLive, floor9: true), {9, 10, 19, 20});
  });

  test('every seed finds the trader there, never the Stranger', () {
    for (var seed = 1; seed <= 200; seed++) {
      final run = atNine(seed);
      expect(towerEventOf(run, data)?.kind, TowerEventKind.merchant);
      expect(towerEventOf(run, data)!.storeOpen, isTrue);
      expect(towerIsMarketAt(run, 9), isTrue);
      expect(towerOwnWaresAt(run, 9), isFalse);
      expect(towerKeeperOf(run, 9), TowerKeeper.bearded);
      final market = towerMarketOf(run, data)!;
      expect(
        market.stalls.first.goods.map((g) => g.id),
        containsAll(['salve', 'potions']),
      );
      expect(market.stalls[1].open, isFalse, reason: 'no smith so early');
    }
  });

  test('a new player can pay for both: 8 coins, the early half price', () {
    var run = atNine(3).copyWith(health: 10, potions: 1);
    run = towerBuy(run, data, 'salve');
    run = towerBuy(run, data, 'potions');
    expect(run.health, greaterThan(10));
    expect(run.potions, greaterThan(1));
    expect(run.coins, greaterThanOrEqualTo(0));
  });

  test('a climb begun without it keeps its landing', () {
    var shops = 0;
    for (var seed = 1; seed <= 200; seed++) {
      final run = atNine(seed, stall: false);
      expect(towerIsMarketAt(run, 9), isFalse);
      if (towerEventOf(run, data)?.kind == TowerEventKind.merchant) shops++;
    }
    expect(shops, lessThan(100));
  });

  test('saved with the climb; an old save has none', () {
    final run = start(7);
    expect(TowerRun.fromJson(run.toJson()).floor9Stall, isTrue);
    expect(
      TowerRun.fromJson(run.toJson()..remove('floor9Stall')).floor9Stall,
      isFalse,
    );
  });

  test('a new climb of the bot has it, a descent has not', () {
    expect(playTowerRun(seed: 3, data: data).floor9Stall, isTrue);
    expect(
      playTowerRun(seed: 3, data: data, descent: true).floor9Stall,
      isFalse,
    );
  });
}
