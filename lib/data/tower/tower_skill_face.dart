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

  /// The bot's pick ("Let the die decide").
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
String? towerPendingSkillOf(TowerRun run, TowerData data,
    {SimCharacter? hero}) {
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
        Map<String, dynamic> skills) =>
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
        hero.diceFaces, hero.diceSkillAssignments, skillId, data.skills);

/// The faces of the die in play the waiting skill [skillId] of [run] may go
/// on, each with what it holds now, the bot's pick marked; empty when
/// nothing waits.
List<TowerSkillFace> towerSkillFacesOf(TowerRun run, TowerData data,
    {SimCharacter? hero}) {
  final skillId = towerPendingSkillOf(run, data, hero: hero);
  if (skillId == null) return const [];
  final built = hero ?? towerHeroOf(run, data);
  final pick = towerBotSkillFace(built, skillId, data);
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

/// The bot's face for [skillId] on [hero]'s die ("Let the die decide"):
/// [towerBestSkillFace].
int towerBotSkillFace(SimCharacter hero, String skillId, TowerData data) =>
    towerBestSkillFace(
        hero.diceFaces, hero.diceSkillAssignments, skillId, data.skills,
        tiers: hero.skillTiers,
        damage: hero.baseDamage,
        caster: hero.knownSpells.isNotEmpty,
        maxHealth: hero.maxHealth);

/// The face of a die of [faces] (its skills [assigned]) whose change to
/// [skillId] raises the die's worth most (simDieValue, [tiers] applied), an
/// open face first when one is as good, a caster's Mana face never;
/// [towerSkillKeptOff] when no face would raise it.
int towerBestSkillFace(List<Map<String, dynamic>> faces,
    Map<String, String> assigned, String skillId, Map<String, dynamic> skills,
    {Map<String, int> tiers = const {},
    required int damage,
    bool caster = false,
    int maxHealth = 0}) {
  final current = Map<String, String>.of(assigned);
  final tiered = {
    ...skills,
    for (final MapEntry(:key, :value) in tiers.entries)
      if (skills[key] is Map<String, dynamic> && value > 0)
        key: applySkillTier(skills[key] as Map<String, dynamic>, value),
  };
  double worth(Map<String, String> a) =>
      simDieValue(towerNeighbourFaces(faces, a), a, tiered,
          damage: damage, caster: caster, maxHealth: maxHealth);
  // Rule C: on a face holding a skill of the same element, the new skill
  // one rank up (the old one kept, off the die).
  double worthOn(int i) {
    final held = current['$i'] ?? '';
    final a = {...current, '$i': skillId};
    if (!towerSecondLayerOn ||
        held.isEmpty ||
        !towerSameLayer(skills, held, skillId) ||
        skills[skillId] is! Map<String, dynamic>) {
      return worth(a);
    }
    final up = {
      ...tiered,
      skillId: applySkillTier(
          skills[skillId] as Map<String, dynamic>, (tiers[skillId] ?? 0) + 1),
    };
    return simDieValue(towerNeighbourFaces(faces, a), a, up,
        damage: damage, caster: caster, maxHealth: maxHealth);
  }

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
      final gain = worthOn(i) - base;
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
    final gain = worthOn(i) - base;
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
TowerRun towerPlaceSkill(TowerRun run, TowerData data, int faceIndex,
    {SimCharacter? hero}) {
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
  // Only a skill learned from a card on this climb is lost; the calling's
  // and the people's own skills (a technique face) step aside, still known.
  final replaced = held != null &&
          held.isNotEmpty &&
          held != skillId &&
          towerSkillCardsOf(run).contains(held)
      ? held
      : '';
  return run.copyWith(skillPlaced: [
    ...run.skillPlaced,
    TowerSkillPlacement(built.diceId, faceIndex, skillId, replaced).encode(),
  ]);
}

/// The placement study's rule B, "neighbours" (sim only; 0 is off): each
/// skill set on the die adds this much to the number of each plain face
/// next to it on the ring.
int towerNeighbourBonus = 0;

/// The placement study's rule C, "second layer" (sim only): a skill set on a
/// face holding a skill of the same element keeps the old one (still known)
/// and enters one rank up.
bool towerSecondLayerOn = false;

/// Whether skills [a] and [b] go together for rule C: the same element.
bool towerSameLayer(Map<String, dynamic> skills, String a, String b) {
  final x = skills[a], y = skills[b];
  if (x is! Map || y is! Map) return false;
  return (x['element'] ?? 'None').toString() ==
      (y['element'] ?? 'None').toString();
}

/// [faces] with rule B applied for [assigned]: each plain face's number
/// raised by [towerNeighbourBonus] per skill next to it (from its own
/// number, kept as 'baseValue', so it can be applied again).
List<Map<String, dynamic>> towerNeighbourFaces(
    List<Map<String, dynamic>> faces, Map<String, String> assigned) {
  if (towerNeighbourBonus <= 0) return faces;
  final n = faces.length;
  final out = [
    for (final f in faces)
      f.containsKey('baseValue') ? {...f, 'value': f['baseValue']} : f,
  ];
  for (var i = 0; i < n; i++) {
    if ((assigned['$i'] ?? '').isEmpty) continue;
    for (final j in {(i - 1 + n) % n, (i + 1) % n}) {
      if (j == i || !isBasicFace(out[j]) || (assigned['$j'] ?? '').isNotEmpty) {
        continue;
      }
      final base = (out[j]['baseValue'] ?? out[j]['value'] ?? 0) as num;
      out[j] = {
        ...out[j],
        'baseValue': base,
        'value': ((out[j]['value'] ?? 0) as num) + towerNeighbourBonus,
      };
    }
  }
  return out;
}

/// The placement study's hooks (sim only): another face pick than the bot's
/// (null: the bot's), and a trace of each pick.
int? Function(TowerRun run, SimCharacter hero, String skillId, TowerData data)?
    towerFacePickOverride;
void Function(TowerRun run, SimCharacter hero, String skillId, int pick,
    TowerData data)? towerPlacementTrace;

/// [run] with every waiting skill placed on the bot's face.
TowerRun towerBotPlaceSkills(TowerRun run, TowerData data) {
  var next = run;
  for (var guard = 0; guard < 32; guard++) {
    final hero = towerHeroOf(next, data);
    final skillId = towerPendingSkillOf(next, data, hero: hero);
    if (skillId == null) return next;
    final pick = towerFacePickOverride?.call(next, hero, skillId, data) ??
        towerBotSkillFace(hero, skillId, data);
    towerPlacementTrace?.call(next, hero, skillId, pick, data);
    final placed = towerPlaceSkill(next, data, pick, hero: hero);
    if (identical(placed, next)) return next;
    next = placed;
  }
  return next;
}

/// The skills [run]'s placements lost: each replaced or declined, unless a later
/// placement set it on a face again (a fresh card).
Set<String> towerLostSkillsOf(TowerRun run) {
  final lost = <String>{};
  for (final p in towerSkillPlacementsOf(run)) {
    lost.remove(p.skill);
    if (p.replaced.isNotEmpty) lost.add(p.replaced);
    // Declined: the new skill itself.
    if (p.face == towerSkillKeptOff) lost.add(p.skill);
  }
  return lost;
}

/// [hero] (towerHeroOf's, its die in play rolled) with [run]'s placements:
/// the lost skills and their tiers gone; the die in play's faces as the
/// player set them, the open faces left filled as before with the skills
/// still known and not on the die.
void towerApplySkillPlacements(
    TowerRun run, SimCharacter hero, Map<String, dynamic> skills) {
  if (!run.skillFace) return;
  final placements = towerSkillPlacementsOf(run);
  // A skill still waiting for its face is on none yet.
  final waiting = _unplacedSkills(run);
  if (placements.isEmpty && waiting.isEmpty) return;
  final lost = towerLostSkillsOf(run);
  if (towerSecondLayerOn) {
    for (final p in placements) {
      if (p.replaced.isNotEmpty &&
          p.face != towerSkillKeptOff &&
          towerSameLayer(skills, p.replaced, p.skill)) {
        lost.remove(p.replaced);
      }
    }
  }
  hero.unlockedSkillIds.removeAll(lost);
  for (final id in lost) {
    hero.skillTiers.remove(id);
  }
  final faces = hero.diceFaces;
  final chosen = <String, String>{};
  final offDie = <String>{};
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
    unlocked: hero.unlockedSkillIds.where((id) =>
        !chosen.containsValue(id) &&
        !offDie.contains(id) &&
        !waiting.contains(id)),
    skills: skills,
    tiers: hero.skillTiers,
  );
  hero.diceSkillAssignments = limitedFaceAssignments(
    faces,
    {
      for (final MapEntry(:key, :value) in rest.entries)
        if (!chosen.containsKey(key)) key: value,
      ...chosen,
    },
    skills,
  );
  if (towerSecondLayerOn) {
    for (final p in placements) {
      if (lost.contains(p.skill) || p.face == towerSkillKeptOff) continue;
      if (p.replaced.isNotEmpty &&
          towerSameLayer(skills, p.replaced, p.skill)) {
        hero.skillTiers[p.skill] = (hero.skillTiers[p.skill] ?? 0) + 1;
      }
    }
  }
  if (towerNeighbourBonus > 0) {
    hero.diceFaces = towerNeighbourFaces(faces, hero.diceSkillAssignments);
  }
}

/// The skills on the faces of [run]'s owned die [dieId], by face index, as
/// that die would roll them: the placements made on it (a new skill on a
/// chosen face) and its open faces filled as the game fills them. For the
/// die in play, what the fight plays now; for another die, what it plays
/// once in play. Empty when the hero does not own [dieId]. (UX's dice
/// slot, the user's note of 6 December 2026.)
Map<String, String> towerDieAssignmentsOf(
    TowerRun run, TowerData data, String dieId) {
  final hero = towerHeroOf(run, data);
  if (!hero.ownedDice.containsKey(dieId)) return const {};
  if (hero.diceId == dieId) return Map.unmodifiable(hero.diceSkillAssignments);
  final rolled = towerHeroOf(run.copyWith(dieChoice: dieId), data);
  return rolled.diceId == dieId
      ? Map.unmodifiable(rolled.diceSkillAssignments)
      : const {};
}
