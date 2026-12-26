// QA guard (v2.8.4; v2.10.436, the user's pick on #1742): a Tower fight the
// app is killed in starts again as it began. In the real app, from the menu:
// a floor's fight is entered (the marker is saved at its first round, on
// Enter Battle) and one roll is made; the app is killed (the widget tree
// dropped, the saves kept) and opened again. The run is not over: it stands
// before the same fight, with the health it had as the fight began, and the
// fight rolls the same dice (towerFightSeedOf). Opening the app again and
// again does not end it either. (Until v2.10.436 the fight counted as lost.) A fight card backed out of before the battle
// is entered is not a fight begun, Back is refused once it is, and a fight
// won leaves no marker: the run goes on.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

void main() {
  String t(String key) => trFor(AppLanguage.en, key);

  Future<void> settle(WidgetTester tester, [int n = 8]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  /// The app opened afresh on the saves as they are (the process killed).
  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          fightRandomProvider.overrideWithValue(() => Random(7)),
        ],
        child: const MyApp()));
    await settle(tester, 10);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    // The Tower's tables load as the screen opens: give them real time.
    for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
      if (find.textContaining('Still gathering').evaluate().isEmpty) break;
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)));
      await tester.pump(const Duration(milliseconds: 250));
    }
    // A long page builds its lower part only as it is scrolled to.
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      final lists = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
      if (lists.evaluate().isEmpty) break;
      await tester.drag(lists.first, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(f, findsWidgets,
        reason: 'no "$key" on the screen: ${[
          for (final e in find.byType(Text).evaluate())
            if ((e.widget as Text).data case final String d when d.isNotEmpty) d
        ].take(30).join(' | ')}');
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(f.first);
    await settle(tester);
  }

  Future<void> openTower(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    await tapKey(tester, 'menu_tower');
  }

  /// The run's save, as the Tower wrote it.
  Future<Map<String, dynamic>?> savedRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final raw = prefs.getString(towerRunPrefsKey);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  /// A floor's fight opened from the Tower's stand, past the pre-battle card.
  Future<void> enterFight(WidgetTester tester) async {
    await tapKey(tester, 'tower_fight');
    final enter = find.text(t('enter_battle_button'));
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.pump();
      await tester.tap(enter);
      await settle(tester, 10);
    }
  }

  Future<void> setup(WidgetTester tester) async {
    mockTts();
    await tester.runAsync(loadAppFonts);
    final initial = <String, Object>{
      'tutorial_enabled': false,
      'combat_dice_speed': 'quad',
      towerRunPrefsKey: jsonEncode(towerStart(
        // Seed 3: the hero of seed 5 loses floor 1 once the ambush is played
        // in full (the foes strike before the hand starts; a tap on Roll
        // during their throw used to roll it early, v2.10.191).
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: towerDataFromAssets(),
      ).toJson()),
    };
    SharedPreferences.setMockInitialValues(initial);
    // A test after another finds its saves: wipe them, put the start back.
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
  }

  Future<void> resumedOnce(WidgetTester tester) async {
    await setup(tester);
    await openApp(tester);
    await openTower(tester);
    await tapKey(tester, 'tower_continue');
    final before = (await savedRun())!;
    expect(before.containsKey('fighting'), isFalse);
    await enterFight(tester);
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    await FightPageDriver.of(tester).roll();
    await settle(tester, 10);
    // The marker is on the disk from the first roll.
    expect((await savedRun())!['fighting'], isTrue);

    // Killed. Opened again: no end screen, the run before the same fight.
    await openApp(tester);
    await openTower(tester);
    expect(find.byType(TowerEndScreen), findsNothing);
    expect(find.text(t('tower_fight_left')), findsNothing);
    // Told once that it starts over.
    expect(find.text(t('tower_fight_resumed')), findsOneWidget);
    // The line goes by itself (it would cover the stand's buttons).
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await settle(tester);
    final after = (await savedRun())!;
    expect(after.containsKey('fighting'), isFalse,
        reason: 'the resumed run still marks the fight begun');
    expect(after['floor'], before['floor']);
    expect(after['health'], before['health'],
        reason: 'the fight resumed with other health than it began with');
    expect(find.byKey(const Key('tower_continue')), findsOneWidget,
        reason: 'the resumed run cannot be continued');

    // Continue opens its fight's card again (TowerRun.fightOpen): entered,
    // it waits on Roll, not begun; the first roll begins it once more.
    await tapKey(tester, 'tower_continue');
    final enter = find.text(t('enter_battle_button'));
    expect(find.byType(FightScreen), findsOneWidget,
        reason: 'the fight is not open');
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter);
      await tester.pump();
      await tester.tap(enter);
      await settle(tester, 10);
    }
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    expect((await savedRun())!.containsKey('fighting'), isFalse,
        reason: 'a fight not rolled is marked begun');
    await FightPageDriver.of(tester).roll();
    await settle(tester, 10);
    expect((await savedRun())!['fighting'], isTrue);
  }

  Future<void> resumedAgain(WidgetTester tester) async {
    await setup(tester);
    await openApp(tester);
    await openTower(tester);
    await tapKey(tester, 'tower_continue');
    await enterFight(tester);
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    await FightPageDriver.of(tester).roll();
    await settle(tester, 10);
    // Killed, then the app opened twice on the game's menu without visiting
    // the Tower: the run still stands before its fight.
    await openApp(tester);
    await openApp(tester);
    await openTower(tester);
    expect(find.byType(TowerEndScreen), findsNothing);
    expect(find.byKey(const Key('tower_continue')), findsOneWidget);
  }

  Future<void> leftBeforeRoll(WidgetTester tester) async {
    await setup(tester);
    await openApp(tester);
    await openTower(tester);
    await tapKey(tester, 'tower_continue');
    // The fight's card is opened, the battle not entered: back out.
    await tapKey(tester, 'tower_fight');
    expect(find.byType(FightScreen), findsOneWidget,
        reason: 'the fight did not open');
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    await tester.runAsync(nav.maybePop);
    await settle(tester, 10);
    final saved = await savedRun();
    expect(saved, isNotNull);
    expect(saved!.containsKey('fighting'), isFalse,
        reason: 'a fight not entered is marked begun');

    await openApp(tester);
    await openTower(tester);
    expect(find.byType(TowerEndScreen), findsNothing);
    expect(find.byKey(const Key('tower_continue')), findsOneWidget);

    // The battle entered, no die rolled: nothing is begun, and Back leaves
    // with the run as it was (v2.10.522, Back until the first roll).
    await tapKey(tester, 'tower_continue');
    final before = (await savedRun())!;
    await enterFight(tester);
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    expect((await savedRun())!.containsKey('fighting'), isFalse,
        reason: 'a fight not rolled is marked begun');
    final nav2 = tester.state<NavigatorState>(find.byType(Navigator).first);
    await tester.runAsync(nav2.maybePop);
    await settle(tester, 10);
    expect(find.byType(FightScreen), findsNothing,
        reason: 'Back before the first roll did not leave the fight');
    final left = (await savedRun())!;
    expect(left.containsKey('fighting'), isFalse);
    expect(left['floor'], before['floor']);
    expect(left['health'], before['health'],
        reason: 'leaving before the first roll cost health');

    // Once rolled the screen does not let go: Back is refused and the marker
    // stays (the app killed there is the first scenario: the fight starts
    // again).
    await enterFight(tester);
    expect(await FightPageDriver.wait(tester, (page) => page.canRoll), isTrue);
    await FightPageDriver.of(tester).roll();
    await settle(tester, 10);
    expect((await savedRun())!['fighting'], isTrue);
    final nav3 = tester.state<NavigatorState>(find.byType(Navigator).first);
    await tester.runAsync(nav3.maybePop);
    await settle(tester, 6);
    expect(find.text('No retreat in the Tower.'), findsOneWidget,
        reason: 'Back left a fight begun');
    expect((await savedRun())!['fighting'], isTrue);
  }

  Future<void> wonThenKilled(WidgetTester tester) async {
    await setup(tester);
    await openApp(tester);
    await openTower(tester);
    await tapKey(tester, 'tower_continue');
    final end = FightEnd(tester);
    await enterFight(tester);
    for (var i = 0; i < 400 && end.won == null; i++) {
      // The foes' turn plays out first (their throw, each foe's blow): a tap
      // in the middle of it would play another hand.
      final foesAct = find.byWidgetPredicate((w) =>
          w.key == const Key('foe_dice_tray') ||
          (w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>)
                  .value
                  .startsWith('foe_die_acting_')));
      if (foesAct.evaluate().isNotEmpty) {
        // wait
      } else {
        await FightPageDriver.of(tester).playOn();
      }
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(end.won, isTrue, reason: 'floor 1 was not won');
    expect(await end.leave(), isTrue, reason: 'the won fight cannot be left');
    await settle(tester, 20);

    // Killed on the floors' stand: nothing was left mid-fight.
    final saved = await savedRun();
    expect(saved, isNotNull);
    expect(saved!.containsKey('fighting'), isFalse);
    await openApp(tester);
    await openTower(tester);
    expect(find.byType(TowerEndScreen), findsNothing);
    expect(find.byKey(const Key('tower_continue')), findsOneWidget);
    final after = await savedRun();
    expect(after!['floorsCleared'] ?? after['floor'], isNotNull);
  }

  // One test: the Tower's tables stay loading for a second test of the file
  // (its saves outlive a run inside one), so the scenarios run in turn, each
  // on saves wiped and put back.
  testWidgets('a Tower fight the app is killed in starts again as it began',
      (tester) async {
    await resumedOnce(tester);
    await resumedAgain(tester);
    await leftBeforeRoll(tester);
    await wonThenKilled(tester);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
