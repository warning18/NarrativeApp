// QA guard (user feedback, v2.10.50): on the Tower's door the snow drift lay on
// full-width lines instead of on each element (the red "Climb" button is 71 px
// wide, its snow lay along 376 px of the screen: a white rule with nothing
// under it). Every piece that registers a snow edge (a SnowPiece of the
// screen's SnowField) must have the snow rest on what it draws: its edge lies
// within the span of the piece's painted element (a button, a panel's frame, a
// slanted picture, a tab) give or take the 16 px a slanted piece leans, the
// element is at least 16 px high (a rule or a divider holds no snow).
//
// The Tower's door, its marks screen (three tabs), a floor's card table, the
// stall and the end tally, on 320 x 568 French at 1.3x text and 412 x 860
// English, real fonts and the app's theme.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_shop.dart'
    show towerLooksTabOn;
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

/// The paper frame's ragged edge: the columns (in the sheet's pixels, median
/// over the middle half of its height) before its first and after its last
/// opaque pixel. The frame's box is wider than what it shows by this much (at
/// the painter's scale), and a drift on the box's edge hangs off the paper.
(double, double) _frameMargins = (0, 0);

Future<void> _loadFrameMargins() async {
  final bytes = File('assets/visuals/ink/ink_wideframe.png').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  final img = (await codec.getNextFrame()).image;
  final data = (await img.toByteData())!;
  final w = img.width, h = img.height;
  final left = <int>[], right = <int>[];
  for (var y = h ~/ 4; y < 3 * h ~/ 4; y++) {
    int a(int x) => data.getUint8((y * w + x) * 4 + 3);
    var l = 0;
    while (l < w && a(l) <= 40) {
      l++;
    }
    var r = 0;
    while (r < w && a(w - 1 - r) <= 40) {
      r++;
    }
    left.add(l);
    right.add(r);
  }
  left.sort();
  right.sort();
  _frameMargins = (
    left[left.length ~/ 2].toDouble(),
    right[right.length ~/ 2].toDouble(),
  );
}

/// What a piece paints: the box of every descendant that draws a fill, a
/// border, a picture or a custom paint of its own (the worn-paper marks and
/// the snow itself do not count), as one rect in screen coordinates.
Rect? _painted(RenderObject root) {
  Rect? union;
  void visit(RenderObject o) {
    if (o is RenderBox && o.hasSize) {
      final name = o is RenderCustomPaint
          ? '${o.painter.runtimeType} ${o.foregroundPainter.runtimeType}'
          : '';
      final draws =
          '${o.runtimeType}' == '_RenderColoredBox' ||
          o is RenderPhysicalShape ||
          o is RenderPhysicalModel ||
          o is RenderImage ||
          (o is RenderDecoratedBox &&
              (o.decoration is! BoxDecoration ||
                  (o.decoration as BoxDecoration).color != null ||
                  (o.decoration as BoxDecoration).border != null)) ||
          (o is RenderCustomPaint &&
              (o.painter != null || o.foregroundPainter != null) &&
              !name.contains('InkMarks') &&
              !name.contains('Snow'));
      if (draws) {
        final m = o.getTransformTo(null);
        var r = MatrixUtils.transformRect(m, Offset.zero & o.size);
        if (o is RenderCustomPaint && name.contains('_WideFramePainter')) {
          // What the paper shows, not the box its ragged edge sits in.
          final scale = (o.painter as dynamic).scale as double;
          r = Rect.fromLTRB(
            r.left + _frameMargins.$1 * scale,
            r.top,
            r.right - _frameMargins.$2 * scale,
            r.bottom,
          );
        }
        union = union == null ? r : union!.expandToInclude(r);
      }
    }
    o.visitChildren(visit);
  }

  root.visitChildren(visit);
  return union;
}

/// The first key found inside [e] (what a message names a piece by).
String _label(Element e) {
  String? found;
  void visit(Element x) {
    if (found == null && x.widget.key is ValueKey) found = '${x.widget.key}';
    if (found == null) x.visitChildren(visit);
  }

  e.visitChildren(visit);
  return found ?? '${(e.widget as InkWeatherPiece).child.runtimeType}';
}

void main() {
  setUp(() => towerLooksTabOn = true);
  tearDown(() => towerLooksTabOn = false);
  testWidgets('the Tower\'s snow rests on its elements, not on rules', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(_loadFrameMargins);
    // The floor's own sky (v2.10.53) is whatever the seed gives; this guard is
    // about snow, so the floors it opens are snowy.
    towerSkyOverride = const TowerSky(WeatherKind.snow);
    addTearDown(() => towerSkyOverride = null);
    final problems = <String>[];
    var pieces = 0;

    for (final (size, lang, scale) in const [
      (Size(320, 568), AppLanguage.fr, 1.3),
      (Size(412, 860), AppLanguage.en, 1.0),
    ]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} ${lang.name}';
      usePhone(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      Future<void> settle([int n = 12]) async {
        for (var i = 0; i < n; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> open(
        String where,
        Widget screen, {
        Map<String, Object> prefs = const {},
        Future<void> Function()? act,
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
        await act?.call();
        final scaffold = find.byType(Scaffold).evaluate().last;
        final field = inkSnowFieldOf(scaffold);
        expect(field, isNotNull, reason: '$tag $where: no snow field');
        var seen = 0;
        for (final piece in field!.pieces) {
          final edge = piece.snowEdge();
          if (edge == null) continue;
          seen++;
          pieces++;
          final state = piece as InkWeatherPieceState;
          final root = state.context.findRenderObject()!;
          final painted = _painted(root);
          final id = '$tag $where: piece ${_label(state.context as Element)}';
          if (painted == null) {
            problems.add('$id draws nothing under its snow');
            continue;
          }
          final left = edge.$1.dx < edge.$2.dx ? edge.$1.dx : edge.$2.dx;
          final right = edge.$1.dx < edge.$2.dx ? edge.$2.dx : edge.$1.dx;
          const lean = 1.5;
          if (left < painted.left - lean || right > painted.right + lean) {
            problems.add(
              '$id: the snow edge ${left.round()}-${right.round()} '
              '(${(right - left).round()} px) is wider than what it rests '
              'on, ${painted.left.round()}-${painted.right.round()} '
              '(${painted.width.round()} px)',
            );
          }
          if (painted.height < 16) {
            problems.add(
              '$id: a rule or a divider (${painted.height.round()}'
              ' px high) holds snow',
            );
          }
        }
        expect(seen, greaterThan(0), reason: '$tag $where: no snow edge seen');
      }

      // The door: marks panel, tab and button, a run to go on with, the
      // heat picker, the perk slot, Climb, the three bands.
      await open(
        'the door',
        const TowerStartScreen(),
        prefs: {
          towerMarksPrefsKey: jsonEncode(_full.toJson()),
          towerRunPrefsKey: jsonEncode(
            _table()
                .copyWith(status: TowerStatus.climbing, offer: const [])
                .toJson(),
          ),
        },
      );
      // The marks screen, each tab.
      await open(
        'the marks screen',
        const TowerMarksScreen(),
        prefs: {towerMarksPrefsKey: jsonEncode(_full.toJson())},
      );
      for (final tab in [1, 2]) {
        await open(
          'the marks screen tab $tab',
          const TowerMarksScreen(),
          prefs: {towerMarksPrefsKey: jsonEncode(_full.toJson())},
          act: () async {
            await tester.tap(find.byKey(Key('tower_marks_tab_$tab')));
            await settle();
          },
        );
      }
      // A floor's card table.
      await open(
        'the card table',
        const TowerFloorScreen(),
        prefs: {towerRunPrefsKey: jsonEncode(_table().toJson())},
        act: () async {
          // The spoils sheet first, then the cards.
          final take = find.text(lang == AppLanguage.fr ? 'Prendre' : 'Take');
          if (take.evaluate().isNotEmpty) {
            await tester.tap(take.first);
            await settle();
          }
          final level = find.byType(LevelUpScreen);
          if (level.evaluate().isNotEmpty) {
            Navigator.of(tester.element(level)).pop();
            await settle();
          }
        },
      );
      // The end tally.
      await open(
        'the end tally',
        TowerEndScreen(
          run: _table().copyWith(status: TowerStatus.dead, floor: 23),
          progress: _full,
          firstWinBonus: 20,
        ),
      );
      // The end of a short climb by a new hero (a fight left at floor 2).
      await open(
        'the end of a short climb',
        TowerEndScreen(
          run: _table().copyWith(status: TowerStatus.dead, floor: 2),
          progress: const TowerProgress(),
          firstWinBonus: 0,
        ),
      );
      // The same, when the fight was left (the app closed mid-fight).
      await open(
        'the end of a fight left',
        TowerEndScreen(
          run: _table().copyWith(status: TowerStatus.dead, floor: 2),
          progress: const TowerProgress(marks: 1, bestFloor: 2, runs: 1),
          fightLeft: true,
        ),
      );
    }
    expect(pieces, greaterThan(30), reason: 'the sweep saw too few pieces');
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
