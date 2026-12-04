// Builds and pace (the Player's playtest of December 2026, the user's go of
// 4 December): four trials, each behind its own switch, off by default and
// saved with the climb as it begins (TowerRun.mageMana, earlyDie,
// oneStatCard, shortWardens). With all four off, the climb plays as before.
//
// - Mage mana: the Mage's Ash Well opens a fight with half its mana, not
//   none (it died on floors 2 and 3, unable to cast in the opening rounds).
// - Second die earlier: a Level Up hand on floors 3 to 5 offers a die while
//   the hero owns one die (no die card was seen in six climbs).
// - One "+1 stat" card a hand: a Level Up pouch deals at most one stat card
//   (four hands of seven held two).
// - Shorter Wardens: a Warden's foe has less health (Wardens took 8 to 17
//   rounds).

import 'package:flutter/foundation.dart' show visibleForTesting;

/// The share of its max mana the Mage's Ash Well opens a fight with, with
/// Mage mana on (rounded down; 0 otherwise, the core's own rule).
const double towerMageOpeningShare = .5;

/// The floors whose Level Up hand offers a die, with Second die earlier
/// on, while the hero owns [towerEarlyDieOwnedMax] dice or fewer.
const Set<int> towerEarlyDieFloors = {3, 4, 5};
const int towerEarlyDieOwnedMax = 1;

/// The stat cards a Level Up pouch deals at most, with One stat card on.
const int towerHandStatCardsMax = 1;

/// A Warden's foe's health, with Shorter Wardens on (the fight's
/// EncounterModifiers.healthMultiplier: its first foe).
const double towerWardenHealthScale = .8;

/// Whether a new climb plays each trial: off.
const bool towerMageManaLive = false;
const bool towerEarlyDieLive = false;
const bool towerOneStatCardLive = false;
const bool towerShortWardensLive = false;

/// Test hooks: when set, win over the Live values.
@visibleForTesting
bool? towerMageManaOverride;
@visibleForTesting
bool? towerEarlyDieOverride;
@visibleForTesting
bool? towerOneStatCardOverride;
@visibleForTesting
bool? towerShortWardensOverride;

/// Whether a new climb plays each trial (its override, else its Live).
bool get towerMageManaOn => towerMageManaOverride ?? towerMageManaLive;
bool get towerEarlyDieOn => towerEarlyDieOverride ?? towerEarlyDieLive;
bool get towerOneStatCardOn => towerOneStatCardOverride ?? towerOneStatCardLive;
bool get towerShortWardensOn =>
    towerShortWardensOverride ?? towerShortWardensLive;
