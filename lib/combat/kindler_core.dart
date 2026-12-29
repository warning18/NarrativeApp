// The Kindler's core (docs/proposals/kindler-skills.md): the cleric's
// Watchfire, kindled as the die lands.
//
// - A kindling face (a Mana face, a Heal face, or a Skill face that heals
//   or gives mana) adds [kindlerKindle] fire to the Watchfire the moment it
//   lands, on the roll and on every reroll; a face rolled away keeps it.
// - The fire is the live Watchfire's (profession_cores.dart): it takes the
//   foes' blows first, and what is left burns the foe at the round's end.
// - In exchange, a heal from the die burns the foe for its amount once
//   ([kindlerHealBurnShare]), not twice.
// - The starters: Ember Ward (once a round, a Defend face rolled away
//   kindles too), Sanctuary (the round's burn heals [kindlerSanctuaryHeal]),
//   Bank the Coals (a quarter of the fire stays after the round's burn).
//
// In the Tower only, for a climb on the reworked callings' rules (as the
// Carver: EncounterModifiers.towerCarver), behind [kindlerCoreLive].
import 'dart:math';

import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

import 'profession_cores.dart' show watchfireCapShare;
import 'starters_by_floor.dart' show starterOpen;

/// Live since v2.10.375 (the user's go, with UX-2's fire bar).
const bool kindlerCoreLive = true;

@visibleForTesting
bool? kindlerCoreOverride;

bool get kindlerCoreOn => kindlerCoreOverride ?? kindlerCoreLive;

/// The calling that kindles (the cleric, Narrative's Kindler).
const String kindlerCallingId = 'cleric';

/// Whether a hero of [professionId] plays the Kindler: in a Tower fight
/// ([tower]) only.
bool kindlerCoreFor(String? professionId, {bool tower = true}) =>
    kindlerCoreOn && professionId == kindlerCallingId && tower;

/// The fire a kindling face adds as it lands (swept: 2 ran hot).
const int kindlerKindle = 1;

/// The fire a spell the Kindler casts adds (v2.10.427, the user's go: a spell
/// is the Kindler's obvious pick, it feeds the Watchfire).
const int kindlerSpellKindleLive = 1;

/// The sweep's hook: wins over [kindlerSpellKindleLive].
@visibleForTesting
int? kindlerSpellKindleOverride;

int get kindlerSpellKindle =>
    kindlerSpellKindleOverride ?? kindlerSpellKindleLive;

/// What a heal from the die burns the foe for, times itself (the live
/// Watchfire's is 2.0).
const double kindlerHealBurnShare = 1.0;

/// Sanctuary's heal when the round's fire burns.
const int kindlerSanctuaryHeal = 1;

/// Bank the Coals: the share of the fire left after the round's burn.
int kindlerCoalsLeft(int fire) => max(0, fire) ~/ 4;

/// Whether a face of [type] with skill [skill] (skills.json, for a Skill
/// face) kindles.
bool kindlerFaceKindles(String type, Map<String, dynamic>? skill) {
  if (type == 'Mana' || type == 'Heal') return true;
  if (type != 'Skill' || skill == null) return false;
  return ((skill['healAmount'] as num?) ?? 0) > 0 ||
      ((skill['manaGain'] as num?) ?? 0) > 0;
}

/// The fire after [kindle] more, for a hero of [maxHealth]: never past the
/// Watchfire's cap.
int kindlerFireAfter(int fire, int kindle, int maxHealth) =>
    min((maxHealth * watchfireCapShare).round(), fire + max(0, kindle));

/// The sweep's ablation: only these starters play ('ward', 'sanctuary',
/// 'coals'); null, all three.
@visibleForTesting
Set<String>? kindlerStartersOnly;

/// Whether a Kindler knows the starter [id] (all three come with the core).
bool kindlerStarter(String id) =>
    (kindlerStartersOnly?.contains(id) ?? true) && starterOpen('cleric', id);

/// The open fight's Watchfire, for UX-2's fire bar and the tests: the fire
/// now, its cap, and a listenable that fires whenever it moves.
class KindlerFireApi {
  const KindlerFireApi({
    required this.fire,
    required this.cap,
    required this.changes,
    required this.wardUsed,
  });

  /// The starters' glyphs: Ember Ward used this round (Sanctuary and Bank
  /// the Coals have no state: they act at the round's burn).
  final bool Function() wardUsed;

  final int Function() fire;
  final int Function() cap;
  final Listenable changes;
}

/// The open fight's fire hooks (null with no Kindler fight open).
KindlerFireApi? kindlerFireApi;
