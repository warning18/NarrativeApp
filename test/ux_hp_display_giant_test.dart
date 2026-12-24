// The health a bar shows (the Caged Flame, floor 15; UX-3's case): sampled
// on every frame of four rounds, never above the health the giant had when
// the round began (a held number must not come back from an earlier round).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightHpText;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('the giant\'s shown health never goes back up between rounds',
      (tester) async {
    rootBundle.clear();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    mockTts();
    final data = towerDataFromAssets();
    final run = towerStart(
            seed: 9,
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
    usePhone(tester, const Size(360, 800));
    await tester.pumpWidget(ProviderScope(overrides: [
      fightRandomProvider.overrideWithValue(
          () => Random(const int.fromEnvironment('SEED', defaultValue: 3))),
    ], child: const MyApp()));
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
        () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
    await settle(4);
    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await tapKey('tower_fight');
    await settle(12);
    final enter = find.text('Enter Battle');
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.pump();
      await tester.tap(enter);
      await settle(14);
    }
    Finder key(String k) => find.byKey(Key(k));
    // The giant's real health: its line's spoken label ("Name 60 / 60").
    int real() {
      final label = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .map((s) => s.properties.label ?? '')
          .firstWhere(
              (l) => RegExp(r' \d+ / \d+$').hasMatch(l) && l.contains('Flame'),
              orElse: () => '');
      final m = RegExp(r' (\d+) / \d+$').firstMatch(label);
      return m == null ? -1 : int.parse(m[1]!);
    }

    int shown() =>
        tester.widgetList<FightHpText>(find.byType(FightHpText)).first.hp;

    final wrong = <String>[];
    var rounds = 0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var round = 0; round < 4; round++) {
      // Wait for Roll.
      for (var i = 0; i < 300 && key('colossus_roll').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (key('colossus_roll').evaluate().isEmpty) break;
      final start = real();
      rounds++;
      expect(start, greaterThan(0), reason: 'the giant\'s line was found');
      await tester.tap(key('colossus_roll'), warnIfMissed: false);
      for (var i = 0; i < 60 && key('colossus_keep').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (key('colossus_keep').evaluate().isEmpty) break;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(key('colossus_keep'));
      // Every frame until Roll comes back.
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final s = shown();
        if (s > start) {
          wrong.add('round $round, frame $i: shows $s, started $start');
        }
        if (i == 199 && s != real()) {
          wrong.add('round $round: settled shows $s, is ${real()}');
        }
      }
    }
    // A 6 px bottom overflow of the giants' page at 360x800 (not this test's
    // business; sent to UX-3) must not hide the health check.
    while (tester.takeException() != null) {}
    expect(rounds, greaterThanOrEqualTo(3), reason: 'rounds played');
    await tester.pumpWidget(const SizedBox());
    expect(wrong, isEmpty, reason: wrong.take(8).join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
