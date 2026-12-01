// QA guard: a second testWidgets in a file that opens the Tower works. The
// Tower's tables load lazily through the shared rootBundle; a load started in
// the first test's fake-async zone was cached and the second test waited on
// "Still gathering the pages..." for ever, which is why the Tower's scenario
// files ran everything in one test. freshBundlePerTest (test/support/
// bundle.dart) empties the bundle before each test; this fails if that stops
// working (the first test passing and the second hanging is the sign).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

Future<void> _openFloor(WidgetTester tester) async {
  mockTts();
  final run = towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          data: towerDataFromAssets())
      .copyWith(floor: 3);
  SharedPreferences.setMockInitialValues({
    'app_language': 'en',
    'tutorial_enabled': false,
    towerRunPrefsKey: jsonEncode(run.toJson()),
  });
  usePhone(tester, const Size(412, 860));
  await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())));
  for (var i = 0; i < 8; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.textContaining('Still gathering'), findsNothing,
      reason: 'the Tower is still loading its pages');
  expect(find.textContaining('Floor 3'), findsWidgets);
}

void main() {
  freshBundlePerTest();
  testWidgets('the Tower opens in the first test', _openFloor);
  testWidgets('and in the second', _openFloor);
  testWidgets('and in the third', _openFloor);
}
