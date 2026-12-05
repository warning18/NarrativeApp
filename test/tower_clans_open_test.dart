// The Tower's clans from the hero (tower_clans_open.dart, the user's
// request of 5 December 2026, the union picked): a climb's pool the
// story's first courtiers for its race and calling, every clan open, none
// bought with marks. A trial, off by default.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/clan_affinity.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() {
    towerClansOpenOverride = null;
    towerCallingsOpenOverride = null;
  });

  test('off by default: the record\'s clans, the shop sells them', () {
    expect(towerClansOpenOn, isFalse);
    const progress = TowerProgress();
    expect(
        towerStartPoolFor(progress, 'orc', 'ranger', data), towerStartClanPool);
    for (final u in towerUnlocks) {
      expect(towerUnlockOffered(u), isTrue, reason: u.id);
    }
  });

  test('the story\'s first courtiers: the clans behind people or calling', () {
    expect(towerClanPoolOf('human', 'warrior', data),
        ['dominion', 'vigil', 'compact', 'penitents']);
    expect(
        towerClanPoolOf('elf', 'rogue', data), ['mire', 'crows', 'penitents']);
    expect(towerClanPoolOf('human', 'ranger', data),
        ['dominion', 'compact', 'mire', 'crows', 'penitents']);
    // Every hero: 3 to 5 clans, the union of the story's matrix, every
    // clan reachable by some hero.
    final matrix = buildAffinityMatrix(
        data: data.clanData,
        skillTrees: data.skillTrees,
        raceIds: data.races.keys.toList(),
        professionIds: data.professions.keys.toList());
    final reached = <String>{};
    for (final race in data.races.keys) {
      for (final calling in data.professions.keys) {
        final pool = towerClanPoolOf(race, calling, data);
        expect(pool.length, inInclusiveRange(3, 5), reason: '$race $calling');
        expect(pool.toSet(), {
          ...matrix.clansOfRace(race),
          ...matrix.clansOfProfession(calling),
        });
        reached.addAll(pool);
      }
    }
    expect(reached, towerClans.toSet());
  });

  test('on: the shop sells no clan; the rest of the tree still opens', () {
    towerClansOpenOverride = true;
    final offered = [
      for (final u in towerUnlocks)
        if (towerUnlockOffered(u)) u,
    ];
    expect(offered.where((u) => u.kind == TowerUnlockKind.clan), isEmpty);
    final ids = {for (final u in offered) u.id};
    for (final u in offered) {
      if (u.needs != null) expect(ids, contains(u.needs), reason: u.id);
    }
  });

  test('a climb begun with the clans open keeps its pool when saved', () {
    towerClansOpenOverride = true;
    final run = playTowerRun(
        seed: 4, data: data, raceId: 'dwarf', professionId: 'rogue');
    expect(run.clanPool, towerClanPoolOf('dwarf', 'rogue', data));
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.clanPool, run.clanPool);
    // The trial turned off later: the climb plays on with its pool.
    towerClansOpenOverride = false;
    expect(back.clanPool, run.clanPool);
  });

  test('the controller: the hero\'s pool, no clan bought', () async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(const TowerProgress(marks: 100).toJson()),
    });
    final c = TowerController(clansOpen: () => true);
    for (var i = 0; i < 50 && c.state.value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await c.buy('crows');
    expect(c.state.value!.progress.unlocked, isNot(contains('crows')));
    await c.buy('flame_die');
    expect(c.state.value!.progress.unlocked, contains('flame_die'));
    final run =
        await c.start(data: data, raceId: 'voidkin', professionId: 'mage');
    expect(run.clanPool, ['dominion', 'vigil', 'crows', 'penitents']);
    c.dispose();
  });

  test('every calling open: off the record\'s three, on all five', () {
    expect(towerCallingsOpenOn, isFalse);
    const progress = TowerProgress();
    final all = data.professions.keys;
    expect(towerOpenCallingsFor(progress, all), towerStartProfessions);
    towerCallingsOpenOverride = true;
    expect(towerOpenCallingsFor(progress, all),
        {'warrior', 'mage', 'rogue', 'cleric', 'ranger'});
    // The shop sells no calling; nothing left depends on one.
    final offered = [
      for (final u in towerUnlocks)
        if (towerUnlockOffered(u)) u,
    ];
    expect(offered.where((u) => u.kind == TowerUnlockKind.profession), isEmpty);
    final ids = {for (final u in offered) u.id};
    for (final u in offered) {
      if (u.needs != null) expect(ids, contains(u.needs), reason: u.id);
    }
    // The clans' unlocks are still sold (their own switch is off).
    expect(offered.where((u) => u.kind == TowerUnlockKind.clan), isNotEmpty);
    // The bot draws every calling with no unlock.
    final drawn = {
      for (var seed = 1; seed <= 40; seed++)
        playTowerRun(seed: seed, data: data, rules: towerRulesLive)
            .professionId,
    };
    expect(drawn, containsAll(['cleric', 'ranger']));
  });

  test('the controller refuses a calling\'s unlock with the callings open',
      () async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(const TowerProgress(marks: 100).toJson()),
    });
    final c = TowerController(callingsOpen: () => true);
    for (var i = 0; i < 50 && c.state.value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await c.buy('cleric');
    expect(c.state.value!.progress.unlocked, isNot(contains('cleric')));
    await c.buy('crows');
    expect(c.state.value!.progress.unlocked, contains('crows'));
    c.dispose();
  });

  test('the words', () {
    for (final key in [
      'tower_clans_open_setting_title',
      'tower_clans_open_setting_desc',
      'tower_callings_open_setting_title',
      'tower_callings_open_setting_desc',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  testWidgets('the callings\' Settings row turns its trial on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_callings_open_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerCallingsOpenProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerCallingsOpenProvider), isTrue);
  });

  testWidgets('the Settings row turns the trial on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_clans_open_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerClansOpenProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerClansOpenProvider), isTrue);
  });
}
