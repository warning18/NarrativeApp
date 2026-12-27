// Every Tower card's rarity (tower_card_rarity.dart): the halo on every
// card, the cards in hand too.

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_card_rarity.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  int of(TowerRewardKind kind, [String id = '']) =>
      towerCardRarityOf(TowerReward(kind, id: id), data);

  test('every card of every table is on the scale', () {
    for (final (kind, table) in [
      (TowerRewardKind.skill, data.skills),
      (TowerRewardKind.rankUp, data.skills),
      (TowerRewardKind.gear, data.items),
      (TowerRewardKind.die, data.dice),
      (TowerRewardKind.spell, data.spells),
    ]) {
      final seen = <int>{};
      for (final id in table.keys) {
        final r = of(kind, id);
        expect(r, inInclusiveRange(0, towerRarityTop), reason: '$kind $id');
        seen.add(r);
      }
      // Each table spreads over more than one rarity.
      expect(seen.length, greaterThan(1), reason: '$kind');
    }
    for (final kind in TowerRewardKind.values) {
      expect(
        of(kind, 'nothing_by_that_name'),
        inInclusiveRange(0, towerRarityTop),
      );
    }
  });

  test('the skills keep their own rarity; the rest by price, mana or kind', () {
    final skill = data.skills.entries.firstWhere(
      (e) => '${(e.value as Map)['rarity']}' == 'legendary',
    );
    expect(of(TowerRewardKind.skill, skill.key), 4);
    expect(of(TowerRewardKind.rankUp, skill.key), 4);
    final relic = data.items.entries.firstWhere(
      (e) => '${(e.value as Map)['rarity']}' == 'Relic',
    );
    expect(of(TowerRewardKind.gear, relic.key), 4);
    expect(of(TowerRewardKind.die, 'starter_die'), 0);
    expect(of(TowerRewardKind.die, 'iron_die'), 0);
    expect(of(TowerRewardKind.die, 'flame_die'), 1);
    expect(of(TowerRewardKind.die, 'greenwood_die'), 2);
    expect(of(TowerRewardKind.die, 'chorus_die'), 3);
    expect(of(TowerRewardKind.die, 'tearglass_die'), 4);
    expect(of(TowerRewardKind.spell, 'spell_arcane_bolt'), 0);
    expect(of(TowerRewardKind.fuse), 4);
    expect(of(TowerRewardKind.rare), 3);
    expect(of(TowerRewardKind.clanOath), 3);
    expect(of(TowerRewardKind.gamble), 1);
    expect(of(TowerRewardKind.statPick), 0);
    expect(of(TowerRewardKind.purse), 0);
    expect(of(TowerRewardKind.bundle), 0);
  });
}
