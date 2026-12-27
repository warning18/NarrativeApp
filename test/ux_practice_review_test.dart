// The practice fight, reviewed (the UX review of 26 December): a step names a
// button that is on screen (a round the player moved on shows the Roll step
// again), the last step has no counter, and before the fight the way out
// stands above the Enter button, never on the page's own tags.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import 'skill_fight_harness.dart' show pumpUntil, settle;
import 'support/fonts.dart';
import 'support/pump.dart';

String? _step() {
  for (final e in find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith('practice_step_');
  }).evaluate()) {
    return (e.widget.key! as ValueKey<String>).value.substring(
      'practice_step_'.length,
    );
  }
  return null;
}

String _w(String k) => trFor(AppLanguage.fr, k);

void main() {
  testWidgets(
    'practice: Confirm where Reroll was asked, the lesson shows Roll',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({
        'combat_dice_speed': 'quad',
        'app_language': 'fr',
      });
      practiceOfferOverride = true;
      addTearDown(() => practiceOfferOverride = null);
      usePhone(tester, const Size(384, 832), bars: (24, 48));
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await settle(tester);
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                  key: const Key('host'),
                  onPressed: () => offerTowerPractice(
                    context,
                    ref,
                    raceId: 'human',
                    calling: 'warrior',
                  ),
                  child: const Text('host'),
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('host')));
      await settle(tester);
      final yes = find.byKey(const Key('practice_offer_yes'));
      await pumpUntil(tester, () => yes.evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tapAt(tester.getRect(yes).center);
      // The practice opens on the fight itself, as the real fights do: no
      // pre-battle page, no Enter button.
      await settle(tester);
      expect(find.byKey(const Key('fight_enter_battle')), findsNothing);
      await pumpUntil(tester, () => _step() != null);

      Finder button(String key) => find.text(_w(key));
      Future<void> next() async {
        await tester.tap(
          find.byKey(const Key('practice_next')).first,
          warnIfMissed: false,
        );
        await settle(tester);
      }

      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 60 && !done(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(done(), isTrue, reason: 'step ${_step()}');
      }

      expect(_step(), 'practice_intro');
      await next();
      await until(() => _step() == 'practice_new_roll');
      await tester.tap(button('roll_dice_button').first, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      await until(() => _step() == 'practice_new_face');
      await next();
      await until(() => _step() == 'practice_new_reroll');
      // Confirm instead of Reroll.
      await until(() => button('confirm_roll_button').evaluate().isNotEmpty);
      await tester.tap(
        button('confirm_roll_button').first,
        warnIfMissed: false,
      );
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      // Whatever step shows next, the button it asks for is on screen.
      final asked = <String>[];
      for (var i = 0; i < 14; i++) {
        // The foes' turn plays first: neither Roll nor Confirm is live then.
        for (
          var w = 0;
          w < 80 &&
              button('roll_dice_button').evaluate().isEmpty &&
              button('confirm_roll_button').evaluate().isEmpty;
          w++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(milliseconds: 600));
        final key = _step();
        if (key == null) continue;
        if (asked.isEmpty || asked.last != key) asked.add(key);
        final roll = button('roll_dice_button').evaluate().isNotEmpty;
        switch (key) {
          case 'practice_new_confirm':
          case 'practice_new_reroll':
          case 'practice_warrior_full':
          case 'practice_warrior_strike':
            // The die lands first, then Confirm is there.
            await until(
              () => button('confirm_roll_button').evaluate().isNotEmpty,
            );
            expect(find.byKey(const Key('practice_next')), findsNothing);
            i = 99;
          case 'practice_new_roll':
            expect(roll, isTrue, reason: 'Roll is named, Roll is there');
            await tester.tap(
              button('roll_dice_button').first,
              warnIfMissed: false,
            );
            await tester.pump(const Duration(seconds: 2));
            await settle(tester);
          case 'practice_close_page':
            i = 99;
          default:
            if (find.byKey(const Key('practice_next')).evaluate().isNotEmpty) {
              await next();
            }
        }
      }
      expect(
        asked,
        contains('practice_new_roll'),
        reason: 'a new round asks to roll first: $asked',
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
