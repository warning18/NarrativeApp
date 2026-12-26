// Presence: Charisma in a Tower fight (the user's option A of 3 December
// 2026, Core's proposal): each point of the hero's Charisma modifier makes
// the foes of an ordinary floor waver sooner (fight_length.dart's
// waverShareOf: 25% of their health, 3 points more a point of modifier, at
// most 40%), and a foe that wavers flees at 50% a round, as today. Never a
// warden or a boss. A trial behind its own switch, off: a climb saves
// whether it plays it (TowerRun.presence).

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/fight_length.dart' show presenceOf;
import '../sim_combat.dart' show SimCharacter;
import 'tower_run.dart';
import 'tower_tables.dart' show TowerFloorKind;

/// Presence for new climbs: off until the user has tried it (the Settings
/// row, towerPresenceProvider, turns it on for the player's climbs).
const bool towerPresenceLive =
    true; // A rule of the game since v2.10.201 (the user's call).

/// Tests and the simulator only: in place of [towerPresenceLive]; null, as
/// it says.
@visibleForTesting
bool? towerPresenceOverride;

/// Whether a climb begun now plays Presence (read once, by towerStart:
/// TowerRun.presence).
bool get towerPresenceOn => towerPresenceOverride ?? towerPresenceLive;

/// The Presence [run]'s [hero] brings to a fight on a floor of [kind]: its
/// Charisma's (presenceOf) when the climb plays it and the floor is an
/// ordinary one; 0 otherwise.
int towerPresenceFor(TowerRun run, SimCharacter hero, TowerFloorKind kind) =>
    run.presence && kind == TowerFloorKind.fight
        ? presenceOf(hero.charisma)
        : 0;
