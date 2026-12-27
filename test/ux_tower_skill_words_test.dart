// The Tower's skill texts never show a placeholder (found by Maps): a tap on
// Dip the Nib (mage) or Prayer (cleric) said "gain {mana} ink". The Tower
// reads its skills table raw, for the engine; its words go through
// towerSkillWordsRow, which fills the numbers the texts name.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show skillDescriptionOf;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_skill_info.dart'
    show towerSkillWordsRow;

void main() {
  final skills = (jsonDecode(
    File('assets/gamedata/skills.json').readAsStringSync(),
  ) as Map)
      .cast<String, dynamic>();

  test('no Tower skill text shows a "{", EN and FR, every calling', () {
    final bad = <String>[];
    for (final MapEntry(:key, :value) in skills.entries) {
      final row = towerSkillWordsRow(key, value);
      for (final lang in AppLanguage.values) {
        for (final calling in const [
          null,
          'warrior',
          'mage',
          'cleric',
          'rogue',
          'ranger',
        ]) {
          final words = skillDescriptionOf(
            row,
            language: lang,
            calling: calling,
          );
          if (words.contains('{')) {
            bad.add('$key ${lang.name} $calling: $words');
          }
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('Dip the Nib and Prayer read their numbers', () {
    for (final (id, calling) in const [
      ('mage_channel', 'mage'),
      ('cleric_prayer', 'cleric'),
    ]) {
      final raw = skills[id] as Map;
      expect(
        '${raw['description']}',
        contains('{'),
        reason: 'the raw row keeps its placeholder for the engine',
      );
      final words = skillDescriptionOf(
        towerSkillWordsRow(id, raw),
        language: AppLanguage.en,
        calling: calling,
      );
      expect(words, isNot(contains('{')));
      expect(words, contains(RegExp(r'\d')));
    }
  });

  test('the Tower reads its skill words through towerSkillWordsRow', () {
    for (final f in const [
      'lib/screens/tower/tower_skill_info.dart',
      'lib/screens/tower/tower_die_sheet.dart',
    ]) {
      expect(
        File(f).readAsStringSync(),
        contains('towerSkillWordsRow('),
        reason: f,
      );
    }
  });
}
