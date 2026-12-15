// The Drawer's core off: the mage's mana comes at confirm, as before it.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';

import 'drawer_core_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('off, the mana comes at confirm as today', (tester) async {
    drawerCoreOverride = false;
    addTearDown(() => drawerCoreOverride = null);
    final max = await enterDrawerFight(tester);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(meterReads(0, max), isTrue);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(meterReads(0, max), isTrue);
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    expect(meterReads(2, max), isTrue);
    await tester.pump(const Duration(seconds: 3));
  });
}
