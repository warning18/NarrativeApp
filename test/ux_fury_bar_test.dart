// The Carver's Fury bar (widgets/fury_meter.dart) in the fight, off with the
// Carver: it replaces the mana row, shows the arts in the kit as chips (an
// (i) on each), and a tap uses an art, paid in Fury.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('the Fury bar replaces the mana row; a chip uses its art', (
    tester,
  ) async {
    carverCoreOverride = true;
    carverBastionOverride = true;
    addTearDown(() {
      carverCoreOverride = null;
      carverBastionOverride = null;
    });
    await enterCarverFight(
      tester,
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
        tower: true,
        armourMeter: true,
        towerFloor: 5,
      ),
    );
    expect(find.byKey(const Key('fury_meter')), findsOneWidget);
    expect(
      find.textContaining('No spells known'),
      findsNothing,
      reason: 'a Carver has no mana row',
    );
    expect(find.byKey(const Key('fury_chip_brace')), findsOneWidget);
    expect(find.byKey(const Key('fury_chip_shoulderIn')), findsOneWidget);
    expect(
      find.byKey(const Key('fury_chip_ram')),
      findsNothing,
      reason: 'Ram comes on floor 16',
    );
    expect(find.byKey(const Key('fury_info_brace')), findsOneWidget);

    // Two notches (a roll and a reroll), and Brace can be paid.
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Reroll (2)');
    await pumpUntil(tester, () => shows('Reroll (1)'));
    await settle(tester);
    final api = carverFuryApi!;
    expect(api.fury(), 2);

    // The (i) opens the sheet.
    await tester.tap(find.byKey(const Key('fury_info_brace')));
    await settle(tester);
    expect(find.byKey(const Key('fury_chip_sheet')), findsOneWidget);
    await tester.tapAt(const Offset(300, 100));
    await settle(tester);

    // A tap uses the art: 2 Fury paid.
    await tester.tap(find.byKey(const Key('fury_chip_brace')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(api.fury(), 0);
    await tester.pump(const Duration(seconds: 3));
  });
}
