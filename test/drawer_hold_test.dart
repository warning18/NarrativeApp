// The hold of a pour in a Rime Drawer's fight (fight_drawer.dart): the hooks
// UX-2's long-press plugs into (drawerHoldApi) take a landed Mana die's drop
// out of the pool, show it, preview the release, and pour it back.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a landed Mana die is held, previewed and released',
      (tester) async {
    drawerCoreOverride = true;
    drawerRimeOverride = true;
    addTearDown(() {
      drawerCoreOverride = null;
      drawerRimeOverride = null;
    });
    // Wisdom 1: a pool of 5, and Mana faces of 2.
    final max = await enterDrawerFight(tester, faceValue: 2);
    final api = drawerHoldApi!;
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(meterReads(2, max), isTrue, reason: 'poured as it landed');
    expect(api.canHold('player'), isTrue);

    var changes = 0;
    void heard() => changes++;
    api.changes.addListener(heard);
    addTearDown(() => api.changes.removeListener(heard));
    api.hold('player');
    await settle(tester);
    expect(changes, 1, reason: 'the hold is heard');
    expect(api.heldOf('player'), 2);
    expect(meterReads(0, max), isTrue, reason: 'the drop hangs on the die');
    expect(api.canHold('player'), isFalse, reason: 'held once');
    expect(api.previewRelease('player'), (pool: 2, overflow: 0));

    api.release('player');
    await settle(tester);
    expect(changes, 2, reason: 'the release is heard');
    expect(api.heldOf('player'), 0);
    expect(meterReads(2, max), isTrue, reason: 'poured back');
    await tester.pump(const Duration(seconds: 3));
  });
}
