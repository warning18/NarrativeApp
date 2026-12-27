// The Tower's rules 19 (v2.10.272, tower_stranger.dart): the Hooded
// Stranger keeps half the merchants met by chance (never a fixed shop's),
// with his own wares; a climb begun on rules 18 keeps the trader.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_grudges.dart'
    show towerHunterKills;
import 'package:narrative_data_app/data/tower/tower_change.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerStallBoonId;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';
import 'support/tower_worn.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(int seed, {int rules = towerRulesLive}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data,
      );

  /// A climb of [seed] standing on the landing after [floor], its store
  /// open, [coins] in hand.
  TowerRun atStall(int seed, int floor, {int coins = 60}) =>
      start(seed).copyWith(floor: floor + 1, store: floor, coins: coins);

  /// The first (seed, floor) whose Stranger lays out [kind] (a floor no
  /// fork quiets, so the landing's own draw holds the merchant).
  (int, int) stallWith(TowerStockKind kind) {
    for (var seed = 1; seed < 4000; seed++) {
      final run = start(seed);
      for (var f = 2; f < 26; f++) {
        if (run.doorsOn && towerForkQuiet(f)) continue;
        if (towerStrangerAt(run, f) &&
            towerStrangerWaresOf(seed, f).contains(kind)) {
          return (seed, f);
        }
      }
    }
    throw StateError('no Stranger lays out $kind');
  }

  test('rules 19 was live; 20 is now the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerStrangerRules, 19);
  });

  test(
    'never on a fixed shop, never before rules 19, half the chance ones',
    () {
      var chance = 0, stranger = 0;
      for (var seed = 1; seed <= 1500; seed++) {
        // Rules 22, the last with his whole half (rules 23's rare merchants
        // take a little of it: tower_rules23_test).
        final now = start(seed, rules: 22);
        final before = start(seed, rules: 18);
        for (var f = 1; f < towerTop; f++) {
          if (towerShopFloorsOf(now.rules).contains(f)) {
            expect(towerStrangerAt(now, f), isFalse);
            expect(towerKeeperOf(now, f), TowerKeeper.bearded);
            continue;
          }
          expect(towerStrangerAt(before, f), isFalse);
          // Before rules 19 the keeper is v2.10.271's look.
          expect(towerKeeperOf(before, f), towerKeeperLookOf(seed, f + 1));
          if (now.doorsOn && towerForkQuiet(f)) continue;
          if (towerFloorEventKindAt(now, f) != TowerEventKind.merchant)
            continue;
          chance++;
          if (towerStrangerAt(now, f)) {
            stranger++;
            expect(towerKeeperOf(now, f), TowerKeeper.hooded);
          } else {
            expect(towerKeeperOf(now, f), TowerKeeper.bearded);
          }
        }
      }
      expect(stranger / chance, inInclusiveRange(0.42, 0.58));
    },
  );

  test('his wares: three of five, the same for the same seed and floor', () {
    for (var seed = 1; seed <= 300; seed++) {
      for (var f = 2; f < 30; f++) {
        final wares = towerStrangerWaresOf(seed, f);
        expect(wares, hasLength(towerStrangerWareCount));
        expect(wares.toSet(), hasLength(towerStrangerWareCount));
        expect(wares, towerStrangerWaresOf(seed, f));
      }
    }
  });

  test('his stall: no clan price, no salve, no boon, no smith', () {
    final (seed, f) = stallWith(TowerStockKind.sealedGear);
    final run = atStall(seed, f);
    final view = towerEventOf(run, data)!;
    expect(view.kind, TowerEventKind.merchant);
    expect(view.stranger, isTrue);
    expect(view.keeper, TowerKeeper.hooded);
    expect(view.boon, isNull);
    expect(view.discount, isFalse);
    expect(view.stock!.map((s) => s.kind), towerStrangerWaresOf(seed, f));
    expect(towerBuy(run, data, 'salve'), same(run));
    expect(towerBuy(run, data, towerStallBoonId), same(run));
    expect(towerExtraBoonPrice(run), isNull);
    expect(towerSmithOffered(run), isFalse);
    expect(
      towerStoreGoodsOf(run, data).map((g) => g.id),
      view.stock!.map((s) => s.id),
    );
    // No clan's half price: the price list is his.
    expect(
      view.stock!.map((s) => s.price),
      view.stock!.map((s) => towerStrangerPriceOf(s.kind)),
    );
  });

  test('the sealed gear: worn when better, its price paid, once', () {
    final (seed, f) = stallWith(TowerStockKind.sealedGear);
    final run = atStall(seed, f);
    final hero = towerHeroOf(run, data);
    final gear = towerSealedGearOf(run, data, f, hero);
    expect(gear, isNotNull);
    final bought = towerBuy(run, data, 'sealed');
    expect(bought.coins, run.coins - towerStrangerSealedPrice);
    expect(bought.stallExtra[f]!.single.id, gear);
    expect(towerHeroOf(bought, data).ownedItemIds, contains(gear));
    expect(towerBuy(bought, data, 'sealed'), same(bought));
  });

  test('the sealed gear answers Worn / New: worn or set aside (#1743)', () {
    final (seed, f) = stallWith(TowerStockKind.sealedGear);
    final bare = atStall(seed, f);
    final run = towerAllWorn(bare, data);
    final bought = towerBuy(run, data, 'sealed');
    final gear = towerSealedPieceToAsk(run, bought, data, 'sealed')!;
    expect(gear, bought.stallExtra[f]!.last.id);
    final slot = data.items[gear]!['equipSlot'] as String;
    final before = towerHeroOf(run, data).equippedBySlot[slot];

    final worn = towerAnswerSealed(bought, gear, true);
    expect(towerHeroOf(worn, data).equippedBySlot[slot], gear);
    final aside = towerAnswerSealed(bought, gear, false);
    final hero = towerHeroOf(aside, data);
    expect(hero.equippedBySlot[slot], before);
    expect(hero.ownedItemIds, contains(gear));
    // Saved, answered once, sold once, and no new card to announce.
    final back = TowerRun.fromJson(aside.toJson());
    expect(towerHeroOf(back, data).equippedBySlot[slot], before);
    expect(towerAnswerSealed(aside, gear, true), same(aside));
    expect(towerBuy(aside, data, 'sealed'), same(aside));
    expect(towerChangeOf(bought, aside)?.gained ?? const [], isEmpty);

    // Nothing in its slot, nothing bought, another ware: nothing to ask.
    final first = towerBuy(bare, data, 'sealed');
    final piece = first.stallExtra[f]!.last.id;
    final empty = towerGearSlotEmpty(bare, data, piece);
    expect(
      towerSealedPieceToAsk(bare, first, data, 'sealed'),
      empty ? isNull : piece,
    );
    expect(towerSealedPieceToAsk(bought, bought, data, 'sealed'), isNull);
    expect(towerSealedPieceToAsk(run, bought, data, 'map'), isNull);
  });

  test('the rare card: the climb holds it, and no second one', () {
    final (seed, f) = stallWith(TowerStockKind.rareCard);
    final run = atStall(seed, f);
    final shown = towerEventOf(
      run,
      data,
    )!
        .stock!
        .firstWhere((s) => s.kind == TowerStockKind.rareCard);
    expect(shown.cardId, isNotNull);
    final bought = towerBuy(run, data, 'rare');
    expect(bought.coins, run.coins - towerStrangerRarePrice);
    expect(towerRareTakenOf(bought), shown.cardId);
    // Too poor: nothing.
    expect(towerBuy(run.copyWith(coins: 3), data, 'rare').coins, 3);
  });

  test('the weather charm clears the next floors, in the fight too', () {
    final (seed, f) = stallWith(TowerStockKind.weatherCharm);
    final run = atStall(seed, f);
    expect(run.weather, isTrue);
    final bought = towerBuy(run, data, 'charm');
    expect(bought.skyClearUntil, f + towerCharmFloors);
    for (var at = f + 1; at <= f + towerCharmFloors; at++) {
      final there = bought.copyWith(floor: at);
      expect(towerRunSkyOf(there, at).kind, WeatherKind.clear);
      final weather = towerFightWeatherOf(there, towerFloorOf(there, data));
      expect(weather?.sky.kind ?? WeatherKind.clear, WeatherKind.clear);
      expect(weather?.anomaly, isNull);
    }
    final after = f + towerCharmFloors + 1;
    expect(
      towerRunSkyOf(bought.copyWith(floor: after), after).kind,
      towerSkyFor(seed, after, rules: bought.rules).kind,
    );
  });

  test('the map scrap shows the next floors', () {
    final (seed, f) = stallWith(TowerStockKind.mapScrap);
    final run = atStall(seed, f);
    expect(towerMapScrapOf(run, data), isEmpty);
    final bought = towerBuy(run, data, 'map');
    expect(bought.coins, run.coins - towerStrangerMapPrice);
    final lines = towerMapScrapOf(bought, data);
    expect(lines.first.floor, f + 1);
    expect(lines.last.floor, (f + towerMapFloors).clamp(0, towerTop));
    for (final line in lines) {
      final plan = towerFloorOf(bought.copyWith(floor: line.floor), data);
      expect(line.enemyIds, plan.enemyIds);
      expect(line.kind, plan.kind);
    }
  });

  test(
      'the map scrap shows what the landings hold, not the seed\'s draw '
      '(#1616, v2.10.341)', () {
    // Every floor the scrap shows an event on holds it on its landing as the
    // climb stands; a rival never on floors 1 to 3 (rules 22).
    var shown = 0;
    for (var seed = 1; seed <= 200; seed++) {
      // A seasoned record, so a rival has its reason (tower_grudges.dart).
      final run = start(seed).copyWith(
        mapUntil: towerTop,
        pastKills: const {'veteran': towerHunterKills},
      );
      for (final line in towerMapScrapOf(run, data)) {
        final e = line.event;
        if (e == null ||
            e == TowerEventKind.merchant ||
            e == TowerEventKind.bargain) {
          continue;
        }
        shown++;
        expect(
          towerEventKindOf(run.copyWith(floor: line.floor)),
          e,
          reason: 'seed $seed floor ${line.floor}',
        );
        if (e == TowerEventKind.rival) {
          expect(line.floor, greaterThanOrEqualTo(4));
        }
      }
    }
    expect(shown, greaterThan(0));
  });

  test('the blood price: a face honed, max health cut for good, no coins', () {
    final (seed, f) = stallWith(TowerStockKind.bloodPrice);
    final run = atStall(seed, f);
    final hero = towerHeroOf(run, data);
    final cost = towerBloodCostOf(run, data)!;
    expect(cost, towerBloodCostFor(hero));
    final faces = towerSmithableFaces(run, data, 0, hero: hero);
    final face = faces.indexWhere((x) => x.honesLeft > 0);
    expect(face, greaterThanOrEqualTo(0));
    final paid = towerBloodHone(run, data, 0, face, hero: hero);
    expect(paid.coins, run.coins);
    expect(paid.bloodCuts[f], cost);
    expect(towerHeroOf(paid, data).maxHealth, hero.maxHealth - cost);
    expect(
      paid.smithed.values.fold<int>(0, (a, b) => a + b),
      run.smithed.values.fold<int>(0, (a, b) => a + b) + 1,
    );
    expect(towerBloodCostOf(paid, data), isNull);
    expect(towerBloodHone(paid, data, 0, face), same(paid));
    // Saved and loaded.
    final back = TowerRun.fromJson(paid.toJson());
    expect(back.bloodCuts, paid.bloodCuts);
    expect(towerHeroOf(back, data).maxHealth, hero.maxHealth - cost);
  });

  test('his fields survive a save; an old save has none', () {
    final run = start(3).copyWith(skyClearUntil: 9, mapUntil: 11);
    final back = TowerRun.fromJson(run.toJson());
    expect(back.skyClearUntil, 9);
    expect(back.mapUntil, 11);
    final old = TowerRun.fromJson(start(3).toJson());
    expect(old.skyClearUntil, 0);
    expect(old.mapUntil, 0);
    expect(old.bloodCuts, isEmpty);
  });
}
