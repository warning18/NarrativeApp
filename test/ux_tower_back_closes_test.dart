// The system Back button on the Tower's floor (QA's #1618, v2.10.344): it
// closes what is laid over the floor first (the arrival pop-in, an open tab)
// and leaves the floor on the press after, instead of going straight out from
// under them.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 3,
    raceId: 'human',
    professionId: 'warrior',
    rules: 4,
    data: data,
    events: 0,
  );
  // Heat 2 curses the floor: its arrival pop-in shows.
  final run = TowerRun.fromJson({...start.toJson(), 'heat': 2});

  Future<void> open(WidgetTester tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  key: const Key('back_test_open'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TowerFloorScreen(),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('back_test_open')));
    await settleRounds(tester, rounds: 8, realMs: 20);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settleRounds(tester, rounds: 6, realMs: 20);
  }

  testWidgets('Back closes the arrival pop-in, then leaves the floor', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('tower_arrival')), findsOneWidget);
    await back(tester);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
    expect(
      find.byType(TowerFloorScreen),
      findsOneWidget,
      reason: 'the first Back only closed the pop-in',
    );
    await back(tester);
    expect(
      find.byType(TowerFloorScreen),
      findsNothing,
      reason: 'the second Back leaves the floor',
    );
  });

  testWidgets('Back closes an open tab before the arrival and the floor', (
    tester,
  ) async {
    await open(tester);
    await tester.tapAt(const Offset(180, 700));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsOneWidget);
    await back(tester);
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsNothing);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
    await back(tester);
    expect(find.byType(TowerFloorScreen), findsNothing);
  });
}
