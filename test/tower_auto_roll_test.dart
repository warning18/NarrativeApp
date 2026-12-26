// The Tower's automatic first roll (F8's A, docs/proposals/tower-fight-taps.md):
// the setting is taken by a climb as it begins and saved with it; with it on,
// a Tower fight's round opens with the dice rolled (Confirm and Reroll on the
// bar, the "Round N · rolled" stamp up); with it off, nothing changes (Roll).
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/settings_fold.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/old_pace.dart';

void main() {
  useOldPace();
  String t(String key) => trFor(AppLanguage.en, key);
  final data = towerDataFromAssets();
  // Each widget test loads the app's assets afresh.
  setUp(rootBundle.clear);

  test('the switch is saved with the climb; off by default', () async {
    final run = towerStart(
        seed: 3, raceId: 'human', professionId: 'warrior', data: data);
    expect(run.autoFirstRoll, isFalse);
    expect(run.toJson().containsKey('autoRoll'), isFalse);
    final on = run.copyWith(autoFirstRoll: true);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>);
    expect(back.autoFirstRoll, isTrue);
  });

  test('a climb begun takes the setting as it is', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final setting in [false, true]) {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(towerAutoFirstRollProvider.notifier)
          .setEnabled(setting);
      final run = await container
          .read(towerProvider.notifier)
          .start(data: data, raceId: 'human', professionId: 'warrior', seed: 9);
      expect(run.autoFirstRoll, setting);
    }
  });

  testWidgets('the Settings row turns the switch on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_auto_roll_setting'));
    await openSettingsFoldFor(tester, row);
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerAutoFirstRollProvider), isFalse);
    await tester.tap(find.descendant(of: row, matching: find.byType(Switch)));
    await tester.pump();
    expect(container.read(towerAutoFirstRollProvider), isTrue);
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

  /// The app opened on a saved climb ([auto]: its switch) and its floor's
  /// fight entered, past the pre-battle card.
  Future<void> enterFight(WidgetTester tester,
      {required bool auto, String diceSpeed = 'quad'}) async {
    mockTts();
    await tester.runAsync(loadAppFonts);
    final initial = <String, Object>{
      'tutorial_enabled': false,
      'combat_dice_speed': diceSpeed,
      towerRunPrefsKey: jsonEncode(() {
        final run = towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
        return run.copyWith(autoFirstRoll: auto).toJson();
      }()),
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

  testWidgets('on: the round opens rolled, Confirm first, the stamp up',
      (tester) async {
    await enterFight(tester, auto: true);
    bool confirm() => FightPageDriver.of(tester).canConfirm;
    for (var i = 0; i < 40 && !confirm(); i++) {
      await settle(tester, 1);
    }
    expect(confirm(), isTrue);
    expect(FightPageDriver.of(tester).canReroll, isTrue);
    expect(FightPageDriver.of(tester).canRoll, isFalse);
    // The Tower's own page has no stamp (the manager's decision of 24 December
    // 2026): today's says it, and the stamp goes by itself.
    final stamped = FightPageDriver.of(tester) is! SceneFightPage;
    expect(
        find.text('ROUND 1 · ROLLED'), stamped ? findsOneWidget : findsNothing);
    await settle(tester, 12);
    if (stamped) {
      expect(
          tester
              .widget<AnimatedOpacity>(
                  find.byKey(const Key('fight_auto_roll_stamp')))
              .opacity,
          0);
    }
    // Confirmed: the enemies answer, and round 2 opens rolled too.
    expect(await FightPageDriver.of(tester).confirm(), isTrue);
    await settle(tester, 4);
    final stamp2 = find.text('ROUND 2 · ROLLED');
    bool second() => stamped
        ? stamp2.evaluate().isNotEmpty
        : ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
                .read(fightSnapshotProvider)
                .read()?['round'] ==
            '2';
    for (var i = 0; i < 60 && !second(); i++) {
      await settle(tester, 1);
    }
    expect(second(), isTrue);
    for (var i = 0; i < 40 && !confirm(); i++) {
      await settle(tester, 1);
    }
    expect(confirm(), isTrue);
    expect(FightPageDriver.of(tester).canRoll, isFalse);
    // The stamp's own timer runs out before the test ends.
    await settle(tester, 12);
  });

  // The foes' dice (v2.10.140, version B): the round opens with the foes'
  // phase; Roll for me waits for their dice to land, then rolls.
  testWidgets('foes\' dice on: the round still opens rolled', (tester) async {
    foeDiceOverride = true;
    addTearDown(() => foeDiceOverride = null);
    await enterFight(tester, auto: true);
    bool confirm() => FightPageDriver.of(tester).canConfirm;
    for (var i = 0; i < 60 && !confirm(); i++) {
      await settle(tester, 1);
    }
    expect(confirm(), isTrue);
    expect(
        find.text('ROUND 1 · ROLLED'),
        FightPageDriver.of(tester) is SceneFightPage
            ? findsNothing
            : findsOneWidget);
    await settle(tester, 12);
  });

  testWidgets('off: the round waits on Roll, as before', (tester) async {
    await enterFight(tester, auto: false);
    await settle(tester, 20);
    expect(FightPageDriver.of(tester).canRoll, isTrue);
    expect(FightPageDriver.of(tester).canConfirm, isFalse);
    expect(find.byKey(const Key('fight_auto_roll_stamp')), findsNothing);
  });
  // QA's finding (v2.10.124): a round rolled for the player waited a beat
  // of its own (300 ms + 220 ms a foe) before the throw. From Confirm to the
  // next keep-or-reroll, a round rolled for the player is never slower than
  // one rolled by hand by a player who taps Roll the moment it takes a tap
  // (dice at their normal speed: 2.64 s both).
  testWidgets('a round rolled for you is never slower than by hand',
      (tester) async {
    FightPageDriver page() => FightPageDriver.of(tester);
    Future<int> until(bool Function() done) async {
      var ms = 0;
      for (var i = 0; i < 400 && !done(); i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 4)));
        await tester.pump(const Duration(milliseconds: 20));
        ms += 20;
      }
      return ms;
    }

    Future<int> roundTime({required bool auto}) async {
      await enterFight(tester, auto: auto, diceSpeed: 'normal');
      if (!auto) {
        await until(() => page().canRoll);
        expect(await page().roll(), isTrue);
      }
      await until(() => page().canConfirm);
      expect(await page().confirm(), isTrue);
      await tester.pump();
      var ms = 0;
      if (!auto) {
        ms += await until(() => page().canRoll);
        expect(await page().roll(), isTrue);
        await tester.pump();
      }
      ms += await until(() => page().canConfirm);
      await settle(tester, 30);
      return ms;
    }

    final hand = await roundTime(auto: false);
    final auto = await roundTime(auto: true);
    expect(hand, greaterThan(1000));
    expect(auto, lessThanOrEqualTo(hand),
        reason: 'auto $auto ms, hand $hand ms');
  });
}
