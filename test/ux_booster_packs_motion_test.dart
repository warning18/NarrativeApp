// Reduce Motion (the phone's setting): a pack taken opens straight to its
// cards, no unlacing, no zoom (a second test in a file leaks the first's state, so
// it has its own file).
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
    show towerPouchTakeOn, towerPouchUnlaceOn;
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
    towerPouchUnlaceOn = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerPouchTakeOn = false;
    towerPouchUnlaceOn = false;
  });

  testWidgets(
      'with Reduce Motion a pack opens straight to its cards, no unlacing',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 7,
        data: data);
    final run = towerAfterFight(start.copyWith(floor: 3), data,
        won: true, healthLeft: start.health);
    SharedPreferences.setMockInitialValues({
      'app_language': 'fr',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 640));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
          theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light)),
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!),
          home: const TowerFloorScreen()),
    ));
    await settleRounds(tester, rounds: 30, realMs: 20);
    expect(find.byKey(const Key('tower_pouch_step')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_pouch_1')));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byKey(const Key('tower_pouch_1')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('tower_pouch_unlace')), findsNothing,
        reason: 'no unlacing under Reduce Motion');
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_pouch_step')), findsNothing);
    expect(find.byKey(const Key('tower_card_0')), findsOneWidget,
        reason: 'its cards are on the table');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
