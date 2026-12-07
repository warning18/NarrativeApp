// A skill's main number at a tier (combat_engine.dart's skillPowerAt), the
// rank-up card's "Damage 6 → 8": the fight's own rules, tier by tier.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';

void main() {
  test('a strike: (base + damageMod) x multiplier, raised by each tier', () {
    const strike = {'damageMod': 4, 'damageMultiplier': 1.5};
    final t0 = skillPowerAt(strike, 0, baseDamage: 2)!;
    final t1 = skillPowerAt(strike, 1, baseDamage: 2)!;
    expect(t0.kind, SkillPowerKind.damage);
    expect(t0.value, ((2 + 4) * 1.5).round());
    // Tier 1: damageMod x1.25 (5), multiplier +0.1 (1.6).
    expect(t1.value, ((2 + 5) * 1.6).round());
    expect(t1.value, greaterThan(t0.value));
    // Two blows count twice.
    expect(skillPowerAt({'damageMod': 3, 'strikes': 2}, 0)!.value, 6);
  });

  test('a heal, a mana skill, a guard; none for a skill of no number', () {
    final heal = skillPowerAt({'healAmount': 8}, 2)!;
    expect(heal.kind, SkillPowerKind.heal);
    expect(heal.value, (8 * 1.5).round());
    final mana = skillPowerAt({'manaGain': 2}, 3)!;
    expect(mana.kind, SkillPowerKind.mana);
    expect(mana.value, 2);
    expect(skillPowerAt({'blockAmount': 5}, 0)!.kind, SkillPowerKind.block);
    expect(skillPowerAt({'description': 'x'}, 1), isNull);
  });

  test('every rankable skill reads a number that never drops with a tier', () {
    final skills =
        jsonDecode(File('assets/gamedata/skills.json').readAsStringSync())
            as Map<String, dynamic>;
    var read = 0;
    for (final MapEntry(:key, :value) in skills.entries) {
      final skill = value as Map<String, dynamic>;
      for (var t = 0; t < maxSkillTier; t++) {
        final now = skillPowerAt(skill, t, baseDamage: 3);
        final next = skillPowerAt(skill, t + 1, baseDamage: 3);
        if (now == null) continue;
        read++;
        expect(next!.kind, now.kind, reason: key);
        expect(next.value, greaterThanOrEqualTo(now.value), reason: key);
      }
    }
    expect(read, greaterThan(100));
  });
}
