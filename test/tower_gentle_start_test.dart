// A gentler start (tower_gentle_start.dart; the user's "all recommended" of
// 4 December 2026): the blow cap on floors 1 to 10, the foe dice read, and
// the new-player trials and calling mastery on by default.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_early.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_gentle_start.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_pace.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('on by default: the new-player trials, the blow cap and mastery', () {
    expect([
      towerMageManaOn,
      towerEarlyDieOn,
      towerOneStatCardOn,
      towerShortWardensOn,
      towerEarlyEmbersOn,
      towerCheapMerchantOn,
      towerBlowCapOn,
      towerMasteryOn,
    ], everyElement(isTrue));
    final run = towerStart(
        seed: 1, raceId: 'human', professionId: 'warrior', data: data);
    expect(run.blowCap, isTrue);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.blowCap, isTrue);
    // A save from before: no cap.
    final old = run.toJson()..remove('blowCap');
    expect(TowerRun.fromJson(old).blowCap, isFalse);
  });

  test('the blow cap: 30% of max health on floors 1 to 10', () {
    expect(towerBlowCapOf(1, on: true), towerBlowCapShare);
    expect(towerBlowCapOf(10, on: true), .30);
    expect(towerBlowCapOf(11, on: true), isNull);
    expect(towerBlowCapOf(3, on: false), isNull);
  });

  test('the foe dice read: +5 on floors 1-10, +3 on 11-20, none above', () {
    expect([1, 10, 11, 20, 21, 30].map(towerFoeDiceReadOf), [5, 5, 3, 3, 0, 0]);
  });

  test('the fight is given both (TowerFloor.modifiersFor)', () {
    final floors = towerFloorsFor(1, data.enemies);
    final early = floors[2].modifiersFor('warrior',
        blowCap: towerBlowCapOf(3, on: true),
        foeDiceRead: towerFoeDiceReadOf(3));
    expect(early.towerBlowCap, towerBlowCapShare);
    expect(early.foeDiceRead, 5);
    final late = floors[24].modifiersFor('warrior');
    expect(late.towerBlowCap, isNull);
    expect(late.foeDiceRead, 0);
  });

  test('the words', () {
    for (final key in [
      'tower_blow_cap_setting_title',
      'tower_blow_cap_setting_desc',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  testWidgets('the blow cap\'s Settings row turns it off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_blow_cap_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerBlowCapProvider), isTrue);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerBlowCapProvider), isFalse);
  });
}
