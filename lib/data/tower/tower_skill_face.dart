// A new skill on a face the player chooses (docs/proposals/
// tower-skill-on-face.md, the user's answers of 5 December 2026). A trial,
// off by default, saved with the climb as it begins (TowerRun.skillFace).
//
// With it, each skill card taken waits (towerPendingSkillOf) for the player
// to set it on a face of the die in play (towerPlaceSkill):
// - an open Skill face, a Skill face holding a learned skill, or a numbered
//   face (Attack, Defend, Heal, Mana), as Story's loadout allows them
//   (isAssignableFace, the copy limits of maxFacesForSkill);
// - never the die's own signature face (a special die's skill is fixed) nor
//   a blank or fixed face;
// - or declined, "Keep my die as it is" (face -1): the new skill is lost.
// The skill a placement replaces is lost for the rest of the climb, with its
// tiers, as is a declined one (the user's answers; neither is offered
// again: a card taken is never drawn twice). A skill card stays a
// skill while a face can take it: it turns into a rank-up only when none
// can (towerRankUpsFor).
//
// Each choice is kept in TowerRun.skillPlaced, in order, and replayed by
// towerHeroOf at the end (towerApplySkillPlacements): the die in play's
// faces as the player set them, the others filled as before.

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/combat_engine.dart' show applySkillTier;
import '../../combat/dice_faces.dart'
    show
        canSetSkillOnFace,
        isAssignableFace,
        isBasicFace,
        isOpenSkillFace,
        isSignatureFace,
        limitedFaceAssignments;
import '../sim_combat.dart' show SimCharacter;
import '../sim_policy.dart' show simDieValue, simSkillAssignments;
import 'tower_hero.dart' show TowerData, towerHeroOf;
import 'tower_run.dart';
import 'tower_rewards.dart' show TowerReward;
import 'tower_tables.dart' show TowerRewardKind;

/// Whether a new climb plays it: on by default since v2.10.200 (the
/// user's call of 5 December 2026); Settings can still turn it off.
const bool towerSkillFaceLive = true;

/// Test hook: when set, wins over [towerSkillFaceLive].
@visibleForTesting
bool? towerSkillFaceOverride;

/// Whether a new climb plays the trial.
bool get towerSkillFaceOn => towerSkillFaceOverride ?? towerSkillFaceLive;

/// Test hook: false begins a climb as before [TowerRun.dieKeeps] (#1795).
@visibleForTesting
bool? towerDieKeepsOverride;

/// Whether a new climb's die keeps its other skills ([TowerRun.dieKeeps]).
bool get towerDieKeepsOn => towerDieKeepsOverride ?? true;

/// The face index of a declined skill ("Keep my die as it is",
/// TowerSkillPlacement.face): the new skill is lost.
const int towerSkillKeptOff = -1;

/// What a face holds as a new skill may go on it.
enum TowerSkillFaceKind {
  /// A Skill face with no skill of its own (or the generic Heavy Blow):
  /// nothing is lost.
  open,

  /// A Skill face holding a learned skill: that skill is lost.
  skill,

  /// A numbered face (Attack, Defend, Heal, Mana): its action is replaced.
  number,
}

/// One face a new skill may go on (towerSkillFacesOf).
class TowerSkillFace {
  const TowerSkillFace({
    required this.index,
    required this.kind,
    required this.type,
    required this.skillId,
    required this.tier,
    required this.recommended,
    this.locked = false,
  });

  /// The die's own signature face, shown with a padlock: never offered.
  final bool locked;

  /// The face's index on the die in play.
  final int index;
  final TowerSkillFaceKind kind;

  /// The face's own type ('Skill', 'Attack', 'Defend', 'Heal', 'Mana').
  final String type;

  /// The learned skill it holds now ([TowerSkillFaceKind.skill]), lost if
  /// the new one goes there; null otherwise.
  final String? skillId;

  /// That skill's tier (0 none), lost with it.
  final int tier;

  /// The face offered first ([towerOfferedSkillFace]).
  final bool recommended;
}

/// One choice kept with the climb: [skill] set on face [face] of die [die]
/// ([towerSkillKeptOff]: kept off the die), [replaced] the learned skill it
/// took the place of ('' none).
class TowerSkillPlacement {
  const TowerSkillPlacement(this.die, this.face, this.skill, this.replaced);

  final String die;
  final int face;
  final String skill;
  final String replaced;

  String encode() => '$die|$face|$skill|$replaced';

  static TowerSkillPlacement? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length != 4) return null;
    final face = int.tryParse(parts[1]);
    if (face == null) return null;
    return TowerSkillPlacement(parts[0], face, parts[2], parts[3]);
  }
}

/// [run]'s placements, in order.
List<TowerSkillPlacement> towerSkillPlacementsOf(TowerRun run) => [
      for (final raw in run.skillPlaced)
        if (TowerSkillPlacement.decode(raw) case final p?) p,
    ];

/// The skill cards [run] took, in the order the hero learned them (as
/// towerHeroOf replays them: each floor's loot, card, Level Up cards,
/// stall boons and gambles).
List<String> towerSkillCardsOf(TowerRun run) {
  final floors = {
    ...run.loot.keys,
    ...run.taken.keys,
    ...run.levelUps.keys,
    ...run.stallBoons.keys,
    ...run.stallExtra.keys,
    ...run.gambles.keys,
  }.toList()
    ..sort();
  final out = <String>[];
  void add(TowerReward? card) {
    if (card != null && card.kind == TowerRewardKind.skill) out.add(card.id);
  }

  for (final f in floors) {
    add(run.loot[f]);
    add(run.taken[f]);
    for (final c in run.levelUps[f] ?? const []) {
      add(c);
    }
    add(run.stallBoons[f]);
    for (final c in run.stallExtra[f] ?? const []) {
      add(c);
    }
    for (final c in run.gambles[f] ?? const []) {
      add(c);
    }
  }
  return out;
}

/// The skills of [run]'s cards not placed yet (more cards of each than
/// placements): left off the die until placed.
Set<String> _unplacedSkills(TowerRun run) {
  final placed = <String, int>{};
  for (final p in towerSkillPlacementsOf(run)) {
    placed[p.skill] = (placed[p.skill] ?? 0) + 1;
  }
  final seen = <String, int>{};
  final out = <String>{};
  for (final id in towerSkillCardsOf(run)) {
    seen[id] = (seen[id] ?? 0) + 1;
    if (seen[id]! > (placed[id] ?? 0)) out.add(id);
  }
  return out;
}

/// The skill card of [run] still waiting for its face, or null: none with
/// the trial off, every card placed, or (built on [hero], else rebuilt) no
/// face able to take it (the skill stays known, placed as before).
String? towerPendingSkillOf(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  if (!run.skillFace || run.isOver) return null;
  final waiting = _unplacedSkills(run);
  if (waiting.isEmpty) return null;
  final built = hero ?? towerHeroOf(run, data);
  // The first card in the order taken; one no face can take stays known,
  // off the die (as a kept skill), and the next is asked.
  for (final id in towerSkillCardsOf(run)) {
    if (waiting.contains(id) && _candidates(built, id, data).isNotEmpty) {
      return id;
    }
  }
  return null;
}

/// The faces of a die of [faces] (its skills [assigned]) [skillId] may go
/// on: assignable, not the die's signature, not holding it already, within
/// its copy limits.
List<int> towerSkillFaceIndexes(
  List<Map<String, dynamic>> faces,
  Map<String, String> assigned,
  String skillId,
  Map<String, dynamic> skills,
) =>
    [
      for (var i = 0; i < faces.length; i++)
        if (isAssignableFace(faces[i]) &&
            !isSignatureFace(faces[i]) &&
            assigned['$i'] != skillId &&
            canSetSkillOnFace(skillId, i, faces, assigned, skills))
          i,
    ];

List<int> _candidates(SimCharacter hero, String skillId, TowerData data) =>
    towerSkillFaceIndexes(
      hero.diceFaces,
      hero.diceSkillAssignments,
      skillId,
      data.skills,
    );

/// The faces of the die in play the waiting skill [skillId] of [run] may go
/// on, each with what it holds now, the one offered first marked; empty
/// when nothing waits.
List<TowerSkillFace> towerSkillFacesOf(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  final skillId = towerPendingSkillOf(run, data, hero: hero);
  if (skillId == null) return const [];
  final built = hero ?? towerHeroOf(run, data);
  final pick = towerOfferedSkillFace(built, skillId, data);
  final offered = _candidates(built, skillId, data).toSet();
  return [
    for (var i = 0; i < built.diceFaces.length; i++)
      if (offered.contains(i))
        _faceOf(built, i, pick == i)
      else if (isSignatureFace(built.diceFaces[i]))
        TowerSkillFace(
          index: i,
          kind: TowerSkillFaceKind.skill,
          type: built.diceFaces[i]['type']?.toString() ?? '',
          skillId: built.diceSkillAssignments['$i'] ??
              built.diceFaces[i]['linkedSkillID']?.toString(),
          tier: 0,
          recommended: false,
          locked: true,
        ),
  ];
}

TowerSkillFace _faceOf(SimCharacter hero, int i, bool recommended) {
  final face = hero.diceFaces[i];
  final held = hero.diceSkillAssignments['$i'];
  final kind = isOpenSkillFace(face) && (held == null || held.isEmpty)
      ? TowerSkillFaceKind.open
      : isBasicFace(face) && (held == null || held.isEmpty)
          ? TowerSkillFaceKind.number
          : TowerSkillFaceKind.skill;
  final learned = kind == TowerSkillFaceKind.skill ? held : null;
  return TowerSkillFace(
    index: i,
    kind: kind,
    type: face['type']?.toString() ?? '',
    skillId: learned,
    tier: learned == null ? 0 : hero.skillTiers[learned] ?? 0,
    recommended: recommended,
  );
}

/// The bot's face for [skillId] on [hero]'s die: the face the app offers
/// the player first ([towerOfferedSkillFace]), as "Let the die decide"
/// places it. Before the honest bot (24 December 2026) the bot took
/// [towerBestSkillFace], which kept a skill off (lost it) when no face
/// gained by its rating, where the app always places it: every win rate
/// read a little low. [towerBotOldPickOverride] brings that back (studies).
int towerBotSkillFace(SimCharacter hero, String skillId, TowerData data) =>
    towerBotOldPickOverride
        ? towerBestSkillFace(
            hero.diceFaces,
            hero.diceSkillAssignments,
            skillId,
            data.skills,
            tiers: hero.skillTiers,
            damage: hero.baseDamage,
            caster: hero.knownSpells.isNotEmpty,
            maxHealth: hero.maxHealth,
            rankFloor: hero.rankFloor,
          )
        : towerOfferedSkillFace(hero, skillId, data);

/// Sim only: the bot places with the old pick ([towerBestSkillFace]).
bool towerBotOldPickOverride = false;

/// The face the player is offered first for [skillId] on [hero]'s die
/// (#1852), so that confirming without a look never weakens the die: an empty
/// Skill face when the skill is worth more there than the Heavy Blow it casts
/// (Core's rule), then a plain numbered face, then one holding a learned
/// skill, each only when the die gains by it; when none does, in the same
/// order, so that the skill is not lost while a face is free. A caster's mana
/// comes last: its spells live on it. Among equals, the one worth most
/// ([towerBestSkillFace]'s measure). The bot keeps its own pick.
int towerOfferedSkillFace(SimCharacter hero, String skillId, TowerData data) {
  final open = _candidates(hero, skillId, data);
  if (open.isEmpty) return towerSkillKeptOff;
  final caster = hero.knownSpells.isNotEmpty;
  bool feedsMana(int i) {
    if (hero.diceFaces[i]['type'] == 'Mana') return true;
    final held = data.skills[hero.diceSkillAssignments['$i']];
    return held is Map &&
        ((held['damageMultiplier'] as num?)?.toDouble() ?? 1) <= 0;
  }

  final tiered = {
    ...data.skills,
    for (final MapEntry(:key, :value) in hero.skillTiers.entries)
      if (data.skills[key] is Map<String, dynamic> && value > 0)
        key: applySkillTier(
          data.skills[key] as Map<String, dynamic>,
          value,
          rankFloor: hero.rankFloor,
          baseDamage: hero.baseDamage,
        ),
  };
  double worth(Map<String, String> assigned) => simDieValue(
        hero.diceFaces,
        assigned,
        tiered,
        damage: hero.baseDamage,
        caster: caster,
        maxHealth: hero.maxHealth,
      );
  final base = worth(hero.diceSkillAssignments);
  final gain = {
    for (final i in open)
      i: worth({...hero.diceSkillAssignments, '$i': skillId}) - base,
  };
  int cost(int i) => caster && feedsMana(i)
      ? 6
      : switch (_faceOf(hero, i, false).kind) {
            TowerSkillFaceKind.open => 0,
            TowerSkillFaceKind.number => 1,
            TowerSkillFaceKind.skill => 2,
          } +
          (gain[i]! > 1e-9 ? 0 : 3);
  return open.reduce(
    (a, b) =>
        cost(b) < cost(a) || (cost(b) == cost(a) && gain[b]! > gain[a]! + 1e-9)
            ? b
            : a,
  );
}

/// The face of a die of [faces] (its skills [assigned]) whose change to
/// [skillId] raises the die's worth most (simDieValue, [tiers] applied), an
/// open face first when one is as good, a caster's Mana face never;
/// [towerSkillKeptOff] when no face would raise it.
int towerBestSkillFace(
  List<Map<String, dynamic>> faces,
  Map<String, String> assigned,
  String skillId,
  Map<String, dynamic> skills, {
  Map<String, int> tiers = const {},
  required int damage,
  bool caster = false,
  int maxHealth = 0,
  bool rankFloor = false,
}) {
  final current = Map<String, String>.of(assigned);
  final tiered = {
    ...skills,
    for (final MapEntry(:key, :value) in tiers.entries)
      if (skills[key] is Map<String, dynamic> && value > 0)
        key: applySkillTier(
          skills[key] as Map<String, dynamic>,
          value,
          rankFloor: rankFloor,
          baseDamage: damage,
        ),
  };
  double worth(Map<String, String> a) => simDieValue(
        faces,
        a,
        tiered,
        damage: damage,
        caster: caster,
        maxHealth: maxHealth,
      );
  final base = worth(current);
  // A caster's mana skill on a face (the mage's Channel) feeds its spells:
  // never the pick to replace (Batch A's sweep: the pick took the mage's
  // Channel for a damage skill, the mage 6 to 8 points weaker).
  bool holdsMana(int i) {
    final id = current['$i'];
    final skill = id == null || id.isEmpty ? null : skills[id];
    return skill is Map &&
        ((skill['damageMultiplier'] as num?)?.toDouble() ?? 1) <= 0;
  }

  var best = towerSkillKeptOff;
  var bestGain = 0.0;
  // An open face still free takes the new skill rather than losing it,
  // even when the face's generic technique rates higher (Batch A's sweep:
  // without this the mage lost about half its new skills).
  var open = towerSkillKeptOff;
  var openGain = double.negativeInfinity;
  for (final i in towerSkillFaceIndexes(faces, current, skillId, skills)) {
    if (caster && (faces[i]['type'] == 'Mana' || holdsMana(i))) continue;
    if (isOpenSkillFace(faces[i]) &&
        (current['$i'] == null || current['$i']!.isEmpty)) {
      final gain = worth({...current, '$i': skillId}) - base;
      if (gain > openGain) {
        open = i;
        openGain = gain;
      }
    }
  }
  for (final i in towerSkillFaceIndexes(faces, current, skillId, skills)) {
    // A caster's Mana face feeds its spells: never the pick (the player may
    // still choose it). Without this the pick took the mage's mana for a
    // skill, the mage 8 points weaker (Batch A's sweep, v2.10.197).
    if (caster && (faces[i]['type'] == 'Mana' || holdsMana(i))) continue;
    final gain = worth({...current, '$i': skillId}) - base;
    final open = isOpenSkillFace(faces[i]) &&
        (current['$i'] == null || current['$i']!.isEmpty);
    if (gain > bestGain + 1e-9 || (open && gain >= bestGain && gain > 0)) {
      best = i;
      bestGain = gain;
    }
  }
  return best == towerSkillKeptOff ? open : best;
}

/// [run] with its waiting skill set on face [faceIndex] of the die in play
/// ([towerSkillKeptOff]: declined, the new skill lost), the learned skill
/// there lost;
/// [run] as it is when nothing waits or the face is not offered.
TowerRun towerPlaceSkill(
  TowerRun run,
  TowerData data,
  int faceIndex, {
  SimCharacter? hero,
}) {
  final built = hero ?? towerHeroOf(run, data);
  final skillId = towerPendingSkillOf(run, data, hero: built);
  if (skillId == null) return run;
  if (faceIndex != towerSkillKeptOff &&
      !_candidates(built, skillId, data).contains(faceIndex)) {
    return run;
  }
  final held = faceIndex == towerSkillKeptOff
      ? null
      : built.diceSkillAssignments['$faceIndex'];
  // Only a skill learned from a card on this climb is unlearned; the
  // calling's and the people's own skills step aside, still known: off the
  // die for the climb with TowerRun.dieKeeps ([towerAsideSkillsOf]).
  final replaced = held != null &&
          held.isNotEmpty &&
          held != skillId &&
          (run.dieKeeps || towerSkillCardsOf(run).contains(held))
      ? held
      : '';
  return run.copyWith(
    skillPlaced: [
      ...run.skillPlaced,
      TowerSkillPlacement(built.diceId, faceIndex, skillId, replaced).encode(),
    ],
  );
}

/// [run] with every waiting skill placed on the bot's face.
TowerRun towerBotPlaceSkills(TowerRun run, TowerData data) {
  var next = run;
  for (var guard = 0; guard < 32; guard++) {
    final hero = towerHeroOf(next, data);
    final skillId = towerPendingSkillOf(next, data, hero: hero);
    if (skillId == null) return next;
    final placed = towerPlaceSkill(
      next,
      data,
      towerBotSkillFace(hero, skillId, data),
      hero: hero,
    );
    if (identical(placed, next)) return next;
    next = placed;
  }
  return next;
}

/// The skills [run]'s placements lost: each replaced or declined, unless a later
/// placement set it on a face again (a fresh card). The hero's own skills
/// are [towerAsideSkillsOf]'s.
Set<String> towerLostSkillsOf(TowerRun run) {
  final lost = <String>{};
  final cards = towerSkillCardsOf(run).toSet();
  for (final p in towerSkillPlacementsOf(run)) {
    lost.remove(p.skill);
    if (cards.contains(p.replaced)) lost.add(p.replaced);
    // Declined: the new skill itself.
    if (p.face == towerSkillKeptOff) lost.add(p.skill);
  }
  return lost;
}

/// The calling's and the people's own skills [run]'s placements took the face
/// of (TowerRun.dieKeeps): still known, on no die for the rest of the climb.
Set<String> towerAsideSkillsOf(TowerRun run) {
  if (!run.dieKeeps) return const {};
  final cards = towerSkillCardsOf(run).toSet();
  return {
    for (final p in towerSkillPlacementsOf(run))
      if (p.replaced.isNotEmpty && !cards.contains(p.replaced)) p.replaced,
  };
}

/// The skills on [hero]'s die that [run]'s waiting skill, set on face
/// [faceIndex], would push off it besides the one that face holds: none with
/// TowerRun.dieKeeps; a climb begun before may lose one (#1795), so the step
/// says it before the choice.
List<String> towerPushedOffBy(
  TowerRun run,
  TowerData data,
  int faceIndex, {
  SimCharacter? hero,
}) {
  if (run.dieKeeps) return const [];
  final built = hero ?? towerHeroOf(run, data);
  final placed = towerPlaceSkill(run, data, faceIndex, hero: built);
  if (identical(placed, run)) return const [];
  final after = towerHeroOf(placed, data).diceSkillAssignments;
  final held = built.diceSkillAssignments['$faceIndex'];
  return [
    for (final id in built.diceSkillAssignments.values.toSet())
      if (id != held && !after.containsValue(id)) id,
  ];
}

/// [hero] (towerHeroOf's, its die in play rolled) with [run]'s placements:
/// the lost skills and their tiers gone; the die in play's faces as the
/// player set them, the open faces left filled as before with the skills
/// still known and not on the die.
void towerApplySkillPlacements(
  TowerRun run,
  SimCharacter hero,
  Map<String, dynamic> skills,
) {
  if (!run.skillFace) return;
  final placements = towerSkillPlacementsOf(run);
  // A skill still waiting for its face is on none yet.
  final waiting = _unplacedSkills(run);
  if (placements.isEmpty && waiting.isEmpty) return;
  final lost = towerLostSkillsOf(run);
  hero.unlockedSkillIds.removeAll(lost);
  for (final id in lost) {
    hero.skillTiers.remove(id);
  }
  final faces = hero.diceFaces;
  final chosen = <String, String>{};
  final offDie = {...towerAsideSkillsOf(run)};
  for (final p in placements) {
    if (lost.contains(p.skill)) continue;
    if (p.face == towerSkillKeptOff) {
      offDie.add(p.skill);
      continue;
    }
    if (p.die != hero.diceId || p.face >= faces.length) continue;
    // The skill moves: off any face it held before on this die.
    chosen.removeWhere((_, id) => id == p.skill);
    chosen['${p.face}'] = p.skill;
    offDie.remove(p.skill);
  }
  // The faces the hero's die held before, minus the chosen and lost: a mana
  // skill keeps its face there, as with the trial off (simSkillAssignments
  // places a mana skill only where it already is: the mage's Channel).
  final before = {
    for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
      if (!chosen.containsKey(key) &&
          !chosen.containsValue(value) &&
          !lost.contains(value) &&
          !offDie.contains(value) &&
          !waiting.contains(value))
        key: value,
  };
  final rest = simSkillAssignments(
    faces: faces,
    current: before,
    unlocked: hero.unlockedSkillIds.where(
      (id) =>
          !chosen.containsValue(id) &&
          !offDie.contains(id) &&
          !waiting.contains(id),
    ),
    skills: skills,
    tiers: hero.skillTiers,
    // The chosen faces are the player's: the others share the rest (#1795).
    taken:
        run.dieKeeps ? {for (final k in chosen.keys) int.parse(k)} : const {},
  );
  hero.diceSkillAssignments = limitedFaceAssignments(
      faces,
      {
        for (final MapEntry(:key, :value) in rest.entries)
          if (!chosen.containsKey(key)) key: value,
        ...chosen,
      },
      skills);
}

/// The skills on the faces of [run]'s owned die [dieId], by face index, as
/// that die would roll them: the placements made on it (a new skill on a
/// chosen face) and its open faces filled as the game fills them. For the
/// die in play, what the fight plays now; for another die, what it plays
/// once in play. Empty when the hero does not own [dieId]. (UX's dice
/// slot, the user's note of 6 December 2026.)
Map<String, String> towerDieAssignmentsOf(
  TowerRun run,
  TowerData data,
  String dieId,
) {
  final hero = towerHeroOf(run, data);
  if (!hero.ownedDice.containsKey(dieId)) return const {};
  if (hero.diceId == dieId) return Map.unmodifiable(hero.diceSkillAssignments);
  final rolled = towerHeroOf(run.copyWith(dieChoice: dieId), data);
  return rolled.diceId == dieId
      ? Map.unmodifiable(rolled.diceSkillAssignments)
      : const {};
}
