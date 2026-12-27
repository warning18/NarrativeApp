// A gentler start (the Player's second playtest, the user's decisions of 4
// December 2026: "all recommended"): two rules for the Tower's first floors.
//
// - The blow cap: on floors 1 to [towerBlowCapLastFloor], one foe blow takes
//   at most [towerBlowCapShare] of the hero's max health (four of five
//   deaths in the playtest were single spikes). A trial, on by default,
//   saved with the climb as it begins (TowerRun.blowCap).
// - The foe dice read: the Tower's foe dice are read with
//   [towerFoeDiceReadOf] more Perception on the early floors (most heroes
//   start at 1 against foes of Guile 1, so every die showed "?"). Only the
//   foe dice's picture reads it; the telegraph badges and the story's fights
//   are as they were.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// One foe blow's most, as a share of the hero's max health.
const double towerBlowCapShare = .30;

/// The last floor the blow cap holds on.
const int towerBlowCapLastFloor = 10;

/// Whether a new climb plays the blow cap: on.
const bool towerBlowCapLive = true;

/// Test hook: when set, wins over [towerBlowCapLive].
@visibleForTesting
bool? towerBlowCapOverride;

/// Whether a new climb plays the blow cap.
bool get towerBlowCapOn => towerBlowCapOverride ?? towerBlowCapLive;

/// The blow cap's share on [floor] for a climb that plays it ([on]), or
/// null (no cap).
double? towerBlowCapOf(int floor, {required bool on}) =>
    on && floor <= towerBlowCapLastFloor ? towerBlowCapShare : null;

/// The Perception the foe dice are read with on [floor], over the party's
/// own: +5 on floors 1 to 10, +3 on 11 to 20, none above.
int towerFoeDiceReadOf(int floor) => floor <= 10
    ? 5
    : floor <= 20
        ? 3
        : 0;
