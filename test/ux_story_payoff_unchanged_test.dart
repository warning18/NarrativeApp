// Story fights stay as they were: the bar's big hit (the Carver's heavy
// blow) flares nothing and says no word (the Tower's celebration is Tower
// only). One fight per test file.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a story fight spends the bar with no flare and no word', (
    tester,
  ) async {
    carverCoreOverride = true;
    carverStoryOverride = true;
    addTearDown(() {
      carverCoreOverride = null;
      carverStoryOverride = null;
    });
    await enterCarverFight(
      tester,
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
      ),
    );
    var heavy = false;
    for (var i = 0; i < 12 && !heavy; i++) {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
      heavy = (carverFuryApi?.fury() ?? 0) >= 5;
      await tapWhenEnabled(tester, 'Confirm');
      for (var k = 0; k < 12; k++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('payoff_flare')), findsNothing);
      }
      await tester.pump(const Duration(seconds: 3));
    }
    expect(heavy, isTrue, reason: 'the bar was full once, and spent');
    expect(find.byKey(const Key('payoff_flare')), findsNothing);
    expect(find.byKey(const Key('boss_ribbon')), findsNothing);
  });
}
