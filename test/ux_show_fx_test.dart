// The six showpieces of v2.10.298 (meteor shower, shadow clones, scalding
// tempest, great volley, tendril drain, berserk cleave): each skill plays its
// showpiece, the plans name strips that exist, and every scene draws at every
// moment, with the caster or without.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/painted_fx.dart';

void main() {
  test('the six skills play their showpiece, and its strips exist', () {
    for (final id in [
      'mage_meteor',
      'blazing_shadow',
      'mage_scalding_tempest',
      'ranger_deadeye_volley',
      'void_drain',
      'orc_berserk_rage',
    ]) {
      final fx = paintedFxFor(id)!;
      expect(fx.isShow, isTrue, reason: id);
      for (var i = 0; i < (fx.split > 1 ? fx.split : 1); i++) {
        final plan = (fx.split > 1 ? fx.forHit(i, fx.split) : fx).plan;
        for (final l in plan.layers) {
          expect(
            File('assets/visuals/pixel_fx/${l.strip}.png').existsSync(),
            isTrue,
            reason: '$id draws ${l.strip}',
          );
        }
        expect(plan.script, isNotNull, reason: id);
      }
    }
  });

  test(
    'the volley is two waves and the giant arrow; the meteor lands hard',
    () {
      final fx = paintedFxFor('ranger_deadeye_volley')!;
      expect(fx.split, 3);
      expect(fx.forHit(0, 3).plan.hard, isFalse);
      expect(fx.forHit(1, 3).plan.hard, isFalse);
      expect(fx.forHit(2, 3).plan.hard, isTrue);
      expect(fx.forHit(2, 3).plan.nudgeDown, isTrue);
      expect(paintedFxFor('mage_meteor')!.plan.hard, isTrue);
      expect(paintedFxFor('orc_berserk_rage')!.plan.strokes.length, 3);
    },
  );

  test('every showpiece draws at every moment, with the caster or without', () {
    for (final id in [
      'mage_meteor',
      'blazing_shadow',
      'mage_scalding_tempest',
      'ranger_deadeye_volley',
      'void_drain',
      'orc_berserk_rage',
    ]) {
      final fx = paintedFxFor(id)!;
      final n = fx.split > 1 ? fx.split : 1;
      for (var i = 0; i < n; i++) {
        final plan = (n > 1 ? fx.forHit(i, n) : fx).plan;
        for (final source in [null, const Rect.fromLTWH(10, 60, 60, 60)]) {
          for (var ms = 0.0; ms <= plan.ms; ms += 25) {
            final rec = ui.PictureRecorder();
            paintShow(
              Canvas(rec),
              plan,
              const Size(400, 300),
              const Rect.fromLTWH(200, 60, 90, 90),
              source,
              90,
              ms,
            );
            rec.endRecording();
          }
        }
      }
    }
  });

  test(
    'the five painted showpieces: their strips are in, their mixes plan',
    () {
      for (final id in [
        'void_blast',
        'warrior_matriarch_reckoning',
        'venomous_ambush',
        'ranger_call_of_the_wilds',
        'warrior_reaping_whirl',
      ]) {
        final fx = paintedFxFor(id)!;
        expect(fx.isShow, isTrue, reason: id);
        for (final mix in [null, 'foot', 'crack']) {
          final plan = fx.withMix(mix).plan;
          expect(plan.layers, isNotEmpty, reason: id);
          for (final l in plan.layers) {
            expect(
              File('assets/visuals/pixel_fx/${l.strip}.png').existsSync(),
              isTrue,
              reason: '$id draws ${l.strip}',
            );
          }
        }
      }
      // The foot's stamp comes first and shifts the skeletons; the hand's crack
      // adds the ground splitting.
      final skel = paintedFxFor('void_blast')!;
      expect(skel.withMix('foot').plan.layers.first.strip, 'fx_giant_foot');
      expect(skel.plan.layers.first.strip, 'fx_ground_crack');
      expect(skel.withMix('foot').plan.ms, greaterThan(skel.plan.ms));
      final hand = paintedFxFor('warrior_matriarch_reckoning')!;
      expect(
        hand.withMix('crack').plan.layers.length,
        greaterThan(hand.plan.layers.length),
      );
      expect(hand.plan.strokes, isNotEmpty, reason: 'the one straight cut');
    },
  );

  test('the shield bash is a shield slamming into the foe', () {
    final fx = paintedFxFor('warrior_shield_bash')!;
    expect(fx.isShow, isTrue);
    expect(fx.plan.script, 'bash');
    expect(fx.plan.layers, isEmpty, reason: 'drawn by code');
    for (final source in [null, const Rect.fromLTWH(10, 60, 60, 60)]) {
      for (var ms = 0.0; ms <= fx.plan.ms; ms += 20) {
        final rec = ui.PictureRecorder();
        paintShow(
          Canvas(rec),
          fx.plan,
          const Size(400, 300),
          const Rect.fromLTWH(200, 60, 90, 90),
          source,
          90,
          ms,
        );
        rec.endRecording();
      }
    }
  });
}
