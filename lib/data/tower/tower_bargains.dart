// Fresher Bargains (tower_fresh.dart; Narrative's six characters): which
// character a Bargain draws, what taking it does, and how the hero carries
// it for the rest of the climb. The Tally-Clerk plays as before.

import 'dart:math';

import '../../combat/dice_faces.dart' show isTowerEmptyFace;
import '../sim_combat.dart' show SimCharacter;
import 'tower_clan_rank.dart' show towerClanBargainCostOf;
import 'tower_coin_sink.dart' show towerSmithDiceOf, towerSmithTypes;
import 'tower_floors.dart' show TowerStream, towerRandom;
import 'tower_fresh.dart';
import 'tower_hero.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

/// The draw a Bargain's character reads (its own, on the board stream).
const int towerBargainDraw = 6000;

/// The character of the Bargain whose store is on floor [floor] of [run]
/// (TowerRun.bargainDeals; the Tally-Clerk when none was drawn).
TowerBargainDeal towerBargainDealAt(TowerRun run, int floor) {
  final id = run.bargainDeals[floor]?.split(':').first;
  return TowerBargainDeal.values.firstWhere(
    (d) => d.name == id,
    orElse: () => TowerBargainDeal.tally,
  );
}

/// [run] with the character of the Bargain opening on store floor [floor]
/// drawn and kept (fresher Bargains; [run] as it is without the trial or
/// once drawn). Narrative's guards: the Cup-Factor from floor
/// towerBrokerFirstFloor, the Ember Sister only with her price in hand and
/// no Shrine on the same fork ([shrineOnFork]), the Croupier only with a
/// potion, the Smith only with a face to lose.
TowerRun towerDrawBargain(
  TowerRun run,
  TowerData data,
  int floor, {
  bool shrineOnFork = false,
}) {
  if (!run.freshBargains || run.bargainDeals.containsKey(floor)) return run;
  final hero = towerHeroOf(run, data);
  final band = towerBandOf(floor);
  final eligible = [
    TowerBargainDeal.tally,
    // S1 (the user's pick of 4 December 2026): only the Tally-Clerk on the
    // first floors, so the early climb keeps its stat point.
    if (floor > towerBargainTallyOnlyFloorMax) ...[
      if (floor >= towerBrokerFirstFloor) TowerBargainDeal.broker,
      if (!shrineOnFork && run.coins >= towerEmberCoins[band])
        TowerBargainDeal.ember,
      if (run.potions >= 1) TowerBargainDeal.croupier,
      if (towerSmithDealFacesOf(hero, run) != null) TowerBargainDeal.smith,
      TowerBargainDeal.courtier,
    ],
  ];
  final deal = eligible[towerRandom(
    run.seed,
    towerBargainDraw + floor,
    TowerStream.board,
  ).nextInt(eligible.length)];
  return run.copyWith(bargainDeals: {...run.bargainDeals, floor: deal.name});
}

/// The Smith's faces on [hero]'s die in play: its weakest face that can
/// lose (an Attack, Defend or Heal face above 0) and its best Attack face
/// (another one); null when there is none of either. [run], when it is a
/// climb begun since #1842, leaves out the faces a skill covers: a loss
/// there costs nothing, a gain there is never rolled.
({String die, int weak, int best})? towerSmithDealFacesOf(
  SimCharacter hero, [
  TowerRun? run,
]) {
  final dice = towerSmithDiceOf(hero);
  if (dice.isEmpty) return null;
  final die = dice.first;
  final faces = hero.ownedDice[die] ?? const [];
  bool covered(int i) =>
      (run?.decFixes ?? false) &&
      (hero.diceSkillAssignments['$i'] ?? '').isNotEmpty;
  int value(int i) => (faces[i]['value'] as num?)?.toInt() ?? 0;
  int? weak;
  for (var i = 0; i < faces.length; i++) {
    if (!towerSmithTypes.contains(faces[i]['type']) ||
        value(i) <= 0 ||
        covered(i)) {
      continue;
    }
    if (weak == null || value(i) < value(weak)) weak = i;
  }
  int? best;
  for (var i = 0; i < faces.length; i++) {
    if (faces[i]['type'] != 'Attack' || i == weak || covered(i)) continue;
    if (best == null || value(i) > value(best)) best = i;
  }
  if (weak != null && best != null) return (die: die, weak: weak, best: best);
  // A die with rules 28's Empty Face may hold one Attack face only (the
  // starter die's Strike), tied with its Guard: the best Attack first, then
  // the weakest of the others, so the Smith still deals. A die of older
  // rules keeps its faces as above.
  if (!faces.any(isTowerEmptyFace)) return null;
  best = null;
  for (var i = 0; i < faces.length; i++) {
    if (faces[i]['type'] != 'Attack' || covered(i)) continue;
    if (best == null || value(i) > value(best)) best = i;
  }
  if (best == null) return null;
  weak = null;
  for (var i = 0; i < faces.length; i++) {
    if (!towerSmithTypes.contains(faces[i]['type']) ||
        value(i) <= 0 ||
        i == best ||
        covered(i)) {
      continue;
    }
    if (weak == null || value(i) < value(weak)) weak = i;
  }
  return weak == null ? null : (die: die, weak: weak, best: best);
}

/// What the Bargain of character [deal] on store floor [floor] gives and
/// costs [hero] now: the numbers its texts' {n} read (a cost of 0 or a
/// gain of 0 has no figure).
({int cost, int gain}) towerBargainNumbersOf(
  TowerBargainDeal deal,
  int floor,
  SimCharacter hero, {
  TowerRun? run,
}) {
  final n = _bargainNumbersOf(deal, floor, hero);
  // Clan rank 3 with the character's clan: its cost one step lower.
  return run == null
      ? n
      : (cost: towerClanBargainCostOf(run, deal, n.cost), gain: n.gain);
}

({int cost, int gain}) _bargainNumbersOf(
  TowerBargainDeal deal,
  int floor,
  SimCharacter hero,
) {
  final band = towerBandOf(floor);
  return switch (deal) {
    TowerBargainDeal.tally => (
        cost: max(1, (hero.maxHealth * towerBargainHealthShare).round()),
        gain: towerBargainPoints,
      ),
    TowerBargainDeal.broker => (
        cost: max(1, (hero.maxHealth * towerBrokerShare[band]).round()),
        gain: towerBrokerCoins[band],
      ),
    TowerBargainDeal.ember => (
        cost: towerEmberCoins[band],
        gain: (towerEmberHeal[band] * 100).round(),
      ),
    TowerBargainDeal.croupier => (cost: 1, gain: towerCroupierPoints),
    TowerBargainDeal.smith => (
        cost: towerSmithDealLoss,
        gain: towerSmithDealGain,
      ),
    TowerBargainDeal.courtier => (
        cost: 0,
        gain: max(1, (hero.maxHealth * towerCourtierShare).round()),
      ),
  };
}

/// [run] taking (or refusing) the fresh Bargain of character [deal] on
/// store floor [floor]: what it pays now (the coins, the heal, the potion)
/// and what the hero carries (TowerRun.bargains' cut, bargainTaken,
/// bargainDeals' record). The Tally-Clerk is towerChooseBargain's own.
TowerRun towerTakeFreshBargain(
  TowerRun run,
  TowerData data,
  int floor,
  TowerBargainDeal deal,
  bool accept, {
  SimCharacter? hero,
}) {
  if (!accept) return run.copyWith(bargains: {...run.bargains, floor: 0});
  final built = hero ?? towerHeroOf(run, data);
  final n = towerBargainNumbersOf(deal, floor, built, run: run);
  final taken = {...run.bargainTaken, floor};
  switch (deal) {
    case TowerBargainDeal.tally:
      return run;
    case TowerBargainDeal.broker:
      return run.copyWith(
        coins: run.coins + n.gain,
        coinsEarned: run.coinsEarned + n.gain,
        bargains: {...run.bargains, floor: n.cost},
        bargainTaken: taken,
      );
    case TowerBargainDeal.ember:
      if (run.coins < n.cost) return run;
      return run.copyWith(
        coins: run.coins - n.cost,
        health: min(
          built.maxHealth,
          run.health + (built.maxHealth * n.gain / 100).round(),
        ),
        bargains: {...run.bargains, floor: 0},
        bargainTaken: taken,
      );
    case TowerBargainDeal.croupier:
      if (run.potions < 1) return run;
      return run.copyWith(
        potions: run.potions - 1,
        bargains: {...run.bargains, floor: 0},
        bargainTaken: taken,
      );
    case TowerBargainDeal.smith:
      final faces = towerSmithDealFacesOf(built, run);
      if (faces == null) return run;
      return run.copyWith(
        bargains: {...run.bargains, floor: 0},
        bargainTaken: taken,
        bargainDeals: {
          ...run.bargainDeals,
          // The loss kept (clan rank 3 may lower it).
          floor: 'smith:${faces.die}:${faces.weak}:${faces.best}:${n.cost}',
        },
      );
    case TowerBargainDeal.courtier:
      return run.copyWith(
        health: run.health + n.gain,
        bargains: {...run.bargains, floor: 0},
        bargainTaken: taken,
        bargainDeals: {...run.bargainDeals, floor: 'courtier:${n.gain}'},
      );
  }
}

/// Whether the Tally-Clerk's point goes with the cut on store floor
/// [floor] (the Cup-Factor's cut pays coins instead).
bool towerBargainCutGivesStat(TowerRun run, int floor) =>
    towerBargainDealAt(run, floor) != TowerBargainDeal.broker;

/// What the fresh Bargains taken give [hero] for the rest of the climb (in
/// towerHeroOf): the Croupier's Luck, the Courtier's max health. The
/// Smith's faces are a die upgrade (towerDieUpgradesOf).
void towerApplyFreshBargains(TowerRun run, SimCharacter hero) {
  for (final floor in run.bargainTaken) {
    final record = run.bargainDeals[floor] ?? '';
    final parts = record.split(':');
    switch (towerBargainDealAt(run, floor)) {
      case TowerBargainDeal.croupier:
        hero.addAbilities({towerCroupierStat: towerCroupierPoints});
      case TowerBargainDeal.courtier:
        hero.maxHealth += int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
      case TowerBargainDeal.smith:
      // The Smith's faces: towerDieUpgradesOf (tower_die_upgrades.dart).
      case TowerBargainDeal.tally:
      case TowerBargainDeal.broker:
      case TowerBargainDeal.ember:
        break;
    }
  }
}

/// Whether the Courtier's promise hexes the floor [run] fights next: his
/// Bargain taken on the store just below it.
bool towerCourtierHexOf(TowerRun run) =>
    run.bargainTaken.contains(run.floor - 1) &&
    towerBargainDealAt(run, run.floor - 1) == TowerBargainDeal.courtier;
