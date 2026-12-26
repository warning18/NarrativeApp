// Opens a calling's Tower practice fight on the new fight page and plays it
// with its own buttons, the coach left where it stands (the practice_*_test
// files; one fight per file: the fight screen leaves state behind).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import '../skill_fight_harness.dart' show pumpUntil, settle;
import 'fonts.dart';
import 'pump.dart';

/// The coach's step on screen (its text key), or null.
String? practiceStepOnScreen() {
  for (final e in find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith('practice_step_');
  }).evaluate()) {
    return (e.widget.key! as ValueKey<String>)
        .value
        .substring('practice_step_'.length);
  }
  return null;
}

/// Opens [calling]'s practice and waits for its coach's first words. The
/// fight's dice, dodges and critical blows come from a fixed seed.
Future<void> openPractice(WidgetTester tester, String calling) async {
  await tester.runAsync(loadAppFonts);
  SharedPreferences.setMockInitialValues(
      {'combat_dice_speed': 'quad', 'app_language': 'en'});
  practiceOfferOverride = true;
  addTearDown(() => practiceOfferOverride = null);
  usePhone(tester, const Size(384, 832), bars: (24, 48));
  await tester.pumpWidget(ProviderScope(overrides: [
    fightRandomProvider.overrideWithValue(() => Random(7)),
  ], child: const MyApp()));
  await settle(tester);
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
            body: Consumer(
                builder: (context, ref, _) => Center(
                      child: TextButton(
                        key: const Key('host'),
                        onPressed: () => offerTowerPractice(context, ref,
                            raceId: 'human', calling: calling),
                        child: const Text('host'),
                      ),
                    )),
          )));
  await settle(tester);
  await tester.tap(find.byKey(const Key('host')));
  await settle(tester);
  final yes = find.byKey(const Key('practice_offer_yes'));
  await pumpUntil(tester, () => yes.evaluate().isNotEmpty);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.tapAt(tester.getRect(yes).center);
  final enter = find.byKey(const Key('fight_enter_battle'));
  await pumpUntil(tester, () => enter.evaluate().isNotEmpty);
  await tester.tap(enter.first, warnIfMissed: false);
  await settle(tester);
  await pumpUntil(tester, () => practiceStepOnScreen() != null);
}

/// Whether the practice's fight is still on the screen.
bool practiceIsOpen() => find.byType(FightHeroPlate).evaluate().isNotEmpty;

/// Presses one of the fight's own buttons, whatever the coach lays over
/// them: Roll, else Confirm ([rerolls] first when asked). Whether it was
/// Confirm, which plays the round.
Future<bool> practicePress(WidgetTester tester, {bool rerolls = false}) async {
  String w(String k) => trFor(AppLanguage.en, k);
  final order = [
    find.text(w('roll_dice_button')),
    if (rerolls) find.textContaining('${w('reroll_button')} ('),
    find.text(w('confirm_roll_button')),
  ];
  var confirmed = false;
  for (final words in order) {
    final button = find.ancestor(
        of: words,
        matching: find.byWidgetPredicate((b) => b is ButtonStyleButton));
    if (button.evaluate().isEmpty) continue;
    final onPressed = tester.widget<ButtonStyleButton>(button.first).onPressed;
    if (onPressed == null) continue;
    onPressed();
    confirmed = words == order.last;
    break;
  }
  await tester.pump(const Duration(seconds: 2));
  await settle(tester);
  return confirmed;
}
