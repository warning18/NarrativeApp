// The first Legate (the user's go of 22 December 2026, Core's mechanics
// report, top ten item 3): until a player has beaten the floor-10 boss once,
// that boss has [towerFirstLegateHealthScale] of its health. A new player's
// climbs died there one time in four (2,285 of 10,000 climbs with no
// unlocks); a player who has gone past floor 10 meets it whole.
//
// Read from the progress the game already keeps (TowerProgress.bestFloor,
// as tower_discovery.dart reads it) and saved with the climb as it begins
// (TowerRun.firstLegate), so a climb under way keeps its rules.
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_tables.dart' show TowerFloorKind;
import 'tower_progress.dart';

/// Whether a new climb plays the first Legate: on (v2.10.426).
const bool towerFirstLegateLive = true;

@visibleForTesting
bool? towerFirstLegateOverride;

bool get towerFirstLegateOn => towerFirstLegateOverride ?? towerFirstLegateLive;

/// The boss's floor the rule softens.
const int towerFirstLegateFloor = 10;

/// The first Legate's share of its health.
const double towerFirstLegateHealthScale = .85;

/// Whether a climb begun by a player of [progress] meets the first Legate:
/// no climb of theirs has gone past floor [towerFirstLegateFloor] yet, nor
/// won.
bool towerFirstLegateFor(TowerProgress progress) =>
    towerFirstLegateOn &&
    progress.bestFloor <= towerFirstLegateFloor &&
    // Beaten, and the climb left at its table (#1842).
    !progress.embersOpen &&
    progress.wins == 0;

/// The health scale of the floor-[floor] foe of [kind] on a climb that
/// [firstLegate] (TowerRun.firstLegate): [towerFirstLegateHealthScale] for
/// the floor-10 boss, else 1.
double towerFirstLegateScaleOf({
  required bool firstLegate,
  required int floor,
  required TowerFloorKind kind,
}) =>
    firstLegate && floor == towerFirstLegateFloor && kind == TowerFloorKind.boss
        ? towerFirstLegateHealthScale
        : 1.0;
