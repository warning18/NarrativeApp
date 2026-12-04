// Fresher doors and Bargains (tower_fresh.dart, tower_bargains.dart; the
// Player's playtest, the user's go of 4 December 2026, Narrative's words):
// two trials, each off by default and saved with the climb.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(int seed, {bool bargains = true, bool doors = true}) =>
      towerStart(
              seed: seed, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(freshBargains: bargains, freshDoors: doors);

  test('on by default (v2.10.151); saved with the climb', () {
    expect([towerFreshBargainsOn, towerFreshDoorsOn], everyElement(isTrue));
    final plain = towerStart(
        seed: 1, raceId: 'human', professionId: 'warrior', data: data);
    expect(plain.freshBargains && plain.freshDoors, isTrue);
    final on =
        start(1).copyWith(bargainDeals: {5: 'smith:d6:0:3'}, bargainTaken: {5});
    final read = TowerRun.fromJson(
        jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>);
    expect(read.freshBargains && read.freshDoors, isTrue);
    expect(read.bargainDeals, {5: 'smith:d6:0:3'});
    expect(read.bargainTaken, {5});
  });

  group('doors', () {
    test('without the trial, the draw is as it was', () {
      for (var seed = 1; seed <= 50; seed++) {
        for (var k = 0; k < towerForkFloors.length; k++) {
          expect(towerDoorDrawOf(seed, k, fresh: false, fullHealth: true),
              towerDoorDrawOf(seed, k));
        }
      }
    });

    test('the early forks: every kind but the Elite, the event kept', () {
      final seen = <String>{};
      for (var seed = 1; seed <= 200; seed++) {
        for (var k = 0; k < towerDoorFirstEliteFork; k++) {
          final old = towerDoorDrawOf(seed, k);
          final fresh = towerDoorDrawOf(seed, k, fresh: true);
          expect(fresh, hasLength(3));
          expect(fresh, isNot(contains('elite')));
          // The store kept, beside a Rest, a Shrine or a Cache.
          expect(fresh.where((d) => towerDoorKindOf(d) == TowerDoorKind.market),
              hasLength(1));
          expect(fresh.where((d) => ['rest', 'shrine', 'cache'].contains(d)),
              hasLength(1));
          expect(towerDoorDrawOf(seed, k, fresh: true, fullHealth: true),
              isNot(contains('elite')));
          expect(fresh.toSet(), hasLength(3));
          // The event and its slot are the old draw's.
          final event = old
              .firstWhere((id) => towerDoorKindOf(id) == TowerDoorKind.event);
          expect(fresh.indexOf(event), old.indexOf(event));
          seen.addAll(fresh);
        }
      }
      expect(seen, containsAll(['shrine', 'cache', 'rest']));
    });

    test('no Rest at full health', () {
      for (var seed = 1; seed <= 200; seed++) {
        for (var k = 0; k < towerForkFloors.length; k++) {
          expect(towerDoorDrawOf(seed, k, fresh: true, fullHealth: true),
              isNot(contains('rest')));
        }
      }
    });

    test('the Shrine heals and lifts a Hex; the Cache pays', () {
      final run = start(3);
      final hero = towerHeroOf(run, data);
      final hurt = run.copyWith(health: hero.maxHealth ~/ 2);
      // A fork's landing with a Shrine and a Cache dealt.
      const k = 0;
      final at = hurt.copyWith(
          floor: towerForkFloors[k] + 1,
          crest: towerForkFloors[k],
          doorOffer: ['shrine', 'cache', 'parley']);
      expect(towerDoorPending(at), isTrue);
      final shrined = towerTakeDoor(at, data, 0);
      expect(shrined.health, hurt.health + towerShrineHealOf(hero));
      final cached = towerTakeDoor(at, data, 1);
      expect(cached.coins, at.coins + towerCacheCoinsOf(towerForkFloors[k]));
      // Earned coins: the end of the climb counts them (qa_tower_coins).
      expect(cached.coinsEarned,
          at.coinsEarned + towerCacheCoinsOf(towerForkFloors[k]));
      // A Courtier's Hex on this floor, lifted by the Shrine.
      final hexed = at.copyWith(
          bargainDeals: {at.floor - 1: 'courtier:4'},
          bargainTaken: {at.floor - 1});
      expect(towerHexedOf(hexed), isTrue);
      expect(towerHexedOf(towerTakeDoor(hexed, data, 0)), isFalse);
    });
  });

  group('Bargains', () {
    TowerRun draw(TowerRun run, int floor, {bool shrine = false}) =>
        towerDrawBargain(run, data, floor, shrineOnFork: shrine);

    test('the guards: who can be drawn', () {
      final seen = <TowerBargainDeal>{};
      for (var seed = 1; seed <= 300; seed++) {
        for (final floor in [4, 8, 14, 24]) {
          final poor = start(seed).copyWith(coins: 0, potions: 0);
          final deal = towerBargainDealAt(draw(poor, floor), floor);
          seen.add(deal);
          expect(deal, isNot(TowerBargainDeal.ember), reason: 'no coins');
          expect(deal, isNot(TowerBargainDeal.croupier), reason: 'no potion');
          if (floor <= towerBargainTallyOnlyFloorMax) {
            // S1: the first floors keep the Tally-Clerk, whatever the bag.
            expect(towerBargainDealAt(draw(start(seed), floor), floor),
                TowerBargainDeal.tally);
          }
          if (floor < towerBrokerFirstFloor) {
            expect(deal, isNot(TowerBargainDeal.broker));
          }
          final rich = start(seed).copyWith(coins: 99, potions: 2);
          final beside =
              towerBargainDealAt(draw(rich, floor, shrine: true), floor);
          expect(beside, isNot(TowerBargainDeal.ember), reason: 'a Shrine');
          seen.add(towerBargainDealAt(draw(rich, floor), floor));
        }
      }
      expect(seen, containsAll(TowerBargainDeal.values));
      // Without the trial: always the Tally-Clerk.
      expect(
          towerBargainDealAt(
              towerDrawBargain(start(1, bargains: false), data, 4), 4),
          TowerBargainDeal.tally);
    });

    TowerRun withDeal(TowerBargainDeal deal, int floor) => start(7).copyWith(
        floor: floor + 1,
        store: floor,
        coins: 50,
        potions: 2,
        bargainDeals: {floor: deal.name});

    test('what each deal does, now and for the climb', () {
      const floor = 14;
      final base = withDeal(TowerBargainDeal.tally, floor);
      final hero = towerHeroOf(base, data);

      final broker = towerTakeFreshBargain(
          withDeal(TowerBargainDeal.broker, floor),
          data,
          floor,
          TowerBargainDeal.broker,
          true);
      final brokerN =
          towerBargainNumbersOf(TowerBargainDeal.broker, floor, hero);
      expect(broker.coins, 50 + brokerN.gain);
      expect(broker.coinsEarned, base.coinsEarned + brokerN.gain);
      final brokerHero = towerHeroOf(broker, data);
      expect(brokerHero.maxHealth, hero.maxHealth - brokerN.cost);
      // The cut pays coins, not the Tally-Clerk's point.
      expect(brokerHero.abilityScore(hero.preferredStat),
          hero.abilityScore(hero.preferredStat));

      final hurt = withDeal(TowerBargainDeal.ember, floor)
          .copyWith(health: hero.maxHealth ~/ 3);
      final ember = towerTakeFreshBargain(
          hurt, data, floor, TowerBargainDeal.ember, true);
      expect(ember.coins, 50 - towerEmberCoins[1]);
      expect(ember.health, greaterThan(hurt.health));

      final croupier = towerTakeFreshBargain(
          withDeal(TowerBargainDeal.croupier, floor),
          data,
          floor,
          TowerBargainDeal.croupier,
          true);
      expect(croupier.potions, 1);
      expect(towerHeroOf(croupier, data).abilityScore(towerCroupierStat),
          hero.abilityScore(towerCroupierStat) + towerCroupierPoints);

      final smith = towerTakeFreshBargain(
          withDeal(TowerBargainDeal.smith, floor),
          data,
          floor,
          TowerBargainDeal.smith,
          true);
      final faces = towerSmithDealFacesOf(hero)!;
      final after = towerHeroOf(smith, data).ownedDice[faces.die]!;
      final before = hero.ownedDice[faces.die]!;
      expect(after[faces.weak]['value'],
          (before[faces.weak]['value'] as num) - towerSmithDealLoss);
      expect(after[faces.best]['value'],
          (before[faces.best]['value'] as num) + towerSmithDealGain);

      final courtier = towerTakeFreshBargain(
          withDeal(TowerBargainDeal.courtier, floor),
          data,
          floor,
          TowerBargainDeal.courtier,
          true);
      final lent =
          towerBargainNumbersOf(TowerBargainDeal.courtier, floor, hero).gain;
      expect(towerHeroOf(courtier, data).maxHealth, hero.maxHealth + lent);
      expect(towerHexedOf(courtier), isTrue, reason: 'the floor above it');

      // Refused: nothing but the choice.
      final no = towerTakeFreshBargain(withDeal(TowerBargainDeal.broker, floor),
          data, floor, TowerBargainDeal.broker, false);
      expect(no.coins, 50);
      expect(no.bargains[floor], 0);
      expect(no.bargainTaken, isEmpty);
    });

    test('every character\'s words, in English and French', () {
      for (final deal in TowerBargainDeal.values) {
        if (deal == TowerBargainDeal.tally) continue;
        for (final part in [
          'title',
          'body',
          'gain_text',
          'cost_text',
          'accept',
          'refuse',
          'refuse_text',
        ]) {
          final key = 'tower_bargain_${deal.name}_$part';
          expect(hasStringKey(key), isTrue, reason: key);
          expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
        }
      }
      for (final id in ['shrine', 'cache']) {
        for (final key in [
          'tower_door_$id',
          'tower_door_${id}_line',
          'tower_door_kind_$id',
          'tower_door_figure_$id',
        ]) {
          expect(hasStringKey(key), isTrue, reason: key);
        }
      }
    });
  });

  testWidgets('the two Settings rows turn their switches off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    for (final (key, provider) in [
      ('tower_fresh_bargains_setting', towerFreshBargainsProvider),
      ('tower_fresh_doors_setting', towerFreshDoorsProvider),
    ]) {
      final row = find.byKey(Key(key));
      await tester.scrollUntilVisible(row, 200,
          scrollable: find.byType(Scrollable).first);
      expect(container.read(provider), isTrue);
      await tester.tap(row);
      await tester.pump();
      expect(container.read(provider), isFalse, reason: key);
    }
  });
}
