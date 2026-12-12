// The climb's first fight a plain one, and an ambush straight into its
// fight (the user's feedback of 5 December 2026, approved): a trial, off by
// default, saved with the climb as it begins (TowerRun.calmFirst).
//
// With it:
// - floor 1 is a plain fight: no ambush, no Elite (the floor's or the
//   fight's own roll), no affix, no battlefield condition or weather
//   anomaly, no floor event. The early floors' balance stays (foes at
//   towerEarlyScale of the curve, the unlock damage factor, a quarter of
//   max health back after the floor): those are numbers, not the ambush.
// - an ambush floor (the early floors 2 and 3, towerAmbushFloor) draws no
//   event that asks a choice before its fight (a parley, a shortcut); the
//   pedlar and a new skill waiting for its face wait for the landing after
//   the fight. Its landing is the fight at once (towerLandingStepOf): only
//   the die and the gear to pick.

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_run.dart';
import 'tower_tables.dart' show towerForcedAmbushOf;

const bool towerCalmFirstLive =
    true; // A rule of the game since v2.10.201 (the user's call).
@visibleForTesting
bool? towerCalmFirstOverride;
bool get towerCalmFirstOn => towerCalmFirstOverride ?? towerCalmFirstLive;

/// Whether [run]'s floor is its calm first fight: floor 1 with the trial.
bool towerCalmFloor(TowerRun run) => run.calmFirst && run.floor == 1;

/// Whether [run]'s floor is an ambush taken straight into its fight: an
/// early floor (towerEarlyFloorOf) but the calm first, with the trial.
bool towerStraightAmbush(TowerRun run) =>
    run.calmFirst && run.floor > 1 && towerForcedAmbushOf(run.rules, run.floor);
