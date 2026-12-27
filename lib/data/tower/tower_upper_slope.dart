// Floor 21 as a slope (the user's go of 22 December 2026, Core's mechanics
// report, top ten item 8): the upper foes' extra health (towerUpperFoeHealth,
// ×1.08 from floor 21) comes in over floors 21 to 24, a quarter a floor,
// instead of all at once. Floor 21 was the second deadliest floor of the
// climb (681 deaths in 10,000 climbs, against 448 on floor 20).
//
// Saved with the climb as it begins (TowerRun.upperSlope), so a climb under
// way keeps its rules.
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether a new climb plays the slope: on (v2.10.430).
const bool towerUpperSlopeLive = true;

@visibleForTesting
bool? towerUpperSlopeOverride;

bool get towerUpperSlopeOn => towerUpperSlopeOverride ?? towerUpperSlopeLive;

/// The first floor of the upper foes' health, and the floors it takes to
/// reach its whole.
const int towerUpperSlopeFirst = 21;
const int towerUpperSlopeFloors = 4;

/// The factor on floor [floor]'s foe health for a climb that plays the
/// slope ([on]), given the floor's own scale [topScale] (TowerFloor.
/// topHealthScale): the share of the extra this floor has reached, over
/// the whole. 1 off the slope, below floor 21 and from floor 24 on.
double towerUpperSlopeOf({
  required bool on,
  required int floor,
  required double topScale,
}) {
  if (!on || topScale <= 1 || floor < towerUpperSlopeFirst) return 1.0;
  final step = floor - towerUpperSlopeFirst + 1;
  if (step >= towerUpperSlopeFloors) return 1.0;
  final target = 1 + (topScale - 1) * step / towerUpperSlopeFloors;
  return target / topScale;
}
