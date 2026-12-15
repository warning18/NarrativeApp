// The Drawer's starters (drawer_core.dart): Brimming Hand, Open Vein and
// Two Hands, and Brimming Hand in a fight (one fight per test file).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('Brimming Hand tops up a pour one short of full, once', () {
      expect(drawerBrimOf(4, 5, used: false), 1);
      expect(drawerBrimOf(4, 5, used: true), 0);
      expect(drawerBrimOf(3, 5, used: false), 0);
      expect(drawerBrimOf(5, 5, used: false), 0);
    });

    test('Open Vein pays the one mana short, once, never the last health', () {
      expect(drawerVeinCovers(1, 2, 30, used: false), isTrue);
      expect(drawerVeinCovers(0, 2, 30, used: false), isFalse);
      expect(drawerVeinCovers(1, 2, 30, used: true), isFalse);
      expect(drawerVeinCovers(1, 2, drawerVeinHealth, used: false), isFalse);
    });

    test('Two Hands: the second spell, of another element, costs 1 less', () {
      expect(drawerTwoHandsCost(3, 'Ice', castBefore: 0), 3);
      expect(
          drawerTwoHandsCost(3, 'Ice',
              castBefore: 1, firstElement: 'Electricity'),
          2);
      expect(
          drawerTwoHandsCost(3, 'Ice', castBefore: 1, firstElement: 'Ice'), 3);
      expect(
          drawerTwoHandsCost(1, 'Ice', castBefore: 1, firstElement: 'Fire'), 1);
      expect(
          drawerTwoHandsCost(3, 'Ice', castBefore: 2, firstElement: 'Fire'), 3);
    });

    test('the starters need the core', () {
      drawerStartersOverride = true;
      drawerCoreOverride = false;
      expect(drawerStartersFor('mage'), isFalse);
      drawerCoreOverride = true;
      expect(drawerStartersFor('mage'), isTrue);
      expect(drawerStartersFor('warrior'), isFalse);
      drawerCoreOverride = null;
      drawerStartersOverride = null;
    });
  });

  testWidgets('Brimming Hand fills the pool a pour left one short',
      (tester) async {
    drawerCoreOverride = true;
    drawerStartersOverride = true;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerStartersOverride = null;
    });
    // Wisdom 1: a pool of 5, and Mana faces of 2.
    final max = await enterDrawerFight(tester, faceValue: 2);
    expect(max, 5);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(meterReads(2, max), isTrue);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(meterReads(5, max), isTrue, reason: '2 + 2 = 4, one short: +1');
    await tester.pump(const Duration(seconds: 3));
  });
}
