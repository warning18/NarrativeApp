// The Carver's core (carver_core.dart): the warrior carves 1 Fury as a
// striking face lands, a face rolled away keeps its notch, and the confirm
// adds none for the hit; at the top a notch is the round's overflow. Off,
// nothing changes (carverCoreLive is false until the sweeps say so).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/profession_cores.dart' show furyMax;

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  group('the rules', () {
    test('a striking face carves; a guard, a heal or a ward does not', () {
      expect(carverFaceStrikes('Attack', null), isTrue);
      expect(carverFaceStrikes('Defend', null), isFalse);
      expect(carverFaceStrikes('Mana', null), isFalse);
      expect(
        carverFaceStrikes('Skill', {'damageMultiplier': 1.0, 'healAmount': 0}),
        isTrue,
        reason: 'Shield Bash strikes',
      );
      expect(
        carverFaceStrikes('Skill', {'damageMultiplier': 1.0, 'healAmount': 3}),
        isFalse,
        reason: 'Iron Stance heals',
      );
      expect(
        carverFaceStrikes('Skill', {'damageMultiplier': 0.0, 'blockAmount': 2}),
        isFalse,
        reason: 'Thornwall blocks',
      );
    });

    test('a notch at the top is overflow, and Fury never passes it', () {
      expect(carverCarve(0), (fury: 1, overflow: 0));
      expect(carverCarve(furyMax - 1), (fury: furyMax, overflow: 0));
      expect(carverCarve(furyMax), (fury: furyMax, overflow: 1));
    });

    test('only the warrior carves, and only when on', () {
      expect(carverCoreLive, isTrue, reason: 'live (the user\'s go)');
      expect(carverCoreFor('warrior'), isTrue);
      expect(carverCoreFor('mage'), isFalse);
      expect(
        carverCoreFor('warrior', tower: false),
        isFalse,
        reason: 'story fights wait for their own tune',
      );
      carverStoryOverride = true;
      addTearDown(() => carverStoryOverride = null);
      expect(carverCoreFor('warrior', tower: false), isTrue);
      carverCoreOverride = false;
      addTearDown(() => carverCoreOverride = null);
      expect(carverCoreFor('warrior'), isFalse);
    });

    test('the levers the sweeps set', () {
      expect(
        carverStopFury,
        isFalse,
        reason: 'a blow stopped whole feeds no Fury (lever 1)',
      );
      expect(
        carverThroughOnce,
        isTrue,
        reason: 'blows through feed Fury once a foes\' turn',
      );
    });
  });

  testWidgets('on, a Slash carves as it lands and on every reroll', (
    tester,
  ) async {
    carverCoreOverride = true;
    addTearDown(() => carverCoreOverride = null);
    await enterCarverFight(tester);
    final api = carverFuryApi!;
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    expect(api.fury(), 0);
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    expect(api.fury(), 1, reason: 'carved as it landed');
    expect(ticks, greaterThan(0), reason: 'the Fury bar hears the carve');
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    expect(api.fury(), 2, reason: 'the face rolled away kept its notch');
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    // The confirm adds no notch for the hit; the foes' turn adds at most one
    // (blows through feed Fury once a turn).
    expect(api.fury(), inInclusiveRange(2, 3));
    await tester.pump(const Duration(seconds: 3));
  });
}
