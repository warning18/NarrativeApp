// The basic faces as skills (the user's choice B, 6 December 2026): each
// numbered face of a die (Attack, Defend, Heal, Mana) is the move of a
// basic skill (skills.json's basic_strike, basic_guard, basic_mend,
// basic_focus, each naming its face in `basicFace`). A rank of that skill
// adds one to every face of its kind, on every die the hero holds; rank-up
// cards may raise them like any skill on the die. No pool draws them (their
// restrictedProfessionID is "basic"), and a climb saved before has no ranks:
// a missing tier reads as 0, so its faces keep their numbers.
//
// On for new climbs since v2.10.279 (the user's "Turn on and build"; the
// sweep, off against on, 1,000 seeds a calling at Heats 0 and 3: every cell
// within 0.6 of off, no retune). The climb keeps the switch as it began
// (TowerRun.basicSkills).

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/combat_engine.dart' show maxSkillTier;
import '../sim_combat.dart' show SimCharacter;

const bool basicSkillsLive = true;
@visibleForTesting
bool? basicSkillsOverride;
bool get basicSkillsOn => basicSkillsOverride ?? basicSkillsLive;

/// The basic skill of each numbered face type, from [skills]' `basicFace`
/// fields: `{'Attack': 'basic_strike', ...}`.
Map<String, String> basicSkillsOf(Map<String, dynamic> skills) =>
    _byFace[skills] ??= {
      for (final MapEntry(:key, :value) in skills.entries)
        if (value is Map<String, dynamic> && value['basicFace'] is String)
          value['basicFace'] as String: key,
    };

final Expando<Map<String, String>> _byFace = Expando();

/// The basic skill [face] plays and the number it is worth with [tiers]
/// (the hero's skill ranks): null for a face that is no basic one (a Skill
/// face, a face with a skill on it).
({String skillId, int value})? towerFaceSkillOf(
  Map<String, dynamic> face,
  Map<String, dynamic> skills,
  Map<String, int> tiers,
) {
  final id = basicSkillsOf(skills)[face['type']];
  if (id == null) return null;
  final value = (face['value'] as num?)?.toInt() ?? 0;
  return (skillId: id, value: value + _rankOf(id, tiers));
}

int _rankOf(String id, Map<String, int> tiers) =>
    min(tiers[id] ?? 0, maxSkillTier);

/// [faces] with each basic face's number raised by its skill's rank
/// ([tiers]); the same list when no rank changes one.
List<Map<String, dynamic>> towerBasicFaces(
  List<Map<String, dynamic>> faces,
  Map<String, dynamic> skills,
  Map<String, int> tiers,
) {
  final byFace = basicSkillsOf(skills);
  if (!byFace.values.any((id) => _rankOf(id, tiers) > 0)) return faces;
  return [
    for (final face in faces)
      if (towerFaceSkillOf(face, skills, tiers) case (:final value, skillId: _)
          when value != ((face['value'] as num?)?.toInt() ?? 0))
        {...face, 'value': value}
      else
        face,
  ];
}

/// [hero]'s dice, every one it holds and the one in play, with the basic
/// faces worth their ranks (towerHeroOf, the last change to the faces).
void towerApplyBasicSkills(SimCharacter hero, Map<String, dynamic> skills) {
  final tiers = hero.skillTiers;
  for (final die in hero.ownedDice.keys.toList()) {
    hero.ownedDice[die] = towerBasicFaces(hero.ownedDice[die]!, skills, tiers);
  }
  hero.diceFaces = hero.ownedDice[hero.diceId] ??
      towerBasicFaces(hero.diceFaces, skills, tiers);
}

/// The basic skills a rank-up card could raise on a die of [faces]: one for
/// each numbered face type the die has, below [maxSkillTier], the most
/// faces first (ties by id).
List<String> towerBasicRankUps(
  List<Map<String, dynamic>> faces,
  Map<String, dynamic> skills,
  Map<String, int> tiers,
) {
  final byFace = basicSkillsOf(skills);
  final count = <String, int>{};
  for (final face in faces) {
    final id = byFace[face['type']];
    if (id != null) count[id] = (count[id] ?? 0) + 1;
  }
  return [
    for (final id in count.keys)
      if ((tiers[id] ?? 0) < maxSkillTier) id,
  ]..sort((a, b) {
      final byCount = count[b]!.compareTo(count[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
}
