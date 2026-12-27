// "Climb again, same hero" after a Green Descent starts a new descent, not a
// climb of the Tower (#1759, 2.10.435).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  tearDown(() => descentOverride = null);

  testWidgets('after a descent, the same hero goes down again', (tester) async {
    mockTts();
    descentOverride = true;
    final progress = const TowerProgress().copyWith(
      marks: 1,
      bestFloor: 30,
      runs: 2,
      wins: 1,
    );
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerMarksPrefsKey: jsonEncode(progress.toJson()),
    });
    usePhone(tester, const Size(412, 860));
    final data = towerDataFromAssets();
    final run = descentStart(
      seed: 3,
      raceId: 'orc',
      professionId: 'rogue',
      data: data,
    ).copyWith(floor: 3, status: TowerStatus.dead);
    expect(run.isDescent, isTrue);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerEndScreen(run: run, progress: progress),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final same = find.byKey(const Key('tower_end_again_same'));
    expect(same, findsOneWidget);
    expect(
      find.text('Go down again, same hero'),
      findsOneWidget,
      reason: 'the button says the descent',
    );
    await tester.ensureVisible(same);
    await tester.tap(same, warnIfMissed: false);
    await settle();
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < 40 && prefs.getString(towerRunPrefsKey) == null; i++) {
      await settle();
    }
    final saved = TowerRun.fromJson(
      jsonDecode(prefs.getString(towerRunPrefsKey)!) as Map<String, dynamic>,
    );
    expect(saved.isDescent, isTrue, reason: 'a new descent, not the Tower');
    expect(saved.floor, 1);
    expect(saved.raceId, 'orc');
    expect(saved.professionId, 'rogue');
  });
}
