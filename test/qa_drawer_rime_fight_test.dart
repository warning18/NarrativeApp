// QA play-check of Rime in the fight (v2.10.350, the Drawer core and Rime on
// by their test switches): the real fight screen, a mage with a one-face Mana
// die (value 2, Wisdom 1: a pool of 5, empty at the start), a foe that can
// freeze. The user's picks, trigger (a) one foe and the hold of a pour:
//  - a pour that lands the pool exactly on an Ice spell's cost chills the foe
//    (pool 2 = Glacier's cost: Chill 1/3 on the foe's plate);
//  - the Chill holds across the foe's turn (the live rule takes 1) and a pour
//    that is not a landing leaves it;
//  - a pour that would pass the top auto-holds on its die (the pool stays,
//    the drop hangs on the die) and melts nothing: the melt happens only when
//    the held drop is released past the top, by Confirm, a reroll or the
//    hold's release (the hook UX-2's long-press plugs into);
//  - after the melt the foe's Chill is gone; a release by Confirm leaves the
//    pool at its top.
// One fight in the file (the fight screen leaves state behind).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('Rime in the fight: the landing, the hold, the melt',
      (tester) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
    });
    final max = await enterDrawerFight(tester, faceValue: 2);
    expect(max, 5, reason: 'a starting mage: a pool of 5');
    final api = drawerHoldApi!;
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
    expect(chill1(), isTrue,
        reason: 'a landing on an Ice spell\'s cost chills the foe');
    await confirm();
    expect(chill1(), isTrue, reason: 'the Chill holds across the foe\'s turn');
    expect(api.heldOf('player'), 0);

    // Round 2: 4 is no Ice cost: no landing, the Chill neither grows nor melts.
    await roll();
    expect(pool(4), isTrue);
    expect(chill1(), isTrue,
        reason: 'a pour that is not a landing leaves the Chill');

    // A reroll lands the same face again: 4 + 2 would pass the top, so the
    // pour auto-holds on its die. Nothing melts while it hangs there.
    await reroll();
    expect(api.heldOf('player'), 2, reason: 'a pour past the top auto-holds');
    expect(pool(4), isTrue, reason: 'the pool stays where it was');
    expect(chill1(), isTrue, reason: 'the melt waits for the release');
    expect(api.canHold('player'), isFalse, reason: 'already held');
    expect(api.previewRelease('player'), (pool: 5, overflow: 1));

    // Released by Confirm: the pour passes the top, the melt clears the
    // Chill, the pool is at its top and the excess lost.
    await confirm();
    expect(api.heldOf('player'), 0, reason: 'Confirm releases the held drop');
    expect(chill1(), isFalse, reason: 'the pour past the top melted the Chill');
    expect(pool(5), isTrue);

    // Round 3: the pool is at its top, the next face holds at once; released
    // by the hold hook (the long-press UX-2 plugs in): off the die, pool
    // unchanged.
    await roll();
    expect(api.heldOf('player'), 2);
    expect(pool(5), isTrue);
    api.release('player');
    await settle(tester);
    expect(api.heldOf('player'), 0, reason: 'the release lets the drop go');
    expect(pool(5), isTrue);
    await confirm();

    // Round 4: released by a reroll: the held drop goes, the die lands again
    // past the top and holds again; Confirm lets that one go.
    await roll();
    expect(api.heldOf('player'), 2);
    await reroll();
    expect(api.heldOf('player'), 2,
        reason: 'the reroll released it and the new face holds');
    expect(pool(5), isTrue);
    await confirm();
    expect(api.heldOf('player'), 0);
    expect(pool(5), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });
}
