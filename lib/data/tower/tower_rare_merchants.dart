// The three rare merchants (rules 23, v2.10.406, the user's "Create 3 other
// merchants like the hooded one for variety. Each one is rare to encounter
// but will provide special items"): each keeps a merchant met by chance at
// the bonfire, as the Hooded Stranger does, far more rarely than he.
//
// - Who keeps a chance merchant: the Stranger's own draw
//   (towerStrangerRollValue). On rules 23 its upper half is still the
//   Stair-Chandler's (his salve and potions as often as before); of its lower
//   half each rare merchant whose floor band holds the landing takes
//   [towerRareMerchantShare] from the bottom, the Stranger the rest. A rare
//   merchant keeps one stall a climb at most (a second of his landings is the
//   Stranger's). Never a Market, never a fixed shop, never a Green Descent.
// - Their stalls: no clan, no salve, no potions, no boon, three wares each,
//   each once ([towerRareWaresOf], [towerRarePriceOf]):
//   - the skill seller (floors 6 to 18): a fuse of two held skills, a
//     rank-up of the player's choice, three fresh skill cards a rarity step
//     up;
//   - the dice seller (floors 6 to 24): the calling's mastery die before it
//     is earned, the die of a clan not sworn, two hones on one face;
//   - the relic seller (floors 21 to 29): a Relic shown face up, the Phoenix
//     Sigil (worn at once: a blow that would fell the hero leaves it
//     standing, once a fight), the health back to full.
// Their names and lines are Narrative's (tower_rare_* strings). Pure, as the
// rest of lib/data/tower/.

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_clans_open.dart' show towerClanPoolOf;
import 'tower_events.dart' show TowerStockKind;
import 'tower_floors.dart' show TowerStream, towerRandom;
import 'tower_hero.dart';
import 'tower_mastery.dart' show towerMasteryDice;
import 'tower_rare_cards.dart' show towerFuseRecipesFor;
import 'tower_rewards.dart';
import 'tower_run.dart';
import 'tower_tables.dart';
import '../sim_combat.dart' show SimCharacter;

/// The first rules whose chance merchants may be a rare merchant.
const int towerRareMerchantRules = 23;

/// The share of the chance merchants' keeper draw each rare merchant in
/// band takes (of the Stranger's half: 0.5).
const double towerRareMerchantShare = .04;

/// The simulator's switch (qa_tower_sweep_test's TOWER_SWEEP_RARE): 'off'
/// for none, or a [TowerRareKeeper]'s name for him at every chance merchant
/// in his band; null for the game's draw.
@visibleForTesting
String? towerRareKeeperOverride;

/// The three rare merchants, in the order their shares are laid from the
/// bottom of the draw.
enum TowerRareKeeper {
  /// Skills: fuse, a rank-up chosen, fresh skill cards.
  skills,

  /// Dice: the mastery die early, a clan's die, two hones on one face.
  dice,

  /// Relics: a Relic, the Phoenix Sigil, the health back to full.
  relics,
}

/// The landings ([first] to [last], the floor the stall opens after) where
/// [keeper] may keep a chance merchant.
({int first, int last}) towerRareKeeperBand(TowerRareKeeper keeper) =>
    switch (keeper) {
      TowerRareKeeper.skills => (first: 6, last: 18),
      TowerRareKeeper.dice => (first: 6, last: 24),
      TowerRareKeeper.relics => (first: 21, last: 29),
    };

/// The rare merchant the keeper draw [roll] (0 to 1) gives a chance merchant
/// after [floor], before the once-a-climb rule: each merchant in band takes
/// [towerRareMerchantShare] from the bottom, in [TowerRareKeeper]'s order;
/// null for the rest of the draw.
TowerRareKeeper? towerRareKeeperOfRoll(double roll, int floor) {
  // The sweep's switch: none of them, or one at every chance merchant in
  // his band (the once-a-climb rule still holds: his first).
  switch (towerRareKeeperOverride) {
    case 'off':
      return null;
    case final String name:
      final keeper =
          TowerRareKeeper.values.where((k) => k.name == name).firstOrNull;
      if (keeper == null) break;
      final band = towerRareKeeperBand(keeper);
      return floor >= band.first && floor <= band.last ? keeper : null;
  }
  var at = 0;
  for (final keeper in TowerRareKeeper.values) {
    final band = towerRareKeeperBand(keeper);
    if (floor < band.first || floor > band.last) continue;
    at++;
    if (roll < towerRareMerchantShare * at) return keeper;
  }
  return null;
}

/// The ware ids (TowerRun.bought), by kind.
const Map<String, TowerStockKind> towerRareWareIds = {
  'skill_fuse': TowerStockKind.fuseSkills,
  'skill_rank': TowerStockKind.chosenRank,
  'skill_fresh': TowerStockKind.freshSkills,
  'dice_mastery': TowerStockKind.masteryDie,
  'dice_clan': TowerStockKind.clanDie,
  'dice_cut': TowerStockKind.trueCut,
  'relic_piece': TowerStockKind.relic,
  'relic_sigil': TowerStockKind.phoenixSigil,
  'relic_light': TowerStockKind.lastLight,
};

/// The id of ware [kind] ([towerRareWareIds]).
String towerRareWareId(TowerStockKind kind) =>
    towerRareWareIds.entries.firstWhere((e) => e.value == kind).key;

/// [keeper]'s three wares, in the order shown.
List<TowerStockKind> towerRareWaresOf(TowerRareKeeper keeper) =>
    switch (keeper) {
      TowerRareKeeper.skills => const [
          TowerStockKind.fuseSkills,
          TowerStockKind.chosenRank,
          TowerStockKind.freshSkills,
        ],
      TowerRareKeeper.dice => const [
          TowerStockKind.masteryDie,
          TowerStockKind.clanDie,
          TowerStockKind.trueCut,
        ],
      TowerRareKeeper.relics => const [
          TowerStockKind.relic,
          TowerStockKind.phoenixSigil,
          TowerStockKind.lastLight,
        ],
    };

/// The prices in coins (no clan's half price).
const int towerRareFusePrice = 14;
const int towerRareRankPrice = 9;
const int towerRareFreshPrice = 6;
const int towerRareMasteryDiePrice = 15;
const int towerRareClanDiePrice = 12;
const int towerRareTrueCutPrice = 10;
const int towerRareRelicPrice = 18;
const int towerRareSigilPrice = 25;
const int towerRareLastLightPrice = 10;

/// The price of rare ware [kind] (0 for any other).
int towerRarePriceOf(TowerStockKind kind) => switch (kind) {
      TowerStockKind.fuseSkills => towerRareFusePrice,
      TowerStockKind.chosenRank => towerRareRankPrice,
      TowerStockKind.freshSkills => towerRareFreshPrice,
      TowerStockKind.masteryDie => towerRareMasteryDiePrice,
      TowerStockKind.clanDie => towerRareClanDiePrice,
      TowerStockKind.trueCut => towerRareTrueCutPrice,
      TowerStockKind.relic => towerRareRelicPrice,
      TowerStockKind.phoenixSigil => towerRareSigilPrice,
      TowerStockKind.lastLight => towerRareLastLightPrice,
      _ => 0,
    };

/// The cards a choice ware lays out at most.
const int towerRareChoiceCards = 3;

/// The hones the true cut puts on one face (as many as the face takes).
const int towerTrueCutHones = 2;

/// The Phoenix Sigil (items.json, a Relic, uniqueEffect secondWind).
const String towerPhoenixSigilId = 'phoenix_sigil';

/// The random a rare stall after [floor] of [run] draws its [n]th set of
/// cards from (TowerStream.rareMerchant).
Random _rareRandom(TowerRun run, int floor, int n) =>
    towerRandom(run.seed, floor * 4 + n, TowerStream.rareMerchant);

/// The skill seller's fuse: one card per recipe [hero] can fuse, at most
/// [towerRareChoiceCards], in id order. Empty when it can fuse none.
List<TowerReward> towerRareFuseCards(
  SimCharacter hero,
  TowerData data, {
  bool merge = false,
}) =>
    [
      for (final r in towerFuseRecipesFor(
        hero,
        data,
        merge: merge,
      ).take(towerRareChoiceCards))
        TowerReward(TowerRewardKind.fuse, id: r.id),
    ];

/// The skill seller's rank-up: one card per skill on [run]'s hero's die
/// with a tier left, best first (towerRankUpsFor's order), at most
/// [towerRareChoiceCards]. Empty when none can be raised.
List<TowerReward> towerRareRankCards(
  TowerRun run,
  SimCharacter hero,
  TowerData data,
) {
  final ups = towerRankUpsFor('', towerHeroView(run, hero), data.skills) ??
      const <String>[];
  return [
    for (final id in ups.take(towerRareChoiceCards))
      TowerReward(TowerRewardKind.rankUp, id: id),
  ];
}

/// The skill seller's fresh skills: [towerRareChoiceCards] skill cards of
/// the Tower's pool one rarity step above the floor's draw (capped at the
/// top step), as a table deals them (a skill with no face for it a rank-up
/// card, towerCardOf), drawn after [floor] of [run].
List<TowerReward> towerRareFreshCards(
  TowerRun run,
  SimCharacter hero,
  TowerData data,
  int floor,
) {
  final random = _rareRandom(run, floor, 1);
  final step = min(maxRarityStep, towerRarityStep(floor, random) + 1);
  final view = towerHeroView(run, hero);
  // Banished or fused away: gone for the climb (#1835).
  bool gone(String id) => view.takenIds.contains(id);
  final pool = [
    for (final MapEntry(:key, :value) in data.skills.entries)
      if (!gone(key) && towerSkillInPool(view, key, value, step)) key,
  ]..sort();
  // The pool a step lower when the step's is too thin.
  if (pool.length < towerRareChoiceCards && step > 0) {
    pool.addAll(
      [
        for (final MapEntry(:key, :value) in data.skills.entries)
          if (!gone(key) &&
              !pool.contains(key) &&
              towerSkillInPool(view, key, value, step - 1))
            key,
      ]..sort(),
    );
  }
  final cards = <TowerReward>[];
  while (pool.isNotEmpty && cards.length < towerRareChoiceCards) {
    final id = pool.removeAt(random.nextInt(pool.length));
    final card = towerCardOf(view, data.skills, id, cards);
    if (card != null) cards.add(card);
  }
  return cards;
}

/// The mastery die of [hero]'s calling, owned or not.
String? towerRareMasteryDieIdOf(SimCharacter hero) =>
    towerMasteryDice[hero.professionId]?.id;

/// The dice seller's mastery die: the calling's sidegrade die
/// (towerMasteryDice) while the hero has none of it; null otherwise.
String? towerRareMasteryDieOf(SimCharacter hero, TowerData data) {
  final id = towerRareMasteryDieIdOf(hero);
  if (id == null || data.dice[id] == null) return null;
  if (hero.ownedDice.containsKey(id) || hero.diceId == id) return null;
  return id;
}

/// The dice seller's clan dice: the dice of the clans of the climb's pool
/// (towerClanPoolOf) not sworn, none the hero owns, at most
/// [towerRareChoiceCards], drawn after [floor] of [run].
List<TowerReward> towerRareClanDiceCards(
  TowerRun run,
  SimCharacter hero,
  TowerData data,
  int floor,
) {
  final dice = <String>{
    for (final clan in towerClanPoolOf(
      run.raceId,
      run.professionId,
      data,
      fourth: run.clanOathPace,
    ))
      if (!run.clanIds.contains(clan))
        if (towerClanDieOf(clan, data.dice) case final die?)
          if (!hero.ownedDice.containsKey(die) &&
              hero.diceId != die &&
              !run.banishedIds.contains(die))
            die,
  }.toList()
    ..sort();
  final random = _rareRandom(run, floor, 2);
  final cards = <TowerReward>[];
  while (dice.isNotEmpty && cards.length < towerRareChoiceCards) {
    cards.add(
      TowerReward(
        TowerRewardKind.die,
        id: dice.removeAt(random.nextInt(dice.length)),
      ),
    );
  }
  return cards;
}

/// The relic seller's Relic: one Relic of items.json (worn in a slot, not
/// the Phoenix Sigil, none the hero owns), drawn after [floor] of [run];
/// null when none is left.
String? towerRareRelicOf(
  TowerRun run,
  SimCharacter hero,
  TowerData data,
  int floor,
) {
  final relics = [
    for (final MapEntry(:key, :value) in data.items.entries)
      if (value is Map &&
          value['rarity'] == 'Relic' &&
          (value['equipSlot']?.toString() ?? '').isNotEmpty &&
          key != towerPhoenixSigilId &&
          !hero.ownedItemIds.contains(key))
        key,
  ]..sort();
  if (relics.isEmpty) return null;
  return relics[_rareRandom(run, floor, 3).nextInt(relics.length)];
}

/// The Relic [run] bought from the relic seller after [floor], or null.
String? towerRareRelicSoldAt(TowerRun run, TowerData data, int floor) {
  for (final card in run.stallExtra[floor] ?? const <TowerReward>[]) {
    final item = data.items[card.id];
    if (card.kind == TowerRewardKind.gear &&
        card.id != towerPhoenixSigilId &&
        item is Map &&
        item['rarity'] == 'Relic') {
      return card.id;
    }
  }
  return null;
}

/// A piece of gear bought at a rare stall (the Relic, the Sigil): worn at
/// once whatever its score (TowerReward.amount 1, towerApplyReward).
TowerReward towerRareWornGear(String itemId) =>
    TowerReward(TowerRewardKind.gear, id: itemId, amount: 1);
