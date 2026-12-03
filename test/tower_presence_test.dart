// Presence (tower_presence.dart; fight_length.dart's waverShareOf; the
// user's option A of 3 December 2026): the hero's Charisma modifier raises
// the line under which an ordinary floor's foes waver, 3 points of health a
// point (25% to at most 40%); never a warden's or a boss's floor; a trial
// switch, off by default, saved per climb.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/fight_length.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_presence.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerPresenceOverride = null);

  test(
      'Charisma to Presence: the score itself (the small scale), never '
      'under 0', () {
    expect([
      for (final c in [-2, 0, 1, 3, 4, 7]) presenceOf(c)
    ], [
      0,
      0,
      1,
      3,
      4,
      7
    ]);
  });

  test('the waver line: 25%, 3 points a point, at most 40%', () {
    expect(waverShareOf(0), .25);
    expect(waverShareOf(1), closeTo(.28, 1e-9));
    expect(waverShareOf(2), closeTo(.31, 1e-9));
    expect(waverShareOf(5), closeTo(.40, 1e-9));
    expect(waverShareOf(9), closeTo(.40, 1e-9));
    // A foe at 30 of 100 wavers with +2, not without.
    expect(wavers(health: 30, maxHealth: 100), isFalse);
    expect(wavers(health: 30, maxHealth: 100, presence: 2), isTrue);
    // A dead foe never.
    expect(wavers(health: 0, maxHealth: 100, presence: 5), isFalse);
  });

  test('off by default; saved with the climb when on', () {
    expect(towerPresenceLive, isFalse);
    final off = towerStart(
        seed: 3, raceId: 'human', professionId: 'warrior', data: data);
    expect(off.presence, isFalse);
    expect(off.toJson().containsKey('presence'), isFalse);
    towerPresenceOverride = true;
    final on = towerStart(
        seed: 3, raceId: 'human', professionId: 'warrior', data: data);
    expect(on.presence, isTrue);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>);
    expect(back.presence, isTrue);
    expect(back.copyWith(floor: 7).presence, isTrue);
  });

  test('an ordinary floor only; none when the climb plays without it', () {
    final run = towerStart(
            seed: 3, raceId: 'human', professionId: 'warrior', data: data)
        .copyWith(presence: true);
    final hero = towerHeroOf(run, data)..charisma = 3;
    expect(towerPresenceFor(run, hero, TowerFloorKind.fight), 3);
    expect(towerPresenceFor(run, hero, TowerFloorKind.warden), 0);
    expect(towerPresenceFor(run, hero, TowerFloorKind.boss), 0);
    expect(
        towerPresenceFor(
            run.copyWith(presence: false), hero, TowerFloorKind.fight),
        0);
  });

  test('a climb begun takes the setting as it is', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final setting in [false, true]) {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(towerPresenceProvider.notifier).setEnabled(setting);
      final run = await container
          .read(towerProvider.notifier)
          .start(data: data, raceId: 'human', professionId: 'warrior', seed: 9);
      expect(run.presence, setting);
    }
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
    final row = find.byKey(const Key('tower_presence_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerPresenceProvider), isFalse);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerPresenceProvider), isTrue);
  });
}
