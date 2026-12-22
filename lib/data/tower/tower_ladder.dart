// The complexity ladder's trial switches (docs/proposals/
// tower-complexity-by-floor.md): each mechanic opened from a later floor,
// and the callings' instinct rules. Sweep hooks only, every one null (the
// live rules) until the user picks: nothing here plays in the app.
import 'package:flutter/foundation.dart' show visibleForTesting;

/// The floor a shared system opens on, by name, when the ladder trial sets
/// it (null: as live). Names: 'weather', 'gamble', 'rare', 'rival',
/// 'events' (the check and the shortcut), 'parley', 'bargain', 'meter'
/// (the armour meter; the Carver's own from 'carverMeter'), 'windup'.
@visibleForTesting
Map<String, int>? towerLadderFloorsOverride;

/// Whether [system] is open on [floor] under the ladder trial (always, off
/// the trial).
bool towerLadderOpen(String system, int floor) {
  final from = towerLadderFloorsOverride?[system];
  return from == null || floor >= from;
}

/// The callings' starters by floor under the trial: calling → starter id →
/// floor (null: starters_by_floor.dart's 1, 5, 10).
@visibleForTesting
Map<String, Map<String, int>>? towerLadderStarterFloorsOverride;

/// The Carver's instinct rule under the trial: 1, every die rerolled away
/// carves 1 Fury and the striking face confirmed carves 1; 2, only the
/// rerolls carve. Null: live (a striking face carves as it lands).
@visibleForTesting
int? towerLadderCarverRerollOverride;

/// The Inker's instinct rule under the trial: Edge carved by the striking
/// face confirmed only (not by those rolled away).
@visibleForTesting
bool? towerLadderInkerConfirmOverride;

/// The Tracker under the trial: no scatter before this floor (the Aim past
/// the top is lost instead).
@visibleForTesting
int? towerLadderScatterFromOverride;

/// The Kindler under the trial: the fire a spell cast adds.
@visibleForTesting
int? towerLadderKindleSpellOverride;

/// Rime's spells and passives by floor under the trial (id or name →
/// floor), and the Bastion kit's (name → floor).
@visibleForTesting
Map<String, int>? towerLadderRimeFloorsOverride;
@visibleForTesting
Map<String, int>? towerLadderBastionFloorsOverride;

// The rules read these (the overrides are the sweep's to set).
int? get towerLadderCarverReroll => towerLadderCarverRerollOverride;
bool get towerLadderInkerConfirm => towerLadderInkerConfirmOverride ?? false;
int get towerLadderScatterFrom => towerLadderScatterFromOverride ?? 0;
int get towerLadderKindleSpell => towerLadderKindleSpellOverride ?? 0;
Map<String, Map<String, int>>? get towerLadderStarterFloors =>
    towerLadderStarterFloorsOverride;
Map<String, int>? get towerLadderRimeFloors => towerLadderRimeFloorsOverride;
Map<String, int>? get towerLadderBastionFloors =>
    towerLadderBastionFloorsOverride;

/// The companion trial (docs/proposals/tower-vs-roguelikes.md §9.3): from
/// this floor a companion fights beside the hero (null: never).
@visibleForTesting
int? towerLadderCompanionFromOverride;

/// The companions.json records the trial draws from (the sweep loads them).
@visibleForTesting
Map<String, dynamic>? towerLadderCompanionsOverride;

/// Which companion: 'seed' (drawn by the climb's seed), or a companion id.
@visibleForTesting
String? towerLadderCompanionPickOverride;

/// The foes' health from the companion's floor on, times this (its
/// counterweight; null: 1).
@visibleForTesting
double? towerLadderCompanionStepOverride;

int? get towerLadderCompanionFrom => towerLadderCompanionFromOverride;
Map<String, dynamic>? get towerLadderCompanions =>
    towerLadderCompanionsOverride;
String get towerLadderCompanionPick =>
    towerLadderCompanionPickOverride ?? 'seed';
double get towerLadderCompanionStep => towerLadderCompanionStepOverride ?? 1.0;

/// Keen Eye's trace (the sweep's TOWER_SWEEP_KEEN): which part plays when
/// the perk is worn, 'loot' (a chest tier on floors 1 to 10) or 'rarity'
/// (a step on the first Level Up table); null, both (live).
@visibleForTesting
String? towerKeenEyePartOverride;
bool towerKeenEyePartOn(String part) =>
    towerKeenEyePartOverride == null || towerKeenEyePartOverride == part;

/// The companion trial's form: 'full' (every round from its floor), 'third'
/// (acts one round in three), 'bosses' (the floor-20 and floor-30 bosses
/// only), 'packs' (fights of three foes or more, from its floor), 'window:N'
/// (N floors from its floor), 'own' (the hero's own second die: its faces
/// and damage, never aimed at). Null: 'full'.
@visibleForTesting
String? towerLadderCompanionModeOverride;
String get towerLadderCompanionMode =>
    towerLadderCompanionModeOverride ?? 'full';
String? get towerKeenEyePart => towerKeenEyePartOverride;
