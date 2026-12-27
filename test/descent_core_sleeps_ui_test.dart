// The Green Descent's option A (v2.10.470): an Inker whose Edge sleeps sees
// one line in the core bar's place, and no Edge bar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';

import 'carver_harness.dart';

void main() {
  testWidgets('an Inker in a gated descent: the line, not the Edge bar', (
    tester,
  ) async {
    await enterCarverFight(
      tester,
      professionId: 'rogue',
      size: const Size(412, 860),
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
        tower: true,
        towerCarver: false,
        towerCoreSleeps: true,
      ),
    );
    expect(find.byKey(const Key('fight_core_sleeps')), findsOneWidget);
    expect(
      find.text('Your Edge has no effect in the Descent.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('edge_bar')), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });
}
