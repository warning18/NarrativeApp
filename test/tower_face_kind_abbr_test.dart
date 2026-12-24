// The short word a die face's kind wears on the Tower's die lists, in both
// languages (#1883: SKL/ATK/DEF/HEAL/MANA were English on French screens).

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_ink_tabs.dart'
    show towerFaceKindAbbr;

void main() {
  test('English keeps its words, French has its own, an unknown kind none', () {
    const en = {
      'Attack': 'ATK',
      'Defend': 'DEF',
      'Skill': 'SKL',
      'Heal': 'HEAL',
      'Mana': 'MANA',
    };
    for (final MapEntry(:key, :value) in en.entries) {
      expect(towerFaceKindAbbr(key, AppLanguage.en), value, reason: key);
      final fr = towerFaceKindAbbr(key, AppLanguage.fr);
      expect(fr, isNotEmpty, reason: key);
      expect(fr.length, lessThanOrEqualTo(5), reason: '$key fits its face');
    }
    expect(towerFaceKindAbbr('Attack', AppLanguage.fr), 'ATQ');
    expect(towerFaceKindAbbr('Miss', AppLanguage.fr), '');
  });
}
