// The Carver's core (docs/proposals/carver-skills.md, the user's answers of
// 17 December 2026): the warrior's Fury is carved as the die lands.
//
// - A striking face (an Attack face, or a Skill face that deals damage)
//   carves 1 Fury the moment it lands, on the roll and on every reroll; a
//   face rerolled away keeps its notch. This replaces "each hit the hero
//   lands adds 1 Fury".
// - The top stays [furyMax]: at it, the next damaging face confirmed is the
//   heavy blow, which spends it all (profession_cores.dart).
// - A notch carved at the top is the round's overflow: counted for the
//   round, then lost.
// - The foes' turn still feeds Fury as today.
//
// Live since v2.10.362 ([carverCoreLive], the user's go); the sweeps
// (qa_tower_sweep_test's TOWER_SWEEP_CARVER) set its numbers.
import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

import 'dart:math';

import 'face_keywords.dart' show painHealthShare;
import 'profession_cores.dart' show furyMax;
import 'starters_by_floor.dart' show starterOpen;

/// Live since v2.10.362 (the user's go, once the Fury bar was in).
const bool carverCoreLive = true;

/// Tests and the sweep: true plays the core, false never, null follows
/// [carverCoreLive].
@visibleForTesting
bool? carverCoreOverride;

bool get carverCoreOn => carverCoreOverride ?? carverCoreLive;

/// In story fights: off (v2.10.362). The Carver's numbers were tuned on
/// the Tower sweep; in the story it moved the warrior's bosses
/// (boss_balance_test) before the story was re-tuned for it, as the armour
/// meter's story switch waits too.
const bool carverStoryLive = false;
@visibleForTesting
bool? carverStoryOverride;
bool get carverStoryOn => carverStoryOverride ?? carverStoryLive;

/// The calling that carves (the warrior, Narrative's Carver).
const String carverCallingId = 'warrior';

/// Whether a hero of [professionId] plays the Carver's core, in a Tower
/// fight ([tower]) or a story fight (only when [carverStoryOn]).
bool carverCoreFor(String? professionId, {bool tower = true}) =>
    carverCoreOn && professionId == carverCallingId && (tower || carverStoryOn);

/// The core's levers, set by the sweeps (docs/simulation/carver-sweeps.md):
/// a blow the armour meter stops whole no longer feeds Fury (lever 1, the
/// manager's approved base), and a blow that gets through feeds it once a
/// foes' turn at most, not once a blow (sweep 3).
const bool carverStopFuryLive = false;
@visibleForTesting
bool? carverStopFuryOverride;
bool get carverStopFury => carverStopFuryOverride ?? carverStopFuryLive;

const bool carverThroughOnceLive = true;
@visibleForTesting
bool? carverThroughOnceOverride;
bool get carverThroughOnce =>
    carverThroughOnceOverride ?? carverThroughOnceLive;

/// Whether a face of [type] whose skill is [skill] (skills.json, for a
/// Skill face) strikes, and so carves: an Attack face, or a Skill face
/// that deals damage and neither heals nor blocks.
bool carverFaceStrikes(String type, Map<String, dynamic>? skill) {
  if (type == 'Attack') return true;
  if (type != 'Skill' || skill == null) return false;
  // A people skill that strikes every foe itself (rules 39).
  if (skill['strikesAll'] == true) return true;
  final multiplier = (skill['damageMultiplier'] as num?)?.toDouble() ?? 0;
  final heal = (skill['healAmount'] as num?)?.toInt() ?? 0;
  final block = (skill['blockAmount'] as num?)?.toInt() ?? 0;
  return multiplier > 0 && heal <= 0 && block <= 0;
}

/// One notch carved into [fury]: the Fury after it, and the overflow it
/// makes (1 when Fury was already at the top).
({int fury, int overflow}) carverCarve(int fury) => fury >= furyMax
    ? (fury: furyMax, overflow: 1)
    : (fury: fury + 1, overflow: 0);

// --- The three starters (carver-skills.md §1) --------------------------------
//
// - Set Your Feet: once a round, a Defend face raises the armour meter as
//   it lands (kept if rerolled away), not at confirm.
// - Blood Price: once a round, when Fury is one short of the top, Pain's
//   cost of health carves the last notch.
// - True Edge: a heavy blow fired in a round with no overflow Pierces.

/// Live with the core (v2.10.362).
const bool carverStartersLive = true;

@visibleForTesting
bool? carverStartersOverride;

bool get carverStartersOn => carverStartersOverride ?? carverStartersLive;

/// The sweep's ablation: only these starters play ('feet', 'price',
/// 'edge'); null, all three.
@visibleForTesting
Set<String>? carverStartersOnly;

/// Whether a hero of [professionId] knows the starter [id].
bool carverStarterFor(String? professionId, String id) =>
    carverCoreFor(professionId) &&
    carverStartersOn &&
    (carverStartersOnly?.contains(id) ?? true) &&
    starterOpen('warrior', id);

/// The open fight's Fury, for the Fury bar (UX) and the tests: Fury now,
/// and what the round carved past the top (the bar's OVER +N).
class CarverFuryApi {
  const CarverFuryApi({
    required this.fury,
    required this.overflow,
    required this.canPayPrice,
    required this.payPrice,
    required this.canUseArt,
    required this.useArt,
    required this.isArtUnlocked,
    required this.changes,
    this.artDud = _noDud,
  });

  static String? _noDud(String art) => null;

  /// Fires whenever Fury, the round's overflow, Blood Price or an art moves
  /// (a carve, a payment, an art, a heavy blow, the foes' notches, the
  /// round's end), for the Fury bar to redraw.
  final Listenable changes;

  final int Function() fury;
  final int Function() overflow;

  /// Blood Price (a starter): whether the player may pay it now, and paying
  /// it. The player's choice, so UX's Fury bar offers it (a chip) while
  /// [canPayPrice] holds.
  final bool Function() canPayPrice;
  final void Function() payPrice;

  /// The Fury arts (Bastion's: 'brace', 'shoulderIn', 'ram', by
  /// carver_bastion.dart's BastionSkill names): whether the player may use
  /// one now, and using it. Each once a round, paid in Fury, between rolls;
  /// UX's chips offer them.
  final bool Function(String art) canUseArt;
  final void Function(String art) useArt;

  /// Whether [art] is in this fight's kit (Bastion's, by Tower floor), so
  /// the bar can tell "locked" from "can't use now" ([canUseArt]).
  final bool Function(String art) isArtUnlocked;

  /// Why [art] is dimmed though paid for and in the kit: it would do
  /// nothing now (carver_bastion.dart's bastionArtDud), a string key for the
  /// chip's reason; null when it would do something.
  final String? Function(String art) artDud;
}

/// The open fight's Fury hooks (null with no Carver fight open).
CarverFuryApi? carverFuryApi;

/// Blood Price's cost for a hero of [maxHealth]: Pain's, a share of max
/// health, at least 1.
int carverPriceCost(int maxHealth) =>
    max(1, (maxHealth * painHealthShare).round());

/// Whether Blood Price can carve the last notch: Fury one short of the top,
/// not paid yet this round, and the health to pay it without falling.
bool carverPriceCovers(int fury, int health, int maxHealth,
        {required bool used}) =>
    !used && fury == furyMax - 1 && health > carverPriceCost(maxHealth);
