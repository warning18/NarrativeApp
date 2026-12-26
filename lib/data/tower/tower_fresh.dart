// Fresher doors and Bargains (the Player's playtest, the user's go of 4
// December 2026; Narrative's words in docs/proposals/
// tower-bargains-doors-text.md): two trials, each behind its own switch,
// on since v2.10.151 (the user's decision; Settings can still turn each off)
// and saved with the climb as it begins (TowerRun.freshBargains,
// freshDoors). With both off, the climb plays as before.
//
// - Fresher Bargains: a Bargain draws one of six characters, each with its
//   own deal (towerBargainDealOf), drawn as the store opens and kept; on
//   floors 1 to 5 always the Tally-Clerk.
// - Fresher doors: two new doors (the Shrine: heals and lifts a Hex; the
//   Cache: coins), no Rest at full health, and the early forks drawn from
//   every kind but the Elite.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether a new climb plays each trial: on.
const bool towerFreshBargainsLive = true;
const bool towerFreshDoorsLive = true;

/// Test hooks: when set, win over the Live values.
@visibleForTesting
bool? towerFreshBargainsOverride;
@visibleForTesting
bool? towerFreshDoorsOverride;

/// Whether a new climb plays each trial (its override, else its Live).
bool get towerFreshBargainsOn =>
    towerFreshBargainsOverride ?? towerFreshBargainsLive;
bool get towerFreshDoorsOn => towerFreshDoorsOverride ?? towerFreshDoorsLive;

/// The floor band of [floor]: 0 for floors 1-10, 1 for 11-20, 2 above.
int towerBandOf(int floor) => floor <= 10 ? 0 : (floor <= 20 ? 1 : 2);

/// Fresher Bargains: the last floor whose bargain is always the
/// Tally-Clerk (S1, the user's pick of 4 December 2026).
const int towerBargainTallyOnlyFloorMax = 5;

// ---------------------------------------------------------------------------
// Doors.

/// The Shrine door: the share of max health it heals, and it lifts a Hex
/// on the floor fought next.
const double towerShrineHealShare = .15;

/// The Cache door: its coins, by band.
const List<int> towerCacheCoins = [6, 9, 12];

// ---------------------------------------------------------------------------
// Bargains: the six characters (Narrative's), each with its deal.

/// A Bargain's character and deal. [tally] is the Tally-Clerk, the one
/// Bargain of a climb without the trial.
enum TowerBargainDeal {
  /// The Tally-Clerk (Dominion): max health for a point to the damage stat.
  tally,

  /// The Cup-Factor (Salt Crows): max health for coins; floors 11 and up
  /// only (Narrative: the deal is thin below).
  broker,

  /// The Ember Sister (Ashen Penitents): coins for a heal; never on a fork
  /// that also offers a Shrine.
  ember,

  /// The Last Croupier (no clan): a potion for a point of Luck; only with
  /// a potion in the bag.
  croupier,

  /// The Deaf Smith (Cinder Compact): the weakest face of the die in play
  /// loses [towerSmithDealLoss], its best Attack face gains
  /// [towerSmithDealGain]; only with a face to lose.
  smith,

  /// The Courtier of the Reeds (Mire Courts): max health now, a Hex on the
  /// floor fought next.
  courtier,
}

/// The Cup-Factor: the first floor he appears on, the share of max health
/// he takes and the coins he pays, by band (floors 11-20, 21-30).
const int towerBrokerFirstFloor = 11;
const List<double> towerBrokerShare = [.10, .10, .12];
const List<int> towerBrokerCoins = [8, 12, 16];

/// The Ember Sister: her price in coins and the share of max health she
/// heals, by band.
const List<int> towerEmberCoins = [6, 10, 14];
const List<double> towerEmberHeal = [.30, .35, .40];

/// The Last Croupier: the stat he gives (one point, for the climb).
const String towerCroupierStat = 'luck';
const int towerCroupierPoints = 1;

/// The Deaf Smith: what the weakest face loses and the best Attack face
/// gains.
const int towerSmithDealLoss = 1;
const int towerSmithDealGain = 2;

/// The Courtier of the Reeds: the share of max health he lends.
const double towerCourtierShare = .10;
