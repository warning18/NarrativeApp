// The giants' page, version B (the user's choice of 24 Dec 2026): small
// words over the big picture (the giant's name, its health and next blow, the
// hero's "29/29", the floor and whose turn), round 48 dp buttons with their
// word under them even on a 640 dp phone, and the tick throws at once, as
// Confirm does in every other fight.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  pinTodaysFightPage();
  for (final h in [800.0, 640.0]) {
    testWidgets('floor 15 at 360x$h: the words, the buttons, the throw',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      final data = towerDataFromAssets();
      final run = towerStart(
              seed: 5,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
              rules: 26)
          .copyWith(floor: 15, events: 0, crest: 0);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'tower_auto_first_roll': false,
      });
      usePhone(tester, Size(360, h));
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      Future<void> settle([int n = 8]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      Future<void> tapKey(String k) async {
        final f = find.byKey(Key(k));
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first);
        await settle(10);
      }

      await settle(12);
      final c =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      await tester.runAsync(() =>
          c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
      await settle(4);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await tapKey('tower_fight');
      await settle(12);
      Finder key(String k) => find.byKey(Key(k));
      expect(key('colossus_dice_zone'), findsOneWidget);
      // The words over the picture.
      expect(key('colossus_foe_name'), findsOneWidget);
      expect(key('colossus_floor_tag'), findsOneWidget);
      expect(find.text('Floor 15'), findsOneWidget);

      // Roll: Reroll and Confirm, 48 dp, their word under them.
      Future<void> wait(int tenths) async {
        for (var i = 0; i < tenths; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await wait(60);
      await tester.tap(key('colossus_roll'), warnIfMissed: false);
      await wait(40);
      for (final k in ['colossus_reroll', 'colossus_keep']) {
        expect(key(k), findsOneWidget, reason: k);
        // The ordinary page's own boxes: a 48 dp button each.
        expect(tester.getSize(key(k)).height, greaterThanOrEqualTo(44),
            reason: '$k at $h');
      }
      expect(
          find.descendant(
              of: key('colossus_keep'), matching: find.text('Confirm')),
          findsOneWidget);
      expect(
          find.descendant(
              of: key('colossus_reroll'),
              matching: find.textContaining('Reroll')),
          findsOneWidget);
      expect(key('simple_strike_word'), findsOneWidget);
      // The giant's line shows the blow aimed at it ("60 → 55"); the page
      // does not say "Your turn" (the foes' turn is the one it names).
      expect(find.byIcon(Icons.arrow_forward), findsWidgets);
      expect(key('colossus_your_turn'), findsNothing);
      expect(key('colossus_throw_hint'), findsNothing);
      expect(tester.takeException(), isNull);

      // The tick throws at once: the die leaves the table.
      await tester.tap(key('colossus_keep'));
      await wait(30);
      expect(key('colossus_keep'), findsNothing,
          reason: 'the tick threw the die');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
