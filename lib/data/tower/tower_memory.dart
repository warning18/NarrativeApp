// Rules 36, the encounter memory (the user's idea of 27 December 2026, yes of
// 28 December; docs/simulation/encounter-memory.md, option (c)).
//
// The elements a player has not met for a while weigh more in the draw that
// chooses WHICH of them a place holds; how many places hold one never
// changes. The Tower and the Descent keep apart counts
// (TowerProgress.memory): for each element, the games since it was last met,
// counted only in games that reached a place where it could appear, and
// whether the last such game met it. A run begun on rules 36 freezes the
// weights as it begins (TowerRun.memory, towerWithPast); every weight at 1
// (no record yet, an older save) draws exactly as before. The player sees
// nothing of it.
//
// What it weighs: the chance merchant's keeper (the trader, the Hooded
// Stranger, the three rare merchants: towerMemoryKeeperRoll), the landing
// store's merchant or bargain (the parley keeps its share), the fork's doors
// (the one left out, the Market's store) and the Descent's ten events. The Tower's floor events (rival, test, shortcut) are
// left as they are: they hold on different floors, and every player meets
// them within a few climbs.

import 'dart:math';

import 'tower_rare_merchants.dart'
    show TowerRareKeeper, towerRareKeeperBand, towerRareMerchantShare;

/// A game not meeting an element adds this to its weight.
const double towerMemoryStep = .5;

/// The most an element may weigh, however long it was not met (reached after
/// five games).
const double towerMemoryCap = 3.5;

/// An element's weight in the game right after one that met it.
const double towerMemoryJustMet = .8;

/// The largest share of the hooded half (the Stranger's half of the chance
/// merchants) one rare merchant may take: 20 % of the half, 10 % of the
/// chance merchants (today's 8 % of the half, at weight 1).
const double towerMemoryRareCeiling = .20;

/// A rare merchant's share of the hooded half at weight 1 (today's
/// [towerRareMerchantShare] of all chance merchants).
const double towerMemoryRareShare = .08;

/// The Tower's elements, as the record counts them.
const List<String> towerMemoryTowerIds = [
  'trader', 'stranger', 'skills', 'dice', 'relics', 'bargain', //
  'door:market', 'door:rest', 'door:elite',
];

/// The Descent's elements: its rare merchants and its ten events
/// ('dev:' and the event's name, DescentEvent).
const List<String> towerMemoryDescentIds = [
  'skills', 'dice', 'relics', //
  'dev:lostPath', 'dev:collapse', 'dev:inscription', 'dev:figFruit',
  'dev:bridge', 'dev:den', 'dev:camp', 'dev:pool', 'dev:seed', 'dev:diary',
];

/// The memory id of rare merchant [keeper].
String towerMemoryRareId(TowerRareKeeper keeper) => keeper.name;

/// The floor (or depth) a run must reach for [id] to count it as a game it
/// could have been met in: the rare merchants' bands (the merchant after
/// floor 6 stands on 7), the first fork's doors (after floor 3), the first
/// Elite door (after floor 12); every other one from floor 2.
int towerMemoryFirstFloorOf(String id) => switch (id) {
      'skills' || 'dice' => 7,
      'relics' => 22,
      'door:market' || 'door:rest' => 4,
      'door:elite' => 13,
      _ => 2,
    };

/// The weight of an element met [since] games ago ([justMet]: the last game
/// that could meet it did).
double towerMemoryWeight(int since, {bool justMet = false}) => justMet
    ? towerMemoryJustMet
    : min(towerMemoryCap, 1 + towerMemoryStep * since);

/// [memory]'s weight for [id] (1 when it holds none).
double towerMemoryWeightOf(Map<String, double> memory, String id) =>
    memory[id] ?? 1;

/// Whether any of [ids] weighs other than 1 in [memory]: a draw among them
/// is today's otherwise, number for number.
bool towerMemoryMoves(Map<String, double> memory, Iterable<String> ids) =>
    ids.any((id) => (memory[id] ?? 1) != 1);

/// The merchant's weight in the landing's store draw: his two keepers'
/// mean (the rare merchants are the hooded half's).
double towerMemoryMerchantWeight(Map<String, double> memory) =>
    (towerMemoryWeightOf(memory, 'trader') +
        towerMemoryWeightOf(memory, 'stranger')) /
    2;

/// The merchant's and the bargain's shares ([merchant], [bargain], today's)
/// shared by their weights, their sum kept.
(double, double) towerMemoryStoreShares(
  Map<String, double> memory,
  double merchant,
  double bargain,
) {
  final m = merchant * towerMemoryMerchantWeight(memory);
  final b = bargain * towerMemoryWeightOf(memory, 'bargain');
  final scale = (merchant + bargain) / (m + b);
  return (m * scale, b * scale);
}

/// One of [ids] drawn on [random] by their weights in [memory] ([key] the
/// memory id of each).
String towerMemoryPick(
  Map<String, double> memory,
  List<String> ids,
  Random random, {
  String Function(String id)? key,
}) {
  final ws = [
    for (final id in ids) towerMemoryWeightOf(memory, key?.call(id) ?? id),
  ];
  var u = random.nextDouble() * ws.fold<double>(0, (a, b) => a + b);
  for (var i = 0; i < ids.length; i++) {
    u -= ws[i];
    if (u < 0) return ids[i];
  }
  return ids.last;
}

/// The keeper draw [roll] (0 to 1) of a chance merchant after [floor] read
/// through [memory], as a roll in today's layout (the rare merchants in
/// band at the bottom, [towerRareMerchantShare] each, the Stranger to .5,
/// the trader above): the trader and the hooded half split by the trader's
/// and the Stranger's weights; each rare merchant in band takes
/// [towerMemoryRareShare] of the half times his weight, at most
/// [towerMemoryRareCeiling]; the Stranger the rest of the half. [roll] as it
/// is when none of them weighs other than 1.
double towerMemoryKeeperRoll(
  Map<String, double> memory,
  double roll,
  int floor,
) {
  if (!towerMemoryMoves(memory, const [
    'trader',
    'stranger',
    'skills',
    'dice',
    'relics',
  ])) {
    return roll;
  }
  final wt = towerMemoryWeightOf(memory, 'trader');
  final ws = towerMemoryWeightOf(memory, 'stranger');
  final half = ws / (wt + ws);
  // The trader's: above the hooded half, as today's.
  if (roll >= half) return .75;
  final inHalf = roll / half;
  var at = 0;
  var acc = 0.0;
  for (final keeper in TowerRareKeeper.values) {
    final band = towerRareKeeperBand(keeper);
    if (floor < band.first || floor > band.last) continue;
    at++;
    acc += min(
      towerMemoryRareCeiling,
      towerMemoryRareShare *
          towerMemoryWeightOf(memory, towerMemoryRareId(keeper)),
    );
    // The middle of his slot in today's layout.
    if (inHalf < acc) return towerRareMerchantShare * (at - .5);
  }
  // The Stranger's: above every rare merchant's slot, below .5.
  return .3;
}
