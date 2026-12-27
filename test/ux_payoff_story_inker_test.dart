// #1745: a story rogue's preview is what the Flurry's two hits deal, as in
// the Tower (since 2.10.471; the plain strike's 8 before, for 9 dealt: two
// hits at 55 % of it, flurryDamage).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

int _drop(WidgetTester tester) {
  final bar = find.byWidgetPredicate(
    (w) => w is Text && RegExp(r'\d+ [→»] \d+ / \d+').hasMatch(w.data ?? ''),
  );
  final nums = RegExp(r'\d+')
      .allMatches(tester.widget<Text>(bar.first).data!)
      .map((m) => int.parse(m.group(0)!))
      .toList();
  return nums[0] - nums[1];
}

/// The foe's health on its bar (its max is over the hero's 400).
int _health(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map(
      (t) => RegExp(r'^(\d+)(?: [→»] \d+)? / (\d+)$').firstMatch(t.data ?? ''),
    )
    .nonNulls
    .where((m) => int.parse(m.group(2)!) > 400)
    .map((m) => int.parse(m.group(1)!))
    .first;

void main() {
  testWidgets('a story rogue previews what its Flurry deals', (tester) async {
    await enterCarverFight(
      tester,
      professionId: 'rogue',
      faces: const [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 6},
      ],
      modifiers: const EncounterModifiers(
        forcedCondition: BattlefieldCondition.highGround,
        forcedGoal: FightGoal.slay,
      ),
    );
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    final shown = _drop(tester);
    final before = _health(tester);
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => _health(tester) < before);
    await settle(tester);
    expect(before - _health(tester), 9);
    expect(shown, 9, reason: 'the bar promises what lands');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
