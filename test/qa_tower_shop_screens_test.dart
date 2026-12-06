// QA guard (B5 of docs/qa/tower-round-qa.md): the marks shop on the real
// screens, the saves behind it. With the tree bought (the perks and the trims
// are for sale only then): a perk bought with the marks in hand costs exactly
// its price, is owned and worn; the next one that the marks do not pay is
// refused and nothing is spent; a worn perk is put off and on by a tap; a trim
// is bought, shown, hidden by a second tap; the Ash trim is not for sale. Each
// step is read back from the saved record, not from the screen.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_old_rules.dart';

Future<TowerProgress> _saved() async {
  final prefs = await SharedPreferences.getInstance();
  return TowerProgress.fromJson(
      jsonDecode(prefs.getString(towerMarksPrefsKey)!) as Map<String, dynamic>);
}

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  freshBundlePerTest();
  testWidgets(
      'the marks shop buys, refuses, wears and shows on the real screen',
      (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerMarksPrefsKey: jsonEncode(towerAllUnlocked
          .copyWith(marks: 100, bestFloor: 12, runs: 5, wins: 1)
          .toJson()),
    });
    // Tall, so that every shop row is on the screen (the layout is not under test).
    usePhone(tester, const Size(412, 2000));
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerMarksScreen())));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(String key) async {
      final f = find.byKey(Key(key));
      expect(f, findsOneWidget, reason: 'no "$key" on the screen');
      await tester.ensureVisible(f);
      await tester.tap(f);
      await settle();
    }

    await settle();
    expect((await _saved()).treeFull, isTrue,
        reason: 'the tree must be full for the shop to open');
    final purse = towerPerkOf(towerPerkPurse)!;
    final fourth = towerPerkOf(towerPerkFourthCard)!;

    // The perks tab: buy the purse perk (40) with 100 marks.
    await tap('tower_marks_tab_1');
    await tap('tower_perk_$towerPerkPurse');
    var p = await _saved();
    expect(p.marks, 100 - purse.cost, reason: 'the purse perk costs its price');
    expect(p.perks, contains(towerPerkPurse));
    expect(p.worn, [towerPerkPurse], reason: 'a perk bought is worn at once');

    // The fourth-card perk (70) is not paid by 60 marks: refused, nothing spent.
    await tap('tower_perk_$towerPerkFourthCard');
    p = await _saved();
    expect(p.marks, 100 - purse.cost, reason: 'a refused buy spends nothing');
    expect(p.perks, isNot(contains(towerPerkFourthCard)));
    expect(fourth.cost, greaterThan(p.marks));

    // A worn perk is taken off by a tap, and put on by another.
    await tap('tower_perk_$towerPerkPurse');
    p = await _saved();
    expect(p.worn, isEmpty);
    expect(p.perks, contains(towerPerkPurse), reason: 'off is not sold');
    await tap('tower_perk_$towerPerkPurse');
    expect((await _saved()).worn, [towerPerkPurse]);
    expect((await _saved()).marks, 100 - purse.cost);

    // The looks tab: a trim is bought (10), shown, hidden by a second tap.
    await tap('tower_marks_tab_2');
    await tap('tower_trim_moth');
    p = await _saved();
    expect(p.marks, 100 - purse.cost - 10);
    expect(p.trims, contains('moth'));
    expect(p.trim, 'moth', reason: 'a trim bought is shown');
    await tap('tower_trim_moth');
    p = await _saved();
    expect(p.trim, isNull, reason: 'a second tap shows none');
    expect(p.trims, contains('moth'));
    expect(p.marks, 100 - purse.cost - 10, reason: 'showing costs nothing');

    // The Ash trim is earned, never sold.
    await tap('tower_trim_ash');
    p = await _saved();
    expect(p.trims, isNot(contains('ash')));
    expect(p.marks, 100 - purse.cost - 10);
  });
}
