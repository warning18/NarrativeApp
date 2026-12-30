// Rules 29's dust (strikes +10%): the number under the die and the foe's bar
// say what Confirm deals. One fight per file (the fight screen leaves state
// behind).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/weather_effects.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/any_sheet.dart';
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
    // The die's face says its plain number; the strike, a tenth more.
    const plain = 60;
    final struck = WeatherEffects.towerPair(WeatherKind.dust).strike(plain);
    expect(struck, 66);
    expect(texts, contains('Strike $struck'));
    // The foe's bar: its health now, then what the strike leaves it.
    final bar = [
      for (final t in texts)
        if (RegExp(r'^\d{4}$').hasMatch(t)) int.parse(t)
    ];
    expect(bar, hasLength(2), reason: '$texts');
    expect(bar[0] - bar[1], struck);
    await tapWhenEnabled(tester, 'Confirm');
    await pumpUntil(tester, () => shows('Roll Dice'));
    await settle(tester);
    expect(find.text('${bar[1]}/${bar[0]}'), findsOneWidget);
    // The log, from the hero's sheet, says what the dust made of it.
    await pumpUntil(tester, () => shows('Your turn'));
    await settle(tester);
    // 562: the whole sheet is the plate's long press (a tap shows the
    // effects in play).
    await tester.longPress(find
        .byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('party_slot_'))
        .first);
    final log = find.descendant(
        of: anySheet,
        matching:
            find.textContaining(trFor(AppLanguage.en, 'battle_log_title')));
    await pumpUntil(tester, () => log.evaluate().isNotEmpty);
    await tester.ensureVisible(log);
    await settle(tester);
    await tester.tap(log);
    final line = find.textContaining('(Dusty air: $struck)');
    await pumpUntil(tester, () => line.evaluate().isNotEmpty);
    expect(line, findsOneWidget);
  });
}
