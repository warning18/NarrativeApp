// The strike skills' straight strokes (v2.10.294): the warrior's and the plain
// strikes play a code-drawn stroke, a chain of two or three for the bigger
// blows (the hits follow the skill's damage multiplier in skills.json); the
// others keep their painted strips.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/painted_fx.dart';

void main() {
  test('every stroke skill exists and its hits follow its damage multiplier',
      () {
    final raw =
        jsonDecode(File('assets/gamedata/skills.json').readAsStringSync());
    final skills = raw is Map
        ? raw.cast<String, dynamic>()
        : {
            for (final s in raw as List)
              ((s as Map)['skillId'] ?? s['id']).toString(): s
          };
    for (final MapEntry(:key, :value) in strokeFxMap.entries) {
      final skill = skills[key] as Map?;
      expect(skill, isNotNull, reason: '$key is not a skill');
      final mult = (skill!['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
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

  test('a stroke plan is straight cuts, in order, the last one landing', () {
    for (final fx in strokeFxMap.values) {
      final plan = fx.plan;
      expect(plan.strokes.length, fx.hits.clamp(1, 3));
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
    expect(paintedFxFor('rogue_gale_cut')!.isStroke, isFalse);
  });
}
