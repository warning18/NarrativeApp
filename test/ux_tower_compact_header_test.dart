// The Tower's one-row fight header on a short phone (P3b, 2.10.457): under
// 700 px the foe's name and "Floor n" alone sit on the left of the app bar and
// the icon tiles beside them; on a tall phone the header is as it was.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('one row on a short phone, the usual two lines on a tall one',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final (size, scale, compact) in [
      (const Size(360, 640), 1.0, true),
      (const Size(320, 640), 1.3, true),
      (const Size(360, 740), 1.0, false),
    ]) {
      final data = towerDataFromAssets();
      final run = towerStart(
              seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: 5);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
          child: const MyApp()));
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
      final strip =
          tester.widget<Text>(find.byKey(const Key('fight_ground_strip')));
      final inBar = find.descendant(
          of: find.byType(AppBar),
          matching: find.byKey(const Key('fight_ground_strip')));
      if (compact) {
        expect(strip.data, 'Floor 5', reason: '$size: the floor alone');
        expect(inBar, findsOneWidget);
        expect(
            find.descendant(
                of: find.byType(AppBar),
                matching: find.byIcon(Icons.flag_outlined)),
            findsOneWidget,
            reason: '$size: the icon tiles are in the app bar');
      } else {
        expect(strip.data, startsWith('The Ashen Tower'));
        expect(
            find.descendant(
                of: find.byType(AppBar),
                matching: find.byIcon(Icons.flag_outlined)),
            findsNothing);
      }
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a pack of three is counted over the floor at every height',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final size in const [Size(360, 740), Size(360, 640)]) {
      final data = towerDataFromAssets();
      var run = towerStart(
          seed: 5, raceId: 'human', professionId: 'warrior', data: data);
      var pick = 5;
      for (var f = 1; f <= 30; f++) {
        final fl = towerFloorOf(run.copyWith(floor: f), data);
        if (fl.enemyIds.length == 3 && !fl.elitePack) {
          pick = f;
          break;
        }
      }
      run = run.copyWith(floor: pick, events: 0);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, size);
      await tester.pumpWidget(ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(1))],
          child: const MyApp()));
      Future<void> settle([int n = 8]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      Future<void> tapKey(String k) async {
        final f = find.byKey(Key(k));
        if (f.evaluate().isEmpty) return;
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first);
        await settle(10);
      }

      await settle(12);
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
      expect(
          find.descendant(
              of: find.byType(AppBar), matching: find.text('3 foes')),
          findsOneWidget,
          reason: '$size: the pack is counted');
      expect(
          tester.widget<Text>(find.byKey(const Key('fight_ground_strip'))).data,
          'Floor $pick',
          reason: '$size: the floor alone');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
