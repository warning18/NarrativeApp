// A face that carves Edge pops "+1 EDGE" over the hero (widgets/core_pop.dart);
// a fall pops nothing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/inker_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows;
import 'support/fight_page_driver.dart';

void main() {
  testWidgets('an Edge notch pops +1 EDGE over the hero', (tester) async {
    inkerCoreOverride = true;
    addTearDown(() => inkerCoreOverride = null);
    await enterCarverFight(
      tester,
      professionId: 'rogue',
      size: const Size(412, 860),
    );
    expect(find.byKey(const Key('core_pop')), findsNothing);
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    await FightPageDriver.of(tester).roll();
    var seen = false;
    for (var i = 0; i < 200 && !seen; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      seen = find.text('+1 EDGE').evaluate().isNotEmpty;
    }
    expect(seen, isTrue, reason: 'the pop shows as the face lands');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(
      find.byKey(const Key('core_pop')),
      findsNothing,
      reason: 'it fades out and removes itself',
    );
  });
}
