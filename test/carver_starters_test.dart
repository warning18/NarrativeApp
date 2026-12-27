// The Carver's starters (carver_core.dart): Blood Price buys the last notch
// with Pain's cost, once a round, through the Fury hooks UX's bar offers it
// with. Set Your Feet and True Edge are the simulator's to measure
// (docs/simulation/carver-sweeps.md); their rules are below.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/profession_cores.dart' show furyMax;

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('Blood Price costs Pain\'s share of max health, at least 1', () {
      expect(carverPriceCost(400), 32);
      expect(carverPriceCost(5), 1);
    });

    test('it buys only the last notch, once a round, never the last life', () {
      expect(carverPriceCovers(furyMax - 1, 100, 400, used: false), isTrue);
      expect(carverPriceCovers(furyMax - 2, 100, 400, used: false), isFalse);
      expect(carverPriceCovers(furyMax, 100, 400, used: false), isFalse);
      expect(carverPriceCovers(furyMax - 1, 100, 400, used: true), isFalse);
      expect(carverPriceCovers(furyMax - 1, 32, 400, used: false), isFalse);
    });

    test('live with the core, and off with it', () {
      expect(carverStartersLive, isTrue);
      expect(carverStarterFor('warrior', 'price'), isTrue);
      expect(carverStarterFor('mage', 'price'), isFalse);
      carverCoreOverride = false;
      addTearDown(() => carverCoreOverride = null);
      expect(
        carverStarterFor('warrior', 'price'),
        isFalse,
        reason: 'the core is off',
      );
      carverCoreOverride = true;
      carverStartersOnly = {'feet'};
      addTearDown(() => carverStartersOnly = null);
      expect(carverStarterFor('warrior', 'price'), isFalse);
      expect(carverStarterFor('warrior', 'feet'), isTrue);
    });
  });

  testWidgets('Blood Price carves the last notch for health, once a round', (
    tester,
  ) async {
    carverCoreOverride = true;
    carverStartersOverride = true;
    addTearDown(() {
      carverCoreOverride = null;
      carverStartersOverride = null;
    });
    await enterCarverFight(tester);
    final api = carverFuryApi!;
    // Carve to one short of the top: a Slash carves on each landing.
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.canPayPrice(), isFalse, reason: '1 Fury: not one short');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (1)');
    await pumpUntil(tester, () => !shows('Reroll (1)'));
    await settle(tester);
    // The third roll waits for Confirm (#1842); the foes' turn may add one.
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(api.fury(), inInclusiveRange(3, 4));
    if (api.fury() == 3) {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
    }
    expect(api.fury(), furyMax - 1);
    expect(api.canPayPrice(), isTrue);
    api.payPrice();
    await tester.pump();
    expect(api.fury(), furyMax);
    expect(api.canPayPrice(), isFalse, reason: 'at the top, and paid');
    await tester.pump(const Duration(seconds: 3));
  });
}
