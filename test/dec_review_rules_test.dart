// The December review's rules apart from the fight screen: #1836 (Hexborn's
// gamble read by its own outcome) and the fixes' flag on a saved climb.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      clanId: 'vigil',
      unlocksOwned: 0,
      perks: const [towerPerkKeenEye],
      data: data);

  test('#1836: with Hexborn, a Wound or a Spill reads as the Hex it is', () {
    for (final outcome in [
      TowerGambleOutcome.wound,
      TowerGambleOutcome.spill
    ]) {
      final table = run.copyWith(
          offer: const [TowerReward(TowerRewardKind.gamble)],
          gambleOutcome: outcome);
      final hero = towerHeroOf(table, data);
      expect(towerGambleOutcomeShown(table, hero), outcome);
      final hexborn = table.copyWith(levelUps: {
        6: const [TowerReward(TowerRewardKind.rare, id: towerRareHexborn)]
      });
      expect(towerGambleOutcomeShown(hexborn, hero), TowerGambleOutcome.hex);
    }
  });

  test('a climb saved before the December fixes keeps its rules', () {
    final old = run.toJson()..remove('decFixes');
    expect(TowerRun.fromJson(old).decFixes, isFalse);
    final fresh = run.copyWith(decFixes: true);
    expect(TowerRun.fromJson(fresh.toJson()).decFixes, isTrue);
  });
}
