// The practice fight on the new fight page, walked step by step for the
// ux_practice_page_*_test files (one fight per file: the fight screen leaves
// state behind). The guide's words (a line or the strip sheet) never lie on a
// figure or on a plate, so the scene always reads.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import '../skill_fight_harness.dart' show pumpUntil, settle;
import 'fonts.dart';
import 'pump.dart';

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

/// What must stay readable: the figures and their plates.
Map<String, Rect> _scene(WidgetTester tester) {
  final out = <String, Rect>{};
  void add(String name, Finder f) {
    for (final (i, e) in f.evaluate().indexed) {
      final box = e.renderObject;
      if (box is RenderBox && box.hasSize && box.attached) {
        out['$name#$i'] = box.localToGlobal(Offset.zero) & box.size;
      }
    }
  }

  add('hero', find.byKey(const Key('simple_hero')));
  add(
    'foe',
    find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('simple_foe_'),
    ),
  );
  add('foe plate', find.byType(FightFoePlate));
  add('hero plate', find.byType(FightHeroPlate));
  // The round's line, left of the die between rounds.
  add(
    'round line',
    find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('simple_struck_line_'),
    ),
  );
  return out;
}

Rect? _words(WidgetTester tester) {
  final f = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('practice_step_'),
  );
  if (f.evaluate().isEmpty) return null;
  return tester.getRect(f.first);
}

/// Walks [calling]'s practice on a [size] phone (with its bars), checking
/// every step's words against the scene. With [rerollAlways], the player
/// rerolls twice a round and never casts (QA's endless Drawer): the lesson
/// still reaches its last step and its End practice, never a dead page.
Future<void> walkPracticePage(
  WidgetTester tester,
  String calling,
  Size size, {
  bool rerollAlways = false,
  double textScale = 1,
}) async {
  final tag = '$calling ${size.width.toInt()}x${size.height.toInt()}';
  await tester.runAsync(loadAppFonts);
  SharedPreferences.setMockInitialValues({
    'combat_dice_speed': 'quad',
    'app_language': 'fr',
  });
  practiceOfferOverride = true;
  addTearDown(() => practiceOfferOverride = null);
  usePhone(tester, size, bars: (24, 48));
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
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
  final yes = find.byKey(const Key('practice_offer_yes'));
  await pumpUntil(tester, () => yes.evaluate().isNotEmpty);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.tapAt(tester.getRect(yes).center);
  // The practice opens on the fight itself (no pre-battle page).
  await settle(tester);
  await pumpUntil(tester, () => _stepOnScreen() != null);

  var rerolls = 0, streak = 0;
  Future<void> act({bool confirm = false}) async {
    String w(String k) => trFor(AppLanguage.fr, k);
    final roll = find.text(w('roll_dice_button'));
    final reroll = find.textContaining('${w('reroll_button')} (');
    final ok = find.text(w('confirm_roll_button'));
    // The endless Drawer: two rerolls a round, then she confirms.
    final order = rerollAlways
        ? (streak < 2 ? [reroll, roll, ok] : [ok, roll, reroll])
        : confirm
            ? [ok, roll, reroll]
            : [roll, reroll, ok];
    for (final f in order) {
      if (f.evaluate().isNotEmpty) {
        if (identical(f, reroll)) {
          rerolls++;
          streak++;
        } else {
          streak = 0;
        }
        await tester.tap(f.first, warnIfMissed: false);
        break;
      }
    }
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
  }

  final steps = practiceStepsNewPageFor(calling);
  final seen = <String>[];
  final covered = <String>[];
  for (var guard = 0; guard < (rerollAlways ? 120 : 40); guard++) {
    var key = _stepOnScreen();
    for (var wait = 0; key == null && wait < 30; wait++) {
      await tester.pump(const Duration(milliseconds: 100));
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
          find.text(trFor(AppLanguage.fr, 'roll_dice_button')),
          findsWidgets,
        );
        expect(
          find.text(trFor(AppLanguage.fr, 'confirm_roll_button')),
          findsNothing,
        );
      }
      await tester.pump(const Duration(milliseconds: 600));
      final words = _words(tester)!;
      final scene = _scene(tester);
      // The die step: its words never cover the die they speak of.
      if (key == 'practice_new_face') {
        final row = find.byType(FightDieRow);
        if (row.evaluate().isNotEmpty) {
          final side = tester.widget<FightDieRow>(row.first).dieSize;
          scene['die'] = Rect.fromCenter(
            center: tester.getRect(row.first).center,
            width: side,
            height: side,
          );
        }
      }
      for (final part in scene.entries) {
        final cut = words.intersect(part.value);
        // The round's line hidden whole under a sheet is clean; words that
        // only partly lie on it would tangle.
        if (part.key.startsWith('round line') && cut == part.value) continue;
        if (cut.width > 1 && cut.height > 1) {
          covered.add(
            '$key covers ${part.key} '
            '(words $words, part ${part.value})',
          );
        }
      }
    }
    // The last step has no counter ("10 sur 10" ran into End practice).
    if (key == 'practice_close_page') {
      expect(find.textContaining(' sur '), findsNothing, reason: tag);
    }
    final step = steps.firstWhere((s) => s.textKey == key);
    // The endless Drawer reaches the last step: End practice is there.
    if (rerollAlways && key == 'practice_close_page') {
      expect(
        find.byKey(const Key('practice_next')),
        findsWidgets,
        reason: '$tag: End practice is there',
      );
      break;
    }
    switch (step.until) {
      case null:
        await tester.tap(
          find.byKey(const Key('practice_next')).first,
          warnIfMissed: false,
        );
        await settle(tester);
      case PracticeUntil.confirmed:
        await act(confirm: true);
      case PracticeUntil.spellCast when rerollAlways:
        await act();
      case PracticeUntil.spellCast:
        final spells = find.byKey(const Key('spells_button'));
        expect(spells, findsWidgets, reason: tag);
        await tester.tap(spells.first, warnIfMissed: false);
        await settle(tester);
        final row = find.byWidgetPredicate(
          (w) => w.key is Key && '${w.key}'.contains('spell_row_'),
        );
        expect(row, findsWidgets, reason: tag);
        await tester.tap(row.first, warnIfMissed: false);
        await tester.pump(const Duration(seconds: 1));
        await settle(tester);
      default:
        await act();
    }
    if (key == 'practice_close_page') break;
    for (var tries = 0; _stepOnScreen() == key && tries < 3; tries++) {
      await act();
    }
  }
  if (rerollAlways) {
    expect(seen.last, 'practice_close_page', reason: '$tag: $seen');
    expect(rerolls, greaterThan(0), reason: tag);
  } else {
    expect(seen, [for (final s in steps) s.textKey], reason: tag);
  }
  expect(covered, isEmpty, reason: tag);
  expect(tester.takeException(), isNull, reason: tag);
}
