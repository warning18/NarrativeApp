// Why a stall will not sell a good (issue #1729): too few coins, or coins
// enough and nothing in it for the hero (health full, bag full, no skill to
// work on). It reads the good as Core built it and changes nothing.
import '../../data/tower/tower_one_choice.dart';

/// Whether [g] is refused for want of coins ([wallet], the hero's): the only
/// case where its price is written in red.
bool towerStallShort(TowerStoreGood g, int wallet) => g.price > wallet;

/// The string key of the stall's reason for refusing [g], which cannot be
/// bought now, to a hero with [wallet] coins.
String towerStallRefusalKey(TowerStoreGood g, int wallet) {
  // The Stranger's rare card to a hero who already carries one (2.10.455).
  if (g.kind == TowerStoreGoodKind.rareCard && g.cardId == null) {
    return 'tower_ware_rare_held';
  }
  if (towerStallShort(g, wallet)) return 'tower_merchant_poor';
  return switch (g.kind) {
    TowerStoreGoodKind.salve => 'tower_merchant_no_use_health',
    TowerStoreGoodKind.potions => 'tower_merchant_no_use_bag',
    _ => switch (g.id) {
        'relic_light' => 'tower_merchant_no_use_health',
        'skill_fuse' => 'tower_merchant_no_use_fuse',
        'skill_rank' => 'tower_merchant_no_use_rank',
        _ => 'tower_merchant_no_use',
      },
  };
}
