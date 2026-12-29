// A tap while a packet opens skips straight to its cards (v2.10.457).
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
import 'package:narrative_data_app/screens/tower/tower_motion.dart'
    show TowerCardsRise;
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

  testWidgets('a tap while a packet opens skips straight to its cards',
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
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
          theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light)),
          home: const TowerFloorScreen()),
    ));
    Future<void> settle([int n = 30]) =>
        settleRounds(tester, rounds: n, realMs: 20);
    await settle();
    expect(find.byKey(const Key('tower_pouch_skip')), findsNothing,
        reason: 'no skip layer before a packet is taken');
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_pouch_skip')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_pouch_skip')));
    // The cards fade in: for the first beat they let a tap through, so the
    // tap that skipped can never take one by accident.
    await tester.pump(const Duration(milliseconds: 50));
    IgnorePointer guard() => tester.widget<IgnorePointer>(find
        .descendant(
            of: find.byType(TowerCardsRise),
            matching: find.byType(IgnorePointer))
        .first);
    expect(guard().ignoring, isTrue,
        reason: 'the hand ignores taps while it rises');
    // The opening is cut: a few frames, and the offer's cards are up.
    await settle(6);
    expect(find.byKey(const Key('tower_pouch_step')), findsNothing,
        reason: 'the skip jumped to the hand-off');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
