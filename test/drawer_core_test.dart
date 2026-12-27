// The Drawer's core (drawer_core.dart): the mage pours a Mana face's mana as
// the die lands, a face rolled away keeps what it poured, and the confirm
// adds only what the face ended on did not pour. Off, nothing changes.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the pool', () {
    test('a pour stops at the top and counts what passed it', () {
      expect(drawerPour(3, 2, 10), (pool: 5, overflow: 0));
      expect(drawerPour(9, 4, 10), (pool: 10, overflow: 3));
    });

    test('the confirm adds only what the face did not pour', () {
      // The face gives 4 at confirm (a critical's extra), 2 poured already.
      expect(drawerManaAtConfirm(4, 2), 2);
      expect(drawerManaAtConfirm(2, 2), 0);
      expect(drawerManaAtConfirm(1, 2), 0);
    });

    test('its states', () {
      expect(drawerPoolStateOf(0, 10), DrawerPoolState.empty);
      expect(drawerPoolStateOf(4, 10), DrawerPoolState.partial);
      expect(drawerPoolStateOf(10, 10), DrawerPoolState.full);
      expect(drawerPoolStateOf(10, 10, overflow: 2), DrawerPoolState.over);
    });

    test('the Drawer gives up the Ash Well\'s double and discount', () {
      drawerCoreOverride = true;
      expect(drawerAshWellMultiplier, 1);
      expect(ashWellDiscountFor('mage'), isFalse);
      expect(ashWellDiscountFor('warrior'), isTrue);
      drawerCoreOverride = false;
      expect(ashWellDiscountFor('mage'), isTrue);
      drawerCoreOverride = null;
    });

    test('only the mage draws, and only when on', () {
      drawerCoreOverride = null;
      expect(drawerCoreFor('mage'), drawerCoreLive);
      drawerCoreOverride = true;
      expect(drawerCoreFor('mage'), isTrue);
      expect(drawerCoreFor('warrior'), isFalse);
      drawerCoreOverride = null;
    });
  });

  testWidgets('on, a Mana face pours as it lands and on every reroll', (
    tester,
  ) async {
    drawerCoreOverride = true;
    addTearDown(() => drawerCoreOverride = null);
    final max = await enterDrawerFight(tester);
    expect(meterReads(0, max), isTrue, reason: 'the Ash Well starts empty');
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(meterReads(1, max), isTrue, reason: 'poured as it landed');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(meterReads(2, max), isTrue, reason: 'the face rolled away kept it');
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    // The face kept poured all it gives (the Drawer's pour replaces the
    // Ash Well's double): the confirm adds nothing more.
    expect(meterReads(2, max), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });
}
