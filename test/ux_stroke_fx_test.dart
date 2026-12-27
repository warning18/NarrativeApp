// The strike skills' straight strokes (v2.10.294): the warrior's and the plain
// strikes play a code-drawn stroke, a chain of two or three for the bigger
// blows (the hits follow the skill's damage multiplier in skills.json); the
// others keep their painted strips.
import 'dart:convert';
import 'dart:io';

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/painted_fx.dart';

void main() {
  test('every stroke skill exists and its hits follow its damage multiplier',
      () {
    final raw = jsonDecode(
      File('assets/gamedata/skills.json').readAsStringSync(),
    );
    final skills = raw is Map
        ? raw.cast<String, dynamic>()
        : {
            for (final s in raw as List)
              ((s as Map)['skillId'] ?? s['id']).toString(): s,
          };
    for (final MapEntry(:key, :value) in strokeFxMap.entries) {
      final skill = skills[key] as Map?;
      expect(skill, isNotNull, reason: '$key is not a skill');
      final mult = (skill!['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
      if (value.effect == 'stroke_pillar') {
        expect(value.split, 4, reason: key);
        continue;
      }
      if (value.effect == 'stroke_rain') {
        expect(value.split, 5, reason: key);
        continue;
      }
      if (value.split > 1) {
        // The rogue's chain: 3 hits a plain skill, 4 at x1.4 and up, 5 at x1.7.
        expect(
          value.split,
          mult >= 1.7 ? 5 : (mult >= 1.4 ? 4 : 3),
          reason: '$key x$mult',
        );
        continue;
      }
      final always =
          value.effect == 'stroke_whirl' || value.effect == 'stroke_blade';
      final want = always || mult >= 1.5
          ? 3
          : mult >= 1.4
              ? 2
              : 1;
      expect(value.hits, want, reason: '$key x$mult');
    }
  });

  test("the rogue's small numbers add up to the damage dealt", () {
    for (var total = 1; total <= 40; total++) {
      for (final hits in [3, 4, 5]) {
        final parts = splitDamage(total, hits);
        expect(
          parts.fold<int>(0, (a, b) => a + b),
          total,
          reason: '$total over $hits',
        );
        expect(parts.length, lessThanOrEqualTo(hits));
        expect(parts.every((p) => p >= 1), isTrue, reason: '$total/$hits');
      }
    }
    expect(splitDamage(10, 3), [3, 3, 4]);
    expect(splitDamage(2, 5), [1, 1]);
  });

  test('every element draws its stroke, at every moment, without error', () {
    const elements = [
      'Fire',
      'Ice',
      'Electricity',
      'Earth',
      'Wind',
      'Water',
      'Light',
      'Void',
    ];
    for (final element in elements) {
      for (final kind in ['cut', 'heavy', 'impact', 'lance', 'flick', 'stab']) {
        final fx = PaintedFx('stroke_$kind', element, hits: 2);
        final plan = fx.plan;
        expect(plan.element, element);
        // The ramp colours the strokes: not the Apollo golds.
        expect(
          plan.strokes.first.core.toARGB32() & 0xFFFFFF,
          isNot(0xFFF6E0 & 0xFFFFFF),
        );
        for (var ms = 0.0; ms <= plan.ms + 50; ms += 25) {
          final rec = ui.PictureRecorder();
          paintStrokes(Canvas(rec), plan, const Offset(100, 100), 90, ms);
          rec.endRecording();
        }
      }
    }
    // None keeps the golds; the elemental skills are mapped.
    expect(const PaintedFx('stroke_cut', 'None').plan.element, 'None');
    for (final id in [
      'orc_berserk_rage',
      'warrior_quarry_break',
      'warrior_bastion_slam',
      'rogue_gale_cut',
      'cleric_dawn_lance',
      'ranger_camouflage',
    ]) {
      expect(strokeFxMap[id]!.element, isNot('None'), reason: id);
    }
  });

  test('the rain of swords: five bursts, the last one big and hard', () {
    final fx = strokeFxMap['wrath_of_dawn']!;
    expect(fx.mendAfterMs, greaterThan(1000), reason: 'the mend waits');
    for (final n in [5, 3]) {
      for (var i = 0; i < n; i++) {
        final plan = fx.forHit(i, n).plan;
        final big = i == n - 1;
        expect(plan.sword!.$2, big, reason: 'hit $i of $n');
        expect(plan.hard, big);
        expect(plan.nudgeDown, big);
        expect(plan.dim, i == 0, reason: 'only the first darkens the sky');
        // Every moment draws without error.
        for (var ms = 0.0; ms <= plan.ms; ms += 25) {
          final rec = ui.PictureRecorder();
          paintSword(Canvas(rec), plan, const Offset(100, 100), 90, ms);
          rec.endRecording();
        }
      }
    }
  });

  test('the lightning pillars and the blizzard draw at every moment', () {
    final pillars = strokeFxMap['arcane_convergence']!;
    for (var i = 0; i < 4; i++) {
      final plan = pillars.forHit(i, 4).plan;
      expect(plan.pillar!.$2, i == 3, reason: 'only the last is the great one');
      expect(plan.hard, i == 3);
      expect(plan.dim, i == 0);
      for (var ms = 0.0; ms <= plan.ms; ms += 25) {
        final rec = ui.PictureRecorder();
        paintPillar(Canvas(rec), plan, const Offset(100, 100), 90, ms);
        rec.endRecording();
      }
    }
    final plan = strokeFxMap['cleric_winter_hush']!.plan;
    expect(plan.blizzard, isTrue);
    for (var ms = 0.0; ms <= plan.ms; ms += 25) {
      final rec = ui.PictureRecorder();
      paintBlizzard(Canvas(rec), plan, const Offset(100, 100), 90, ms);
      rec.endRecording();
    }
  });

  test('the mixes: the rain on frozen ice, the pillar that pulls a meteor', () {
    final rain = strokeFxMap['wrath_of_dawn']!.withMix('frozen');
    expect(rain.forHit(0, 5).plan.script, 'shatter');
    expect(rain.forHit(1, 5).plan.script, isNull);
    expect(strokeFxMap['wrath_of_dawn']!.forHit(0, 5).plan.script, isNull);
    for (var ms = 0.0; ms <= 1300; ms += 25) {
      final rec = ui.PictureRecorder();
      paintShow(
        Canvas(rec),
        rain.forHit(0, 5).plan,
        const Size(400, 300),
        const Rect.fromLTWH(200, 60, 90, 90),
        null,
        90,
        ms,
      );
      rec.endRecording();
    }
    final pillars = strokeFxMap['arcane_convergence']!.withMix('meteor');
    final big = pillars.forHit(3, 4).plan;
    expect(big.layers.map((l) => l.strip), ['fx_meteor']);
    expect(pillars.forHit(0, 4).plan.layers, isEmpty);
    expect(
      strokeFxMap['arcane_convergence']!.forHit(3, 4).plan.layers,
      isEmpty,
    );
    expect(pillars.forHit(3, 4).mix, 'meteor', reason: 'the mix rides the hit');
  });

  test('a stroke plan is straight cuts, in order, the last one landing', () {
    for (final fx in strokeFxMap.values) {
      final plan = fx.plan;
      if (fx.effect == 'stroke_rain') {
        expect(plan.sword, isNotNull);
        continue;
      }
      if (fx.effect == 'stroke_pillar') {
        expect(plan.pillar, isNotNull);
        continue;
      }
      if (fx.effect == 'stroke_blizzard') {
        expect(plan.blizzard, isTrue);
        continue;
      }
      expect(plan.strokes.length, fx.split > 1 ? 1 : fx.hits.clamp(1, 3));
      expect(plan.layers, isEmpty, reason: 'no strip is drawn');
      var at = -1;
      for (final s in plan.strokes) {
        expect(s.from, greaterThan(at), reason: 'a chain plays in order');
        at = s.from;
      }
      expect(plan.impactMs, greaterThanOrEqualTo(plan.strokes.last.from));
      expect(plan.ms, greaterThan(plan.strokes.last.to));
    }
    expect(paintedFxFor('basic_strike')!.isStroke, isTrue);
    // A skill outside the list keeps its painted strip.
    expect(paintedFxFor('rogue_poison_blade')!.isStroke, isFalse);
    expect(paintedFxFor('rogue_gale_cut')!.forHit(2).step, 2);
  });
}
