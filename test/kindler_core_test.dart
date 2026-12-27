// The Kindler's core (kindler_core.dart): the cleric kindles the Watchfire
// as a kindling face lands, a face rolled away keeps its fire. Off until
// UX-2's fire bar; Tower only.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/kindler_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('what kindles', () {
      expect(kindlerFaceKindles('Mana', null), isTrue);
      expect(kindlerFaceKindles('Heal', null), isTrue);
      expect(kindlerFaceKindles('Attack', null), isFalse);
      expect(kindlerFaceKindles('Defend', null), isFalse);
      expect(
        kindlerFaceKindles('Skill', {'manaGain': 2}),
        isTrue,
        reason: 'the Prayer',
      );
      expect(kindlerFaceKindles('Skill', {'healAmount': 3}), isTrue);
      expect(
        kindlerFaceKindles('Skill', {'damageMultiplier': 1.2}),
        isFalse,
        reason: 'Holy Light strikes',
      );
    });

    test(
      'the fire never passes the Watchfire\'s cap; the coals keep a quarter',
      () {
        expect(kindlerFireAfter(0, kindlerKindle, 40), 1);
        expect(kindlerFireAfter(20, 1, 40), 20, reason: 'cap: half of 40');
        expect(kindlerCoalsLeft(9), 2);
        expect(kindlerHealBurnShare, 1.0);
      },
    );

    test('only the cleric, only in the Tower, only when on', () {
      expect(kindlerCoreLive, isTrue, reason: "the user's go");
      expect(kindlerCoreFor('cleric'), isTrue);
      kindlerCoreOverride = false;
      addTearDown(() => kindlerCoreOverride = null);
      expect(kindlerCoreFor('cleric'), isFalse);
      kindlerCoreOverride = true;
      expect(kindlerCoreFor('cleric', tower: false), isFalse);
      expect(kindlerCoreFor('mage'), isFalse);
    });
  });

  testWidgets('on, a Mana face kindles as it lands and on every reroll', (
    tester,
  ) async {
    kindlerCoreOverride = true;
    addTearDown(() => kindlerCoreOverride = null);
    await enterCarverFight(
      tester,
      professionId: 'cleric',
      faces: const [
        {'faceName': 'Focus', 'type': 'Mana', 'value': 1},
      ],
    );
    final api = kindlerFireApi!;
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    expect(api.fire(), 0);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.fire(), kindlerKindle, reason: 'kindled as it landed');
    expect(ticks, greaterThan(0), reason: 'the fire bar hears it');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(
      api.fire(),
      2 * kindlerKindle,
      reason: 'the face rolled away kept its fire',
    );
    expect(api.cap(), greaterThan(0));
    await tester.pump(const Duration(seconds: 3));
  });
}
