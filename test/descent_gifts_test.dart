// The Green Descent's late gifts (#1770, v2.10.452): a seed planted too deep
// to ripen pays on the last depth; the den's potion with the bag full is
// drunk at once, as the Tower's loot past the cap.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/combat/fight_numbers.dart'
    show potionHealAmount;

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final start = descentStart(
    seed: 4,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  );

  test('a seed planted at depth 22 or 23 pays on the last depth', () {
    for (final planted in [21, 22, 23]) {
      final run = start.copyWith(
        floor: descentDepths,
        descentStops: {planted: 'seed:0'},
      );
      final paid = descentGiftsOn(run, descentDepths);
      expect(paid.coins - run.coins, descentSeedCoins, reason: '$planted');
    }
    // Two planted late: both pay, once each.
    final two = start.copyWith(
      floor: descentDepths,
      descentStops: {22: 'seed:0', 23: 'seed:0'},
    );
    expect(
      descentGiftsOn(two, descentDepths).coins - two.coins,
      2 * descentSeedCoins,
    );
    // A seed still ripens where it always did: depth 10's on depth 13 only.
    final mid = start.copyWith(floor: 13, descentStops: {10: 'seed:0'});
    expect(descentGiftsOn(mid, 13).coins - mid.coins, descentSeedCoins);
    expect(descentGiftsOn(mid, 12).coins, mid.coins);
  });

  test('the den\'s potion: in the bag, or drunk at once when it is full', () {
    final hero = towerHeroOf(start, data);
    final cap = towerBagCapOf(start);
    final room = start.copyWith(
      floor: 6,
      potions: cap - 1,
      descentStops: {5: 'den:0'},
    );
    final kept = descentGiftsOn(room, 6, data: data);
    expect(kept.potions, cap);
    expect(kept.health, room.health);
    // Full, and hurt: drunk, a potion's heal.
    final full = room.copyWith(potions: cap, health: hero.maxHealth - 30);
    final drunk = descentGiftsOn(full, 6, data: data);
    expect(drunk.potions, cap);
    expect(drunk.health, full.health + potionHealAmount);
    // Full, at full health: the heal stops at the max.
    final whole = room.copyWith(potions: cap, health: hero.maxHealth);
    expect(descentGiftsOn(whole, 6, data: data).health, hero.maxHealth);
  });
}
