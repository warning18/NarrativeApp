// QA guard (the user's note 25 of 9 December 2026, built by UX in v2.10.284):
// in the pouch hand a swipe up or a double tap OPENS a pouch, one tap only
// lifts it, and what opens is the pouch that was swiped or tapped. UX's two
// tests hold one pouch each, on rules 7; this runs the climb the game starts
// (live rules, the hand with its Take button on, as the player has it) for
// each of the three pouches and each gesture, and the gestures that must NOT
// open: one tap (however long it waits), two taps on two different pouches,
// a swipe down, a swipe sideways, a short upward drag.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() => towerPouchTakeOn = true);
  tearDown(() => towerPouchTakeOn = false);

  /// A floor won, its pouches face down in a hand of three.
  final base = guardWon(guardClimb(3, events: 0), 4);

  /// The saved run, read back from the preferences.
  Future<TowerRun> saved(WidgetTester tester) async {
    final raw = await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(towerRunPrefsKey);
    });
    return TowerRun.fromJson(jsonDecode(raw!) as Map<String, dynamic>);
  }

  Future<Rig152> open(WidgetTester tester) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/qa_pouch_gesture', AppLanguage.en);
    await rig.boot(runPrefs152(base), size: const Size(412, 860));
    await rig.openTower();
    await tester.tapAt(const Offset(5, 500));
    await rig.settle(10);
    expect(rig.has('tower_pouch_step'), isTrue, reason: 'no pouch step');
    expect(rig.has('tower_pouch_2'), isTrue, reason: 'a hand of three');
    return rig;
  }

  Finder pouch(int i) => find.byKey(Key('tower_pouch_$i'));

  test('the three pouches of the hand are three different pouches', () {
    final kinds = [
      for (var i = 0; i < 3; i++) towerOpenPouch(base, guardData, i).pouch,
    ];
    expect(kinds.toSet().length, 3, reason: 'pouches: $kinds');
  });

  for (var i = 0; i < 3; i++) {
    final want = towerOpenPouch(base, guardData, i).pouch;

    testWidgets('a swipe up opens the pouch $i, and that one ($want)', (
      tester,
    ) async {
      final rig = await open(tester);
      await tester.fling(pouch(i), const Offset(0, -300), 1500);
      await rig.settle(40);
      expect(
        rig.has('tower_pouch_step'),
        isFalse,
        reason: 'the swipe did not open pouch $i',
      );
      expect(
        (await saved(tester)).pouch,
        want,
        reason: 'a swipe on pouch $i opened another pouch',
      );
    });

    testWidgets('a double tap opens the pouch $i, and that one ($want)', (
      tester,
    ) async {
      final rig = await open(tester);
      await tester.tap(pouch(i));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(pouch(i));
      await rig.settle(40);
      expect(
        rig.has('tower_pouch_step'),
        isFalse,
        reason: 'the double tap did not open pouch $i',
      );
      expect(
        (await saved(tester)).pouch,
        want,
        reason: 'a double tap on pouch $i opened another pouch',
      );
    });
  }

  testWidgets(
      'one tap only lifts a pouch, however long it waits, and Take '
      'opens it', (tester) async {
    final rig = await open(tester);
    await tester.tap(pouch(1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
      await rig.settle(2);
    }
    expect(
      rig.has('tower_pouch_step'),
      isTrue,
      reason: 'one tap opened the pouch',
    );
    expect(
      rig.has('tower_pouch_take'),
      isTrue,
      reason: 'one tap did not lift it (no Take button)',
    );
    expect((await saved(tester)).pouch, isNull, reason: 'one tap opened it');
    expect(await rig.tapKey('tower_pouch_take'), isTrue);
    await rig.settle(30);
    expect(rig.has('tower_pouch_step'), isFalse, reason: 'Take did not open');
    expect(
      (await saved(tester)).pouch,
      towerOpenPouch(base, guardData, 1).pouch,
      reason: 'Take opened another pouch than the lifted one',
    );
  });

  testWidgets('what is not a swipe up or a double tap opens nothing', (
    tester,
  ) async {
    final rig = await open(tester);
    Future<void> stillClosed(String what) async {
      await rig.settle(30);
      expect(rig.has('tower_pouch_step'), isTrue, reason: '$what opened it');
      expect((await saved(tester)).pouch, isNull, reason: '$what opened it');
    }

    // Two taps on two different pouches are not a double tap.
    await tester.tap(pouch(0));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(pouch(1));
    await stillClosed('two taps on two pouches');

    await tester.fling(pouch(1), const Offset(0, 300), 1500);
    await stillClosed('a swipe down');

    await tester.fling(pouch(1), const Offset(300, 0), 1500);
    await stillClosed('a swipe sideways');

    await tester.drag(pouch(2), const Offset(0, -15));
    await stillClosed('a short upward drag');
  });
}
