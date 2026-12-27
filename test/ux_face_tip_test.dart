// A die's face says what it does (v2.10.311, the user: "I should be able to tap
// on any face to see what it does"): the Dice tab's discs and the place-skill
// ring give its name, its value and its effect, a skill face its skill's text.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';

void main() {
  const skills = {
    'power_strike': {'description': 'A heavy blow.'},
  };
  test('a numbered face names its value and its effect', () {
    expect(
      towerFaceTip({
        'type': 'Attack',
        'faceName': 'Slash',
        'value': 3,
      }, AppLanguage.en),
      'Slash 3: Deals 3 damage',
    );
    expect(
      towerFaceTip({
        'type': 'Defend',
        'faceName': 'Guard',
        'value': 2,
      }, AppLanguage.en),
      'Guard 2: Blocks 2 damage',
    );
    expect(
      towerFaceTip({
        'type': 'Heal',
        'faceName': 'Mend',
        'value': 1,
      }, AppLanguage.en),
      'Mend 1: Heals 1',
    );
    expect(
      towerFaceTip({
        'type': 'Mana',
        'faceName': 'Focus',
        'value': 1,
      }, AppLanguage.en),
      'Focus 1: Restores 1 mana',
    );
    expect(
      towerFaceTip({
        'type': 'Attack',
        'faceName': 'Frappe',
        'value': 3,
      }, AppLanguage.fr),
      'Attaque 3: Inflige 3 dégâts',
    );
  });

  test('a skill face names its skill and says what it does', () {
    final tip = towerFaceTip(
      {'type': 'Skill', 'value': 0},
      AppLanguage.en,
      assigned: 'power_strike',
      skills: skills,
    );
    expect(tip, endsWith(': A heavy blow.'));
    // Without the skills' text it is still the name.
    expect(
      towerFaceTip(
        {'type': 'Skill', 'value': 0},
        AppLanguage.en,
        assigned: 'power_strike',
      ),
      isNot(contains(':')),
    );
  });
}
