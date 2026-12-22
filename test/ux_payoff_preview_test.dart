// #1745: with a full Fury the die's number and the foe's preview show what
// Confirm will deal, "HEAVY 20" in the bar's word, not the plain strike's 8.
// The rules are Core's (heroPayoffPreview, fight_queries.dart); this checks the
// screen says it. One fight per file (the fight screen leaves state behind).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/profession_cores.dart' show furyMax;

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows, tapWhenEnabled;

void main() {
  testWidgets('a full Fury shows the heavy blow\'s damage on the die',
      (tester) async {
    carverCoreOverride = true;
    addTearDown(() => carverCoreOverride = null);
    await enterCarverFight(tester, faces: const [
      {'faceName': 'Slash', 'type': 'Attack', 'value': 6},
    ]);
    final api = carverFuryApi!;
    for (var round = 0; round < 6 && api.fury() < furyMax; round++) {
      await tapWhenEnabled(tester, 'Roll Dice');
      await pumpUntil(tester, () => shows('Confirm'));
      await settle(tester);
      await tapWhenEnabled(tester, 'Reroll (2)');
      await pumpUntil(tester, () => shows('Reroll (1)'));
      await settle(tester);
      if (api.fury() >= furyMax) break;
      await tapWhenEnabled(tester, 'Confirm');
      await pumpUntil(tester, () => shows('Roll Dice'));
      await settle(tester);
    }
    expect(api.fury(), furyMax, reason: 'the bar is full');
    // The number under the die: the bar's word and the payoff (x2.5 of 8).
    final under = find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'^HEAVY \d+').hasMatch(w.data ?? ''));
    expect(under, findsOneWidget);
    final shown = int.parse(RegExp(r'\d+')
        .firstMatch((tester.widget<Text>(under)).data!)!
        .group(0)!);
    expect(shown, greaterThan(8), reason: 'more than the plain strike');
    // The foe's bar previews the drop to the number the die says.
    final bar = find.byWidgetPredicate((w) =>
        w is Text && RegExp(r'\d+ [→»] \d+ / \d+').hasMatch(w.data ?? ''));
    expect(bar, findsOneWidget);
    final nums = RegExp(r'\d+')
        .allMatches(tester.widget<Text>(bar).data!)
        .map((m) => int.parse(m.group(0)!))
        .toList();
    expect(nums[0] - nums[1], shown, reason: 'the plate and the die agree');
  });
}
