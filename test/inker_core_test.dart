// The Inker's core (inker_core.dart): the rogue carves 1 Edge as a striking
// face lands, a face rolled away keeps its notch; at the top the next strike
// is an Edge strike. Live since v2.10.375 (the user's go), after UX-2's Edge bar; Tower only.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/inker_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('Edge tops out at 5, and 5 is an Edge strike', () {
      expect(inkerEdgeTop, 5);
      expect(inkerCarve(0), 1);
      expect(inkerCarve(inkerEdgeTop - 1), inkerEdgeTop);
      expect(inkerCarve(inkerEdgeTop), inkerEdgeTop, reason: 'a notch lost');
      expect(inkerEdgeReady(inkerEdgeTop - 1), isFalse);
      expect(inkerEdgeReady(inkerEdgeTop), isTrue);
    });

    test('only the rogue, only in the Tower, only when on', () {
      expect(inkerCoreLive, isTrue, reason: "the user's go");
      expect(inkerCoreFor('rogue'), isTrue);
      inkerCoreOverride = false;
      addTearDown(() => inkerCoreOverride = null);
      expect(inkerCoreFor('rogue'), isFalse);
      inkerCoreOverride = true;
      expect(inkerCoreFor('rogue', tower: false), isFalse);
      expect(inkerCoreFor('warrior'), isFalse);
    });

    test('the starters, and their sweep ablation', () {
      expect(inkerStarter('quick'), isTrue);
      expect(inkerStarter('lowblow'), isTrue);
      expect(inkerStarter('twist'), isTrue);
      expect(inkerLowBlowPercent, 10);
      inkerStartersOnly = {'twist'};
      addTearDown(() => inkerStartersOnly = null);
      expect(inkerStarter('quick'), isFalse);
    });
  });

  testWidgets('on, a Slash carves Edge as it lands and on every reroll', (
    tester,
  ) async {
    inkerCoreOverride = true;
    addTearDown(() => inkerCoreOverride = null);
    await enterCarverFight(tester, professionId: 'rogue');
    final api = inkerEdgeApi!;
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    expect(api.edge(), 0);
    expect(api.top, 5);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.edge(), 1, reason: 'carved as it landed');
    expect(ticks, greaterThan(0), reason: 'the Edge bar hears the carve');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.edge(), 2, reason: 'the face rolled away kept its notch');
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    expect(api.edge(), 2, reason: 'Edge is kept from round to round');
    await tester.pump(const Duration(seconds: 3));
  });
}
