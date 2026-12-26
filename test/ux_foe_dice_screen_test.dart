// The Tower fight's targeting (the user's pick, 2 Dec 2026): a die aimed at a
// FIGURE, not a bar. A picked die marks the figure it strikes (gold brackets,
// a chevron, a glow), its blow is ghosted on that foe's bar the way a blow on
// the hero is ghosted on the hero's, the passive marks stand on the panels
// (the hero's odds, an eye per foe), and a die can be dragged onto another
// foe's figure. PICTURES (UX_SHOTS=<folder>) at 412 and 360.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorsOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() {
    towerPanelLayout.value = null;
    towerDoorsOverride = null;
  });

  // One test for every case (a second one in a file leaks state).
  testWidgets('the foes\' dice: tray, then icons, then a pop-in',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    WidgetsApp.debugAllowBannerOverride = false;
    // Floor 23 is a fork landing: the door step would come before the fight.
    towerDoorsOverride = false;
    final data = towerDataFromAssets();
    final key = GlobalKey();

    Future<void> boot(int seed, int floor, Size size,
        {AppLanguage lang = AppLanguage.en}) async {
      var run = towerStart(
          seed: seed, raceId: 'human', professionId: 'warrior', data: data);
      if (floor > 1) run = run.copyWith(floor: floor);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, size);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: ProviderScope(overrides: [
            fightRandomProvider.overrideWithValue(() => Random(1))
          ], child: const MyApp())));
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
      await tester.runAsync(
          () => c.read(appLanguageProvider.notifier).setLanguage(lang));
      await settle(4);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await tapKey('tower_fight');
      await settle(12);
      final enter = find.text(trFor(lang, 'enter_battle_button'));
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.pump();
        await tester.tap(enter);
        await settle(14);
      }
      final roll = find.text(trFor(lang, 'roll_dice_button'));
      if (roll.evaluate().isNotEmpty) {
        await tester.tap(roll.first);
        await settle(40);
      }
    }

    towerPanelLayout.value = null;
    await boot(3, 23, const Size(360, 800));
    // The phase is over by now (the round's dice have landed): one icon under
    // each living foe's bar, the tray gone.
    final chips = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('foe_die_chip_'));
    expect(chips.evaluate().length, greaterThanOrEqualTo(2),
        reason: 'an icon for each foe of the pack');
    expect(find.byKey(const Key('foe_dice_tray')), findsNothing);
    await tester.tap(chips.first);
    await settleRounds(tester, rounds: 8, realMs: 40);
    final detail = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('foe_die_detail_'));
    expect(detail, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
