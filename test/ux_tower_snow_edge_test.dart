// The snow rests inside what is painted (user feedback, v2.10.50 and v2.10.58:
// "still some snow off the panels"). Art's wide frame has a ragged border with
// a clear margin; the drift on a paper panel used to span the whole box, so it
// overhung the panel by ten pixels or more at both ends. Now it starts and ends
// inside the frame's outermost painted point, a few pixels in from the corners.
// With UX_SHOTS=<folder> it also draws the end screen, the door and a floor.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

final _data = towerDataFromAssets();

TowerRun _table() =>
    towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: _data,
    ).copyWith(
      floor: 5,
      coins: 20,
      status: TowerStatus.choosing,
      offer: const [
        TowerReward(TowerRewardKind.skill, id: 'second_wind'),
        TowerReward(TowerRewardKind.skill, id: 'shadow_step'),
        TowerReward(TowerRewardKind.skill, id: 'void_blast'),
      ],
    );

const _progress = TowerProgress(
  marks: 1,
  bestFloor: 2,
  runs: 1,
  wins: 0,
  heatWon: 0,
  unlocked: {},
  perks: {},
  worn: [],
);

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('the drift on a paper panel stays inside its painted frame', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    towerSkyOverride = const TowerSky(WeatherKind.snow);
    addTearDown(() => towerSkyOverride = null);
    usePhone(tester, const Size(412, 860));
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
    });
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
    final key = GlobalKey();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(
            c.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: RepaintBoundary(
            key: key,
            child: TowerEndScreen(
              run: _table().copyWith(status: TowerStatus.dead, floor: 2),
              progress: _progress,
              firstWinBonus: 0,
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The panels whose drift rests on a painted paper frame: every one stays
    // inside its frame.
    int checkPanels() {
      final scaffold = find.byType(Scaffold).evaluate().last;
      final field = inkSnowFieldOf(scaffold)!;
      var panels = 0;
      for (final piece in field.pieces) {
        final state = piece as InkWeatherPieceState;
        final edge = piece.snowEdge();
        if (edge == null || state.widget.edgeInset == null) continue;
        panels++;
        final box = state.context.findRenderObject()! as RenderBox;
        final rect = MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        );
        // The frame's outermost painted points (its 160 px sheet at 0.5): 4 px
        // from the left edge of the sheet, 9 from the right: 2 and 4.5 dp.
        expect(
          edge.$1.dx,
          greaterThanOrEqualTo(rect.left + 2 + 4),
          reason: 'the drift starts a few px inside the frame',
        );
        expect(
          edge.$2.dx,
          lessThanOrEqualTo(rect.right - 4.5 - 4),
          reason: 'and ends a few px inside it',
        );
      }
      return panels;
    }

    // The end screen is dark slabs now (v2.10.171): no paper frame there.
    expect(checkPanels(), 0, reason: 'the end screen has no paper panel');
    expect(find.text('You earn 1 Ash Mark.'), findsOneWidget);
    expect(find.textContaining('1 Ash Mark ·'), findsOneWidget);
    expect(
      find.textContaining('1 Ash Marks'),
      findsNothing,
      reason: 'one mark is never "1 Ash Marks"',
    );

    // The marks screen keeps its paper panel: the drift stays in its frame.
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerMarksPrefsKey: jsonEncode(_progress.toJson()),
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(
            c.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: const TowerMarksScreen(),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(checkPanels(), greaterThanOrEqualTo(1));
  });

  for (final (name, screen, prefs) in <(String, Widget, Map<String, Object>)>[
    (
      'end',
      TowerEndScreen(
        run: _table().copyWith(status: TowerStatus.dead, floor: 2),
        progress: _progress,
        firstWinBonus: 0,
      ),
      const {},
    ),
    (
      'door',
      const TowerStartScreen(),
      {towerMarksPrefsKey: jsonEncode(_progress.toJson())},
    ),
    (
      'floor',
      const TowerFloorScreen(),
      {towerRunPrefsKey: jsonEncode(_table().toJson())},
    ),
  ]) {
    testWidgets('picture: $name', skip: shots == null, (tester) async {
      await tester.runAsync(loadAppFonts);
      towerSkyOverride = const TowerSky(WeatherKind.snow);
      addTearDown(() => towerSkyOverride = null);
      usePhone(tester, const Size(412, 860));
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tutorial_enabled': false,
        ...prefs,
      });
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: buildAppTheme(
              c.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: RepaintBoundary(key: key, child: screen),
          ),
        ),
      );
      for (var i = 0; i < 16; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      final level = find.byType(LevelUpScreen);
      if (level.evaluate().isNotEmpty) {
        Navigator.of(tester.element(level)).pop();
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      // Time for the drift to build up.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      await tester.runAsync(() async {
        final r =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await r.toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    });
  }
}
