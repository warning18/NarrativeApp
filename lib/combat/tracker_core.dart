// The Tracker's core (docs/proposals/tracker-skills.md): the ranger's Aim,
// carved as the die lands, read with the Trail's sight of the next face.
//
// - A striking face (an Attack face, or a Skill face that deals damage)
//   carves 1 Aim the moment it lands, on the roll and on every reroll.
// - At the top ([trackerAimTop]) the next strike confirmed is a Called
//   Shot: it hits [trackerCalledShot] times as hard and Pierces, and spends
//   the Aim.
// - A notch carved at the top scatters the Aim to 0: the ranger, who sees
//   the next face coming (the Trail), stops rerolling in time.
// - The starters: Steady Breath (once a round, a face that does not strike
//   carves 1 too), Hobble (a Called Shot slows its target, the Pitch Hand's
//   short Weaken), Patience (once a fight, a scatter keeps half the Aim).
//
// In the Tower only, for a climb on the reworked callings' rules (as the
// Carver: EncounterModifiers.towerCarver), behind [trackerCoreLive].
import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

import 'starters_by_floor.dart' show starterOpen;

/// Off until UX-2's Aim bar is in (the user's go: on once the bar is).
const bool trackerCoreLive = false;

@visibleForTesting
bool? trackerCoreOverride;

bool get trackerCoreOn => trackerCoreOverride ?? trackerCoreLive;

/// The calling that tracks (the ranger).
const String trackerCallingId = 'ranger';

/// Whether a hero of [professionId] plays the Tracker: in a Tower fight
/// ([tower]) only.
bool trackerCoreFor(String? professionId, {bool tower = true}) =>
    trackerCoreOn && professionId == trackerCallingId && tower;

/// Aim's top (docs/simulation/tracker-sweeps.md: 4 ran hot).
const int trackerAimTop = 5;

/// What a Called Shot hits for, times itself (×2 ran hot).
const double trackerCalledShot = 1.5;

/// One notch carved into [aim] by a striking face: the Aim after it (past
/// the top it scatters: to half with [patience], else to 0).
({int aim, bool scattered}) trackerCarve(int aim, {bool patience = false}) =>
    aim < trackerAimTop
        ? (aim: aim + 1, scattered: false)
        : (aim: patience ? trackerAimTop ~/ 2 : 0, scattered: true);

/// Whether [aim] makes the next strike a Called Shot.
bool trackerShotReady(int aim) => aim >= trackerAimTop;

/// The sweep's ablation: only these starters play ('breath', 'hobble',
/// 'patience'); null, all three.
@visibleForTesting
Set<String>? trackerStartersOnly;

/// Whether a Tracker knows the starter [id] (all three come with the core).
bool trackerStarter(String id) =>
    (trackerStartersOnly?.contains(id) ?? true) && starterOpen('ranger', id);

/// The open fight's Aim, for UX-2's Aim bar and the tests: Aim now, its
/// top, and a listenable that fires whenever it moves (a carve, a scatter,
/// Steady Breath, a Called Shot).
class TrackerAimApi {
  const TrackerAimApi({
    required this.aim,
    required this.changes,
    required this.breathUsed,
    required this.patienceUsed,
    required this.nextScatters,
  });

  /// At the top of the Aim, whether the Trail's next face strikes (a reroll
  /// would scatter the Aim): the bar's warning.
  final bool Function() nextScatters;

  final int Function() aim;

  /// The starters' glyphs: Steady Breath used this round, Patience used this
  /// fight (Hobble has no state: it fires on a Called Shot).
  final bool Function() breathUsed;
  final bool Function() patienceUsed;
  int get top => trackerAimTop;
  final Listenable changes;
}

/// The open fight's Aim hooks (null with no Tracker fight open).
TrackerAimApi? trackerAimApi;
