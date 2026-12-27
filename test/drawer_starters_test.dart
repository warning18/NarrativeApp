// The Drawer's starters (drawer_core.dart): Brimming Hand, Open Vein and
// Two Hands, and Brimming Hand in a fight (one fight per test file).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('Brimming Hand fills a pour 1 or 2 short of full, once', () {
      expect(drawerBrimOf(4, 5, used: false), 1);
      expect(drawerBrimOf(3, 5, used: false), 2);
      expect(drawerBrimOf(4, 5, used: true), 0);
      expect(drawerBrimOf(2, 5, used: false), 0);
      expect(drawerBrimOf(5, 5, used: false), 0);
    });

    test('Open Vein pays the one mana short, once, never the last health', () {
      expect(drawerVeinCovers(1, 2, 30, used: false), isTrue);
      expect(drawerVeinCovers(0, 2, 30, used: false), isFalse);
      expect(drawerVeinCovers(1, 2, 30, used: true), isFalse);
      expect(drawerVeinCovers(1, 2, drawerVeinHealth, used: false), isFalse);
    });

    test('Two Hands: a change of element costs 1 less, once a round', () {
      expect(
        drawerTwoHandsCost(3, 'Ice', used: false),
        3,
        reason: 'the fight\'s first spell',
      );
      expect(
        drawerTwoHandsCost(3, 'Ice', lastElement: 'Electricity', used: false),
        2,
      );
      expect(drawerTwoHandsCost(3, 'Ice', lastElement: 'Ice', used: false), 3);
      expect(drawerTwoHandsCost(3, 'Ice', lastElement: 'Fire', used: true), 3);
      expect(drawerTwoHandsCost(1, 'Ice', lastElement: 'Fire', used: false), 1);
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

  testWidgets('Brimming Hand fills the pool a pour left short', (tester) async {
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
    expect(meterReads(5, max), isTrue, reason: '2 + 2 = 4, one short: filled');
    await tester.pump(const Duration(seconds: 3));
  });
}
