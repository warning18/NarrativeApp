// Heat and coins earlier (tower_early.dart; the Player's playtest, the user's
// decision of 4 December 2026): two trials, each off by default and saved
// with the climb. Early Embers: a climb that beats the floor-10 boss opens
// Heat 1. Cheap merchants: salves and potions at half price on floors 1-10.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_early.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_defaults.dart';

void main() {
  // The rules as v2.10.161 played them (support/tower_defaults.dart).
  towerPlayV161Defaults();
  tearDownAll(towerPlayLiveDefaults);

  final data = towerDataFromAssets();
  TowerRun start({bool embers = false, bool cheap = false}) =>
      towerStart(seed: 4, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(earlyEmbers: embers, cheapMerchant: cheap);

  test('on since v2.10.162; each saved with the climb as it begins', () {
    // On for a new climb (the user's "all recommended"); this file plays
    // v2.10.161's defaults (support/tower_defaults.dart), so each is off
    // here unless a test turns it on.
    expect(
        [towerEarlyEmbersLive, towerCheapMerchantLive], everyElement(isTrue));
    expect([towerEarlyEmbersOn, towerCheapMerchantOn], everyElement(isFalse));
    expect(start().toJson().keys,
        isNot(anyOf(contains('earlyEmbers'), contains('cheapMerchant'))));
    towerEarlyEmbersOverride = true;
    towerCheapMerchantOverride = true;
    addTearDown(() {
      towerEarlyEmbersOverride = null;
      towerCheapMerchantOverride = null;
    });
    final on = towerStart(
        seed: 4, raceId: 'human', professionId: 'warrior', data: data);
    final read = TowerRun.fromJson(
        jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>);
    expect([read.earlyEmbers, read.cheapMerchant], everyElement(isTrue));
  });

  group('Early Embers', () {
    const none = TowerProgress();
    TowerRun ended(TowerRun run, int floor) =>
        run.copyWith(status: TowerStatus.dead, floor: floor);

    test('the floor-10 boss beaten opens Heat 1, and only Heat 1', () {
      final after = none.afterRun(ended(start(embers: true), 11));
      expect(after.embersOpen, isTrue);
      expect(after.heatOpen, 1);
      expect(after.isHeatOpen(1), isTrue);
      expect(after.isHeatOpen(2), isFalse);
      // Not a win: no first-win bonus, the top's record untouched.
      expect(after.heatWon, -1);
      final read = TowerProgress.fromJson(
          jsonDecode(jsonEncode(after.toJson())) as Map<String, dynamic>);
      expect(read.embersOpen, isTrue);
      expect(read.heatOpen, 1);
    });

    test('dying on floor 10, or the switch off: Heat stays shut', () {
      expect(none.afterRun(ended(start(embers: true), 10)).heatOpen, 0);
      expect(none.afterRun(ended(start(), 25)).heatOpen, 0);
      expect(none.afterRun(ended(start(), 25)).toJson(),
          isNot(contains('embersOpen')));
    });

    test('a save from before: open when it beat the floor-10 boss', () {
      // The user's decision of 4 December 2026: a save that reached above
      // floor 10 opens Embers as it loads; one that did not stays shut.
      final beat = TowerProgress.fromJson(const {'marks': 3, 'bestFloor': 14});
      expect(beat.embersOpen, isTrue);
      expect(beat.heatOpen, 1);
      expect(beat.toJson()['embersOpen'], isTrue);
      for (final best in [0, 9, towerEarlyEmbersFloor]) {
        final short = TowerProgress.fromJson({'marks': 3, 'bestFloor': best});
        expect(short.embersOpen, isFalse, reason: 'best floor $best');
        expect(short.heatOpen, 0);
      }
    });

    test('the ladder above it is the same', () {
      const won = TowerProgress(heatWon: 2);
      expect(won.copyWith(embersOpen: true).heatOpen, won.heatOpen);
    });
  });

  test('Cheap merchants: salve and potions half price on floors 1 to 10', () {
    final cheap = start(cheap: true);
    for (final kind in [TowerStockKind.salve, TowerStockKind.potions]) {
      final full = towerStockPriceOf(start().copyWith(floor: 4), kind, 'x');
      expect(towerStockPriceOf(cheap.copyWith(floor: 4), kind, 'x'),
          (full + 1) ~/ 2);
      expect(towerStockPriceOf(cheap.copyWith(floor: 11), kind, 'x'), full);
    }
    // The boon keeps its price.
    expect(
        towerStockPriceOf(cheap.copyWith(floor: 4), TowerStockKind.boon, 'x'),
        towerStockPriceOf(
            start().copyWith(floor: 4), TowerStockKind.boon, 'x'));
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
      ('tower_early_embers_setting', towerEarlyEmbersProvider),
      ('tower_cheap_merchant_setting', towerCheapMerchantProvider),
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
