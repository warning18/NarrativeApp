// The hero's buff auras (v2.10.298 wiring, off until Art's strips land): the
// plans name the files Art delivers, the shield's size follows the block, the
// shouts take the fire's or the light's ramp, and while the flag is off the
// buffs keep their current painted strips.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/painted_fx.dart';

void main() {
  test('every aura plan draws only strips on the list, and has a still', () {
    const effects = [
      'aura_mana',
      'aura_heal',
      'aura_shield',
      'aura_stone',
      'aura_radiance',
      'aura_shout',
    ];
    final used = <String>{};
    for (final e in effects) {
      final plan = PaintedFx(e, 'None', onHero: true).plan;
      expect(plan.layers, isNotEmpty, reason: e);
      expect(plan.still, isNotNull, reason: e);
      for (final l in plan.layers) {
        expect(auraStrips, contains(l.strip), reason: '$e draws ${l.strip}');
        used.add(l.strip);
      }
    }
    expect(used, auraStrips.toSet(), reason: 'every listed strip is drawn');
    expect(
      const PaintedFx(
        'aura_shield',
        'None',
        onHero: true,
      ).plan.layers.any((l) => l.sized),
      isTrue,
      reason: 'the shield follows the block amount',
    );
  });

  test("the shield's size follows the block, from 0.7 to 1.5", () {
    expect(auraSizeOf(0, 40), closeTo(0.7, 1e-9));
    expect(auraSizeOf(3, 40), lessThan(auraSizeOf(12, 40)));
    expect(auraSizeOf(10, 40), closeTo(1.5, 1e-9));
    expect(auraSizeOf(99, 40), closeTo(1.5, 1e-9));
    expect(auraSizeOf(5, 0), closeTo(0.7, 1e-9));
    expect(const PaintedFx('aura_shield', 'None').sized(1.3).size, 1.3);
  });

  test(
    'the shouts take the fire ramp, the rallies the light, and the flag',
    () {
      final war = auraFxOf('warcry', skillFxMap['warcry']!);
      final rally = auraFxOf('rallying_shout', skillFxMap['rallying_shout']!);
      expect(war.effect, 'aura_shout');
      expect(war.element, 'Fire');
      expect(rally.element, 'Light');
      // A strike or a foe's skill is not an aura.
      expect(
        auraFxOf('basic_strike', skillFxMap['basic_strike']!).isAura,
        isFalse,
      );
      // Off: the buffs keep their painted strips until Art's files land.
      if (!paintedAurasOn) {
        expect(paintedFxFor('basic_focus')!.effect, 'mana');
        expect(paintedFxFor('basic_mend')!.effect, 'heal');
      } else {
        for (final strip in auraStrips) {
          expect(
            File('assets/visuals/pixel_fx/$strip.png').existsSync(),
            isTrue,
            reason: strip,
          );
        }
      }
    },
  );
}
