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
import 'support/fight_page_driver.dart';

void main() {
  testWidgets('a full Fury shows the heavy blow\'s damage on the die', (
    tester,
  ) async {
    carverCoreOverride = true;
    addTearDown(() => carverCoreOverride = null);
    await enterCarverFight(
      tester,
      faces: const [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 6},
      ],
    );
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
      (w) =>
          w is Text &&
          RegExp(r'^HEAVY \d+', caseSensitive: false).hasMatch(w.data ?? ''),
    );
    expect(under, findsOneWidget);
    final shown = int.parse(
      RegExp(r'\d+').firstMatch(tester.widget<Text>(under).data!)!.group(0)!,
    );
    expect(shown, greaterThan(8), reason: 'more than the plain strike');
    // The foe's bar previews the drop to the number the die says.
    // ("23 -> 18" on a plate, "23 » 18 / 29" on a bar).
    final page = FightPageDriver.of(tester);
    final bars = page is SceneFightPage
        ? page.healthLines()
        : [
            for (final w in tester.widgetList<Text>(find.byType(Text)))
              w.data ?? '',
          ];
    final drop = [
      for (final b in bars)
        if (RegExp(r'^\D*\d+ (→|»|->) \d+').hasMatch(b)) b,
    ];
    expect(drop, isNotEmpty);
    final foes = [
      for (final b in drop)
        [for (final m in RegExp(r'\d+').allMatches(b)) int.parse(m[0]!)],
    ];
    expect(
      foes.where((n) => n[0] - n[1] == shown),
      hasLength(1),
      reason: 'the plate and the die agree: $drop, $shown',
    );
  });
}
