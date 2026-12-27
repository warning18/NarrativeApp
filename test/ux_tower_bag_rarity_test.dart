// The Tower bag's gear borders read their rarity (the manager's note of 24
// Dec 2026): the data writes "Uncommon", "Rare", "Relic"; the ship's colours
// knew only lower-case names, so every border was grey. The Tower's own
// tints (the reward cards' halos) now draw them, Common in ink grey.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/tower_halo.dart';
import 'package:narrative_data_app/screens/tower/tower_inventory.dart';

void main() {
  test('each rarity has its own border', () {
    expect(towerGearRarityColor('Common'), inkGrey);
    expect(towerGearRarityColor(null), inkGrey);
    expect(towerGearRarityColor('Uncommon'), towerHaloTint(1));
    expect(towerGearRarityColor('Rare'), towerHaloTint(2));
    expect(towerGearRarityColor('Relic'), towerHaloTint(4));
    // Lower-case and stray spaces read the same.
    expect(towerGearRarityColor(' rare '), towerHaloTint(2));
    final four = {
      for (final r in ['Common', 'Uncommon', 'Rare', 'Relic'])
        towerGearRarityColor(r),
    };
    expect(four.length, 4, reason: 'four rarities, four colours');
    // A rarer piece's frame is thicker and glows; a common one does not.
    expect(towerGearRarityDecoration('Rare').boxShadow, isNotEmpty);
    expect(towerGearRarityDecoration('Common').boxShadow, isNull);
    expect(
      (towerGearRarityDecoration('Uncommon').border! as Border).top.width,
      3,
    );
  });
}
