// QA play-check of Rime in the fight (v2.10.350, the Drawer core and Rime on
// by their test switches): the real fight screen, a mage with a one-face Mana
// die (value 2, Wisdom 1: a pool of 5, empty at the start), a foe that can
// freeze. The user's picks, trigger (a) one foe, and no hold (the user, 16
// December: every Mana face pours the moment it lands):
//  - a pour that lands the pool exactly on an Ice spell's cost chills the foe
//    (pool 2 = Glacier's cost: Chill 1/3 on the foe's plate);
//  - the Chill holds across the foe's turn (the live rule takes 1) and a pour
//    that is not a landing leaves it;
//  - a pour that passes the top pours at once and melts the foe's Chill; the
//    pool stays at its top and the excess is lost.
// (Core rewrote the hold's part for v2.10.351, the hold removed.)
// One fight in the file (the fight screen leaves state behind).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('Rime in the fight: the landing, the Chill that holds, the melt',
      (
    tester,
  ) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    // Rime alone: the starters (live since v2.10.352) would fill a pour
    // 1 or 2 short of the top (Brimming Hand).
    drawerStartersOverride = false;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
      drawerStartersOverride = null;
    });
    final max = await enterDrawerFight(tester, faceValue: 2);
    expect(max, 5, reason: 'a starting mage: a pool of 5');
    bool chill1() => find.text('1/3').evaluate().isNotEmpty;
    bool pool(int n) => meterReads(n, max);

    Future<void> roll() async {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
    }

    Future<void> reroll() async {
      final f = find.textContaining('Reroll');
      await pumpUntil(tester, () => f.evaluate().isNotEmpty);
      await tester.tap(f.first);
      await settle(tester);
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
    }

    Future<void> confirm() async {
      await tapWhenEnabled(tester, 'Confirm');
      await settle(tester);
      await tester.pump(const Duration(seconds: 2));
    }

    expect(chill1(), isFalse, reason: 'no Chill before the first pour');
    expect(pool(0), isTrue);

    // Round 1: the pour lands the pool on 2 = Glacier's cost: the landing.
    await roll();
    expect(pool(2), isTrue, reason: 'the pour counts as the die lands');
    expect(
      chill1(),
      isTrue,
      reason: 'a landing on an Ice spell\'s cost chills the foe',
    );
    await confirm();
    expect(chill1(), isTrue, reason: 'the Chill holds across the foe\'s turn');

    // Round 2: 4 is no Ice cost: no landing, the Chill neither grows nor melts.
    await roll();
    expect(pool(4), isTrue);
    expect(
      chill1(),
      isTrue,
      reason: 'a pour that is not a landing leaves the Chill',
    );

    // A reroll lands the same face again: 4 + 2 passes the top. No hold: it
    // pours at once, the melt clears the Chill, the excess is lost.
    await reroll();
    expect(pool(5), isTrue, reason: 'the pool at its top, the excess lost');
    expect(chill1(), isFalse, reason: 'the pour past the top melted the Chill');
    await confirm();
    expect(pool(5), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });
}
