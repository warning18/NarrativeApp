// Foes keep their spells' old names (v2.10.387, the user's choice): a
// skill the Drawer's ink renamed reads its old name, and its old line, when
// a foe uses it. skills.json's `enemyName` / `enemyName_fr` (and the
// existing `enemyBattleMessage`), read by foeSkillDisplayName.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

void main() {
  final raw = jsonDecode(
    File('assets/gamedata/skills.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final skills = (raw['skills'] as Map<String, dynamic>?) ?? raw;
  final enemies = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  setUp(() => registerSkillNames(skills));
  tearDown(
    () => registerSkillNames({
      for (final id in skills.keys) id: <String, dynamic>{},
    }),
  );

  test('Fireball: the hero reads the ink name, a foe the old one', () {
    expect(foeSkillDisplayName('fireball'), 'Fireball');
    expect(
      foeSkillDisplayName('fireball', language: AppLanguage.fr),
      'Boule de feu',
    );
    expect(skillDisplayName('fireball'), isNot('Fireball'));
    expect(foeSkillDisplayName('mage_arcane_missile'), 'Arcane Missile');
    expect(
      foeSkillDisplayName('mage_arcane_missile', language: AppLanguage.fr),
      'Projectile arcanique',
    );
  });

  test('a skill with no foe name reads as the hero names it', () {
    expect(
      foeSkillDisplayName('heavy_attack'),
      skillDisplayName('heavy_attack'),
    );
  });

  test('every renamed skill a foe uses has its foe name and line', () {
    for (final MapEntry(key: foe, :value) in enemies.entries) {
      if (value is! Map) continue;
      for (final move in (value['skillMoves'] as List?) ?? const []) {
        final id = (move as Map)['skillID']?.toString() ?? '';
        final skill = skills[id];
        if (skill is! Map || (skill['name'] ?? '').toString().isEmpty) {
          continue;
        }
        for (final field in [
          'enemyName',
          'enemyName_fr',
          'enemyBattleMessage',
          'enemyBattleMessage_fr',
        ]) {
          expect(
            (skill[field] ?? '').toString(),
            isNotEmpty,
            reason: '$foe uses $id, renamed for the hero: no $field',
          );
        }
      }
    }
  });
}
