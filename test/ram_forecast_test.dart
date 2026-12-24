// The armour forecast with Bastion's Ram paid (UX-3's floor-20 stills):
// Ram halves the meter at the strike, before the foes' blow, so the
// forecast under the health bar starts from the halved meter. Display only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'carver_harness.dart';
import 'support/todays_fight_page.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  pinTodaysFightPage();
  testWidgets('Ram paid: the forecast is what the blow really takes',
      (tester) async {
    carverCoreOverride = true;
    carverBastionOverride = true;
    addTearDown(() {
      carverCoreOverride = null;
      carverBastionOverride = null;
    });
    await enterCarverFight(tester,
        modifiers: const EncounterModifiers(
            forcedCondition: BattlefieldCondition.highGround,
            forcedGoal: FightGoal.slay,
            tower: true,
            armourMeter: true,
            towerFloor: 20,
            foeDiceRead: 99),
        items: const [
          'shield_t10'
        ],
        foe: const {
          'damage': 8
        },
        faces: const [
          {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
          {'faceName': 'Slash', 'type': 'Attack', 'value': 1},
          {'faceName': 'Guard', 'type': 'Defend', 'value': 6},
        ]);
    final api = carverFuryApi!;
    // The hero's health line: "400 / 400", or "400 → 392 / 400" with the
    // read blow's forecast.
    (int, int) health() {
      final line = find
          .textContaining(RegExp(r'\d+ ?/ ?400'), findRichText: true)
          .evaluate()
          .map((e) => e.widget is RichText
              ? (e.widget as RichText).text.toPlainText()
              : (e.widget as Text).data ?? '')
          .first;
      final n = RegExp(r'\d+').allMatches(line).map((m) => int.parse(m[0]!));
      final now = n.first;
      return (now, line.contains('→') ? n.elementAt(1) : now);
    }

    var checked = false;
    for (var round = 1; round <= 20 && !checked; round++) {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
      if (shows('Reroll (2)')) {
        await tapWhenEnabled(tester, 'Reroll (2)');
        await pumpUntil(tester, () => shows('Reroll (1)'));
        await settle(tester);
      }
      final ram = api.canUseArt('ram');
      final (before, unpaid) = health();
      if (ram) {
        api.useArt('ram');
        await tester.pump();
        await settle(tester);
      }
      final (_, forecast) = health();
      await tapWhenEnabled(tester, 'Confirm');
      await pumpUntil(tester, () => shows('Roll Dice'));
      for (var k = 0; k < 6; k++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await settle(tester);
      final (after, _) = health();
      final lost = before - after;
      // Wait for a Ram round with armour in the meter to halve (more gets
      // through once paid) whose blow lands (a dodge takes nothing).
      if (!ram || forecast == unpaid || lost == 0) continue;
      expect(before - forecast, lost,
          reason: 'the forecast is what the blow really takes');
      checked = true;
    }
    expect(checked, isTrue, reason: 'a Ram round whose blow lands');
  });
}
