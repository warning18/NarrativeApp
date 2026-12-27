// The Tower's bot never casts for the Carver: the app gives it no Spells
// button (its Fury row stands there, #1854), so a win rate that counted its
// spells was no player's.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// Whether [calling]'s fights go otherwise with a spell known than
  /// without; the hero knows it still after each.
  bool spellMatters(String calling) {
    var differs = false;
    for (var seed = 1; seed <= 12; seed++) {
      final run = towerStart(
        seed: seed,
        data: data,
        raceId: 'human',
        professionId: calling,
      ).copyWith(floor: 6, status: TowerStatus.climbing);
      final floor = towerFloorOf(run, data);
      (int, int) fight({required bool knows}) {
        final hero = towerHeroOf(run, data)..mana = 20;
        hero.knownSpells.clear();
        if (knows) hero.knownSpells.add(data.spellSpecs['spell_arcane_bolt']!);
        final out = towerBotFight(
          run: run,
          floor: floor,
          hero: hero,
          data: data,
          random: Random(1),
        );
        expect(hero.knownSpells, hasLength(knows ? 1 : 0));
        return (out.rounds, hero.currentHealth);
      }

      if (fight(knows: true) != fight(knows: false)) differs = true;
    }
    return differs;
  }

  test('a spell the Carver holds is never cast; the mage\'s is', () {
    expect(spellMatters('warrior'), isFalse);
    expect(spellMatters('mage'), isTrue);
  });
}
