// The medieval packs with larger text at 360 x 640 (French): every pack inside
// the screen and Narrative's purse line whole (a second test in a file leaks
// the first's state, so it has its own file).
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

  testWidgets('with larger text at 360 x 640 the packs and their lines fit',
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
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: const TowerFloorScreen()),
    ));
    await settleRounds(tester, rounds: 30, realMs: 20);
    for (var i = 0; i < 3; i++) {
      final r = tester.getRect(find.byKey(Key('tower_pouch_$i')));
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(360), reason: 'pack $i inside');
    }
    // No words under the resting packs (the user, 29 December): what a pack
    // holds is said once, over Take, when it is lifted.
    expect(find.textContaining('petit équipement'), findsNothing);
    await tester.tap(find.byKey(const Key('tower_pouch_2')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    final line = find.byKey(const Key('tower_pouch_line'));
    expect(line, findsOneWidget);
    final lr = tester.getRect(line);
    expect(lr.left, greaterThanOrEqualTo(0));
    expect(lr.right, lessThanOrEqualTo(360), reason: 'the line fits at x1.3');
    expect(find.textContaining('petit équipement'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
