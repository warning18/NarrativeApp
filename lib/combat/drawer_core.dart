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

import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

/// Whether the Drawer's core plays.
const bool drawerCoreLive = false;
@visibleForTesting
bool? drawerCoreOverride;
bool get drawerCoreOn => drawerCoreOverride ?? drawerCoreLive;

/// What the Ash Well multiplies a Drawer's Mana face by at confirm. The
/// pour replaces the Ash Well's double and its discount (the sweep,
/// docs/simulation/drawer-sweeps.md: with both kept, the core alone more
/// than doubled the mage's wins); the empty start and the heal after a win
/// stay.
const int drawerAshWellLive = 1;
@visibleForTesting
int? drawerAshWellOverride;
int get drawerAshWellMultiplier => drawerAshWellOverride ?? drawerAshWellLive;

/// Whether a Drawer's spells keep the Ash Well's discount (1 mana off).
const bool drawerAshWellDiscountLive = false;
@visibleForTesting
bool? drawerAshWellDiscountOverride;
bool get drawerAshWellDiscount =>
    drawerAshWellDiscountOverride ?? drawerAshWellDiscountLive;

/// Whether a hero of [professionId] with the Ash Well gets its discount.
bool ashWellDiscountFor(String? professionId) =>
    !drawerCoreFor(professionId) || drawerAshWellDiscount;

/// Whether a pour carries the Wisdom bonus (else the face's own mana only,
/// and the bonus comes once, at confirm, from the face the die ended on).
const bool drawerPourWisdomLive = false;
@visibleForTesting
bool? drawerPourWisdomOverride;
bool get drawerPourWisdom => drawerPourWisdomOverride ?? drawerPourWisdomLive;

/// The mana a Drawer's Mana face pours as it lands: its signed [value],
/// with the [wisdomBonus] when [drawerPourWisdom].
int drawerPourOf(int value, int wisdomBonus) =>
    value + (drawerPourWisdom ? wisdomBonus : 0);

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

// The three starters (drawer-skills.md §1, revision 1), every Drawer's from
// the first fight. Off (drawerStartersLive) until swept against the core.
// Each works once a round:
// - Brimming Hand (up): a pour that leaves the pool 1 or 2 short of full
//   fills it.
// - Open Vein (down): the one mana a spell is short of is paid with
//   [drawerVeinHealth] health (6: with the Drawer casting after its die, as
//   the fight lets it, cheaper carried the starters alone;
//   docs/simulation/drawer-sweeps.md).
// - Two Hands (across): a spell of another element than the last one cast
//   this fight costs 1 less (never under 1).

/// Whether the Drawer's starters play (with the core).
const bool drawerStartersLive = false;
@visibleForTesting
bool? drawerStartersOverride;
bool get drawerStartersOn => drawerStartersOverride ?? drawerStartersLive;

/// Whether a hero of [professionId] has the Drawer's starters.
bool drawerStartersFor(String? professionId) =>
    drawerStartersOn && drawerCoreFor(professionId);

/// The sweep's one-starter runs: only these play ('brim', 'vein',
/// 'hands'); null, all three.
@visibleForTesting
Set<String>? drawerStartersOnly;
bool _starter(String id) => drawerStartersOnly?.contains(id) ?? true;

/// The health Open Vein takes for the missing mana.
const int drawerVeinHealthLive = 6;
@visibleForTesting
int? drawerVeinHealthOverride;
int get drawerVeinHealth => drawerVeinHealthOverride ?? drawerVeinHealthLive;

/// How far short of full a pour can be for Brimming Hand to fill it.
const int drawerBrimWidthLive = 2;
@visibleForTesting
int? drawerBrimWidthOverride;
int get drawerBrimWidth => drawerBrimWidthOverride ?? drawerBrimWidthLive;

/// Brimming Hand: what a pour that left the pool at [pool] out of
/// [maxMana] adds, the round's brim [used] or not.
int drawerBrimOf(int pool, int maxMana, {required bool used}) =>
    _starter('brim') &&
            !used &&
            pool < maxMana &&
            pool >= maxMana - drawerBrimWidth
        ? maxMana - pool
        : 0;

/// Open Vein: whether a spell of [cost] can be cast from a pool of [mana]
/// by a hero at [health], the round's vein [used] or not.
bool drawerVeinCovers(int mana, int cost, int health, {required bool used}) =>
    _starter('vein') && !used && cost - mana == 1 && health > drawerVeinHealth;

/// Two Hands: what a spell of [cost] and [element] costs after a spell of
/// [lastElement] (this fight's last; null before the first), the round's
/// [used] or not.
int drawerTwoHandsCost(int cost, String element,
        {String? lastElement, required bool used}) =>
    _starter('hands') &&
            !used &&
            lastElement != null &&
            element != lastElement &&
            cost > 1
        ? cost - 1
        : cost;

/// The hold of a pour (hold-a-pour, UX-2's idea A: a long-press on the
/// landed Mana die), as the fight exposes it, by the die's actor id: whether
/// it can be held, hold and release it, the drop held on it, and the pool's
/// level once it is released (with what would pass the top). The open
/// fight registers it in [drawerHoldApi].
class DrawerHoldApi {
  const DrawerHoldApi({
    required this.canHold,
    required this.hold,
    required this.release,
    required this.heldOf,
    required this.previewRelease,
    required this.changes,
  });
  final bool Function(String actorId) canHold;
  final void Function(String actorId) hold;
  final void Function(String actorId) release;
  final int Function(String actorId) heldOf;
  final ({int pool, int overflow}) Function(String actorId) previewRelease;

  /// Fires whenever the pool or a held drop moves (a hold, a release, an
  /// auto-hold, a pour, a spell paid, a confirm), for the mana meter and
  /// the seals to redraw.
  final Listenable changes;
}

/// The open fight's hold hooks (null with no fight open).
DrawerHoldApi? drawerHoldApi;
