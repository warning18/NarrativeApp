// The coin sink (tower_coin_sink.dart; the user's go of 3 December 2026,
// UX's store picture approved): a trial switch, off by default, saved per
// climb. With it on, a stall sells a 2nd boon at 22 and a 3rd at 30 after
// the first (halved when sworn), each its own three cards; a store from
// floor 21 hones one face of one of the hero's dice (+1, an Attack, Defend
// or Heal face, at most its own number of hones), one a stall, 20 then 10
// more a hone.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerCoinSinkOverride = null);

  TowerRun start(int seed, {String clan = '', bool sink = true}) => towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          clanId: clan,
          events: towerEventsLive,
          data: data,
          rules: 1)
      .copyWith(coinSink: sink);

  TowerRun table(TowerRun run, int floor) {
    final on = run.copyWith(
        floor: floor,
        status: TowerStatus.climbing,
        offer: const [],
        health: towerHeroOf(run.copyWith(floor: floor), data).maxHealth);
    return towerAfterFight(on, data, won: true, healthLeft: on.health);
  }

  /// [run] on the landing after [floor], a merchant open, 100 coins; null
  /// when that landing holds none.
  TowerRun? merchant(TowerRun run, int floor) {
    final at = towerPick(table(run, floor), data, null).copyWith(coins: 100);
    return towerStoreKindOf(at) == TowerEventKind.merchant ? at : null;
  }

  /// The first seed's merchant on one of [floors] (with [clan] sworn to it
  /// when [sworn]).
  TowerRun findMerchant(List<int> floors, {bool sworn = false}) {
    for (var seed = 1; seed < 600; seed++) {
      for (final floor in floors) {
        final plain = merchant(start(seed), floor);
        if (plain == null) continue;
        if (!sworn) return plain;
        final clan = towerStoreClanOf(plain)!;
        final with_ = merchant(start(seed, clan: clan), floor);
        if (with_ != null && towerStoreClanOf(with_) == clan) return with_;
      }
    }
    fail('no merchant found');
  }

  TowerRun buyAndTake(TowerRun run, {bool first = false}) {
    final bought = first
        ? towerBuy(run, data, towerStallBoonId)
        : towerBuyExtraBoon(run, data);
    expect(bought.stallOffer, hasLength(3));
    return towerTakeStallBoon(bought, 0);
  }

  test('off by default: nothing more to buy', () {
    expect(towerCoinSinkLive, isFalse);
    final off = towerStart(
        seed: 3, raceId: 'human', professionId: 'warrior', data: data);
    expect(off.coinSink, isFalse);
    expect(off.toJson().containsKey('coinSink'), isFalse);
    final run = findMerchant([5, 10, 15, 20, 25]).copyWith(coinSink: false);
    final first = buyAndTake(run, first: true);
    expect(towerExtraBoonPrice(first), isNull);
    expect(towerSmithOffered(first), isFalse);
  });

  test('a stall: the 1st at 15, a 2nd at 22, a 3rd at 30, then sold out', () {
    final run = findMerchant([5, 10, 15, 20, 25]);
    expect(towerExtraBoonPrice(run), isNull, reason: 'the first not bought');
    final one = buyAndTake(run, first: true);
    expect(one.coins, 100 - towerBoonPrice);
    expect(towerExtraBoonPrice(one), 22);
    final two = buyAndTake(one);
    expect(two.coins, one.coins - 22);
    expect(towerExtraBoonPrice(two), 30);
    final three = buyAndTake(two);
    expect(three.coins, two.coins - 30);
    expect(towerExtraBoonPrice(three), isNull);
    expect(identical(towerBuyExtraBoon(three, data), three), isTrue);
    final floor = three.store!;
    expect(three.stallBoons[floor], isNotNull);
    expect(three.stallExtra[floor], hasLength(2));
    expect(towerBoonsBoughtAt(three, floor), 3);
    // Each boon its own cards: none twice.
    final ids = [
      three.stallBoons[floor]!.id,
      for (final c in three.stallExtra[floor]!) c.id,
    ];
    expect(ids.toSet(), hasLength(3));
    // Saved and read back; the hero holds them.
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(three.toJson())) as Map<String, dynamic>);
    expect(back.stallExtra[floor], three.stallExtra[floor]);
    expect(back.coinSink, isTrue);
    final taken = towerHeroView(three, towerHeroOf(three, data)).takenIds;
    expect(towerHeroView(back, towerHeroOf(back, data)).takenIds, taken);
    // The extra boons are never offered again.
    for (final id in ids) {
      if (id.isNotEmpty) expect(taken, contains(id));
    }
    // Leaving with a boon unchosen gives its first card, as the first's.
    final pending = towerBuyExtraBoon(two, data);
    final left = towerLeaveStore(pending);
    expect(left.stallExtra[floor], hasLength(2));
  });

  test('sworn to the merchant: 8, 11, 15', () {
    final run = findMerchant([5, 10, 15, 20, 25], sworn: true);
    final one = buyAndTake(run, first: true);
    expect(one.coins, 100 - 8);
    expect(towerExtraBoonPrice(one), 11);
    expect(towerExtraBoonPrice(buyAndTake(one)), 15);
  });

  test('Smith a face: from floor 21, one a stall, 20 then 30, +1 a face', () {
    final low = findMerchant([5, 10, 15]);
    expect(towerSmithOffered(low), isFalse);
    final run = findMerchant([20, 25]);
    expect(run.floor, greaterThanOrEqualTo(towerSmithFirstFloor));
    expect(towerSmithOffered(run), isTrue);
    expect(towerSmithUsedHere(run), isFalse);
    expect(towerSmithPriceOf(run), 20);
    final hero = towerHeroOf(run, data);
    final dice = towerSmithDiceOf(hero);
    expect(dice.first, hero.diceId, reason: 'the die rolled first');
    final faces = towerSmithableFaces(run, data, 0);
    final face = faces.firstWhere((f) => f.honesLeft > 0);
    final honed = towerSmith(run, data, 0, face.face);
    expect(honed.coins, 80);
    expect(honed.smithed[towerSmithKey(dice.first, face.face)], 1);
    expect(towerSmithUsedHere(honed), isTrue);
    expect(towerSmithPriceOf(honed), 30);
    // One a stall.
    expect(identical(towerSmith(honed, data, 0, face.face), honed), isTrue);
    // The hero's die: the face one more, the others as they were.
    final after = towerHeroOf(honed, data);
    expect(after.diceFaces[face.face]['value'], face.value + 1);
    for (var i = 0; i < after.diceFaces.length; i++) {
      if (i == face.face) continue;
      expect(after.diceFaces[i]['value'], hero.diceFaces[i]['value']);
    }
    // The tables' die untouched.
    final table =
        (data.dice[dice.first] as Map<String, dynamic>)['faces'] as List;
    expect((table[face.face] as Map)['value'], face.value);
    // A face that takes no hone (an empty or a skill face), refused.
    final none = faces.where((f) => f.honesLeft == 0);
    if (none.isNotEmpty) {
      expect(identical(towerSmith(run, data, 0, none.first.face), run), isTrue);
    }
    // Saved and read back.
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(honed.toJson())) as Map<String, dynamic>);
    expect(back.smithed, honed.smithed);
    expect(back.smithAt, honed.smithAt);
  });

  test('a climb begun takes the setting as it is', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final setting in [false, true]) {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(towerCoinSinkProvider.notifier).setEnabled(setting);
      final run = await container
          .read(towerProvider.notifier)
          .start(data: data, raceId: 'human', professionId: 'warrior', seed: 9);
      expect(run.coinSink, setting);
    }
  });

  testWidgets('the Settings row turns the trial on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_coin_sink_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerCoinSinkProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerCoinSinkProvider), isTrue);
  });
}
