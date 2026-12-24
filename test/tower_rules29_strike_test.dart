// Rules 29's dust (strikes +10%): the number under the die and the foe's bar
// say what Confirm deals. One fight per file (the fight screen leaves state
// behind).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/weather_effects.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('under dust the preview is what the strike deals',
      (tester) async {
    await enterCarverFight(tester,
        faces: const [
          {'faceName': 'Slash', 'type': 'Attack', 'value': 58},
        ],
        modifiers: const EncounterModifiers(
            conditionTold: true,
            forcedGoal: FightGoal.slay,
            sky: WeatherKind.dust,
            towerSkyPairs: true,
            tower: true));
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    final texts = [
      for (final w in tester.widgetList<Text>(find.byType(Text))) w.data ?? ''
    ];
    final bar = texts.firstWhere(
        (t) => RegExp(r'\d+ [→»] \d+ / \d+').hasMatch(t),
        orElse: () => fail('no preview in $texts'));
    final nums = [
      for (final m in RegExp(r'\d+').allMatches(bar)) int.parse(m.group(0)!)
    ];
    // The die's face says its plain number; the strike, a tenth more.
    const plain = 60;
    expect(nums[0] - nums[1],
        WeatherEffects.towerPair(WeatherKind.dust).strike(plain));
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    expect(find.textContaining('(Dusty air: ${nums[0] - nums[1]})'),
        findsOneWidget);
    expect(find.textContaining('${nums[1]} / ${nums[2]}'), findsWidgets);
  });
}
