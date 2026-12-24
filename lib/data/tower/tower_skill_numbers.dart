// What a skill does in numbers in a Tower hero's hands (issue #1856): the
// damage, heal, ink, block and afflictions its card, the Dice tab and the
// fight all read. Worked out by the fight's own rules (SimCharacter
// .casterDamage, applySkillTier, resolvePlayerFace, burnForStrike), with no
// second formula, so that a number on a card is a number dealt.
//
// Left out, as in the fight's forecast: criticals, what the foe brings (its
// weakness, resistance and guard), and what a calling's meter adds.

import 'dart:math';

import '../../combat/combat_engine.dart';
import '../../combat/dice_faces.dart' show applyFaceAssignment;
import '../../combat/face_element.dart' show faceHitElement;
import '../../combat/gear_effects.dart' show ItemSet;
import '../../combat/profession_cores.dart';
import '../../combat/spells.dart' show wisdomHealBonusFor, wisdomManaBonusFor;
import '../../combat/status_effect.dart';
import '../sim_combat.dart' show SimCharacter;
import 'tower_hero.dart' show TowerData, towerHeroOf;
import 'tower_rare_cards.dart' show towerFuseRecipeOf;
import 'tower_rewards.dart' show TowerReward;
import 'tower_run.dart';
import 'tower_tables.dart' show TowerRewardKind;

/// An affliction a skill lays.
class TowerSkillStatus {
  const TowerSkillStatus(this.effect,
      {this.onAll = false, this.whenShieldStruck = false});

  final StatusEffect effect;

  /// On every foe, not the struck one alone.
  final bool onAll;

  /// On a foe that strikes the shield the skill raises, not by the skill.
  final bool whenShieldStruck;

  StatusEffectType get type => effect.type;
  int get turns => effect.remainingTurns;

  /// Its strength (a Poison's or a Burn's damage a turn), 0 for a status
  /// that has none.
  int get magnitude => effect.magnitude;
}

/// One skill's numbers ([towerSkillNumbersOf]).
class TowerSkillNumbers {
  const TowerSkillNumbers({
    required this.skillId,
    required this.tier,
    this.damage = 0,
    this.strikes = 1,
    this.splash = 0,
    this.splashTargets = 0,
    this.heal = 0,
    this.healsAll = false,
    this.mana = 0,
    this.block = 0,
    this.statuses = const [],
    this.main,
  });

  /// The skill the fight plays: a merge's Tower copy on a climb with the
  /// merges' rules.
  final String skillId;
  final int tier;

  /// The whole blow on the foe struck, every one of its [strikes] counted.
  final int damage;
  final int strikes;

  /// What falls on each other foe (0 none), and on how many (0 = all).
  final int splash;
  final int splashTargets;

  final int heal;
  final bool healsAll;

  /// The mana (a Drawer's ink), the hero's Wisdom counted.
  final int mana;
  final int block;
  final List<TowerSkillStatus> statuses;

  /// The number to show first; null for a skill that has none.
  final SkillPower? main;

  /// The same blow on every foe.
  bool get hitsAll => damage > 0 && splashTargets == 0 && splash >= damage;
}

/// [skillId] in [hero]'s hands at [tier] (the hero's own when null), on a
/// Skill face, or on face [face] of the die in play (a numbered face plays
/// it at channeled power). A basic skill is read on [face], else on the
/// die's best face of its kind; null when the die has none, or for a skill
/// [data] does not know. [itemSets]: the sets whose worn pieces add damage.
TowerSkillNumbers? towerSkillNumbersOf(
    SimCharacter hero, TowerData data, String skillId,
    {int? tier, int? face, Map<String, ItemSet> itemSets = const {}}) {
  final record = data.skills[skillId];
  if (record is! Map<String, dynamic>) return null;
  final rank = tier ?? hero.skillTiers[skillId] ?? 0;
  if (record['basicFace'] is String) {
    return _basicNumbers(hero, data, skillId, record['basicFace'] as String,
        rank, face, itemSets);
  }
  final skill = applySkillTier(record, rank);
  final raw = face == null ? null : hero.diceFaces[face];
  final played = raw == null
      ? DiceFaceResult(
          faceIndex: 0,
          faceName: '',
          type: 'Skill',
          value: 0,
          linkedSkillID: skillId,
          element: 'None')
      : applyFaceAssignment(faceFromJson(raw, face!), raw, skillId);
  final result = _resolve(hero, data, played, {skillId: skill}, itemSets);
  final extras = SkillExtras.fromRecord(skill);
  final element = faceHitElement(played.type, played.element, skill);
  final burn = burnForStrike(
      faceType: played.type,
      element: element,
      skill: skill,
      baseDamage: hero.baseDamage,
      dealt: result.damageDealt);
  return TowerSkillNumbers(
    skillId: skillId,
    tier: rank,
    damage: result.damageDealt,
    strikes: extras.strikes,
    splash: (result.damageDealt * extras.splashShare).round(),
    splashTargets: extras.splashTargets,
    heal: result.healingDone,
    healsAll: extras.healAll,
    mana: result.manaGained,
    block: result.blockAmount,
    statuses: [
      if (result.inflictedStatus case final s?)
        TowerSkillStatus(s, onAll: extras.statusAll),
      if (extras.secondStatus case final s?)
        TowerSkillStatus(s, onAll: extras.statusAll),
      if (burn != null) TowerSkillStatus(burn),
      if (extras.reflect case final s?)
        TowerSkillStatus(s, whenShieldStruck: true),
    ],
    main: _mainOf(record, result),
  );
}

/// What a card changes for [run]'s hero: a new skill's or a merge's numbers
/// (`before` null), a rank-up's before and after; null for any other card.
({TowerSkillNumbers? before, TowerSkillNumbers after})? towerCardNumbersOf(
    TowerRun run, TowerData data, TowerReward card,
    {SimCharacter? hero, Map<String, ItemSet> itemSets = const {}}) {
  final built = hero ?? towerHeroOf(run, data);
  TowerSkillNumbers? at(String id, int tier) =>
      towerSkillNumbersOf(built, data, id, tier: tier, itemSets: itemSets);
  switch (card.kind) {
    case TowerRewardKind.skill:
      final after = at(card.id, built.skillTiers[card.id] ?? 0);
      return after == null ? null : (before: null, after: after);
    case TowerRewardKind.fuse:
      final recipe = towerFuseRecipeOf(card.id, data, merge: run.mergeRules);
      final after = recipe == null ? null : at(recipe.result, 0);
      return after == null ? null : (before: null, after: after);
    case TowerRewardKind.rankUp:
      final tier = built.skillTiers[card.id] ?? 0;
      final before = at(card.id, tier);
      final after = at(card.id, min(tier + 1, maxSkillTier));
      return after == null ? null : (before: before, after: after);
    default:
      return null;
  }
}

/// Whether die [dieId] has a Mana face (a Drawer's Ink face).
bool towerDieHasInk(TowerData data, String dieId) =>
    data.facesOf(dieId).any((f) => f['type'] == 'Mana');

PlayerActionResult _resolve(
    SimCharacter hero,
    TowerData data,
    DiceFaceResult face,
    Map<String, dynamic> skills,
    Map<String, ItemSet> itemSets) {
  final result = resolvePlayerFace(
    face,
    skills,
    hero.casterDamage(data.items,
        faceHitElement(face.type, face.element, skills[face.linkedSkillID]),
        itemSets: itemSets),
    wisdomHealBonus: wisdomHealBonusFor(hero.wisdom),
    wisdomManaBonus: wisdomManaBonusFor(hero.wisdom),
    alignmentLabel: hero.alignmentLabel,
    armor: hero.armor(data.items, itemSets: itemSets),
  );
  // The Inker strikes twice with every blow (its Flurry), whatever its Edge.
  return coreOfProfession(hero.professionId) == ProfessionCore.flurry
      ? coreResult(result,
          damage: heroPayoffDamage(result.damageDealt, flurry: true))
      : result;
}

/// The number a skill is known for, by its own [record], as skillPowerAt
/// picks it: a heal that also taps the foe is a heal.
SkillPower? _mainOf(Map<String, dynamic> record, PlayerActionResult result) {
  final strikes = ((record['damageMod'] as num?)?.toInt() ?? 0) > 0 ||
      ((record['damageMultiplier'] as num?)?.toDouble() ?? 1.0) > 1.0;
  if (strikes && result.damageDealt > 0) {
    return SkillPower(SkillPowerKind.damage, result.damageDealt);
  }
  if (result.healingDone > 0) {
    return SkillPower(SkillPowerKind.heal, result.healingDone);
  }
  if (result.manaGained > 0) {
    return SkillPower(SkillPowerKind.mana, result.manaGained);
  }
  if (result.blockAmount > 0) {
    return SkillPower(SkillPowerKind.block, result.blockAmount);
  }
  return result.damageDealt > 0
      ? SkillPower(SkillPowerKind.damage, result.damageDealt)
      : null;
}

/// A basic skill's numbers: its face of [type] as the hero's die has it (its
/// ranks already in the number, towerBasicFaces), moved to [tier].
TowerSkillNumbers? _basicNumbers(
    SimCharacter hero,
    TowerData data,
    String skillId,
    String type,
    int tier,
    int? face,
    Map<String, ItemSet> itemSets) {
  int valueOf(int i) => (hero.diceFaces[i]['value'] as num?)?.toInt() ?? 0;
  final own = [
    for (var i = 0; i < hero.diceFaces.length; i++)
      if (hero.diceFaces[i]['type'] == type &&
          (face == null
              ? (hero.diceSkillAssignments['$i'] ?? '').isEmpty
              : i == face))
        i,
  ];
  if (own.isEmpty) return null;
  final best = own.reduce((a, b) => valueOf(b) > valueOf(a) ? b : a);
  final played = faceFromJson(hero.diceFaces[best], best);
  final result = _resolve(
      hero,
      data,
      played.withValue(played.value + tier - (hero.skillTiers[skillId] ?? 0)),
      const {},
      itemSets);
  final burn = burnForStrike(
      faceType: played.type,
      element: played.element,
      baseDamage: hero.baseDamage,
      dealt: result.damageDealt);
  return TowerSkillNumbers(
    skillId: skillId,
    tier: tier,
    damage: result.damageDealt,
    heal: result.healingDone,
    mana: result.manaGained,
    block: result.blockAmount,
    statuses: [if (burn != null) TowerSkillStatus(burn)],
    main: _mainOf(const {'damageMod': 1}, result),
  );
}
