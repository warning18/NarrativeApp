// The callings' starters unlock by Tower floor: on floor 1 the rogue's first
// is ready and the next two show the floor that opens them (F5, F10); the
// (i) opens the sheet that names all three.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/inker_core.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show settle;
import 'support/fight_page_driver.dart';

void main() {
  testWidgets('rogue starters: ready, F5, F10; the sheet names them', (
    tester,
  ) async {
    inkerCoreOverride = true;
    addTearDown(() => inkerCoreOverride = null);
    await enterCarverFight(
      tester,
      professionId: 'rogue',
      size: const Size(360, 860),
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
        tower: true,
        towerFloor: 1,
      ),
    );
    // The Tower's own page has the (i) alone; today's draws the three.
    if (FightPageDriver.of(tester) is SceneFightPage) {
      await tester.tap(find.byKey(const Key('simple_core_info')));
    } else {
      expect(find.byKey(const Key('starter_quick_ready')), findsOneWidget);
      expect(find.byKey(const Key('starter_twist_locked')), findsOneWidget);
      expect(find.byKey(const Key('starter_lowblow_locked')), findsOneWidget);
      expect(find.text('F5'), findsOneWidget);
      expect(find.text('F10'), findsOneWidget);
      final r = tester.getRect(find.byKey(const Key('core_starter_glyphs')));
      expect(r.right, lessThanOrEqualTo(360));
      await tester.tap(find.byKey(const Key('core_starter_glyphs')));
    }
    await settle(tester);
    expect(find.byKey(const Key('core_starters_sheet')), findsOneWidget);
    expect(find.text('Quick Hands · ready'), findsOneWidget);
    expect(find.text('Low Blow · opens on floor 10'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
