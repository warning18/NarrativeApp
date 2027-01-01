// Every Tower card's rarity, for the halo the user asked for on every card,
// the cards in hand too (manager's brief, 5 December 2026). The scale is
// the one the Level Up's skill and gift cards already read from
// skills.json: 0 common, 1 uncommon, 2 rare, 3 epic, 4 legendary
// (towerRarityIndex in the screens).

import 'tower_goblin_offers.dart' show towerGoblinOffers;
import 'tower_hero.dart';
import 'tower_rewards.dart';
import 'tower_tables.dart';

/// The rarity scale's top: legendary.
const int towerRarityTop = 4;

/// [card]'s rarity, 0 common to [towerRarityTop] legendary:
/// - a skill, and a skill's rank-up: the skill's own rarity in skills.json;
/// - a piece of gear: its item's (Common 0, Uncommon 1, Rare 2, Relic 4);
/// - a die: by its price (under 100 common, under 120 uncommon, under 160
///   rare, under 220 epic, else legendary; a die with no price is common);
/// - a spell: by its mana (2 or less common, 3 uncommon, 4 rare, 5 epic,
///   more legendary);
/// - a clan's oath and a rare rule card epic, a fuse card legendary, the
///   face-down gamble uncommon;
/// - a stat pick, a purse and a bundle common.
///
/// A card whose id is in no table is common.
int towerCardRarityOf(TowerReward card, TowerData data) {
  switch (card.kind) {
    case TowerRewardKind.skill:
    case TowerRewardKind.rankUp:
      return _named(data.skills[card.id], _skillRarities);
    case TowerRewardKind.gear:
      return _named(data.items[card.id], _itemRarities);
    case TowerRewardKind.die:
      final row = data.dice[card.id];
      final cost = row is Map ? (row['cost'] as num?)?.toInt() ?? 0 : 0;
      return cost < 100
          ? 0
          : cost < 120
              ? 1
              : cost < 160
                  ? 2
                  : cost < 220
                      ? 3
                      : 4;
    case TowerRewardKind.spell:
      final row = data.spells[card.id];
      final mana = row is Map ? (row['manaCost'] as num?)?.toInt() ?? 0 : 0;
      return (mana - 2).clamp(0, towerRarityTop);
    case TowerRewardKind.clanOath:
    case TowerRewardKind.rare:
      return 3;
    case TowerRewardKind.fuse:
      return towerRarityTop;
    case TowerRewardKind.goblin:
      return towerGoblinOffers[card.id]?.rarity ?? 1;
    case TowerRewardKind.gamble:
      return 1;
    case TowerRewardKind.statPick:
    case TowerRewardKind.purse:
    case TowerRewardKind.bundle:
      return 0;
  }
}

const _skillRarities = ['common', 'uncommon', 'rare', 'epic', 'legendary'];
const _itemRarities = ['common', 'uncommon', 'rare', '', 'relic'];

int _named(Object? row, List<String> scale) {
  final name = row is Map ? '${row['rarity'] ?? ''}'.toLowerCase() : '';
  final i = name.isEmpty ? -1 : scale.indexOf(name);
  return i < 0 ? 0 : i;
}
