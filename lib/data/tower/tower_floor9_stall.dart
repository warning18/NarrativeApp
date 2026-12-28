// The merchant of floor 9 (#1241, docs/simulation/floor10-new-players.md): a
// fixed shop on the landing before the floor-10 boss, as floor 19 has before
// the floor-20 one. After floor 7 nothing on offer healed a hero: 18% of a
// new rogue's climbs ended on floor 10, most of them come in hurt with one
// potion. Its salve and potions are at the early half price
// (tower_early.dart).
//
// Saved with the climb as it begins (TowerRun.floor9Stall), so a climb under
// way keeps its rules. The Tower only, never a Green Descent.
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether a new climb has the merchant of floor 9: on.
const bool towerFloor9StallLive = true;

@visibleForTesting
bool? towerFloor9StallOverride;

bool get towerFloor9StallOn => towerFloor9StallOverride ?? towerFloor9StallLive;

/// The floor whose landing holds it.
const int towerFloor9Stall = 9;
