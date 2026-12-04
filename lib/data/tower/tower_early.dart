// Heat and coins earlier (the Player's playtest, the user's decision of 4
// December 2026): two trials, each behind its own switch, off by default and
// saved with the climb as it begins (TowerRun.earlyEmbers, cheapMerchant).
//
// - Early Embers: a climb that beats the floor-10 boss opens Embers (Heat 1)
//   for the next climbs (TowerProgress.embersOpen), not only a win at the
//   top. Heat 2 and up still open with a win at the level below.
// - Cheap merchants: on floors 1 to 10 a merchant sells its salve and its
//   potions at half price (the sworn clan's half price doesn't stack), so
//   the early coins buy something.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// The boss floor whose win opens Embers, with Early Embers on (a climb that
/// reaches the floor above it).
const int towerEarlyEmbersFloor = 10;

/// The last floor whose merchant sells at half price, with Cheap merchants
/// on.
const int towerCheapMerchantFloorMax = 10;

/// Whether a new climb plays each trial: on since v2.10.162 (the user's
/// decision); Settings can still turn each off.
const bool towerEarlyEmbersLive = true;
const bool towerCheapMerchantLive = true;

/// Test hooks: when set, win over the Live values.
@visibleForTesting
bool? towerEarlyEmbersOverride;
@visibleForTesting
bool? towerCheapMerchantOverride;

/// Whether a new climb plays each trial (its override, else its Live).
bool get towerEarlyEmbersOn => towerEarlyEmbersOverride ?? towerEarlyEmbersLive;
bool get towerCheapMerchantOn =>
    towerCheapMerchantOverride ?? towerCheapMerchantLive;
