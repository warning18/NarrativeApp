// A blow's number shows as the blow lands, not while the shot is still in
// the hero's hand (the skill sweep on the new Tower page, 24 Dec: a
// fireball's "-5" sat on the foe while the ball was still leaving). It
// leaves when it always did. A heal's or a landed number shows at once.
// Holy Light, a damage beam, plays on the foe it hits.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/painted_fx.dart';

VfxBurst _burst(
  VfxStyle style, {
  String? skill,
  bool hit = true,
  bool landed = false,
}) =>
    VfxBurst(
      style: style,
      palette: paletteFor(style, 'None'),
      target: GlobalKey(),
      text: '-5',
      textKind: hit ? VfxTextKind.damage : VfxTextKind.heal,
      hit: hit,
      landed: landed,
      painted: skill == null ? null : paintedFxFor(skill),
      seed: 1,
    );

void main() {
  test('a fireball\'s number waits for the ball to land', () {
    final fireball = _burst(VfxStyle.fireball, skill: 'fireball');
    expect(fireball.textDelayMs, greaterThan(300));
    expect(fireball.textDelayMs, lessThan(fireball.lifeMs));
    final arrow = _burst(VfxStyle.arrow, skill: 'ranger_aimed_shot');
    expect(arrow.textDelayMs, greaterThan(200));
    final bolt = _burst(VfxStyle.bolt);
    expect(
      bolt.textDelayMs,
      (vfxImpactAt(VfxStyle.bolt) * bolt.durationMs).round(),
    );
  });

  test('a heal or a landed number shows at once', () {
    expect(_burst(VfxStyle.heal, hit: false).textDelayMs, 0);
    expect(_burst(VfxStyle.slash, landed: true).textDelayMs, 0);
  });

  test('Holy Light and Wrath of Dawn strike the foe, not the hero', () {
    expect(paintedFxFor('cleric_holy_light')!.onHero, isFalse);
    // Wrath of Dawn burns and mends: its light is on the foe too (Art).
    expect(paintedFxFor('wrath_of_dawn')!.onHero, isFalse);
  });
}
