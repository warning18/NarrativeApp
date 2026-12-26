// The hero in a fight is the one the player chose (the review of 26
// December): every people with every calling has a back view, the file exists,
// and a hero without one keeps the old stand-in.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart';

void main() {
  test('all 25 chosen heroes have a back view', () {
    for (final people in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final asset = heroDollNorthAsset(people, calling);
        expect(
            asset, 'assets/visuals/heroes/doll/${people}_${calling}_north.png');
        expect(File(asset!).existsSync(), isTrue, reason: asset);
      }
    }
  });

  test('no figure before the character is made, or for an unknown calling', () {
    expect(heroDollNorthAsset('', ''), isNull);
    expect(heroDollNorthAsset('human', 'bard'), isNull);
    expect(heroDollNorthAsset('goblin', 'warrior'), isNull);
  });
}
