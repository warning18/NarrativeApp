// Discovering the Tower (the user's "build as shown"): on a first climb the
// floor shows only the fight and the climb; the Stats tab, the purse and the
// weather's numbers arrive when the climb reaches them, each with one line,
// once; Gear and Dice come with the first loot; "Show everything" opens all;
// a player who already has Tower data finds everything open.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/settings_fold.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart' show climb152, runPrefs152;
import 'support/tower_panel.dart';

void main() {
  setUp(() => towerDiscoveryOn = true);
  tearDown(() => towerDiscoveryOn = false);

  Future<ProviderContainer> boot(
      WidgetTester tester, TowerRun run, Map<String, Object> more) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      ...runPrefs152(run),
      ...more,
    });
    usePhone(tester, const Size(384, 832));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: TowerFloorScreen())));
    await settleRounds(tester, rounds: 30, realMs: 30);
    return container;
  }

  Finder key(String k) => find.byKey(Key(k));

  /// Whether the discovery has opened the tab [k] (2.10.555: no banner of
  /// its own on the floor to look for).
  bool shows(ProviderContainer c, String k) =>
      c.read(towerDiscoveryProvider).shows(k);

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('the Tower is discovered as the climb goes on', (tester) async {
    towerDoorWithoutHero();
    await tester.runAsync(loadAppFonts);
    final first = climb152(5, calling: 'mage', events: 0);
    const fresh = {'tower_discovery_v1': '{"unlocked":[]}'};

    // A first climb: no tabs, no purse, only the fight.
    var c = await boot(tester, first, fresh);
    expect(key('tower_fight'), findsOneWidget);
    for (final k in ['stats', 'gear', 'dice']) {
      expect(shows(c, k), isFalse, reason: k);
    }
    expect(key('tower_coin_chip'), findsNothing);
    final d = c.read(towerDiscoveryProvider.notifier);
    d.reach('stats');
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(shows(c, 'stats'), isTrue);
    expect(shows(c, 'gear'), isFalse);
    // One line, once: Vica walks in and says it (2.10.415), Got it sends
    // her away, and it does not come back.
    await tester.pump(const Duration(seconds: 2));
    expect(key('tower_reveal_stats'), findsOneWidget);
    expect(key('tower_vica_line_portrait'), findsOneWidget);
    await tester.tap(key('tower_vica_line_tap'));
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(key('tower_reveal_stats'), findsNothing);
    d.reach('stats');
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(key('tower_reveal_stats'), findsNothing, reason: 'told once');
    d.reach('gear');
    d.reach('dice');
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(shows(c, 'gear'), isTrue);
    expect(shows(c, 'dice'), isTrue);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // Floor 2 and a coin open the Stats tab, the weather's numbers and the
    // purse by themselves (the watch a floor carries).
    SharedPreferences.setMockInitialValues(fresh);
    final cw = ProviderContainer();
    addTearDown(cw.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: cw,
        child: const MaterialApp(
            home: Scaffold(body: TowerDiscoveryWatch(floor: 2, coins: 3)))));
    await settleRounds(tester, rounds: 12, realMs: 30);
    expect(cw.read(towerDiscoveryProvider).unlocked,
        containsAll(['stats', 'weather', 'gold']));
    expect(cw.read(towerDiscoveryProvider).unlocked, isNot(contains('gear')));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // Show everything opens all, and tells nothing.
    c = await boot(tester, first, {'tower_show_all': true, ...fresh});
    expect(shows(c, 'dice'), isTrue);
    expect(key('tower_coin_chip'), findsOneWidget);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // A player with Tower data already (nothing saved here yet) finds it all
    // open and is told nothing.
    c = await boot(tester, first, const {});
    expect(shows(c, 'gear'), isTrue);
    expect(key('tower_coin_chip'), findsOneWidget);
    expect(c.read(towerDiscoveryProvider).pending, isEmpty);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // The Settings switch turns "Show everything" on.
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final cs = ProviderContainer();
    addTearDown(cs.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: cs, child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = key('tower_show_all_switch');
    await openSettingsFoldFor(tester, row);
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(cs.read(towerDiscoveryProvider).showAll, isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(cs.read(towerDiscoveryProvider).showAll, isTrue);
    // A save that met everything hears Vica's lines again (2.10.416), from
    // the one "Replay all tutorials", first in the Tower's fold (the
    // newcomer review of 28 December).
    final known = cs.read(towerDiscoveryProvider.notifier);
    for (final id in ['stats', 'gear', 'dice']) {
      known.reach(id);
      known.told(id);
    }
    expect(key('tower_vica_replay'), findsNothing, reason: 'one button now');
    final again = key('tutorial_replay_tower');
    await tester.scrollUntilVisible(again, -200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(again);
    await tester.pump();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    expect(cs.read(towerDiscoveryProvider).pending,
        containsAll(['stats', 'gear', 'dice']));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // The oaths panel waits for floor 10 on a climb begun with them held back.
    await boot(tester, first.copyWith(oathsLate: true), fresh);
    expect(find.text('Unsworn'), findsNothing);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await boot(tester, first, fresh);
    expect(find.text('Unsworn'), findsOneWidget);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));

    // Core's locks on the entry page: a new player has no Marks button; after
    // the first climb the Marks shop opens, with a line, once.
    Future<void> entry(TowerProgress p) async {
      SharedPreferences.setMockInitialValues({
        'tutorial_enabled': false,
        'tower_discovery_v1': '{"unlocked":[]}',
        towerMarksPrefsKey: jsonEncode(p.toJson()),
      });
      usePhone(tester, const Size(384, 832));
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: c, child: const MaterialApp(home: TowerStartScreen())));
      await settleRounds(tester, rounds: 24, realMs: 30);
    }

    await entry(const TowerProgress());
    expect(key('tower_marks_button'), findsNothing);
    expect(key('tower_climb'), findsOneWidget);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await entry(const TowerProgress(runs: 1, bestFloor: 6));
    expect(key('tower_marks_button'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(key('tower_reveal_marks'), findsOneWidget);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
  });
}
