// A table with no card left says so: no "Choose one reward", and a real Continue button (the user's screenshot of 9 December).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show towerPouchTakeOn;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    towerPouchOverride = true;
    towerPouchTakeOn = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerPouchTakeOn = false;
  });

  testWidgets('an empty table offers Continue, not a choice', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    final run = towerAfterFight(
      start.copyWith(floor: 3),
      data,
      won: true,
      healthLeft: start.health,
    );
    expect(run.atPouchStep, isTrue);
    final empty = towerOpenPouch(run, data, 0).copyWith(offer: const []);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(empty.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.en);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            container.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: const TowerFloorScreen(),
        ),
      ),
    );
    Future<void> settle([int n = 30]) =>
        settleRounds(tester, rounds: n, realMs: 20);
    await settle();
    expect(find.text('Choose one reward'), findsNothing);
    expect(find.byKey(const Key('tower_cleared')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('tower_refuse')),
        matching: find.text('Continue the climb'),
      ),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
