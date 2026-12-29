// The basic attack is "Strike" in English everywhere (2.10.537, the user's
// call): the starter die's two attack faces, and the mastery dice built from
// them. French is unchanged (the face's kind, the basic skill « Frappe »).
// A die still holding the old name ("Slash") keeps working: its second face
// is still the one the Empty Face takes.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/dice_faces.dart'
    show isTowerEmptyFace;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('the starter die strikes with "Strike"', () {
    final faces = data.facesOf('starter_die');
    expect(faces[0]['faceName'], 'Strike');
    expect(faces[1]['faceName'], 'Strike');
    expect(towerFaceLine(faces[0], AppLanguage.en, ownName: true), 'Strike 1');
    // French shows the face's kind (« Attaque »), never the English name.
    expect(towerFaceLine(faces[0], AppLanguage.fr, ownName: true),
        isNot(contains('Strike')));
  });

  test('the mastery dice are built from the renamed faces', () {
    final table = towerMasteryDiceTable(data.dice);
    for (final calling in ['warrior', 'rogue', 'ranger']) {
      final id = towerMasteryDice[calling]!.id;
      expect(table[id], isNotNull, reason: calling);
      final names = [
        for (final f in (table[id] as Map)['faces'] as List)
          (f as Map)['faceName'],
      ];
      expect(names, contains('Strike'), reason: calling);
      expect(names, isNot(contains('Slash')), reason: calling);
    }
  });

  for (final name in ['Strike', 'Slash']) {
    test('a die whose second face reads "$name" takes the Empty Face there',
        () {
      final run = towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
          rules: 27);
      final hero = towerHeroOf(run, data);
      expect(hero.diceId, 'starter_die');
      hero.diceFaces = [
        for (final (i, f) in hero.diceFaces.indexed)
          i < 2 ? {...f, 'faceName': name} : f,
      ];
      towerApplyEmptyFace(hero);
      expect(isTowerEmptyFace(hero.diceFaces[1]), isTrue);
      expect(isTowerEmptyFace(hero.diceFaces[0]), isFalse);
    });
  }
}
