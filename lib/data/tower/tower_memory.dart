import 'dart:math';

import 'tower_rare_merchants.dart';

// The encounter memory (rules 36, a STUDY: no screen, no save, nothing
// live). Each element the player has not met for a while weighs more in the
// draw that chooses WHICH element a place holds; how many places hold one is
// never changed. The weights are frozen for the whole game (set before it
// starts); none (null) gives today's draws exactly.

/// The weights of the game being played, by element id ('rival', 'test',
/// 'shortcut', 'parley', 'bargain', 'trader', 'stranger', 'skills', 'dice',
/// 'relics', 'door:market', 'door:rest', 'door:elite', 'dev:' and the Descent event's name); an
/// id left out weighs 1. Null: today's draws.
Map<String, double>? towerMemoryWeights;

/// The study's rival option (b): a rival the memory added that holds no
/// grudge falls to the next kind (tower_events.dart, _rivalFallThrough).
bool towerMemoryRivalFallThrough = false;

/// The study's option: the landing's parley keeps today's share, only the
/// merchant and the bargain share theirs by weight (a store never takes an
/// event's place).
bool towerMemoryStoresApart = false;

/// [id]'s weight this game.
double towerMemoryWeightOf(String id) => towerMemoryWeights?[id] ?? 1;

/// The largest share of the hooded half (the Stranger's half of the chance
/// merchants) one rare merchant may take, however long he was not met:
/// 20 % of the half, 10 % of the chance merchants (today 8 % of the half).
const double towerMemoryRareCeiling = .20;

/// [shares] (today's, in today's order) weighted by [ids]' weights and put
/// back to today's total: the thresholds of a draw whose total is kept.
List<double> towerMemoryShares(List<double> shares, List<String> ids) {
  final total = shares.fold<double>(0, (a, b) => a + b);
  final weighted = [
    for (var i = 0; i < shares.length; i++)
      shares[i] * towerMemoryWeightOf(ids[i]),
  ];
  final sum = weighted.fold<double>(0, (a, b) => a + b);
  return [for (final w in weighted) sum == 0 ? 0 : w * total / sum];
}

/// One of [ids] drawn by their weights on [random] (each today's 1).
String towerMemoryPick(List<String> ids, Random random,
    {String Function(String id)? key}) {
  final ws = [for (final id in ids) towerMemoryWeightOf(key?.call(id) ?? id)];
  var u = random.nextDouble() * ws.fold<double>(0, (a, b) => a + b);
  for (var i = 0; i < ids.length; i++) {
    u -= ws[i];
    if (u < 0) return ids[i];
  }
  return ids.last;
}

/// The keeper draw [roll] of a chance merchant after [floor] read through
/// the weights, as a roll in today's layout (rare merchants at the bottom,
/// .04 each in band, the Stranger to .5, the trader above): the trader and
/// the hooded half split by the trader's and the Stranger's weights; each
/// rare merchant in band takes 8 % of the half times his weight, at most
/// [towerMemoryRareCeiling]; the Stranger the rest of the half.
double towerMemoryKeeperRoll(double roll, int floor) {
  if (towerMemoryWeights == null) return roll;
  final wt = towerMemoryWeightOf('trader'),
      ws = towerMemoryWeightOf('stranger');
  final half = ws / (wt + ws);
  if (roll >= half) return .75;
  final inHalf = roll / half;
  var at = 0;
  var acc = 0.0;
  for (final keeper in TowerRareKeeper.values) {
    final band = towerRareKeeperBand(keeper);
    if (floor < band.first || floor > band.last) continue;
    at++;
    acc += min(towerMemoryRareCeiling, .08 * towerMemoryWeightOf(keeper.name));
    if (inHalf < acc) return towerRareMerchantShare * (at - .5);
  }
  return .3;
}
