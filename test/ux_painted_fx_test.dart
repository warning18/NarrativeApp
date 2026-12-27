// The painted skill effects (v2.10.264, see painted_fx.dart): every skill the
// hero or a spell can play is mapped to a painted effect whose strips are in
// the bundle with nine frames; a family is tinted by its element's ramp and a
// showpiece keeps its colours; the effect plays at the pace of the fight, and
// with Reduce Motion it is a still frame.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/painted_fx.dart';

import 'support/old_pace.dart';

Future<ui.Image> _strip(String name) async {
  final bytes = File('assets/visuals/pixel_fx/$name.png').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

void main() {
  useOldPace();
  test('every mapped skill exists, and every effect has its strips', () async {
    final ids = <String>{};
    for (final f in ['skills', 'spells']) {
      final data = jsonDecode(
        File('assets/gamedata/$f.json').readAsStringSync(),
      );
      final recs = data is Map ? (data['skills'] ?? data) : data;
      if (recs is Map) {
        ids.addAll(recs.keys.cast<String>());
      } else {
        ids.addAll([for (final r in recs as List) (r as Map)['id'].toString()]);
      }
    }
    expect(skillFxMap.length, 160);
    for (final id in skillFxMap.keys) {
      expect(ids, contains(id), reason: id);
    }
    final strips = <String>{};
    for (final fx in skillFxMap.values) {
      strips.addAll(paintedAssetsFor(fx));
    }
    for (final strip in strips) {
      final image = await _strip(strip);
      if (strip == 'fx_giant_foot') {
        expect([image.width, image.height], [96, 144]);
      } else {
        expect(
          image.width / image.height,
          strip.endsWith('_still') ? 1 : 9,
          reason: '$strip has nine frames (a still, one)',
        );
      }
    }
    // No bonfire: no flame and no holy fire in the hero's map.
    expect(
      skillFxMap.values.map((f) => f.effect),
      isNot(
        anyOf(
          contains('flame'),
          contains('holy_fire'),
          contains('first_lantern_flame'),
        ),
      ),
    );
  });

  test('a family takes its element ramp, a showpiece its own colours', () {
    final fire = paintedPalette(const PaintedFx('heal', 'Fire'));
    expect(fire.tones, [0xFFE9A0, 0xF08A2A, 0xC4421C, 0x5A1A14]);
    expect(paintedPalette(const PaintedFx('heal', 'None')).primary, 0xFFFFFFFF);
    expect(
      paintedPalette(const PaintedFx('hand', 'Light')).primary,
      0xFFFFFFFF,
    );
    // A holy skill on fire's ramp.
    expect(
      paintedPalette(const PaintedFx('radiance', 'Light', warm: true))
          .tones!
          .first,
      0xFFE9A0,
    );
    expect(skillFxMap['spell_smite_the_wicked']!.warm, isTrue);
    expect(skillFxMap['fireball']!.effect, 'fireball_burst');
    for (final id in ['cleric_second_dawn', 'wrath_of_dawn']) {
      expect(skillFxMap[id]!.effect, 'radiance');
      expect(skillFxMap[id]!.warm, isTrue);
    }
  });

  test('plans: the giant lands hard, the ruined foot stays', () {
    expect(paintedPlanOf('giant_foot').hard, isTrue);
    expect(paintedPlanOf('ruined_foot').hard, isTrue);
    expect(paintedPlanOf('slash').hard, isFalse);
    expect(paintedPlanOf('slash').ms, 900);
  });

  for (final reduced in [false, true]) {
    testWidgets('a painted effect plays${reduced ? ' still' : ''}', (
      tester,
    ) async {
      final boundary = GlobalKey(), hero = GlobalKey(), foe = GlobalKey();
      final controller = CombatVfxController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: boundary,
            child: Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 400,
                  child: SizedBox(key: hero, width: 80, height: 80),
                ),
                Positioned(
                  left: 200,
                  top: 100,
                  child: SizedBox(key: foe, width: 120, height: 120),
                ),
                Positioned.fill(
                  child: CombatVfxLayer(
                    controller: controller,
                    reducedMotion: reduced,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      controller.play(
        style: VfxStyle.slash,
        target: foe,
        source: hero,
        painted: paintedFxFor('basic_strike'),
        timeScale: 0.5,
      );
      // The strips load; the effect starts over.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final painted = await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage();
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        var count = 0;
        for (var p = 3; p < bytes!.lengthInBytes; p += 4) {
          if (bytes.getUint8(p) > 24) count++;
        }
        return count;
      });
      // The crescent is on the screen (a still frame with Reduce Motion).
      expect(painted, greaterThan(300));
      // FAST (0.5): over in about half a second.
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }
}
