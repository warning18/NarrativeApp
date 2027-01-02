// The goblins' clan cards (rules 40, goblin_machine.dart): what the clans
// sell a goblin for their machine. Each opened clan pouch of a Level Up deals
// one more card on [towerGoblinOfferChance] of the tables, one of those its
// clan sells that fits the hero ([towerGoblinOffers]). It comes on top of the
// Level Up's own card, never in its place (measured: in its place, it cost a
// cleric 3 points of wins a card), and is kept in TowerRun.goblinCards.
//
// Who sells what, by what each clan stands for: the Cinder Compact forges
// (the workshop, the hammer), the Grey Vigil watches over the living (steady
// hands, the filter), the Salt Crows trade and shoot (spare parts, the
// magazine), the Mire Courts brew (spare parts, the mixture), the Ashen
// Penitents are patient (steady hands, the tank), the Lantern Dominion builds
// (the workshop, the tank). Every calling finds something at each.

import '../../combat/goblin_device.dart';
import '../../combat/goblin_machine.dart';
import 'tower_floors.dart';
import 'tower_levelup_loot.dart' show towerLevelUpsTaken;
import 'tower_rewards.dart' show TowerReward;
import 'tower_run.dart';
import 'tower_tables.dart';

/// One of the goblins' cards: its rarity (tower_card_rarity.dart's ladder, 0
/// to 4), how many a climb may take, the clans that sell it and the calling
/// it is for ('' for all).
typedef TowerGoblinOffer = ({
  int rarity,
  int most,
  Set<String> clans,
  String calling,
});

const String goblinBiggerWorkshop = 'bigger_workshop';
const String goblinSteadyHands = 'steady_hands';
const String goblinSpareParts = 'spare_parts';
const String goblinHeavierHead = 'heavier_head';
const String goblinBiggerMagazine = 'bigger_magazine';
const String goblinStickyMixture = 'sticky_mixture';
const String goblinSafetyFilter = 'safety_filter';
const String goblinInkTank = 'ink_tank';

const Map<String, TowerGoblinOffer> towerGoblinOffers = {
  goblinBiggerWorkshop: (
    rarity: 1,
    most: goblinTopParts - goblinMaxParts,
    clans: {'compact', 'dominion'},
    calling: '',
  ),
  goblinSteadyHands: (
    rarity: 1,
    most: 2,
    clans: {'vigil', 'penitents'},
    calling: '',
  ),
  goblinSpareParts: (
    rarity: 1,
    most: 1,
    clans: {'crows', 'mire'},
    calling: '',
  ),
  goblinHeavierHead: (
    rarity: 2,
    most: 1,
    clans: {'compact'},
    calling: 'warrior',
  ),
  goblinBiggerMagazine: (
    rarity: 2,
    most: 1,
    clans: {'crows'},
    calling: 'ranger',
  ),
  goblinStickyMixture: (
    rarity: 2,
    most: 1,
    clans: {'mire'},
    calling: 'rogue',
  ),
  goblinSafetyFilter: (
    rarity: 2,
    most: 1,
    clans: {'vigil'},
    calling: 'cleric',
  ),
  goblinInkTank: (
    rarity: 3,
    most: 1,
    clans: {'penitents', 'dominion'},
    calling: 'mage',
  ),
};

/// The share of clan pouches opened that deal a goblin's card.
double towerGoblinOfferChance = .30;

/// The studies: the only cards dealt; null, all.
Set<String>? towerGoblinOffersOnly;

/// [run] with card [index] of its offer, a goblin's, taken: the table stays
/// open for the Level Up's own card (a goblin's card never costs one).
TowerRun towerTakeGoblinCard(TowerRun run, int index) => run.copyWith(
      goblinCards: [...run.goblinCards, run.offer[index].id],
      offer: [
        for (var i = 0; i < run.offer.length; i++)
          if (i != index) run.offer[i],
      ],
    );

/// [run] about to take another card of its table: the goblin's cards still
/// on it come along, so the order never matters.
TowerRun towerKeepGoblinCards(TowerRun run) {
  final left = [
    for (final c in run.offer)
      if (c.kind == TowerRewardKind.goblin) c.id,
  ];
  return left.isEmpty
      ? run
      : run.copyWith(goblinCards: [...run.goblinCards, ...left]);
}

/// How many of each card [run] took.
Map<String, int> towerGoblinOffersTaken(TowerRun run) {
  final taken = <String, int>{};
  for (final id in run.goblinCards) {
    taken[id] = (taken[id] ?? 0) + 1;
  }
  return taken;
}

/// What [run]'s machine is made of: its cards played.
GoblinKit towerGoblinKitOf(TowerRun run) {
  if (!run.goblinMachine) return const GoblinKit();
  final taken = towerGoblinOffersTaken(run);
  int of(String id) => taken[id] ?? 0;
  return GoblinKit(
    maxParts: goblinMaxParts + of(goblinBiggerWorkshop),
    steadyHands: of(goblinSteadyHands),
    spareParts: of(goblinSpareParts) > 0,
    heavierHead: of(goblinHeavierHead) > 0,
    biggerMagazine: of(goblinBiggerMagazine) > 0,
    stickyMixture: of(goblinStickyMixture) > 0,
    safetyFilter: of(goblinSafetyFilter) > 0,
    inkTank: of(goblinInkTank) > 0,
  );
}

/// The card [clanId]'s pouch of [run]'s Level Up deals besides its own, or
/// null: a goblin on rules 40, drawn from the floor and the Level Up's number
/// (a reload deals the same).
TowerReward? towerGoblinOfferFor(TowerRun run, String clanId) {
  if (!run.goblinMachine || run.raceId != 'dwarf') return null;
  final random = towerRandom(run.seed,
      run.floor * 8 + towerLevelUpsTaken(run) % 7, TowerStream.goblinOffer);
  final roll = random.nextDouble();
  final pick = random.nextInt(1 << 30);
  if (roll >= towerGoblinOfferChance) return null;
  final taken = towerGoblinOffersTaken(run);
  final fits = [
    for (final MapEntry(:key, :value) in towerGoblinOffers.entries)
      if (value.clans.contains(clanId) &&
          (value.calling.isEmpty || value.calling == run.professionId) &&
          (towerGoblinOffersOnly?.contains(key) ?? true) &&
          (taken[key] ?? 0) < value.most)
        key,
  ];
  if (fits.isEmpty) return null;
  return TowerReward(TowerRewardKind.goblin,
      id: fits[pick % fits.length], clan: clanId);
}

/// The devices (goblin_device.dart, a proposal, switched off): a goblin's
/// Level Up [offer], one of its skill cards now and then the calling's device
/// in its place, until the climb holds it: in one [pouch] of the [pouches].
List<TowerReward> towerGoblinDeviceIn(
    TowerRun run, List<TowerReward> offer, Iterable<String> known,
    {required int pouch, required int pouches}) {
  final id = '${run.professionId}_goblin_device';
  if (!goblinDevicesOn ||
      goblinDeviceNumbers.chance <= 0 ||
      run.floor < goblinDeviceNumbers.fromFloor ||
      !run.goblinMachine ||
      run.raceId != 'dwarf' ||
      known.contains(id) ||
      offer.any((c) => c.id == id)) {
    return offer;
  }
  final at = offer.indexWhere((c) => c.kind == TowerRewardKind.skill);
  if (at < 0) return offer;
  final random = towerRandom(
      run.seed,
      90000 + run.floor * 8 + towerLevelUpsTaken(run) % 7,
      TowerStream.goblinOffer);
  if (random.nextInt(100) >= goblinDeviceNumbers.chance) return offer;
  if (random.nextInt(pouches) != pouch) return offer;
  return [
    for (var i = 0; i < offer.length; i++)
      i == at
          ? TowerReward(TowerRewardKind.skill, id: id, clan: offer[i].clan)
          : offer[i],
  ];
}
