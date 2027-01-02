// QA: on every new background of the Tower's fights, each foe's feet are
// inside the floor, never on the line where it meets the wall nor above it
// (the user, 2 January 2027), and hero, foes, plates and die keep clear of
// each other, on a small phone and on a tall one.
//
// The wall's foot is read by eye here, plate by plate, on the picture itself
// (not taken from the app's table, which could be wrong the same way).
// Three foes (one standing, one floating, one low) on every background; one
// and two on the first only, the page placing them the same on all.
// QA_FEET_ALL=1 plays every group on every background;
// QA_FEET_SHOTS=<folder> keeps the pictures.
import 'dart:io';
import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightDieRow, FightFoePlate, FightHeroPlate;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_plates.dart';
import 'package:narrative_data_app/widgets/tower_brutal_plates.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// The lowest row (of 640) where a wall, a step or a statue still stands
/// across the middle of the picture, where the foes are.
const _wallFoot = {
  'roots_crushing': 432,
  'roots_vast': 410,
  'wells_crushing': 427,
  'wells_vast': 414,
  'galleries_crushing': 390,
  'galleries_vast': 412,
  'shaft_crushing': 400,
  'shaft_vast': 453,
  'outerwall_crushing': 432,
  'outerwall_vast': 416,
  'crown_crushing': 492,
  'crown_vast': 418,
};

/// The older pictures (rows of 320, drawn to cover the page): the Green
/// Descent, with who stands there at the most. Its floors run far back: their row is where the walls beside the
/// path end, for the gardener the edge of his glade.
const _older = <(String, int, bool, List<String>), int>{
  ('gen_d1', 7, true, ['cultist_acolyte', 'void_hound']): 150,
  ('gen_d2', 12, true, ['descent_bone_keeper']): 150,
  ('gen_d3', 13, true, ['cultist_acolyte', 'void_hound']): 150,
  ('gen_d4', 19, true, ['cultist_acolyte', 'void_wisp', 'void_hound']): 150,
  ('descent_gardener', 24, true, ['descent_gardener']): 190,
};

/// The causeway of the Descent's last halls runs over a void: its two edges,
/// in columns of 180 at rows 150 and 220.
const _causeway = ((40, 140), (15, 162));

/// The giants' scenes: no floor line of their own, nobody over another.
const _giants = [
  (15, false, 'tower_lantern_giant'),
  (20, false, 'claimant_morrow'),
  (25, false, 'tower_banner_shroud'),
  (30, false, 'void_sovereign'),
  (18, true, 'descent_waking_finger'),
];

/// How far past the wall's foot the feet are at the least, in rows.
const _inside = 8.0;

const _groups = [
  ['inquisition_soldier'],
  ['harbor_rat', 'angel_sentinel'],
  ['cultist_acolyte', 'void_wisp', 'void_hound'],
];

String _name(String asset) => asset.split('/').last.split('.').first;

void main() {
  final shots = Platform.environment['QA_FEET_SHOTS'];
  final all = Platform.environment['QA_FEET_ALL'] == '1';
  final floors = <String, int>{
    for (var f = 30; f > 0; f--)
      if (towerBrutalFightPlate(f) case final asset?) asset: f,
  };
  setUpAll(loadAppFonts);

  test('every new fight background has its wall read', () {
    expect(floors.keys.map(_name).toSet(), _wallFoot.keys.toSet());
  });

  Rect rectOf(Element e) {
    final box = e.renderObject! as RenderBox;
    return MatrixUtils.transformRect(
        box.getTransformTo(null), Offset.zero & box.size);
  }

  List<Rect> keyedRects(String start) => [
        for (final e in find
            .byWidgetPredicate((w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(start))
            .evaluate())
          rectOf(e),
      ];

  /// What lies over what, or off the page, among [parts].
  List<String> tangled(String title, Map<String, Rect> parts, Size size) {
    final out = <String>[];
    final page = (Offset.zero & size).inflate(1);
    final placed = parts.entries.toList();
    for (final (i, a) in placed.indexed) {
      if (page.expandToInclude(a.value) != page) {
        out.add('$title: ${a.key} leaves the page (${a.value})');
      }
      for (final b in placed.skip(i + 1)) {
        // The hero's plate is at his shoulder by design.
        if ({a.key, b.key}.containsAll({'figure hero', 'plate hero'})) {
          continue;
        }
        final over = a.value.intersect(b.value);
        if (over.width > 1 && over.height > 1) {
          out.add('$title: ${a.key} and ${b.key} share '
              '${over.width.round()}x${over.height.round()}');
        }
      }
    }
    return out;
  }

  Rect dieRect() {
    final row = find.byType(FightDieRow).evaluate().first;
    final die = (row.widget as FightDieRow).dieSize;
    return Rect.fromCenter(center: rectOf(row).center, width: die, height: die);
  }

  /// The page's figures, plates and die.
  Map<String, Rect> partsOf(List<Rect> figures) => {
        for (final (i, f) in figures.indexed) 'figure $i': f.deflate(1),
        'figure hero': keyedRects('simple_hero').first,
        for (final (i, e) in find.byType(FightFoePlate).evaluate().indexed)
          'plate $i': rectOf(e),
        'plate hero': rectOf(find.byType(FightHeroPlate).evaluate().first),
        'die': dieRect(),
      };

  /// Who is not on the floor: [figures] by their feet, a flyer by its shadow.
  List<String> offFloor(String title, List<Rect> figures, int wall,
      double Function(double y) rowOf, double inside) {
    final shadows = keyedRects('foe_ground_shadow');
    final rows = [for (final f in figures) rowOf(f.bottom)];
    final low = rows.where((r) => r >= wall + inside).length;
    return [
      // A shadow lies flat: its far edge is clear of the wall.
      for (final s in shadows)
        if (rowOf(s.top) < wall)
          '$title: a shadow from row ${rowOf(s.top).round()}, '
              'the wall ends at $wall',
      if (low + shadows.length < figures.length)
        '$title: ${figures.length - low - shadows.length} foe(s) off the floor '
            '(${[for (final r in rows) r.round()]}, the wall ends at $wall)',
    ];
  }

  for (final size in const [Size(360, 640), Size(384, 832)]) {
    final at = '${size.width.round()}x${size.height.round()}';
    testWidgets('feet on the floor, nobody over another, $at', (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final wrong = <String>[];
      for (final MapEntry(key: asset, value: floor) in [
        ...floors.entries,
        // The first guardian's floor: its zone's immense hall, darker (2.10.571).
        if (towerBrutalFightPlate(5) case final hall?) MapEntry(hall, 5),
      ]) {
        final plate = _name(asset);
        for (final ids
            in all || asset == floors.keys.last ? _groups : [_groups.last]) {
          final title = '$plate, ${ids.length} foe(s)';
          final scene = await openStill(
              tester,
              Still('$at-$plate-${ids.length}', (_) async {},
                  floor: floor,
                  faces: [attack()],
                  foes: [for (final id in ids) (id, foe(id, health: 90))]),
              AppLanguage.fr,
              shots ?? '',
              size: size);
          await scene.roll();
          if (shots != null) await scene.shot('feet', ratio: 1);

          // A page's height as a row of the picture (fit to width).
          final back =
              rectOf(find.byKey(const Key('fight_backdrop')).evaluate().first);
          final floorY = FightPlateImages.floorYs[asset];
          if (floorY == null) {
            wrong.add('$title: the background is not laid by its floor');
            continue;
          }
          double rowOf(double y) =>
              brutalPlateOf(asset)!.row +
              (y - back.top - floorY) * 360 / back.width;

          final figures = keyedRects('simple_foe_enemy_');
          if (figures.length != ids.length) {
            wrong.add('$title: ${figures.length} figures');
          }
          wrong
            ..addAll(
                offFloor(title, figures, _wallFoot[plate]!, rowOf, _inside))
            ..addAll(tangled(title, partsOf(figures), size));
        }
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 8)));

    testWidgets('the older pictures: feet on the floor, $at', (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final wrong = <String>[];
      for (final MapEntry(key: (plate, floor, descent, ids), value: wall)
          in _older.entries) {
        final scene = await openStill(
            tester,
            Still('$at-$plate', (_) async {},
                floor: floor,
                descent: descent,
                descentRun: descent,
                faces: [attack()],
                foes: [for (final id in ids) (id, foe(id, health: 90))]),
            AppLanguage.fr,
            shots ?? '',
            size: size);
        await scene.roll();
        if (shots != null) await scene.shot('feet', ratio: 1);
        expect(
            _name(tester
                .widget<FightPlateOverride>(
                    find.byType(FightPlateOverride).first)
                .asset),
            plate);
        final back = keyedRects('fight_backdrop').first;
        // Drawn to cover the page, from its middle (fight_backdrop.dart); or,
        // laid by its wall line as the new plates (floor 5, 2.10.569), fit to
        // width from its floor row.
        final asset = tester
            .widget<FightPlateOverride>(find.byType(FightPlateOverride).first)
            .asset;
        final laid = FightPlateImages.floorYs[asset];
        final k = max(back.width / 180, back.height / 320);
        double rowOf(double y) => laid != null && brutalPlateOf(asset) != null
            ? (brutalPlateOf(asset)!.row / 2) +
                (y - back.top - laid) * 180 / back.width
            : 160 + (y - back.center.dy) / k;
        double colOf(double x) => 90 + (x - back.center.dx) / k;
        final figures = keyedRects('simple_foe_enemy_');
        if (figures.length != ids.length) {
          wrong.add('$plate: ${figures.length} figures');
        }
        wrong
          ..addAll(offFloor(plate, figures, wall, rowOf, _inside / 2))
          ..addAll(tangled(plate, partsOf(figures), size));
        if (plate == 'gen_d4') {
          final ((l1, r1), (l2, r2)) = _causeway;
          for (final f in figures) {
            final t = (rowOf(f.bottom) - 150) / 70;
            final x = colOf(f.center.dx);
            if (x < l1 + (l2 - l1) * t || x > r1 + (r2 - r1) * t) {
              wrong.add('$plate: a foe stands over the void '
                  '(column ${x.round()}, row ${rowOf(f.bottom).round()})');
            }
          }
        }
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 4)));

    // The small phone is the tight one; the tall one on QA_FEET_ALL.
    if (!all && size.height > 700) continue;
    testWidgets('the giants\' scenes: nobody over another, $at',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final wrong = <String>[];
      for (final (floor, descent, id) in _giants) {
        final scene = await openStill(
            tester,
            Still('$at-$id', (_) async {},
                floor: floor,
                descent: descent,
                descentRun: descent,
                faces: [attack()],
                foes: [(id, foe(id, health: 90))]),
            AppLanguage.fr,
            shots ?? '',
            size: size);
        await scene.roll();
        if (shots != null) await scene.shot('giant', ratio: 1);
        expect(keyedRects('colossus_scene_'), hasLength(1), reason: id);
        wrong.addAll(tangled(
            id,
            {
              'hero': keyedRects('colossus_hero').first,
              'plate': keyedRects('enemy_slot_').first,
              'die': dieRect(),
            },
            size));
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
