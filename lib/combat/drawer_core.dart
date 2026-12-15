// The Drawer's core (professions v3 §2, the user's "you add mana each time a
// mana face lands"): the mage, as a Drawer, pours a Mana face's mana into the
// pool the moment the die lands, on the roll or any reroll, not at the
// round's confirm. Spells can be cast between the rolls, before confirming
// (the fight already allows it once the dice rest). A face poured and then
// rerolled away keeps its mana in the pool: rerolling is a way to fish for
// mana. At confirm, the face the die ended on adds only what it did not pour
// (a critical's extra, a core's).
//
// The pool's level is read as a state (drawerPoolStateOf), for the
// orientations to come (docs/proposals/drawer-skills.md): empty, exactly
// full, over the top. The core alone keeps the pool's top as today: what
// would pass it is counted as overflow for the orientations, not kept.
//
// Off (drawerCoreLive): nothing changes until the sweep is read and the user
// says so.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether the Drawer's core plays.
const bool drawerCoreLive = false;
@visibleForTesting
bool? drawerCoreOverride;
bool get drawerCoreOn => drawerCoreOverride ?? drawerCoreLive;

/// The calling that draws (the mage, Narrative's Drawer).
const String drawerCallingId = 'mage';

/// Whether a hero of [professionId] plays the Drawer's core.
bool drawerCoreFor(String? professionId) =>
    drawerCoreOn && professionId == drawerCallingId;

/// The pool's states (the orientations read them).
enum DrawerPoolState {
  /// Nothing in the pool.
  empty,

  /// Some, under the top.
  partial,

  /// Exactly at the top.
  full,

  /// More was poured than the top holds (the round's overflow above 0).
  over,
}

/// The state of a pool of [mana] out of [maxMana] that has had [overflow]
/// poured past its top this round.
DrawerPoolState drawerPoolStateOf(int mana, int maxMana, {int overflow = 0}) {
  if (overflow > 0) return DrawerPoolState.over;
  if (mana <= 0) return DrawerPoolState.empty;
  if (mana >= maxMana) return DrawerPoolState.full;
  return DrawerPoolState.partial;
}

/// A pour: [mana] of a face into a pool of [current] out of [maxMana].
/// The pool after it (never past the top) and what passed the top.
({int pool, int overflow}) drawerPour(int current, int mana, int maxMana) {
  final next = current + mana;
  return next > maxMana
      ? (pool: maxMana, overflow: next - maxMana)
      : (pool: next, overflow: 0);
}

/// The mana the face a Drawer's die ended on still adds at confirm:
/// [gained] (the face's whole mana, a critical's included) less what it
/// [poured] as it landed, never below 0.
int drawerManaAtConfirm(int gained, int poured) =>
    gained - poured < 0 ? 0 : gained - poured;
