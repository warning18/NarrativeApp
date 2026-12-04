// Calling mastery (docs/proposals/tower-mastery-clan-rank.md, the user's go
// of 4 December 2026): each calling earns mastery points at the end of
// every climb played with it, and ranks open small rewards (a title, a
// sidegrade die, looks). The points are always counted (TowerProgress
// .mastery); the rewards wait for the switch, saved with the climb as it
// begins (TowerRun.mastery). Off by default.
//
// The only rule a rank opens is rank 2's die: a sidegrade of the calling's
// own die (the same six faces' total value, one face of another kind),
// waiting in the bag from floor 0 (TowerRun.masteryDie). The other ranks
// are words and looks (UX and Narrative), read from towerMasteryRankOf.
//
// The clans' favour (TowerProgress.favour) is counted here too, with no
// rank and no effect yet: the clan rank PR reads it.

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_heat_carte.dart' show towerCartePicksOf;
import 'tower_run.dart';
import 'tower_tables.dart';

/// Whether a new climb plays calling mastery's rewards: off.
const bool towerMasteryLive = false;

/// Test hook: when set, wins over [towerMasteryLive].
@visibleForTesting
bool? towerMasteryOverride;

/// Whether a new climb plays calling mastery's rewards.
bool get towerMasteryOn => towerMasteryOverride ?? towerMasteryLive;

// ---------------------------------------------------------------------------
// Points and ranks.

/// The points a climb earns its calling: each floor cleared, each Warden
/// and boss beaten, the top, and each Heat level per boss beaten.
const int towerMasteryPerFloor = 1;
const int towerMasteryPerWarden = 2;
const int towerMasteryPerBoss = 5;
const int towerMasteryForTop = 10;
const int towerMasteryHeatPerBoss = 1;

/// The points each rank needs (rank 1 to 5).
const List<int> towerMasteryRanks = [25, 75, 150, 300, 500];

/// The rank that opens the sidegrade die.
const int towerMasteryDieRank = 2;

/// The points an old save's calling starts with when it has won at the top
/// (TowerProgress.heatWonBy): rank 2's (the user's decision).
int get towerMasteryOldWinPoints => towerMasteryRanks[towerMasteryDieRank - 1];

/// The Heat levels a climb of [heat] plays: its ladder level, or the rules
/// an à la carte climb picked.
int towerMasteryHeatOf(int heat) =>
    towerIsCarte(heat) ? towerCartePicksOf(heat).length : heat;

/// The mastery points [run] earns its calling when it ends (none while it
/// goes on).
int towerMasteryPointsOf(TowerRun run) {
  if (!run.isOver) return 0;
  final cleared = run.floorsCleared;
  final heat = towerMasteryHeatOf(run.heat);
  var points = cleared * towerMasteryPerFloor;
  for (var floor = 1; floor <= cleared; floor++) {
    switch (towerBudgetOf(floor).kind) {
      case TowerFloorKind.warden:
        points += towerMasteryPerWarden;
      case TowerFloorKind.boss:
        points +=
            (floor == towerTop ? towerMasteryForTop : towerMasteryPerBoss) +
                heat * towerMasteryHeatPerBoss;
      default:
    }
  }
  return points;
}

/// The rank of [points]: 0 (none) to 5.
int towerMasteryRankOf(int points) {
  var rank = 0;
  for (final need in towerMasteryRanks) {
    if (points >= need) rank++;
  }
  return rank;
}

/// The points still needed for the next rank after [points], or null at
/// rank 5.
int? towerMasteryToNextOf(int points) {
  for (final need in towerMasteryRanks) {
    if (points < need) return need - points;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Rank 2: the sidegrade dice.

/// One sidegrade die: its calling's own die ([base]), each of its six faces
/// named from the base's ([faces], in order), and its names.
class TowerMasteryDie {
  const TowerMasteryDie(this.id, this.base, this.faces,
      {required this.name, required this.nameFr});

  final String id;
  final String base;

  /// The base's face names, one per face: a name twice copies that face.
  final List<String> faces;
  final String name;
  final String nameFr;
}

/// Each calling's sidegrade die: its own die with one face changed for
/// another of its faces (the total value kept).
/// - warrior: a Slash becomes a Guard (more shield, less blade);
/// - rogue: the Heavy Blow becomes a second Profession Technique (the
///   calling's own tricks twice);
/// - ranger: the Guard becomes a third Slash (all blade);
/// - mage: the Ward becomes a second Focus (more mana, no shield);
/// - cleric: the Arcane Jab becomes a second Ward (no blade, more shield).
const Map<String, TowerMasteryDie> towerMasteryDice = {
  'warrior': TowerMasteryDie(
      'warrior_mastery_die',
      'starter_die',
      [
        'Slash',
        'Guard',
        'Heavy Blow',
        'Guard',
        'Profession Technique',
        'Heritage Technique'
      ],
      name: 'Shield-oath die',
      nameFr: 'Dé du serment-bouclier'),
  'rogue': TowerMasteryDie(
      'rogue_mastery_die',
      'starter_die',
      [
        'Slash',
        'Slash',
        'Profession Technique',
        'Guard',
        'Profession Technique',
        'Heritage Technique'
      ],
      name: 'Cutpurse die',
      nameFr: 'Dé du coupe-bourse'),
  'ranger': TowerMasteryDie(
      'ranger_mastery_die',
      'starter_die',
      [
        'Slash',
        'Slash',
        'Heavy Blow',
        'Slash',
        'Profession Technique',
        'Heritage Technique'
      ],
      name: 'Quarry die',
      nameFr: 'Dé de la traque'),
  'mage': TowerMasteryDie(
      'mage_mastery_die',
      'apprentice_die',
      [
        'Focus',
        'Channeling',
        'Arcane Jab',
        'Focus',
        'Profession Technique',
        'Heritage Technique'
      ],
      name: 'Deep-focus die',
      nameFr: 'Dé de la concentration'),
  'cleric': TowerMasteryDie(
      'cleric_mastery_die',
      'apprentice_die',
      [
        'Focus',
        'Channeling',
        'Ward',
        'Ward',
        'Profession Technique',
        'Heritage Technique'
      ],
      name: 'Vigil die',
      nameFr: 'Dé de la veille'),
};

/// [dice] with the sidegrade dice added (TowerData.dice), each built from
/// its base die's faces; as it is when a base is missing.
Map<String, dynamic> towerMasteryDiceTable(Map<String, dynamic> dice) {
  final added = <String, dynamic>{};
  for (final spec in towerMasteryDice.values) {
    final base = dice[spec.base];
    if (base is! Map || dice.containsKey(spec.id)) continue;
    final faces = [
      for (final name in spec.faces) _faceNamed(base, name),
    ];
    if (faces.any((f) => f == null)) continue;
    added[spec.id] = {
      ...base.cast<String, dynamic>(),
      'diceName': spec.id,
      'diceName_en': spec.name,
      'diceName_fr': spec.nameFr,
      'cost': 0,
      'faces': faces,
    };
  }
  return added.isEmpty ? dice : {...dice, ...added};
}

Map<String, dynamic>? _faceNamed(Map die, String name) {
  for (final face in (die['faces'] as List?) ?? const []) {
    if (face is Map && face['faceName'] == name) {
      return {...face.cast<String, dynamic>()};
    }
  }
  return null;
}

/// The sidegrade die a new climb of [professionId] takes with [points] of
/// mastery, when [on]: its id, or '' below rank 2 (or an unknown calling).
String towerMasteryDieFor(String professionId, int points, {bool on = true}) {
  if (!on || towerMasteryRankOf(points) < towerMasteryDieRank) return '';
  return towerMasteryDice[professionId]?.id ?? '';
}

// ---------------------------------------------------------------------------
// The clans' favour (counted only; the clan rank PR gives it effects).

/// The favour a climb earns a clan.
const int towerFavourSworn = 3;
const int towerFavourPerGift = 1;
const int towerFavourSwornPerBoss = 2;
const int towerFavourSwornTop = 5;
const int towerFavourPerBargain = 1;

/// The Bargain characters' clans (tower_bargains.dart's deals, by name).
const Map<String, String> towerBargainClans = {
  'tally': 'dominion',
  'broker': 'crows',
  'ember': 'penitents',
  'smith': 'compact',
  'courtier': 'mire',
};

/// The favour [run] earns each clan when it ends (none while it goes on):
/// sworn to it (its oath taken, and each boss beaten and the top while
/// sworn), each of its gift cards taken, each deal with its Bargain
/// character accepted.
Map<String, int> towerFavourOf(TowerRun run) {
  if (!run.isOver) return const {};
  final out = <String, int>{};
  void add(String clan, int n) {
    if (clan.isEmpty || n <= 0) return;
    out[clan] = (out[clan] ?? 0) + n;
  }

  // The cards the clans' standing is replayed from (Old friend's start
  // gift is the perk's, not a card taken: left out).
  for (final card
      in towerStandingCardsOf(run).skip(run.friend.isNotEmpty ? 1 : 0)) {
    if (card.kind == TowerRewardKind.clanOath) {
      add(card.id, towerFavourSworn);
    } else {
      add(card.clan, towerFavourPerGift);
    }
  }
  final cleared = run.floorsCleared;
  for (final clan in run.clanIds) {
    for (var floor = 1; floor <= cleared; floor++) {
      if (towerBudgetOf(floor).kind == TowerFloorKind.boss) {
        add(clan,
            floor == towerTop ? towerFavourSwornTop : towerFavourSwornPerBoss);
      }
    }
  }
  for (final floor in run.bargainTaken) {
    final deal = run.bargainDeals[floor]?.split(':').first;
    add(towerBargainClans[deal] ?? '', towerFavourPerBargain);
  }
  // The Tally-Clerk's bargain (the old one, or Fresher Bargains' first
  // character): its cut taken (TowerRun.bargains above 0), never in
  // bargainTaken.
  for (final MapEntry(:key, :value) in run.bargains.entries) {
    final deal = run.bargainDeals[key]?.split(':').first;
    if (value > 0 && (deal == null || deal == 'tally')) {
      add(towerBargainClans['tally']!, towerFavourPerBargain);
    }
  }
  return out;
}
