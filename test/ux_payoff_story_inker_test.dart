// #1745: a story Inker's preview is the plain strike, not the Flurry's two
// hits (the payoff preview is the Tower's and the Descent's).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

int _drop(WidgetTester tester) {
  final bar = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'\d+ [→»] \d+ / \d+').hasMatch(w.data ?? ''));
  final nums = RegExp(r'\d+')
      .allMatches(tester.widget<Text>(bar.first).data!)
      .map((m) => int.parse(m.group(0)!))
      .toList();
  return nums[0] - nums[1];
}

void main() {
  testWidgets('a story rogue previews the plain strike', (tester) async {
    await enterCarverFight(tester,
        professionId: 'rogue',
        faces: const [
          {'faceName': 'Slash', 'type': 'Attack', 'value': 6},
        ],
        modifiers: const EncounterModifiers(
            forcedCondition: BattlefieldCondition.highGround,
            forcedGoal: FightGoal.slay));
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    // ignore: avoid_print
    print('STORY ROGUE DROP ${_drop(tester)}');
    expect(_drop(tester), lessThanOrEqualTo(8),
        reason: 'one hit, not the Flurry');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
