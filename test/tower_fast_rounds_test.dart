// The Tower's fast rounds (F8's C, docs/proposals/tower-fight-taps.md; the
// rules, tower_fast_rounds.dart): offered on an ordinary floor or an Elite at
// Heat 3 or less, never a warden or a boss; they stop at half health; a weak
// face is rerolled as the bot does. In the real app, with the FAST pill on, a
// floor's fight plays itself (a banner names each round) until it ends or the
// hero falls to half health (the red stop banner, the board the player's
// again); with it off, Roll waits, and the pill turns them on.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_fast_rounds.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerFloorKind;
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  String t(String key) => trFor(AppLanguage.en, key);
  final data = towerDataFromAssets();
  // Each widget test loads the app's assets afresh.
  setUp(rootBundle.clear);

  test('offered on an ordinary floor or an Elite at Heat 3 or less', () {
    for (var heat = 0; heat <= 5; heat++) {
      expect(towerFastRoundsOffered(TowerFloorKind.fight, heat), heat <= 3);
      expect(towerFastRoundsOffered(TowerFloorKind.warden, heat), isFalse);
      expect(towerFastRoundsOffered(TowerFloorKind.boss, heat), isFalse);
    }
  });

  test('they stop at half health or under', () {
    expect(towerFastRoundsStopOf(21, 40), isNull);
    expect(towerFastRoundsStopOf(20, 40), TowerFastStop.hurt);
    expect(towerFastRoundsStopOf(3, 40), TowerFastStop.hurt);
    expect(towerFastRoundsStopOf(0, 0), TowerFastStop.hurt);
  });

  test('they stop when the telegraphed blows could fell the hero', () {
    expect(towerFastRoundsStopOf(30, 40, incoming: 29), isNull);
    expect(towerFastRoundsStopOf(30, 40, incoming: 30), TowerFastStop.danger);
    // Hurt first, whatever is coming.
    expect(towerFastRoundsStopOf(20, 40, incoming: 30), TowerFastStop.hurt);
  });

  test('a weak face is rerolled while a roll is left; a strong one kept', () {
    const faces = [
      {'type': 'Attack', 'value': 1},
      {'type': 'Attack', 'value': 6},
    ];
    bool rerolls(int i, int left) =>
        towerFastRerolls(faces, i, const {}, data.skills,
            rollsLeft: left, damage: 4, maxHealth: 30);
    expect(rerolls(0, 2), isTrue);
    expect(rerolls(1, 2), isFalse);
    expect(rerolls(0, 0), isFalse);
  });

  Future<void> settle(WidgetTester tester, [int n = 8]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
      if (find.textContaining('Still gathering').evaluate().isEmpty) break;
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)));
      await tester.pump(const Duration(milliseconds: 250));
    }
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      final lists = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
      if (lists.evaluate().isEmpty) break;
      await tester.drag(lists.first, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(f, findsWidgets, reason: 'no "$key" on the screen');
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(f.first);
    await settle(tester);
  }

  /// The app opened on a saved climb ([fast]: the FAST switch) and its floor's
  /// fight entered, past the pre-battle card.
  Future<void> enterFight(WidgetTester tester,
      {required bool fast, int? health}) async {
    mockTts();
    await tester.runAsync(loadAppFonts);
    final initial = <String, Object>{
      'tutorial_enabled': false,
      'combat_dice_speed': 'quad',
      'tower_fast_rounds': fast,
      towerRunPrefsKey: jsonEncode(towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      ).copyWith(health: health).toJson()),
    };
    SharedPreferences.setMockInitialValues(initial);
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      for (final e in initial.entries) {
        final v = e.value;
        if (v is bool) await prefs.setBool(e.key, v);
        if (v is String) await prefs.setString(e.key, v);
      }
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp()));
    await settle(tester, 10);
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    await tapKey(tester, 'menu_tower');
    await tapKey(tester, 'tower_continue');
    await tapKey(tester, 'tower_fight');
    final enter = find.text(t('enter_battle_button'));
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.pump();
      await tester.tap(enter);
    }
  }

  testWidgets(
      'on: the fight plays itself, round by round, until it ends or '
      'the hero is hurt', (tester) async {
    await enterFight(tester, fast: true);
    final round1 = find.text('Round 1 · played fast');
    for (var i = 0; i < 60 && round1.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    expect(round1, findsOneWidget);
    expect(find.text('FAST ON'), findsOneWidget);
    final stopped = find.text(t('fight_fast_stopped_hurt'));
    final pill = find.byKey(const Key('fight_fast_pill'));
    var rounds = 1;
    for (var i = 0; i < 600; i++) {
      if (stopped.evaluate().isNotEmpty || pill.evaluate().isEmpty) break;
      await settle(tester, 1);
      if (find
          .text('Round ${rounds + 1} · played fast')
          .evaluate()
          .isNotEmpty) {
        rounds++;
      }
    }
    // Never a tap: it got past its first round by itself.
    expect(rounds, greaterThan(1));
    if (stopped.evaluate().isNotEmpty) {
      // Stopped at half health: the pill hidden, the board the player's.
      expect(pill, findsNothing);
      final yours = find.textContaining(t('roll_dice_button'));
      final keep = find.textContaining(t('confirm_roll_button'));
      for (var i = 0;
          i < 40 && yours.evaluate().isEmpty && keep.evaluate().isEmpty;
          i++) {
        await settle(tester, 1);
      }
      expect(yours.evaluate().isNotEmpty || keep.evaluate().isNotEmpty, isTrue);
    }
    await settle(tester, 30);
  });

  testWidgets('hurt: they stop with the red banner; the board is yours',
      (tester) async {
    // The floor's ambush takes the hero to 18 of 29, above half; the
    // blows that follow take them under it.
    await enterFight(tester, fast: true, health: 22);
    final stop = find.text(t('fight_fast_stopped_hurt'));
    for (var i = 0; i < 200 && stop.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    expect(stop, findsOneWidget);
    expect(find.byKey(const Key('fight_fast_pill')), findsNothing);
    final yours = find.textContaining(t('roll_dice_button'));
    for (var i = 0; i < 40 && yours.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    expect(yours, findsWidgets);
    expect(find.text(t('roll_hint')), findsOneWidget);
    // The banner goes; nothing plays by itself any more.
    await settle(tester, 40);
    expect(find.byKey(const Key('fight_fast_banner')), findsNothing);
    expect(yours, findsWidgets);
  });

  testWidgets('off: Roll waits; the pill turns them on', (tester) async {
    await enterFight(tester, fast: false);
    await settle(tester, 20);
    expect(find.textContaining(t('roll_dice_button')), findsWidgets);
    expect(find.text('FAST OFF'), findsOneWidget);
    expect(find.byKey(const Key('fight_fast_banner')), findsNothing);
    await tester.tap(find.byKey(const Key('fight_fast_pill')));
    final round1 = find.text('Round 1 · played fast');
    for (var i = 0; i < 60 && round1.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    expect(round1, findsOneWidget);
    // Off again: the loop lets go at its next step.
    await tester.tap(find.byKey(const Key('fight_fast_pill')));
    await settle(tester, 40);
    expect(find.byKey(const Key('fight_fast_banner')), findsNothing);
    expect(find.text('FAST OFF'), findsOneWidget);
  });
}
