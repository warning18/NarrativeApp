// The Tower names a die face in the player's language (#1730): "Attaque 3",
// "Garde 1" in French as the fight does, never the data's English; a Skill
// face has no number ("Skill 0" read oddly); in English a face keeps its own
// name where it had one ("Slash 1").
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';

void main() {
  const slash = {'type': 'Attack', 'faceName': 'Slash', 'value': 1};
  const guard = {'type': 'Defend', 'faceName': 'Guard', 'value': 4};
  const skill = {'type': 'Skill', 'faceName': 'Skill', 'value': 0};

  test('French: the fight\'s words, with the number', () {
    expect(towerFaceLine(slash, AppLanguage.fr, ownName: true), 'Attaque 1');
    expect(towerFaceLine(guard, AppLanguage.fr, ownName: true), 'Garde 4');
    expect(towerFaceLine(slash, AppLanguage.fr), 'Attaque 1');
  });

  test('a Skill face, or one worth nothing, has no number', () {
    expect(towerFaceLine(skill, AppLanguage.en), 'Skill');
    expect(towerFaceLine(skill, AppLanguage.fr), 'Compétence');
  });

  test(
    'English keeps a face\'s own name where the place-a-skill step had it',
    () {
      expect(towerFaceLine(slash, AppLanguage.en, ownName: true), 'Slash 1');
      expect(towerFaceLine(slash, AppLanguage.en), 'Attack 1');
      expect(towerFaceLine(guard, AppLanguage.en), 'Guard 4');
    },
  );
}
