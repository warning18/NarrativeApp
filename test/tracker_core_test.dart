// The Tracker's core (tracker_core.dart): the ranger carves 1 Aim as a
// striking face lands; at the top the next strike is a Called Shot; past it
// the Aim scatters. Live since v2.10.375 (the user's go), after UX-2's Aim bar; Tower only.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/tracker_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('Aim tops out at 5; past it the Aim scatters', () {
      expect(trackerAimTop, 5);
      expect(trackerCarve(0), (aim: 1, scattered: false));
      expect(trackerCarve(trackerAimTop - 1), (
        aim: trackerAimTop,
        scattered: false,
      ));
      expect(trackerCarve(trackerAimTop), (aim: 0, scattered: true));
      expect(
          trackerCarve(trackerAimTop, patience: true),
          (
            aim: trackerAimTop ~/ 2,
            scattered: true,
          ),
          reason: 'Patience keeps half, once a fight');
      expect(trackerShotReady(trackerAimTop), isTrue);
      expect(trackerShotReady(trackerAimTop - 1), isFalse);
      expect(trackerCalledShot, 1.5);
    });

    test('only the ranger, only in the Tower, only when on', () {
      expect(trackerCoreLive, isTrue, reason: "the user's go");
      expect(trackerCoreFor('ranger'), isTrue);
      trackerCoreOverride = false;
      addTearDown(() => trackerCoreOverride = null);
      expect(trackerCoreFor('ranger'), isFalse);
      trackerCoreOverride = true;
      expect(trackerCoreFor('ranger', tower: false), isFalse);
      expect(trackerCoreFor('rogue'), isFalse);
    });
  });

  testWidgets('on, a Slash carves Aim as it lands and on every reroll', (
    tester,
  ) async {
    trackerCoreOverride = true;
    addTearDown(() => trackerCoreOverride = null);
    await enterCarverFight(tester, professionId: 'ranger');
    final api = trackerAimApi!;
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    expect(api.aim(), 0);
    expect(api.top, 5);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.aim(), 1, reason: 'carved as it landed');
    expect(ticks, greaterThan(0), reason: 'the Aim bar hears it');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.aim(), 2, reason: 'the face rolled away kept its notch');
    await tester.pump(const Duration(seconds: 3));
  });
}
