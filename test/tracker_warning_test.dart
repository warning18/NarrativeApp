// The Tracker's warning (tracker_core.dart's nextScatters): at the top of
// the Aim, when the Trail's next face strikes, a reroll would scatter the
// Aim. With a one-face Slash die the next face always strikes.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/tracker_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('at 5 Aim the bar warns that the next face strikes', (
    tester,
  ) async {
    trackerCoreOverride = true;
    addTearDown(() => trackerCoreOverride = null);
    await enterCarverFight(tester, professionId: 'ranger');
    final api = trackerAimApi!;
    // Round one: three landings, 3 Aim; no warning below the top.
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.nextScatters(), isFalse);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (1)');
    await pumpUntil(tester, () => !shows('Reroll (1)'));
    await settle(tester);
    // The last roll waits for Confirm in the Tower (#1842).
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(api.aim(), 3);
    // Round two: two more, the top.
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.aim(), trackerAimTop);
    expect(
      api.nextScatters(),
      isTrue,
      reason: 'the next face (a Slash) strikes: a reroll scatters',
    );
    await tester.pump(const Duration(seconds: 3));
  });
}
