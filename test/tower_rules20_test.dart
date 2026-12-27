// The Tower's rules 20 (v2.10.288, tower_events.dart, towerMarketKeepersAt):
// the user's "1 merchant, max 2". A Market keeps the trader alone; the
// trader and the smith only at the floor-20 shop. A climb begun on rules 19
// keeps the smith at the late Market doors.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_market.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(int seed, {int rules = towerRulesLive}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data,
      );

  test('rules 20 was live; 21 is now the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerMarketKeeperRules, 20);
  });

  test('one keeper at a Market, the two only at the floor-20 shop', () {
    for (var seed = 1; seed <= 200; seed++) {
      final run = start(seed);
      final old = start(seed, rules: 19);
      expect(run.coinSink, isTrue);
      for (var f = 1; f < towerTop; f++) {
        final keepers = towerMarketKeepersAt(run, f);
        final before = towerMarketKeepersAt(old, f);
        if (!towerIsMarketAt(run, f)) {
          // The bonfire's merchant: as before.
          expect(keepers, before, reason: 'seed $seed floor $f');
          continue;
        }
        expect(keepers.trader, isTrue);
        expect(keepers.smith, f == 20, reason: 'seed $seed floor $f');
        // Rules 19: the smith at every Market from landing 21.
        expect(
          before.smith,
          f + 1 >= towerSmithFirstFloor,
          reason: 'seed $seed floor $f',
        );
      }
    }
  });

  test('a late Market door: the trader alone, no hone', () {
    for (final f in towerForkFloors.where(
      (f) => f + 1 >= towerSmithFirstFloor,
    )) {
      final run = start(3);
      expect(towerIsMarketAt(run, f), isTrue);
      expect(towerMarketKeepersAt(run, f), (trader: true, smith: false));
      // Rules 19 kept the smith there.
      expect(towerMarketKeepersAt(start(3, rules: 19), f), (
        trader: true,
        smith: true,
      ));
    }
  });

  test('the floor-20 shop: the trader and the smith', () {
    final run = start(5).copyWith(floor: 21, store: 20, coins: 60);
    expect(towerSmithOffered(run), isTrue);
    final market = towerMarketOf(run, data)!;
    expect(market.stalls.where((s) => s.open), hasLength(2));
  });
}
