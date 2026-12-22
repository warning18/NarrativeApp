// The callings' starters unlock by Tower floor (the manager's question of
// 18 December 2026, "isn't there too many starters?"): the first from the
// start, the second on floor [starterSecondFloor], the third on floor
// [starterThirdFloor]. Outside the Tower (floor 0) all three play.
//
// Live since v2.10.373 (the user's "All recommended, go ahead").
import '../data/tower/tower_ladder.dart' show towerLadderStarterFloors;
import 'package:flutter/foundation.dart' show visibleForTesting;

const bool startersByFloorLive = true;

@visibleForTesting
bool? startersByFloorOverride;

bool get startersByFloorOn => startersByFloorOverride ?? startersByFloorLive;

const int starterSecondFloor = 5;
const int starterThirdFloor = 10;

/// The Tower floor of the fight open now (the fight screen and the Tower's
/// bot set it as a fight opens; 0 outside the Tower: every starter plays).
int starterTowerFloor = 0;

/// Each calling's starters in the order they unlock: the one closest to the
/// core first (it teaches the core), the riskiest last.
const Map<String, List<String>> starterOrder = {
  'mage': ['brim', 'hands', 'vein'],
  'warrior': ['feet', 'edge', 'price'],
  'rogue': ['quick', 'twist', 'lowblow'],
  'cleric': ['ward', 'coals', 'sanctuary'],
  'ranger': ['breath', 'hobble', 'patience'],
};

/// Whether [calling]'s starter [id] plays on the current fight's floor.
bool starterOpen(String calling, String id) {
  if (!startersByFloorOn || starterTowerFloor <= 0) return true;
  // The ladder trial (tower_ladder.dart): its own floors.
  final ladder = towerLadderStarterFloors?[calling]?[id];
  if (ladder != null) return starterTowerFloor >= ladder;
  final order = starterOrder[calling];
  final index = order?.indexOf(id) ?? -1;
  if (index < 0) return true;
  final floor = switch (index) {
    0 => 1,
    1 => starterSecondFloor,
    _ => starterThirdFloor,
  };
  return starterTowerFloor >= floor;
}
