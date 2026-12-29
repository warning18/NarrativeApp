// The last hero (tower_last_hero.dart): people, calling and look saved and
// read back; a first visit has none; the start screen's old keys still read.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_last_hero.dart';

void main() {
  test('a first visit has no last hero', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await TowerLastHero.load(), isNull);
  });

  test('saved and read back, the look too', () async {
    SharedPreferences.setMockInitialValues({});
    const hero =
        TowerLastHero(raceId: 'elf', professionId: 'mage', look: 'ember');
    await hero.save();
    expect(await TowerLastHero.load(), hero);
  });

  test('a player who climbed before keeps people and calling, no look',
      () async {
    SharedPreferences.setMockInitialValues({
      'tower_last_race': 'human',
      'tower_last_calling': 'cleric',
    });
    expect(await TowerLastHero.load(),
        const TowerLastHero(raceId: 'human', professionId: 'cleric'));
  });

  test('an empty look removes the saved one', () async {
    SharedPreferences.setMockInitialValues({'tower_last_look': 'ember'});
    await const TowerLastHero(raceId: 'dwarf', professionId: 'warrior').save();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('tower_last_look'), isNull);
    expect((await TowerLastHero.load())!.look, '');
  });
}
