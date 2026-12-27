// The end screen's "Climb again, same hero" (v2.10.63) starts the next climb
// with the same hero and Heat in one tap.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/tower_data.dart';

void main() {
  testWidgets('Climb again, same hero starts the next climb at once', (
    t,
  ) async {
    await t.runAsync(loadAppFonts);
    // Heat 2 is open on this record, so a new climb may take it.
    const record = TowerProgress(heatWon: 2);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerMarksPrefsKey: jsonEncode(record.toJson()),
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
    final ended = towerStart(
      seed: 5,
      raceId: 'dwarf',
      professionId: 'cleric',
      data: towerDataFromAssets(),
      heat: 2,
    ).copyWith(status: TowerStatus.dead, floor: 3);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(
            c.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: TowerEndScreen(
            run: ended,
            progress: const TowerProgress(),
            firstWinBonus: 0,
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.byKey(const Key('tower_end_again')),
      findsOneWidget,
      reason: 'the other-hero route stays',
    );
    final same = find.byKey(const Key('tower_end_again_same'));
    await t.ensureVisible(same);
    await t.pump();
    await t.tap(same);
    for (var i = 0; i < 30; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('tower_floor_label')), findsOneWidget);
    final run = c.read(towerProvider).value?.run;
    expect(run?.professionId, 'cleric');
    expect(run?.raceId, 'dwarf');
    expect(run?.heat, 2);
    expect(run?.status, TowerStatus.climbing);
  });
}
