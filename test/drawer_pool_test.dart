// The Drawer's pool in a Rime fight (fight_drawer.dart): no hold (the user,
// 16 December): a landed Mana face pours at once, and the pool's listenable
// (drawerPoolApi, for UX-2's mana meter) hears it.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a Mana face pours as it lands, over the top too, and is heard', (
    tester,
  ) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
    });
    // Wisdom 1: a pool of 5, and Mana faces of 2.
    final max = await enterDrawerFight(tester, faceValue: 2);
    final api = drawerPoolApi!;
    var changes = 0;
    void heard() => changes++;
    api.changes.addListener(heard);
    addTearDown(() => api.changes.removeListener(heard));

    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(meterReads(2, max), isTrue, reason: 'poured as it landed');
    expect(changes, greaterThanOrEqualTo(1), reason: 'the pour is heard');

    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (1)');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    // 2 + 2 + 2: the third pour passes the top and is not held back.
    expect(meterReads(max, max), isTrue, reason: 'no hold: over the top');
    await tester.pump(const Duration(seconds: 3));
  });
}
