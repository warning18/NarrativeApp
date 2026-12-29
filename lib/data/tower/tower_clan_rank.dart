// Clan rank (docs/proposals/tower-mastery-clan-rank.md, the user's go of 4
// December 2026): each clan's favour (TowerProgress.favour, counted since
// v2.10.155 by towerFavourOf) gives it a rank, five shared names for every
// clan. A rank's reward works only on a climb that meets the clan:
// 1 its people greet the hero (words);
// 2 +1 on the check against its parley guardian;
// 3 its Bargain character's cost one step lower;
// 4 the climb may start sworn to it, and its banner trim (look);
// 5 its title and emblem (looks).
// A trial, off by default; a climb keeps the ranks it began with
// (TowerRun.clanRanks), so its rules never change on the way up.

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_fresh.dart' show TowerBargainDeal;
import 'tower_mastery.dart' show towerBargainClans;
import 'tower_run.dart';
import 'tower_tables.dart' show towerClans;

/// Whether a new climb plays the clan ranks' rewards: off.
const bool towerClanRankLive =
    true; // A rule of the game since v2.10.201 (the user's call).

/// Test hook: when set, wins over [towerClanRankLive].
@visibleForTesting
bool? towerClanRankOverride;

/// Whether a new climb plays the clan ranks' rewards.
bool get towerClanRankOn => towerClanRankOverride ?? towerClanRankLive;

/// The favour each rank needs (rank 1 to 5).
const List<int> towerClanRanks = [10, 30, 60, 100, 160];

/// The ranks that open each reward.
const int towerClanParleyRank = 2;
const int towerClanBargainRank = 3;
const int towerClanStartRank = 4;

/// Rank 2's edge on the clan's parley check.
const int towerClanParleyEdge = 1;

/// The rank of [favour]: 0 (none) to 5.
int towerClanRankOf(int favour) {
  var rank = 0;
  for (final need in towerClanRanks) {
    if (favour >= need) rank++;
  }
  return rank;
}

/// The favour still needed for the next rank after [favour], or null at
/// rank 5.
int? towerClanToNextOf(int favour) {
  for (final need in towerClanRanks) {
    if (favour < need) return need - favour;
  }
  return null;
}

/// The ranks a new climb takes from [favour] (each clan at rank 1 or more),
/// when [on]; none otherwise.
Map<String, int> towerClanRanksFor(Map<String, int> favour, {bool on = true}) =>
    !on
        ? const {}
        : {
            for (final clan in towerClans)
              if (towerClanRankOf(favour[clan] ?? 0) case final rank
                  when rank > 0)
                clan: rank,
          };

/// [run]'s rank with [clanId] (0 without the trial or the clan).
int towerClanRankIn(TowerRun run, String clanId) => run.clanRanks[clanId] ?? 0;

/// The edge on the check against a parley guardian of [clanId]: rank 2's
/// +1, or 0.
int towerClanParleyEdgeOf(TowerRun run, String clanId) =>
    towerClanRankIn(run, clanId) >= towerClanParleyRank
        ? towerClanParleyEdge
        : 0;

/// The clans a new climb may start sworn to (rank 4), in [towerClans]'
/// order, among [pool] (the clans open to it). With [setAside] (rules 38's
/// towerOathsSetAside), a clan whose oath is set aside offers none; its
/// rank 4 opens a choice among the pool's other oaths instead, so nobody
/// loses the sworn start they had earned.
List<String> towerClanStartOathsOf(Map<String, int> ranks,
    {Iterable<String> pool = towerClans, Set<String> setAside = const {}}) {
  bool ranked(String clan) => (ranks[clan] ?? 0) >= towerClanStartRank;
  final anyOpens = setAside.any((c) => pool.contains(c) && ranked(c));
  return [
    for (final clan in towerClans)
      if (pool.contains(clan) &&
          !setAside.contains(clan) &&
          (ranked(clan) || anyOpens))
        clan,
  ];
}

/// The cost of Bargain [deal] for [run] at [cost] (its usual): rank 3 with
/// the character's clan takes it one step lower, a quarter of it and at
/// least one, keeping a blood cut at one or more (a cut of 0 reads as a
/// refusal). The Courtier's cost is his Hex, and the Croupier is no clan's:
/// both as they are.
int towerClanBargainCostOf(TowerRun run, TowerBargainDeal deal, int cost) {
  final clan = towerBargainClans[deal.name];
  if (clan == null ||
      cost <= 0 ||
      towerClanRankIn(run, clan) < towerClanBargainRank) {
    return cost;
  }
  final int lower = cost - max<int>(1, cost ~/ 4);
  return switch (deal) {
    TowerBargainDeal.tally || TowerBargainDeal.broker => max<int>(1, lower),
    _ => max<int>(0, lower),
  };
}
