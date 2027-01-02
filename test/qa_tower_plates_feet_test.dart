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

  for (final size in const [Size(360, 640), Size(384, 832)]) {
    final at = '${size.width.round()}x${size.height.round()}';
    testWidgets('feet on the floor, nobody over another, $at', (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final wrong = <String>[];
      for (final MapEntry(key: asset, value: floor) in floors.entries) {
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

          final figures = {
            for (final e in find
                .byWidgetPredicate((w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>)
                        .value
                        .startsWith('simple_foe_enemy_'))
                .evaluate())
              (e.widget.key! as ValueKey<String>).value: rectOf(e),
          };
          if (figures.length != ids.length) {
            wrong.add('$title: ${figures.length} figures');
          }
          // Who flies or floats stands by its shadow.
          final shadows = [
            for (final e
                in find.byKey(const Key('foe_ground_shadow')).evaluate())
              rectOf(e),
          ];
          final feet = {
            for (final MapEntry(:key, :value) in figures.entries)
              key: value.bottom,
          };
          final low = feet.values
              .where((y) => rowOf(y) >= _wallFoot[plate]! + _inside)
              .length;
          // A shadow lies flat: its far edge is clear of the wall.
          for (final s in shadows) {
            if (rowOf(s.top) < _wallFoot[plate]!) {
              wrong.add('$title: a shadow from row ${rowOf(s.top).round()}, '
                  'the wall ends at ${_wallFoot[plate]}');
            }
          }
          if (low + shadows.length < ids.length) {
            wrong.add('$title: ${ids.length - low - shadows.length} foe(s) '
                'off the floor (${[
              for (final y in feet.values) rowOf(y).round()
            ]}, the wall ends at ${_wallFoot[plate]})');
          }

          final parts = <String, Rect>{
            for (final MapEntry(:key, :value) in figures.entries)
              'figure $key': value.deflate(1),
            'figure hero':
                rectOf(find.byKey(const Key('simple_hero')).evaluate().first),
            for (final (i, e) in find.byType(FightFoePlate).evaluate().indexed)
              'plate $i': rectOf(e),
            'plate hero': rectOf(find.byType(FightHeroPlate).evaluate().first),
          };
          final row = find.byType(FightDieRow).evaluate().first;
          final die = (row.widget as FightDieRow).dieSize;
          parts['die'] = Rect.fromCenter(
              center: rectOf(row).center, width: die, height: die);
          final page = (Offset.zero & size).inflate(1);
          final placed = parts.entries.toList();
          for (final (i, a) in placed.indexed) {
            if (page.expandToInclude(a.value) != page) {
              wrong.add('$title: ${a.key} leaves the page (${a.value})');
            }
            for (final b in placed.skip(i + 1)) {
              // The hero's plate is at his shoulder by design.
              if ({a.key, b.key}.containsAll({'figure hero', 'plate hero'})) {
                continue;
              }
              final over = a.value.intersect(b.value);
              if (over.width > 1 && over.height > 1) {
                wrong.add('$title: ${a.key} and ${b.key} share '
                    '${over.width.round()}x${over.height.round()}');
              }
            }
          }
        }
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
