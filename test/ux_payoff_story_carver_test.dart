// #1745: the payoff's word ("HEAVY 20") is the Tower's (and the Descent's,
// both TowerFloor.modifiersFor). A story fight with a full Fury shows the
// number alone (what the blow deals, since 2.10.471).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a story fight with a full Fury shows no payoff word', (
    tester,
  ) async {
    await enterCarverFight(
      tester,
      faces: const [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 6},
      ],
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
      ),
    );
    // The story warrior's Fury fills as in the Tower; play rounds and never
    // see the payoff word, with the bar full or not.
    final heavy = find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').contains('HEAVY'),
    );
    var rounds = 0;
    for (; rounds < 8 && shows('Roll Dice'); rounds++) {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
      expect(heavy, findsNothing, reason: 'round $rounds');
      await tapWhenEnabled(tester, 'Confirm');
      await pumpUntil(tester, () => shows('Roll Dice') || !shows('Confirm'));
      await settle(tester);
    }
    expect(rounds, greaterThan(2), reason: 'enough rounds were played');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
