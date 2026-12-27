// A story fight with a calling, for the story_calling_*_test files.
// The user's call (v2.10.375): "update tower only for now, keep it if
// already in story". The reworked callings (the warrior's Carver, the
// rogue's Inker, the cleric's Kindler, the ranger's Tracker) play only in
// the Tower; a story fight keeps today's warrior, rogue, cleric and ranger,
// and the mage keeps the Drawer it already has in story.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/kindler_core.dart';
import 'package:narrative_data_app/combat/tracker_core.dart';

import '../carver_harness.dart';
import '../skill_fight_harness.dart'
    show pumpUntil, settle, shows, tapWhenEnabled;

const _story = EncounterModifiers(
  forcedCondition: BattlefieldCondition.highGround,
  forcedGoal: FightGoal.slay,
);

/// No reworked calling's state is built for a story fight, and no core bar
/// shows, through a roll and a confirm.
Future<void> storyFightUnchanged(WidgetTester tester, String calling) async {
  await enterCarverFight(tester, professionId: calling, modifiers: _story);
  void none(String when) {
    expect(carverFuryApi, isNull, reason: '$calling, $when: no Fury');
    expect(inkerEdgeApi, isNull, reason: '$calling, $when: no Edge');
    expect(kindlerFireApi, isNull, reason: '$calling, $when: no fire');
    expect(trackerAimApi, isNull, reason: '$calling, $when: no Aim');
    expect(
      find.byKey(const Key('core_bar_meter')),
      findsNothing,
      reason: '$calling, $when: no core bar',
    );
  }

  none('before the roll');
  await tapWhenEnabled(tester, 'Roll Dice');
  await pumpUntil(tester, () => shows('Confirm'));
  await settle(tester);
  none('as the die lands');
  await tapWhenEnabled(tester, 'Confirm');
  await pumpUntil(tester, () => shows('Roll Dice'));
  await settle(tester);
  none('after the round');
  await tester.pump(const Duration(seconds: 3));
}
