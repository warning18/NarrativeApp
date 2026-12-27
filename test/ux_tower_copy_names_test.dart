// The Tower's copies of a skill (skills.json `towerOf`, v2.10.452) read as
// their original, in English and in French: a player saw "Tower Unbreakable
// Will" in a fight, the name built from the copy's id. Every name the card,
// the die and the fight print comes from skillDisplayName.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

void main() {
  final skills = (jsonDecode(
    File('assets/gamedata/skills.json').readAsStringSync(),
  ) as Map<String, dynamic>)
      .cast<String, dynamic>();
  final copies = {
    for (final MapEntry(:key, :value) in skills.entries)
      if (value is Map && value['towerOf'] is String)
        key: '${value['towerOf']}',
  };

  test('there are Tower copies to read', () {
    expect(copies, isNotEmpty);
  });

  for (final registered in [false, true]) {
    test(
        'every Tower copy reads as its original '
        '(${registered ? 'the skills table loaded' : 'before it loads'})', () {
      if (registered) registerSkillNames(skills);
      for (final MapEntry(key: copy, value: original) in copies.entries) {
        for (final lang in AppLanguage.values) {
          final name = skillDisplayName(copy, language: lang);
          expect(
            name,
            skillDisplayName(original, language: lang),
            reason: '$copy in ${lang.name}',
          );
          expect(
            name.toLowerCase(),
            isNot(contains('tower')),
            reason: '$copy in ${lang.name}',
          );
        }
      }
    });
  }
}
