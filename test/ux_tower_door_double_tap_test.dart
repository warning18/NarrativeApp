// The three-door choice (the user's note 23 of 9 December): one tap on a door
// selects it as before, a double tap takes it at once.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart'
    show towerProvider;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerDoorsOverride = true);
  tearDown(() => towerDoorsOverride = null);

  testWidgets('one tap selects a door, a double tap takes it', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 12,
      data: data,
    );
    final run = towerDealDoors(
      start.copyWith(floor: 4, doors: const [], status: TowerStatus.climbing),
    );
    expect(towerDoorPending(run), isTrue);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(run.toJson()),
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
    await settleRounds(tester, rounds: 25, realMs: 20);
    expect(find.byKey(const Key('tower_door_step')), findsOneWidget);
    // One tap: selected, the step stays.
    await tester.tap(find.byKey(const Key('tower_door_1')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('tower_door_step')), findsOneWidget);
    expect(container.read(towerProvider).value!.run!.doors, isEmpty);
    expect(find.byKey(const Key('tower_door_take')), findsOneWidget);
    // A second tap long after the first is one more single tap: nothing taken.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 450)),
    );
    await tester.tap(find.byKey(const Key('tower_door_1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(towerProvider).value!.run!.doors, isEmpty);
    // Two taps close together: taken at once.
    await tester.tap(find.byKey(const Key('tower_door_2')));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byKey(const Key('tower_door_2')));
    await settleRounds(tester, rounds: 25, realMs: 20);
    final doors = container.read(towerProvider).value!.run!.doors;
    expect(doors, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
}
