// The Drawer's Rime (docs/proposals/drawer-skills.md §3): "measure your
// pour". Live since v2.10.352 (the user's go): every mage plays Rime
// until the orientation is chosen at creation.
//
// - Engine (the user's pick, trigger (a)): a pour that lands the pool
//   exactly on the cost of an Ice spell the Drawer knows (once a round)
//   chills the foe that hits hardest and can still freeze (the live Chill,
//   element_stacks.dart). In a Rime fight the Chill holds (a boss's falls).
// - Payoff: the live freeze at 3 Chill (a boss resists) and the live
//   Shatter; the Drawer's Chill never freezes a foe two turns running, and
//   its ice holds against its own Shatter.
// - Risk: a pour past the top melts every foe's Chill.
// - No hold (the user, 16 December): every Mana face pours the moment it
//   lands, so a reroll keeps its risk; the bot plays around it by spending
//   down before the die.
// - The first build's skills (★): Cold Snap, Still Air, Ice Lance and
//   Glacier (spells here, never in spells.json: offered to no calling),
//   Brittle, Rime Bite, Glass Shards and Absolute Zero (passives,
//   [DrawerRimeSkill]). Hoarfrost Face and Measure come with the second
//   build. Until the orientations are offered (chosen at creation), a Rime
//   Drawer holds the whole first build in a fight (the trial kit) and the
//   sweep grants it by floor.

import '../data/tower/tower_ladder.dart' show towerLadderRimeFloors;
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'drawer_core.dart' show drawerCoreFor;
import 'element_stacks.dart';
import 'spells.dart';
import 'status_effect.dart';

/// Whether the Drawer's Rime plays (with the core).
const bool drawerRimeLive = true;
@visibleForTesting
bool? drawerRimeOverride;
bool get drawerRimeOn => drawerRimeOverride ?? drawerRimeLive;

/// The Rime passives a Drawer holds in the fight; null, the whole first
/// build (the trial kit, until the orientations are offered).
@visibleForTesting
Set<DrawerRimeSkill>? drawerRimeSkillsOverride;
Set<DrawerRimeSkill> get drawerRimeTrialKit =>
    drawerRimeSkillsOverride ?? DrawerRimeSkill.values.toSet();

/// The trial kit's passives in a fight on Tower floor [towerFloor] (0
/// outside the Tower): by floor, as the sweeps grant them ([rimeSkillsAt]),
/// so the player plays what was balanced; elsewhere the whole first build.
Set<DrawerRimeSkill> rimeTrialKitAt(int towerFloor) =>
    drawerRimeSkillsOverride ??
    (towerFloor > 0
        ? rimeSkillsAt(towerFloor)
        : DrawerRimeSkill.values.toSet());

/// The trial kit's spells on Tower floor [towerFloor] (0: all of them).
List<String> rimeTrialSpellsAt(int towerFloor) =>
    towerFloor > 0 ? rimeSpellsAt(towerFloor) : rimeSpells.keys.toList();

/// Whether a hero of [professionId] plays Rime. Until the orientations are
/// offered (the user's call: chosen at creation or found in the run), a
/// Drawer plays Rime when it is on.
bool drawerRimeFor(String? professionId) =>
    drawerRimeOn && drawerCoreFor(professionId);

/// Rime's spells.
const String rimeColdSnapId = 'spell_drawer_cold_snap';
const String rimeStillAirId = 'spell_drawer_still_air';
const String rimeIceLanceId = 'spell_drawer_ice_lance';
const String rimeGlacierId = 'spell_drawer_glacier';

/// The professionId Rime's spells carry (no calling offers them).
const String drawerRimeSpellsOf = 'drawer_rime';

/// Cold Snap: 1 mana, +1 Chill on every foe. Names are placeholders
/// (Narrative names the Drawer's skills).
const SpellSpec rimeColdSnap = SpellSpec(
  id: rimeColdSnapId,
  name: 'Frost Flick',
  nameFr: 'Chiquenaude de givre',
  description: 'A flick of frosted ink on every enemy: +1 Chill each.',
  descriptionFr:
      'Une pichenette d\u2019encre givr\u00e9e sur chaque ennemi\u00a0: +1 Froid chacun.',
  professionId: drawerRimeSpellsOf,
  manaCost: 1,
  effect: SpellEffectKind.status,
  target: SpellTarget.allEnemies,
  amount: 0,
  scalingStat: '',
  element: 'Ice',
  battleMessage: 'The frosted ink bites.',
  battleMessageFr: 'L\u2019encre givr\u00e9e mord.',
  vfx: 'frost',
  status: StatusEffect(
      type: StatusEffectType.chill, remainingTurns: 1, magnitude: 1),
);

/// Still Air: 1 mana, +2 Chill on one foe (at 2 or 3 the freeze cost a
/// round's damage and Rime played under the plain Drawer; at 0 it locked:
/// docs/simulation/drawer-sweeps.md).
const SpellSpec rimeStillAir = SpellSpec(
  id: rimeStillAirId,
  name: 'Held Breath',
  nameFr: 'Souffle retenu',
  description: 'The page stops breathing around one enemy: +2 Chill.',
  descriptionFr:
      'La page retient son souffle autour d\u2019un ennemi\u00a0: +2 Froid.',
  professionId: drawerRimeSpellsOf,
  manaCost: 1,
  effect: SpellEffectKind.status,
  target: SpellTarget.enemy,
  amount: 0,
  scalingStat: '',
  element: 'Ice',
  battleMessage: 'The page holds its breath.',
  battleMessageFr: 'La page retient son souffle.',
  vfx: 'frost',
  status: StatusEffect(
      type: StatusEffectType.chill, remainingTurns: 1, magnitude: 2),
);

/// Ice Lance: 3 mana, an Ice hit (the live Chill, +1).
const SpellSpec rimeIceLance = SpellSpec(
  id: rimeIceLanceId,
  name: 'Ruled Line',
  nameFr: 'Trait \u00e0 la r\u00e8gle',
  description:
      'One straight, hard line of ice at an enemy: an Ice hit, +1 Chill.',
  descriptionFr:
      'Un trait droit et dur de glace sur un ennemi\u00a0: un coup de Glace, +1 Froid.',
  professionId: drawerRimeSpellsOf,
  manaCost: 3,
  effect: SpellEffectKind.damage,
  target: SpellTarget.enemy,
  amount: 1,
  damageMultiplier: 0.9,
  scalingStat: 'intelligence',
  element: 'Ice',
  battleMessage: 'The ruled line snaps on it.',
  battleMessageFr: 'Le trait se brise sur lui.',
  vfx: 'frost',
);

/// Glacier: 2 mana, block equal to the pool (before it is paid).
const SpellSpec rimeGlacier = SpellSpec(
  id: rimeGlacierId,
  name: 'Margin',
  nameFr: 'Marge',
  description:
      'A ruled margin of ice, as wide as your well is full: block equal to your ink.',
  descriptionFr:
      'Une marge de glace tir\u00e9e \u00e0 la r\u00e8gle, aussi large que l\u2019encrier est plein\u00a0: un blocage \u00e9gal \u00e0 votre encre.',
  professionId: drawerRimeSpellsOf,
  manaCost: 2,
  effect: SpellEffectKind.block,
  target: SpellTarget.self,
  amount: 1,
  scalingStat: '',
  element: 'Ice',
  battleMessage: 'A margin of ice rises between you.',
  battleMessageFr: 'Une marge de glace se dresse entre vous.',
  vfx: 'shield',
);

/// Rime's spells by id.
const Map<String, SpellSpec> rimeSpells = {
  rimeColdSnapId: rimeColdSnap,
  rimeStillAirId: rimeStillAir,
  rimeIceLanceId: rimeIceLance,
  rimeGlacierId: rimeGlacier,
};

/// Rime's passives.
enum DrawerRimeSkill {
  /// Frozen foes take +[rimeBrittleShare] from every hit of yours.
  brittle,

  /// Your spells deal +1 per Chill on their target (high).
  rimeBite,

  /// A Shatter also hits the other foes for half (high).
  glassShards,

  /// Once a fight, after [rimeAbsoluteZeroChill] Chill laid in all, every
  /// foe that can freeze is Frozen (huge).
  absoluteZero,
}

/// Whether Rime's ice holds against the Drawer's own Shatter: the hero's
/// physical hit on a Frozen foe still strikes critical, but the freeze
/// stays (the live rule ends it, so the Drawer's own die undid the turn
/// it paid to skip: docs/simulation/drawer-sweeps.md).
const bool rimeIceHoldsLive = true;
@visibleForTesting
bool? rimeIceHoldsOverride;
bool get rimeIceHolds => rimeIceHoldsOverride ?? rimeIceHoldsLive;

/// [effects] after the Drawer's own Shatter: the freeze put back when
/// [rimeIceHolds].
List<StatusEffect> rimeAfterOwnShatter(List<StatusEffect> effects) =>
    rimeIceHolds && !isFrozen(effects)
        ? [
            ...effects,
            const StatusEffect(
                type: StatusEffectType.frozen, remainingTurns: 1),
          ]
        : effects;

/// The Chill an exact landing lays on every foe.
const int rimeExactChillLive = 1;
@visibleForTesting
int? rimeExactChillOverride;
int get rimeExactChill => rimeExactChillOverride ?? rimeExactChillLive;

/// Brittle's bonus on a Frozen foe: a share of the hit.
const double rimeBrittleShareLive = 0.5;
@visibleForTesting
double? rimeBrittleShareOverride;
double get rimeBrittleShare => rimeBrittleShareOverride ?? rimeBrittleShareLive;

/// The Chill that freezes a foe outright (the live cap).
const int rimeFreezeStacks = stacksToTriggerBase;

/// The Chill Absolute Zero waits for.
const int rimeAbsoluteZeroChill = 15;

/// The sweep's stand-in for the offers (the orientation's skills by the
/// floor they come at, as the Tower's tables deal their tiers: standard on
/// floors 1–9, high on 11–19, huge from 21).
const Map<String, int> rimeSpellFloors = {
  rimeColdSnapId: 2,
  rimeStillAirId: 3,
  rimeIceLanceId: 7,
  rimeGlacierId: 8,
};
const Map<DrawerRimeSkill, int> rimeSkillFloors = {
  DrawerRimeSkill.brittle: 5,
  DrawerRimeSkill.rimeBite: 12,
  DrawerRimeSkill.glassShards: 16,
  DrawerRimeSkill.absoluteZero: 22,
};

/// The passives a Rime Drawer holds on [floor] (the sweep's schedule).
Set<DrawerRimeSkill> rimeSkillsAt(int floor) => {
      for (final e in rimeSkillFloors.entries)
        if (floor >= (towerLadderRimeFloors?[e.key.name] ?? e.value)) e.key,
    };

/// Rime's spell ids a Drawer knows on [floor] (the sweep's schedule).
List<String> rimeSpellsAt(int floor) => [
      for (final e in rimeSpellFloors.entries)
        if (floor >= (towerLadderRimeFloors?[e.key] ?? e.value)) e.key,
    ];

/// How far under the top a landing still counts as exact (0: exactly
/// full; 1: full or one under).
const int rimeLandingWindowLive = 0;
@visibleForTesting
int? rimeLandingWindowOverride;
int get rimeLandingWindow => rimeLandingWindowOverride ?? rimeLandingWindowLive;

/// Whether a pour that left the pool at [pool] out of [maxMana], with
/// [overflow] past the top, lands it exactly full (within
/// [rimeLandingWindow]).
bool rimeExactLanding(int pool, int maxMana, int overflow) =>
    maxMana > 0 &&
    overflow == 0 &&
    pool <= maxMana &&
    pool >= maxMana - rimeLandingWindow;

/// What Rime's landing is measured against (the user picks; swept in
/// docs/simulation/drawer-sweeps.md): the pool's top ('top', the live
/// rule), the cost of an Ice spell the Drawer knows ('spell': "pour exactly
/// what your Ice spell costs"), or half the pool ('half').
const String rimeTriggerLive = 'spell';
@visibleForTesting
String? rimeTriggerOverride;
String get rimeTrigger => rimeTriggerOverride ?? rimeTriggerLive;

/// Whether a pour that left the pool at [pool] out of [maxMana], with
/// [overflow] past the top, is Rime's landing under [rimeTrigger]
/// ([iceCosts]: the costs of the Ice spells known, for 'spell').
bool rimeLandingOf(int pool, int maxMana, int overflow,
    {Iterable<int> iceCosts = const []}) {
  if (overflow > 0) return false;
  return switch (rimeTrigger) {
    'spell' => pool > 0 && iceCosts.contains(pool),
    'half' => maxMana > 0 && pool == (maxMana + 1) ~/ 2,
    _ => rimeExactLanding(pool, maxMana, overflow),
  };
}

/// Whether Rime's landing chills every foe (else only the one that hits
/// hardest and can still be frozen).
const bool rimeLandingChillsAllLive = false;
@visibleForTesting
bool? rimeLandingChillsAllOverride;
bool get rimeLandingChillsAll =>
    rimeLandingChillsAllOverride ?? rimeLandingChillsAllLive;

/// Whether the foes' Chill holds in a Rime Drawer's fight: it does not fall
/// at the foe's turn (the live rule takes 1), so the landings build it;
/// Fire, a freeze and a pour past the top still clear it.
const bool rimeChillHoldsLive = true;
@visibleForTesting
bool? rimeChillHoldsOverride;
bool get rimeChillHolds => rimeChillHoldsOverride ?? rimeChillHoldsLive;

/// A foe's stacks at its turn in a Rime fight: the live decay, the Chill
/// kept when [rimeChillHolds], unless the foe [resists] (a boss or a foe
/// with phases: a held Chill would sit at the cap all fight).
List<StatusEffect> rimeDecay(List<StatusEffect> effects,
    {bool resists = false}) {
  final decayed = decayStacks(effects);
  if (!rimeChillHolds || resists) return decayed;
  final chill = stacksOf(effects, StatusEffectType.chill);
  return [
    for (final e in decayed)
      if (e.type != StatusEffectType.chill) e,
    if (chill > 0)
      StatusEffect(
          type: StatusEffectType.chill,
          remainingTurns: 1 << 20,
          magnitude: chill),
  ];
}

/// A foe's Chill melted by a pour past the top: every Chill stack goes
/// (a freeze already on stays: it is the foe's next turn, not the stacks).
List<StatusEffect> rimeMelt(List<StatusEffect> effects) => [
      for (final e in effects)
        if (e.type != StatusEffectType.chill) e,
    ];

/// [power] of the Drawer's Chill on a foe with [effects]: the live Chill
/// (a boss or a foe with phases [resists]); a foe Frozen last round
/// ([frozenLastRound]) is not frozen again: it stays at the cap.
StackOutcome rimeChill(List<StatusEffect> effects, int power,
        {required bool resists, required bool frozenLastRound}) =>
    stackAfterHit(effects, 'Ice',
        landed: 1, power: power, resists: resists || frozenLastRound);

/// Whether [spellId]'s status is the Drawer's Chill (laid as stacks, not as
/// a plain status): Rime's Cold Snap and Still Air.
bool rimeChillSpell(String spellId) =>
    spellId == rimeColdSnapId || spellId == rimeStillAirId;

/// The rounds each foe was last seen Frozen (by object), for "never frozen
/// two turns running": noted as the hero's turn ends, before the foes act.
final Expando<int> rimeFrozenAt = Expando<int>('rimeFrozenAt');

/// Notes the foes of [effectsOf] Frozen in [round].
void rimeNoteFrozen<T extends Object>(
    Iterable<T> foes, List<StatusEffect> Function(T) effectsOf, int round) {
  for (final f in foes) {
    if (isFrozen(effectsOf(f))) rimeFrozenAt[f] = round;
  }
}

/// Whether [foe] was Frozen in the round before [round].
bool rimeFrozenLastRound(Object foe, int round) =>
    rimeFrozenAt[foe] == round - 1;
