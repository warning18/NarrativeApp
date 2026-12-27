// Caps ride their pieces on the Tower's real screens (user, 2 Dec 2026): for
// every piece that rests snow on its top edge, whatever can be seen of it
// (SnowPiece.snowSight: not hidden, not clipped away) has its edge on its
// element's painted top edge (give or take the frame's ragged 10 px) and no
// wider than it, on the door, the marks screen, a floor's card table and the
// end screen, at 360 x 780 French and 412 x 860 English, at rest and after
// scrolling.
import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'support/snow_sweep.dart';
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

final _full = TowerProgress(
  marks: 214,
  bestFloor: 23,
  runs: 9,
  wins: 3,
  heatWon: 1,
  unlocked: {for (final u in towerUnlocks) u.id},
  perks: const {'purse', 'early_word'},
  worn: const ['purse'],
);

void main() {
  testWidgets('every visible snow cap sits on its piece\'s top edge', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadFrameMargins);
    towerSkyOverride = const TowerSky(WeatherKind.snow);
    addTearDown(() => towerSkyOverride = null);
    final problems = <String>[];
    var seenPieces = 0;

    for (final (size, lang) in const [
      (Size(360, 780), AppLanguage.fr),
      (Size(412, 860), AppLanguage.en),
    ]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} ${lang.name}';
      usePhone(tester, size);

      Future<void> settle([int n = 12]) async {
        for (var i = 0; i < n; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      void sweep(String where) {
        final scaffold = find.byType(Scaffold).evaluate().last;
        final field = inkSnowFieldOf(scaffold);
        expect(field, isNotNull, reason: '$tag $where: no snow field');
        problems.addAll(sweepSnow(field!, '$tag $where', () => seenPieces++));
      }

      Future<void> open(
        String where,
        Widget screen, {
        Map<String, Object> prefs = const {},
        bool scroll = false,
      }) async {
        final initial = <String, Object>{
          'app_language': lang.name,
          'tutorial_enabled': false,
          ...prefs,
        };
        SharedPreferences.setMockInitialValues(initial);
        await tester.runAsync(() async {
          final p = await SharedPreferences.getInstance();
          await p.clear();
          for (final e in initial.entries) {
            final v = e.value;
            if (v is bool) await p.setBool(e.key, v);
            if (v is String) await p.setString(e.key, v);
          }
        });
        final c = ProviderContainer();
        addTearDown(c.dispose);
        await c.read(appLanguageProvider.notifier).setLanguage(lang);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              key: UniqueKey(),
              theme: buildAppTheme(
                c.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: screen,
            ),
          ),
        );
        await settle();
        final level = find.byType(LevelUpScreen);
        if (level.evaluate().isNotEmpty) {
          Navigator.of(tester.element(level)).pop();
          await settle();
        }
        sweep('$where, at rest');
        if (scroll) {
          final list = find.byType(Scrollable).evaluate().isEmpty
              ? null
              : find.byType(Scrollable).first;
          if (list != null) {
            for (final dy in [-160.0, -320.0, 240.0]) {
              await tester.drag(list, Offset(0, dy));
              await settle(3);
              sweep('$where, scrolled by $dy');
            }
          }
        }
      }

      await open(
        'the door',
        const TowerStartScreen(),
        scroll: true,
        prefs: {
          towerMarksPrefsKey: jsonEncode(_full.toJson()),
          towerRunPrefsKey: jsonEncode(
            _table()
                .copyWith(status: TowerStatus.climbing, offer: const [])
                .toJson(),
          ),
        },
      );
      await open(
        'the marks screen',
        const TowerMarksScreen(),
        scroll: true,
        prefs: {towerMarksPrefsKey: jsonEncode(_full.toJson())},
      );
      await open(
        'the card table',
        const TowerFloorScreen(),
        scroll: true,
        prefs: {towerRunPrefsKey: jsonEncode(_table().toJson())},
      );
      await open(
        'the end screen',
        TowerEndScreen(
          run: _table().copyWith(status: TowerStatus.dead, floor: 23),
          progress: _full,
          firstWinBonus: 20,
        ),
        scroll: true,
      );
    }
    expect(seenPieces, greaterThan(40), reason: 'the sweep saw too few pieces');
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
