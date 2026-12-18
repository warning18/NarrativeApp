// The Inker's core (docs/proposals/inker-skills.md): the rogue's Edge,
// carved as the die lands, as the Carver carves Fury.
//
// - A striking face (an Attack face, or a Skill face that deals damage)
//   carves 1 Edge the moment it lands, on the roll and on every reroll; a
//   face rolled away keeps its notch.
// - At the top ([inkerEdgeTop]) the next strike confirmed is an Edge
//   strike: both of its Flurry hits are sure criticals, and it spends the
//   Edge. A notch carved at the top is lost.
// - Edge is kept from round to round, and gone when the fight ends.
// - The starters: Quick Hands (once a round, a face rolled away that does
//   not strike carves 1 Edge too), Low Blow (an Edge strike Weakens its
//   target [inkerLowBlowPercent] % for a turn), Twist the Knife (an Edge
//   strike on a foe below half its health hits [inkerTwistDamage] harder).
//
// In the Tower only, for a climb on the reworked callings' rules (as the
// Carver: EncounterModifiers.towerCarver), behind [inkerCoreLive].
import 'dart:math';

import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

import 'starters_by_floor.dart' show starterOpen;

/// Off until UX-2's Edge bar is in (the user's go: on once the bar is).
const bool inkerCoreLive = false;

@visibleForTesting
bool? inkerCoreOverride;

bool get inkerCoreOn => inkerCoreOverride ?? inkerCoreLive;

/// The calling that inks (the rogue, Narrative's Inker).
const String inkerCallingId = 'rogue';

/// Whether a hero of [professionId] plays the Inker: in a Tower fight
/// ([tower]) only, as the Carver's story switch waits for the story's own
/// sweep.
bool inkerCoreFor(String? professionId, {bool tower = true}) =>
    inkerCoreOn && professionId == inkerCallingId && tower;

/// Edge's top (docs/simulation/inker-sweeps.md: 3 and 4 ran hot).
const int inkerEdgeTop = 5;

/// One notch carved into [edge]: the Edge after it (never past the top).
int inkerCarve(int edge) => min(inkerEdgeTop, edge + 1);

/// Whether [edge] makes the next strike an Edge strike.
bool inkerEdgeReady(int edge) => edge >= inkerEdgeTop;

/// Low Blow's Weaken (percent, one turn). Swept at 20: 4 points hot.
const int inkerLowBlowPercent = 10;

/// Twist the Knife's extra damage on a foe below half its health.
const int inkerTwistDamage = 2;

/// The sweep's ablation: only these starters play ('quick', 'lowblow',
/// 'twist'); null, all three.
@visibleForTesting
Set<String>? inkerStartersOnly;

/// Whether an Inker knows the starter [id] (all three come with the core).
bool inkerStarter(String id) =>
    (inkerStartersOnly?.contains(id) ?? true) && starterOpen('rogue', id);

/// The open fight's Edge, for UX-2's Edge bar and the tests: Edge now, its
/// top, and a listenable that fires whenever it moves (a carve, Quick Hands,
/// an Edge strike).
class InkerEdgeApi {
  const InkerEdgeApi({
    required this.edge,
    required this.changes,
    required this.quickUsed,
  });

  /// The starters' glyphs: Quick Hands used this round (Low Blow and Twist
  /// the Knife have no state: they act on an Edge strike).
  final bool Function() quickUsed;

  final int Function() edge;
  int get top => inkerEdgeTop;
  final Listenable changes;
}

/// The open fight's Edge hooks (null with no Inker fight open).
InkerEdgeApi? inkerEdgeApi;
