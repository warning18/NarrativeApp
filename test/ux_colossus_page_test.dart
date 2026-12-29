// The colossus page (the user's layout of 24 Dec 2026) belongs to three
// fights only: the Descent's depth 18 (the Titan), the Tower's floors 10, 15, 20, 25 and 30.
// The story has foes with the same ids and keeps its page; the other
// Tower floors keep theirs.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show colossusPageOf;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:flutter/services.dart';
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
  test('only a Tower or Descent fight against one giant uses the page', () {
    expect(
        colossusPageOf('descent_waking_finger', tower: true, foes: 1), 'titan');
    expect(colossusPageOf('claimant_morrow', tower: true, foes: 1), 'statue');
    expect(colossusPageOf('void_sovereign', tower: true, foes: 1), 'hollow');
    // The story's copies of the same ids (not a Tower fight): today's page.
    expect(colossusPageOf('claimant_morrow', tower: false, foes: 1), isNull);
    expect(colossusPageOf('void_sovereign', tower: false, foes: 1), isNull);
    expect(
        colossusPageOf('descent_waking_finger', tower: false, foes: 1), isNull);
    // Another boss, another warden, a pack: today's page.
    expect(colossusPageOf('inquisition_legate', tower: true, foes: 1), isNull);
    expect(colossusPageOf('descent_bone_keeper', tower: true, foes: 1), isNull);
    expect(colossusPageOf('claimant_morrow', tower: true, foes: 2), isNull);
  });

  for (final (floor, page) in [
    (5, false),
    (10, true),
    (15, true),
    (20, true),
    (25, true)
  ]) {
    testWidgets('Tower floor $floor: the colossus page is $page',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      final data = towerDataFromAssets();
      final run = towerStart(
              seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: floor, events: 0, crest: 0);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 800));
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
      expect(find.byKey(const Key('colossus_dice_zone')),
          page ? findsOneWidget : findsNothing,
          reason: 'floor $floor');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
