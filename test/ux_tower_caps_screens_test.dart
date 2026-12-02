// Caps ride their pieces on the Tower's real screens (user, 2 Dec 2026): for
// every piece that rests snow on its top edge, whatever can be seen of it
// (SnowPiece.snowSight: not hidden, not clipped away) has its edge on its
// element's painted top edge (give or take the frame's ragged 10 px) and no
// wider than it, on the door, the marks screen, a floor's card table and the
// end screen, at 360 x 780 French and 412 x 860 English, at rest and after
// scrolling.
import 'dart:convert';
import 'dart:math' as math;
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
    towerStart(seed: 5, raceId: 'human', professionId: 'warrior', data: _data)
        .copyWith(
            floor: 5,
            coins: 20,
            status: TowerStatus.choosing,
            offer: const [
          TowerReward(TowerRewardKind.skill, id: 'second_wind'),
          TowerReward(TowerRewardKind.skill, id: 'shadow_step'),
          TowerReward(TowerRewardKind.skill, id: 'void_blast'),
        ]);

final _full = TowerProgress(
    marks: 214,
    bestFloor: 23,
    runs: 9,
    wins: 3,
    heatWon: 1,
    unlocked: {for (final u in towerUnlocks) u.id},
    perks: const {'purse', 'early_word'},
    worn: const ['purse']);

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
  _frameMargins =
      (left[left.length ~/ 2].toDouble(), right[right.length ~/ 2].toDouble());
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
      final draws = '${o.runtimeType}' == '_RenderColoredBox' ||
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
          r = Rect.fromLTRB(r.left + _frameMargins.$1 * scale, r.top,
              r.right - _frameMargins.$2 * scale, r.bottom);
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
  testWidgets('every visible snow cap sits on its piece\'s top edge',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(_loadFrameMargins);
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
              () => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      void sweep(String where) {
        final scaffold = find.byType(Scaffold).evaluate().last;
        final field = inkSnowFieldOf(scaffold);
        expect(field, isNotNull, reason: '$tag $where: no snow field');
        for (final piece in field!.pieces) {
          final edge = piece.snowEdge();
          if (edge == null) continue;
          final sight = piece.snowSight();
          // What the scope's painter skips is not on the screen.
          if (sight.alpha < 0.03) continue;
          final top = math.min(edge.$1.dy, edge.$2.dy);
          final bottom = math.max(edge.$1.dy, edge.$2.dy);
          final clip = sight.clip;
          if (clip != null &&
              !clip.overlaps(Rect.fromLTRB(math.min(edge.$1.dx, edge.$2.dx),
                  top - 12, math.max(edge.$1.dx, edge.$2.dx), bottom))) {
            continue;
          }
          seenPieces++;
          final state = piece as InkWeatherPieceState;
          final painted = _painted(state.context.findRenderObject()!);
          final id = '$tag $where: piece ${_label(state.context as Element)}';
          if (painted == null) continue;
          // The cap rests on the top of what is drawn: the edge lies within
          // a frame's ragged margin of it (and the sweep's earlier guard,
          // qa_tower_snow_zones_test, holds the width).
          if ((top - painted.top).abs() > 10 ||
              (bottom - painted.top).abs() > 14) {
            problems.add('$id: the cap is at y ${top.round()}, its element '
                'starts at ${painted.top.round()}');
          }
        }
      }

      Future<void> open(String where, Widget screen,
          {Map<String, Object> prefs = const {}, bool scroll = false}) async {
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
        await tester.pumpWidget(UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
                key: UniqueKey(),
                theme: buildAppTheme(
                    c.read(appPaletteProvider).schemeFor(Brightness.light)),
                home: screen)));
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

      await open('the door', const TowerStartScreen(), scroll: true, prefs: {
        towerMarksPrefsKey: jsonEncode(_full.toJson()),
        towerRunPrefsKey: jsonEncode(_table()
            .copyWith(status: TowerStatus.climbing, offer: const []).toJson()),
      });
      await open('the marks screen', const TowerMarksScreen(),
          scroll: true,
          prefs: {towerMarksPrefsKey: jsonEncode(_full.toJson())});
      await open('the card table', const TowerFloorScreen(),
          scroll: true,
          prefs: {towerRunPrefsKey: jsonEncode(_table().toJson())});
      await open(
          'the end screen',
          TowerEndScreen(
              run: _table().copyWith(status: TowerStatus.dead, floor: 23),
              progress: _full,
              firstWinBonus: 20),
          scroll: true);
    }
    expect(seenPieces, greaterThan(40), reason: 'the sweep saw too few pieces');
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
