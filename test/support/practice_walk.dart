// Plays a calling's Tower practice fight through to its end, as a player
// would, for the practice_fight_*_test files (one fight per file: the fight
// screen leaves state behind). Each bubble that waits for an action must move
// on by itself once the action is done (no Next tapped for it); the fixed
// first rolls must bring the meter to its top in time; End practice comes
// back to the page it was opened from, and nothing of the Tower is saved.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import '../skill_fight_harness.dart' show pumpUntil, settle, shows;
import 'pump.dart';

/// The step on screen now (its text key), or null.
String? _stepOnScreen() {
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder, warnIfMissed: false);
  await settle(tester);
}

/// Taps the dice action that moves the fight on: Roll, else a Reroll, else
/// Confirm ([confirm] first when asked).
Future<void> _act(WidgetTester tester, {bool confirm = false}) async {
  Finder? pick() {
    final roll = find.text('Roll Dice');
    final reroll = find.textContaining('Reroll (');
    final ok = find.text('Confirm');
    final order = confirm ? [ok, roll, reroll] : [roll, reroll, ok];
    for (final f in order) {
      if (f.evaluate().isNotEmpty) return f.first;
    }
    return null;
  }

  final f = pick();
  if (f != null) await _tap(tester, f);
  // The dice land, the foe answers.
  await tester.pump(const Duration(seconds: 2));
  await settle(tester);
}

/// The phone the fight is played on (pictures use the user's).
Size practicePhone = const Size(600, 1600);

/// Called each tenth of a second while Vica walks to the next lit part
/// (pictures only).
Future<void> Function(WidgetTester tester)? practiceWaiting;

/// Called on each new bubble (pictures for the PR, zz_ shots only).
Future<void> Function(WidgetTester tester, String step)? practiceShot;

Future<void> walkPractice(WidgetTester tester, String calling) async {
  SharedPreferences.setMockInitialValues({'combat_dice_speed': 'quad'});
  practiceOfferOverride = true;
  addTearDown(() => practiceOfferOverride = null);
  usePhone(tester, practicePhone);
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
                calling: calling,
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
  // The first climb with the calling: "A practice fight first?"
  expect(find.text('Practice with Vica first?'), findsOneWidget);
  await tester.tap(find.byKey(const Key('practice_offer_yes')));
  // The practice opens on the fight itself (no pre-battle page).
  await settle(tester);
  await pumpUntil(tester, () => _stepOnScreen() != null);

  // The practice plays on the new fight page where it is on (2.10.512): its
  // own steps there.
  final steps = find.byKey(const Key('simple_strip')).evaluate().isNotEmpty
      ? practiceStepsNewPageFor(calling)
      : practiceStepsFor(calling);
  final seen = <String>[];
  for (var guard = 0; guard < 60; guard++) {
    // Vica walks to each lit part before she speaks (v2.10.404): give the
    // next bubble a moment to come.
    var key = _stepOnScreen();
    for (var wait = 0; key == null && wait < 30; wait++) {
      await tester.pump(const Duration(milliseconds: 100));
      await practiceWaiting?.call(tester);
      key = _stepOnScreen();
    }
    if (key == null) break;
    // The Roll step shows again over a step that needs a thrown die while only
    // Roll is on screen (a new round): the lesson's own steps stay as listed.
    final again = key == 'practice_new_roll' && seen.contains(key);
    if (seen.isEmpty || seen.last != key) {
      if (!again) seen.add(key);
      // A repeat is only accepted when Roll is really the only button.
      if (again) {
        expect(
          find.text(trFor(AppLanguage.en, 'roll_dice_button')),
          findsWidgets,
        );
        expect(
          find.text(trFor(AppLanguage.en, 'confirm_roll_button')),
          findsNothing,
        );
      }
      await practiceShot?.call(tester, key);
    }
    final step = steps.firstWhere((s) => s.textKey == key);
    final before = key;
    // A step that asks for a gesture shows no Next: the gesture moves the
    // lesson on (#1747, 2.10.445); Skip stays.
    if (step.until != null) {
      expect(
        find.byKey(const Key('practice_next')),
        findsNothing,
        reason: '$calling: "$key" asks for a gesture, so no Next',
      );
      expect(
        find.byKey(const Key('practice_end')),
        findsWidgets,
        reason: '$calling: "$key" can still be skipped',
      );
    }
    switch (step.until) {
      case null:
        if (key == 'practice_close') {
          await _tap(tester, find.byKey(const Key('practice_next')));
          break;
        }
        await _tap(tester, find.byKey(const Key('practice_next')));
      case PracticeUntil.spellCast:
        await _tap(tester, find.byKey(const Key('spells_button')));
        final row = find.byWidgetPredicate(
          (w) => w.key is Key && '${w.key}'.contains('spell_row_'),
        );
        expect(row, findsWidgets, reason: 'the mage knows a spell');
        await _tap(tester, row.first);
        await tester.pump(const Duration(seconds: 1));
        await settle(tester);
      case PracticeUntil.confirmed:
        await _act(tester, confirm: true);
      case PracticeUntil.held:
        // Hold the die: its sheet opens, then is closed.
        final die = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('die_tile_'),
        );
        expect(die, findsWidgets, reason: '$calling: a die to hold');
        await tester.longPress(die.first);
        await settle(tester);
        await tester.binding.handlePopRoute();
        await settle(tester);
      case PracticeUntil.rolled ||
            PracticeUntil.rerolled ||
            PracticeUntil.meterFull:
        await _act(tester);
    }
    if (step.until != null) {
      // An action step moves on by itself, at the latest a roll or two on.
      var tries = 0;
      while (_stepOnScreen() == before && tries++ < 3) {
        await _act(tester);
      }
      expect(
        _stepOnScreen(),
        isNot(before),
        reason: '$calling: "$before" waited for ${step.until} in vain',
      );
    }
  }
  expect(
      seen,
      [
        for (final s in steps) s.textKey,
      ],
      reason: '$calling: every bubble, in order');
  // End practice: back where it was opened, no climb begun or saved.
  await pumpUntil(tester, () => shows('host'));
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  expect(
    container.read(towerProvider).value?.run,
    isNull,
    reason: 'the practice saves no climb',
  );
  expect(practiceSignals, isNull);
  // The next climb asks "again?".
  expect(await practiceOfferedCallings(), contains(calling));
  await tester.pump(const Duration(seconds: 3));
}
