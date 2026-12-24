// The Tower's rules 10 (docs/proposals/tower-rare-cards.md, the user's yes to
// R1 and R2 of docs/proposals/tower-round-core.md, and to the fuse card):
// three parts, each behind its own switch, all on for new climbs since the
// user's go of 2 December 2026 (a climb saved before keeps them off).
//
// - The rare rule cards (R1, [towerRareCardsOn]): from floor
//   [towerRareFirstFloor], [towerRareChance] of the Level Up tables deal one
//   more card, a rare rule card, until one is taken (one a climb):
//   Overflow, Spare die, Grudge or Hexborn ([towerRareCardIds]).
// - The fuse card ([towerFuseCardOn]): from the same floor, [towerFuseChance]
//   of the Level Up tables of a hero holding both skills of a
//   skill_merges.json recipe deal one more card that fuses them: both
//   skills gone (and their ranks: the story's Skillwright rule,
//   PlayerSessionNotifier.mergeSkills), the recipe's skill learned at rank 1.
// - The filler cut (R2, [towerFillerCutOn]): the loot table's antidote
//   bundles no one takes left out ([towerFillerDeadBundles]), seven
//   pieces of gear taken off the loot ([towerFillerGear]); the skills the
//   climb almost never deals ([towerPoolTrim]) only with [towerPoolTrimOn]
//   (off: measured, they are rare, not filler).
//
// A switch is read once, when a climb begins on rules [towerRareRules] or
// more (TowerRun.rareCards, fuseCards, fillerCut): a climb keeps the deal it
// began with, and with none on, rules 10 plays as rules 9. The rare and
// fuse cards sit at the end of the table, after rules 4's gamble and
// stat-pick draws, so no draw of the table moves; a reroll keeps them; a
// Twin never gives them. With rules 7's pouches (the user's option A), they
// come last in whichever clan pouch of the Level Up is opened: rolled once
// for the table, not per pouch (towerOpenPouch), kept by a reroll of the
// pouch (towerRedrawPouch). See docs/proposals/tower-rare-cards.md.
// Pure, as the rest of lib/data/tower/.

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/combat_engine.dart' show applySkillTier;
import '../../combat/dice_faces.dart' show isOpenSkillFace;
import '../../combat/fight_numbers.dart' show potionHealAmount;
import '../sim_combat.dart' show SimCharacter;
import '../sim_policy.dart' show simDieValue, simSkillAssignments;
import 'tower_coins.dart' show towerBagCapOf;
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_levelup_loot.dart' show towerLevelUpsTaken;
import 'tower_rewards.dart';
import 'tower_rules4.dart' show towerHexedOf, towerRoundTwoOf;
import 'tower_run.dart';
import 'tower_skill_face.dart'
    show
        towerBotSkillFace,
        towerDieAssignmentsOf,
        towerSkillFaceIndexes,
        towerSkillKeptOff;
import 'tower_tables.dart';

// ---------------------------------------------------------------------------
// The switches.

/// The first rules that may deal the rare and fuse cards and cut the filler.
const int towerRareRules = 10;

/// The rare rule cards in the app: on (UX's faces, Narrative's words and
/// Spare die in the app's fight are in; the user's go of 2 December 2026,
/// see docs/proposals/tower-rare-cards.md).
const bool towerRareCardsLive = true;

/// Tests and the simulator only: in place of [towerRareCardsLive]; null, as
/// it says.
@visibleForTesting
bool? towerRareCardsOverride;

/// Whether a climb beginning now on rules 10 deals the rare rule cards.
bool get towerRareCardsOn => towerRareCardsOverride ?? towerRareCardsLive;

/// A climb dealing the rare cards (TowerRun.rareCards), for a calling: its
/// foes on every floor times this (on top of rules 11's
/// towerR11ProfessionScale and the doors' towerDoorCallingScale). The cards
/// lifted the cleric and the mage most and cut the warrior: with these the
/// spread of the callings' tops went from 2.78 to 2.15 points at Heat 0 and
/// 3.95 to 1.35 at Heat 3 (every unlock, the same seeds 1 to 4000;
/// docs/proposals/tower-rare-cards.md, the touch-up). The rogue's is 1.
const Map<String, double> towerRareCallingScale = {
  'cleric': 1.005,
  'mage': 1.01,
  'ranger': 0.99,
  'warrior': 0.99,
};

/// Tests and the simulator only: in place of [towerRareCallingScale].
@visibleForTesting
Map<String, double>? towerRareCallingScaleOverride;

/// [floor] as [run] fights it: on a climb dealing the rare cards, its foes
/// times the calling's [towerRareCallingScale] (towerFloorOf, the bot's
/// fight).
/// Sim only: the foes of floors (depths) 1 to 5 scaled for a calling.
Map<String, double> towerEarlyScaleOverride = {};

/// Sim only: the foes past floor 5 scaled for a calling ([towerLateNoneOnly]:
/// only on a climb with no unlocks).
Map<String, double> towerLateScaleOverride = {};
bool towerLateNoneOnly = false;

/// Sim only: in a Descent, these in place of the two above when set (an
/// empty map: none); the late scale from depth [towerDescentLateFrom] + 1.
Map<String, double>? towerDescentEarlyScaleOverride;
Map<String, double>? towerDescentLateScaleOverride;
int towerDescentLateFrom = 5;

/// Sim only: in a Descent at Heat 3 or more, this in place of
/// [towerDescentLateScaleOverride] when set (the Drawer's Heats pull apart
/// in the Descent: one scale cannot hold both, QA's re-runs).
Map<String, double>? towerDescentLateHeat3ScaleOverride;

TowerFloor towerRareFloorOf(TowerRun run, TowerFloor floor) {
  final scale = run.rareCards
      ? (towerRareCallingScaleOverride ??
          towerRareCallingScale)[run.professionId]
      : null;
  var f = scale == null || scale == 1.0 ? floor : floor.scaledBy(scale);
  // The Carver's counterweight to #1854 (its spell slots now better cards):
  // its foes past floor 5 scaled, a climb where it casts no spell and holds
  // unlocks only (with none, the fix moved nothing: 1.9 -> 2.1%).
  final carverLate = towerCarverLateScaleOverride ?? towerCarverLateScale;
  if (carverLate != 1.0 &&
      run.floor > 5 &&
      run.unlocksOwned > 0 &&
      !towerCastsSpells(run.professionId, run.rules)) {
    f = f.scaledBy(carverLate);
  }
  final descent = run.isDescent;
  final earlyMap = (descent ? towerDescentEarlyScaleOverride : null) ??
      towerEarlyScaleOverride;
  final lateMap =
      (descent && run.heat >= 3 ? towerDescentLateHeat3ScaleOverride : null) ??
          (descent ? towerDescentLateScaleOverride : null) ??
          towerLateScaleOverride;
  final lateFrom = descent ? towerDescentLateFrom : 5;
  final early = run.floor <= 5 ? earlyMap[run.professionId] : null;
  if (early != null) f = f.scaledBy(early);
  final late =
      run.floor > lateFrom && (!towerLateNoneOnly || run.unlocksOwned == 0)
          ? lateMap[run.professionId]
          : null;
  if (late != null) f = f.scaledBy(late);
  // Study: a climb with no unlocks, its foes past floor 5 scaled more; and
  // floors 1 to 3 eased (the beginner's die).
  if (run.floor > lateFrom && run.unlocksOwned == 0) {
    final none = towerNoneLateScaleOverride[run.professionId];
    if (none != null) f = f.scaledBy(none);
  }
  if (run.floor <= 3) {
    final e3 = towerEarly3ScaleOverride[run.professionId];
    if (e3 != null) f = f.scaledBy(e3);
  }
  return f;
}

/// Study only: [towerRareFloorOf]'s no-unlock late scale and floors 1-3's.
Map<String, double> towerNoneLateScaleOverride = {};
Map<String, double> towerEarly3ScaleOverride = {};

/// The Carver's foes past floor 5, times this (#1854's counterweight, to
/// be measured and approved): 1, none yet.
const double towerCarverLateScale = 1.0;

/// Tests and the simulator only: in place of [towerCarverLateScale].
@visibleForTesting
double? towerCarverLateScaleOverride;

/// The fuse card in the app: on.
const bool towerFuseCardLive = true;

/// Tests and the simulator only: in place of [towerFuseCardLive].
@visibleForTesting
bool? towerFuseCardOverride;

/// Whether a climb beginning now on rules 10 deals the fuse card.
bool get towerFuseCardOn => towerFuseCardOverride ?? towerFuseCardLive;

/// The merges' rules (v2.10.449, the user's go on the merge study) in the
/// app: on. A climb with the fuse card begun now plays them
/// (TowerRun.mergeRules): the fuse card on every Level Up table, from any
/// floor, once both halves of a recipe are held, until one is taken
/// ([towerDealRareCards]); the second half on [towerSecondHalfChance] of
/// the skill draws (tower_rewards.dart's towerSecondHalfPick); the merged
/// skill on every face its halves held ([towerApplyFuse]); and the Tower's
/// own numbers, skills.json's `towerOf` rows ([towerMergeResultOf]). The
/// story's merges keep theirs.
const bool towerMergeRulesLive = true;

/// Tests and the simulator only: in place of [towerMergeRulesLive].
@visibleForTesting
bool? towerMergeRulesOverride;

/// Whether a climb beginning now with the fuse card plays the merges' rules.
bool get towerMergeRulesOn => towerMergeRulesOverride ?? towerMergeRulesLive;

/// The share of skill draws that deal a second half (a skill whose recipe
/// partner the hero holds) when one is in the draw's pool, on a
/// TowerRun.mergeRules climb.
const double towerSecondHalfChance = .25;

/// The filler cut (B, live cards in the dead cards' places) in the app: on.
const bool towerFillerCutLive = true;

/// Tests and the simulator only: in place of [towerFillerCutLive].
@visibleForTesting
bool? towerFillerCutOverride;

/// Whether a climb beginning now on rules 10 plays the filler cut.
bool get towerFillerCutOn => towerFillerCutOverride ?? towerFillerCutLive;

// ---------------------------------------------------------------------------
// The deal.

/// The rare rule cards' ids (TowerReward(rare, id: ...)).
const String towerRareOverflow = 'overflow';
const String towerRareSpareDie = 'spare_die';
const String towerRareGrudge = 'grudge';
const String towerRareHexborn = 'hexborn';
const List<String> towerRareCardIds = [
  towerRareOverflow,
  towerRareSpareDie,
  towerRareGrudge,
  towerRareHexborn,
];

/// The first floor whose Level Up tables may deal a rare or a fuse card.
const int towerRareFirstFloor = 6;

/// The share of Level Up tables (from [towerRareFirstFloor], none taken yet)
/// dealt a rare rule card.
const double towerRareChance = .12;

/// The share of Level Up tables (from [towerRareFirstFloor]) of a hero who
/// can fuse dealt the fuse card.
const double towerFuseChance = .30;

/// The rare rule card [run] took (its id), or null: from a Level Up table,
/// or bought from the Hooded Stranger (TowerRun.stallExtra, rules 19).
String? towerRareTakenOf(TowerRun run) {
  for (final cards in run.levelUps.values) {
    for (final c in cards) {
      if (c != null && c.kind == TowerRewardKind.rare) return c.id;
    }
  }
  for (final cards in run.stallExtra.values) {
    for (final c in cards) {
      if (c.kind == TowerRewardKind.rare) return c.id;
    }
  }
  return null;
}

/// Whether [run] took rare card [id].
bool towerHoldsRare(TowerRun run, String id) => towerRareTakenOf(run) == id;

/// A skill_merges.json recipe.
typedef TowerFuseRecipe = ({String id, List<String> inputs, String result});

/// The skill a merge gives in the Tower: [result]'s Tower copy (the
/// skills.json row whose `towerOf` is [result], `tower_<result>`) on a
/// TowerRun.mergeRules climb ([merge]), else [result] itself.
String towerMergeResultOf(String result, TowerData data, {bool merge = false}) {
  if (!merge) return result;
  final copy = data.skills['tower_$result'];
  return copy is Map && copy['towerOf'] == result ? 'tower_$result' : result;
}

/// Each skill's recipe partners (the other inputs of the recipes it is
/// in), on a TowerRun.mergeRules climb ([merge]); empty otherwise.
Map<String, Set<String>> towerMergePartnersOf(TowerData data,
    {bool merge = true}) {
  if (!merge) return const {};
  final out = <String, Set<String>>{};
  for (final id in data.merges.keys) {
    final inputs = towerFuseRecipeOf(id, data)?.inputs ?? const <String>[];
    for (final a in inputs) {
      for (final b in inputs) {
        if (a != b) (out[a] ??= {}).add(b);
      }
    }
  }
  return out;
}

/// Recipe [id] of [data] (TowerData.merges), or null; its result the
/// Tower's copy on a TowerRun.mergeRules climb ([merge],
/// [towerMergeResultOf]).
TowerFuseRecipe? towerFuseRecipeOf(String id, TowerData data,
    {bool merge = false}) {
  final r = data.merges[id];
  if (r is! Map) return null;
  final inputs = [
    for (final s in (r['inputSkillIDs'] as List?) ?? const []) s.toString(),
  ];
  if (inputs.length < 2) return null;
  return (
    id: id,
    inputs: inputs,
    result: towerMergeResultOf(r['resultSkillID']?.toString() ?? id, data,
        merge: merge),
  );
}

/// The recipes [hero] can fuse, in id order: both inputs learned, the
/// result not, the result a skill of [data].
List<TowerFuseRecipe> towerFuseRecipesFor(SimCharacter hero, TowerData data,
        {bool merge = false}) =>
    [
      for (final id in data.merges.keys.toList()..sort())
        if (towerFuseRecipeOf(id, data, merge: merge) case final r?)
          if (r.inputs.every(hero.unlockedSkillIds.contains) &&
              !hero.unlockedSkillIds.contains(r.result) &&
              data.skills[r.result] is Map<String, dynamic>)
            r,
    ];

/// [offer], a Level Up table of [run] as dealt (after rules 4's cards),
/// with rules 10's cards at its end: from [towerRareFirstFloor], a rare rule
/// card on [towerRareChance] of the tables while none is taken (one of
/// [towerRareCardIds] that fits: Spare die with a die in the bag, Hexborn
/// on rules 4 and up), and the fuse card on [towerFuseChance] of them when
/// [hero] can fuse (the first recipe drawn). Drawn on TowerStream.rare from
/// the floor and the Level Up's number, every draw made whatever comes of
/// it, so a reload deals the same. On a TowerRun.mergeRules climb the fuse
/// card is dealt on every table, from any floor, once [hero] can fuse,
/// until one is taken (towerFuseTaken). [offer] as it is with neither switch on.
/// With the pouches, [offer] is the opened clan pouch's cards: the draw
/// does not depend on the pouch, so each pouch of the table deals the same.
List<TowerReward> towerDealRareCards(
    TowerRun run, List<TowerReward> offer, SimCharacter hero, TowerData data) {
  if (!run.rareCards && !run.fuseCards) return offer;
  // The merges' rules: the fuse card from any floor (the rare card keeps
  // its first floor).
  final sure = run.fuseCards && run.mergeRules;
  if (!sure && run.floor < towerRareFirstFloor) return offer;
  final random = towerRandom(
      run.seed, run.floor * 8 + towerLevelUpsTaken(run) % 7, TowerStream.rare);
  final rareRoll = random.nextDouble();
  final rarePick = random.nextInt(1 << 30);
  final fuseRoll = random.nextDouble();
  final fusePick = random.nextInt(1 << 30);
  final out = [...offer];
  if (run.rareCards &&
      run.floor >= towerRareFirstFloor &&
      rareRoll < towerRareChance &&
      towerRareTakenOf(run) == null) {
    final fits = [
      towerRareOverflow,
      if (hero.ownedDice.keys.any((id) => id != hero.diceId)) towerRareSpareDie,
      towerRareGrudge,
      if (towerRoundTwoOf(run.rules)) towerRareHexborn,
    ];
    out.add(
        TowerReward(TowerRewardKind.rare, id: fits[rarePick % fits.length]));
  }
  if (run.fuseCards &&
      (sure ? !towerFuseTaken(run) : fuseRoll < towerFuseChance)) {
    final recipes = towerFuseRecipesFor(hero, data, merge: run.mergeRules);
    if (recipes.isNotEmpty) {
      out.add(TowerReward(TowerRewardKind.fuse,
          id: recipes[fusePick % recipes.length].id));
    }
  }
  return out;
}

/// Whether [run] took a fuse card (one a climb under the merges' rules).
bool towerFuseTaken(TowerRun run) => run.levelUps.values
    .any((cards) => cards.any((c) => c?.kind == TowerRewardKind.fuse));

/// Whether [card] is one of rules 10's cards (kept by a reroll, never a
/// Twin's).
bool towerIsRareCard(TowerReward card) =>
    card.kind == TowerRewardKind.rare || card.kind == TowerRewardKind.fuse;

// ---------------------------------------------------------------------------
// The fuse.

/// The key a fused skill is kept under in SimCharacter.trainingTaken (the
/// Tower's rules 2 and up use it for nothing else): never dealt again
/// (towerHeroView's takenIds).
String _towerFusedKey(String skillId) => 'tower_fused:$skillId';

/// [hero] with the merges' rules' faces (v2.10.449, last in towerHeroOf on
/// a TowerRun.mergeRules climb): each face its fused halves hold as the
/// player placed them holds the merged skill instead ("two skills become
/// one, on both faces"). A half that sat on no face adds none. When
/// neither half sat on a face of the die in play (or the halves were on
/// other dice), the merged skill still takes one: the bot's face for it
/// (towerBotSkillFace), else the first face that can take it, an open one
/// first. A merged skill is never on no face the player can roll (#1794:
/// 68 of 345 checks of the bot's climbs had it on none).
void towerApplyFuseBothFaces(SimCharacter hero, TowerData data) {
  for (final id in data.merges.keys) {
    final r = towerFuseRecipeOf(id, data, merge: true);
    if (r == null || !hero.unlockedSkillIds.contains(r.result)) continue;
    if (!r.inputs.every((i) => hero.trainingTaken[_towerFusedKey(i)] == 1)) {
      continue;
    }
    final faces = [
      for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
        if (r.inputs.contains(value)) key,
    ];
    if (faces.isEmpty) {
      if (!hero.diceSkillAssignments.values.contains(r.result)) {
        _towerLandMerged(hero, r.result, data);
      }
      continue;
    }
    final next = {
      for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
        if (value != r.result || faces.length < 2) key: value,
    };
    for (final f in faces) {
      next[f] = r.result;
    }
    hero.diceSkillAssignments = next;
  }
}

/// [hero]'s merged skill [result] set on a face of the die in play: the
/// bot's pick, else the first face able to take it (an open one first);
/// as it is when no face can.
void _towerLandMerged(SimCharacter hero, String result, TowerData data) {
  var face = towerBotSkillFace(hero, result, data);
  if (face == towerSkillKeptOff) {
    final able = towerSkillFaceIndexes(
        hero.diceFaces, hero.diceSkillAssignments, result, data.skills);
    if (able.isEmpty) return;
    face = able.firstWhere(
        (i) =>
            isOpenSkillFace(hero.diceFaces[i]) &&
            (hero.diceSkillAssignments['$i'] ?? '').isEmpty,
        orElse: () => able.first);
  }
  hero.diceSkillAssignments = {...hero.diceSkillAssignments, '$face': result};
}

/// The skills [hero] fused away (never dealt again).
Iterable<String> towerFusedSkillsOf(SimCharacter hero) => [
      for (final k in hero.trainingTaken.keys)
        if (k.startsWith('tower_fused:')) k.substring('tower_fused:'.length),
    ];

/// [hero] given fuse card [recipeId]: the recipe's two skills unlearned and
/// their ranks lost, its skill learned at rank 1, the die's skills placed
/// again; nothing when [hero] cannot fuse it (an input missing, the result
/// learned).
///
/// On a TowerRun.mergeRules climb ([merge]) the skill learned is the
/// Tower's copy ([towerMergeResultOf]); towerHeroOf then sets it on every
/// face its halves held ([towerApplyFuseBothFaces]).
void towerApplyFuse(SimCharacter hero, String recipeId, TowerData data,
    {bool merge = false}) {
  final r = towerFuseRecipeOf(recipeId, data, merge: merge);
  if (r == null ||
      !r.inputs.every(hero.unlockedSkillIds.contains) ||
      hero.unlockedSkillIds.contains(r.result)) {
    return;
  }
  hero.unlockedSkillIds
    ..removeAll(r.inputs)
    ..add(r.result);
  for (final id in r.inputs) {
    hero.skillTiers.remove(id);
    hero.trainingTaken[_towerFusedKey(id)] = 1;
  }
  hero.diceSkillAssignments = simSkillAssignments(
      faces: hero.diceFaces,
      current: {
        for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
          if (!r.inputs.contains(value)) key: value,
      },
      unlocked: hero.unlockedSkillIds,
      skills: data.skills,
      tiers: hero.skillTiers);
}

// ---------------------------------------------------------------------------
// The rare rule cards' rules.

/// Overflow: the healing of [drunk] potions drunk because the bag was full
/// (double with Overflow) and the coins they pay (1 each with it).
int towerOverflowHealOf(TowerRun run, int drunk) =>
    drunk * potionHealAmount * (towerHoldsRare(run, towerRareOverflow) ? 2 : 1);
int towerOverflowCoinsOf(TowerRun run, int drunk) =>
    towerHoldsRare(run, towerRareOverflow) ? drunk : 0;

/// Grudge: the points to the damage stat (outside the nudges' caps): one a
/// setback taken (TowerRun.setbacks) and one a bargain taken, this climb.
int towerGrudgePointsOf(TowerRun run) => !towerHoldsRare(run, towerRareGrudge)
    ? 0
    : run.setbacks + run.bargains.values.where((cut) => cut > 0).length;

/// Hexborn: a gamble's Wound or Spill is a Hex (the next floor's foes
/// stronger, towerHexFloor). [outcome] as it is otherwise.
TowerGambleOutcome towerHexbornOutcome(
        TowerRun run, TowerGambleOutcome outcome) =>
    towerHoldsRare(run, towerRareHexborn) &&
            (outcome == TowerGambleOutcome.wound ||
                outcome == TowerGambleOutcome.spill)
        ? TowerGambleOutcome.hex
        : outcome;

/// Hexborn: the chest tiers a hexed floor's loot is raised, and the coins
/// it pays more.
int towerHexbornTiersOf(TowerRun run) =>
    towerHoldsRare(run, towerRareHexborn) && towerHexedOf(run) ? 1 : 0;
int towerHexbornCoinsOf(TowerRun run) => towerHexbornTiersOf(run);

/// Spare die: the die of [hero]'s bag rolled once as each fight opens (the
/// best by simDieValue, its skills placed; ties by id), or null without the
/// card or a die in the bag.
String? towerSpareDieOf(TowerRun run, SimCharacter hero, TowerData data) {
  if (!towerHoldsRare(run, towerRareSpareDie)) return null;
  String? best;
  var value = double.negativeInfinity;
  for (final id in hero.ownedDice.keys.toList()..sort()) {
    if (id == hero.diceId) continue;
    final v = simDieValue(hero.ownedDice[id]!,
        towerSpareDiePlaced(hero, id, data, run: run), data.skills,
        damage: hero.baseDamage,
        caster: hero.knownSpells.isNotEmpty,
        maxHealth: hero.maxHealth);
    if (v > value) {
      value = v;
      best = id;
    }
  }
  return best;
}

/// Spare die in the app's fight: the faces of the die [run]'s hero rolls
/// once as each fight opens ([towerSpareDieOf], the bot's own pick) and the
/// skills placed on them (EncounterModifiers.openingDieFaces and
/// openingDieAssignments, through the Tower's fight launcher); null without
/// the card or a die in the bag.
({List<Map<String, dynamic>> faces, Map<String, String> placed})?
    towerOpeningDieOf(TowerRun run, TowerData data) {
  if (!towerHoldsRare(run, towerRareSpareDie)) return null;
  final hero = towerHeroOf(run, data);
  final id = towerSpareDieOf(run, hero, data);
  if (id == null) return null;
  return (
    faces: hero.ownedDice[id]!,
    placed: towerSpareDiePlaced(hero, id, data, run: run),
  );
}

/// The skills on spare die [dieId]'s faces: of [run], the ones that die
/// plays, the player's placements with them (#1832); without it, the die
/// filled afresh.
Map<String, String> towerSpareDiePlaced(
        SimCharacter hero, String dieId, TowerData data, {TowerRun? run}) =>
    run != null
        ? towerDieAssignmentsOf(run, data, dieId)
        : simSkillAssignments(
            faces: hero.ownedDice[dieId] ?? const [],
            current: const {},
            unlocked: hero.unlockedSkillIds,
            skills: data.skills,
            tiers: hero.skillTiers);

// ---------------------------------------------------------------------------
// The filler cut.

/// The bundles the loot table never deals with the cut (unless nothing else
/// is left to fill its third place): the antidote bundles no one takes,
/// each the second of its chest tier (the bot, rules 10 off, every unlock,
/// Heat 0 and 3, seeds 1 to 4000: p0a1 taken 26 times in 8,116 offers,
/// p2a1 28 in 12,729, p3a1 27 in 7,541). The tiers' other antidote bundles,
/// p1a1 and p4a1, are taken 20% of the time or more and stay.
const Set<String> towerFillerDeadBundles = {'p0a1', 'p2a1', 'p3a1'};

// How the filler cut cuts the loot (the user's cut B, 1 December 2026): the
// filler is never drawn and live cards take its places, so every table
// keeps its three cards. Measured about +2 points of top with every unlock
// (more gear worth taking); the user accepted it. The other way (the table
// dealt as ever, its filler taken off, tables of two) was rejected. The
// pouches follow the same rule (towerFillerGearOf, towerSuppliesOf). See
// docs/proposals/tower-rare-cards.md.

/// The gear the loot never deals with the cut: offered often, picked under
/// 5% of the time, no better on towerGearScore than what is worn at its
/// tier (docs/proposals/tower-round-core.md R2).
const Set<String> towerFillerGear = {
  'hauberk_saltcrust',
  'harborwatch_cutlass',
  'helm_last_watch',
  'dagger_t5',
  'staff_t7',
  'siphon_wand',
  'halo_lance',
};

/// The skills the climb almost never deals (the bot, rules 10 with its
/// switches off, Heat 0, seeds 1 to 1000 with no unlock and with every one:
/// offered under 10 times in those 2,000 climbs), left out of every table
/// with the cut when [towerPoolTrimOn] (off). Not cut: a calling's or a people's own
/// start skill (never offered: already learned), a skill of a fuse recipe,
/// and a skill another one needs first. Rank-ups are not cut: one raises a
/// skill already on the die.
const Set<String> towerPoolTrim = {
  'cleric_absolution',
  'cleric_absolved_penance',
  'cleric_candle_vigil',
  'cleric_hallowed_sanctuary',
  'cleric_kept_lantern',
  'cleric_lantern_ward',
  'cleric_revive_prayer',
  'cleric_second_dawn',
  'cleric_sentinel_verdict',
  'cleric_tidal_wash',
  'cleric_unyielding_vigil',
  'cleric_winter_hush',
  'mage_ash_ledger',
  'mage_ember_aegis',
  'mage_glacial_ward',
  'mage_mending_tide',
  'mage_meteor',
  'mage_pyre_heart',
  'mage_scalding_tempest',
  'mage_static_charge',
  'mage_stormcaller',
  'mage_tear_sight',
  'mage_thunderclap',
  'orc_bloodlust',
  'ranger_call_of_the_wilds',
  'ranger_deadeye_volley',
  'ranger_followed_trail',
  'ranger_horn_call',
  'ranger_multi_shot',
  'ranger_pack_ambush',
  'ranger_rain_of_arrows',
  'ranger_snared_shot',
  'ranger_windwalker',
  'rogue_borrowed_face',
  'rogue_borrowed_time',
  'rogue_deadeye_thrust',
  'rogue_second_skin',
  'rogue_viper_kiss',
  'warrior_execute',
  'warrior_reaping_whirl',
  'warrior_thornwall',
  'warrior_unbroken_stance',
  'warrior_writ_banner',
};

/// The skill trim with the filler cut: off. Measured, these skills are
/// rare, not filler: offered 1,189 times in 16,000 climbs and taken 34% of
/// those (every skill card: 24%); with the trim the warrior's top fell
/// about 1.5 points (its execute and writ banner gone). Kept for the user's
/// call (docs/proposals/tower-rare-cards.md).
const bool towerPoolTrimLive = false;

/// Tests and the simulator only: in place of [towerPoolTrimLive]; null, as
/// it says.
@visibleForTesting
bool? towerPoolTrimOverride;

/// Whether the filler cut leaves [towerPoolTrim] out of the tables.
bool get towerPoolTrimOn => towerPoolTrimOverride ?? towerPoolTrimLive;

/// Whether [run]'s loot never deals gear [itemId] (the filler cut).
bool towerFillerGearOf(TowerRun run, String itemId) =>
    run.fillerCut && towerFillerGear.contains(itemId);

// ---------------------------------------------------------------------------
// The bot.

/// The bot's choice of a rules-10 card on [run]'s table, [hero] as it
/// stands: its index, or null to take its plain choice among the others.
/// - a fuse card when the fused die is worth more (simDieValue at the
///   skills' ranks, the result at rank 1);
/// - Overflow with the bag at its cap less one or more;
/// - Spare die always (dealt only with a die in the bag);
/// - Grudge with a setback or a bargain taken, or up to floor 15;
/// - Hexborn up to floor 20.
int? towerBotRareChoice(TowerRun run, SimCharacter hero, TowerData data) {
  for (var i = 0; i < run.offer.length; i++) {
    final card = run.offer[i];
    if (card.kind == TowerRewardKind.fuse &&
        towerBotFuseWorth(hero, card.id, data, merge: run.mergeRules) > 0.01) {
      return i;
    }
  }
  for (var i = 0; i < run.offer.length; i++) {
    final card = run.offer[i];
    if (card.kind != TowerRewardKind.rare) continue;
    final take = switch (card.id) {
      towerRareOverflow => run.potions >= towerBagCapOf(run) - 1,
      towerRareSpareDie => true,
      towerRareGrudge => run.setbacks > 0 ||
          run.bargains.values.any((c) => c > 0) ||
          run.floor <= 15,
      towerRareHexborn => run.floor <= 20,
      _ => false,
    };
    if (take) return i;
  }
  return null;
}

/// What fusing recipe [recipeId] adds to [hero]'s die (simDieValue, the
/// skills at their ranks): negative when it loses.
///
/// On a TowerRun.mergeRules climb ([merge]) the merged skill (the Tower's
/// copy) sits on every face its halves held, as towerApplyFuseBothFaces
/// sets it.
double towerBotFuseWorth(SimCharacter hero, String recipeId, TowerData data,
    {bool merge = false}) {
  final r = towerFuseRecipeOf(recipeId, data, merge: merge);
  if (r == null) return double.negativeInfinity;
  Map<String, dynamic> tiered(Map<String, int> tiers) => {
        ...data.skills,
        for (final MapEntry(:key, :value) in tiers.entries)
          if (data.skills[key] is Map<String, dynamic> && value > 0)
            key:
                applySkillTier(data.skills[key] as Map<String, dynamic>, value),
      };
  final caster = hero.knownSpells.isNotEmpty;
  final now = simDieValue(
      hero.diceFaces, hero.diceSkillAssignments, tiered(hero.skillTiers),
      damage: hero.baseDamage, caster: caster, maxHealth: hero.maxHealth);
  final tiers = {...hero.skillTiers}
    ..removeWhere((k, _) => r.inputs.contains(k));
  final placed =
      merge && hero.diceSkillAssignments.values.any(r.inputs.contains)
          ? {
              for (final MapEntry(:key, :value)
                  in hero.diceSkillAssignments.entries)
                key: r.inputs.contains(value) ? r.result : value,
            }
          : simSkillAssignments(
              faces: hero.diceFaces,
              current: {
                for (final MapEntry(:key, :value)
                    in hero.diceSkillAssignments.entries)
                  if (!r.inputs.contains(value)) key: value,
              },
              unlocked: {
                ...hero.unlockedSkillIds.difference(r.inputs.toSet()),
                r.result
              },
              skills: data.skills,
              tiers: tiers);
  final after = simDieValue(hero.diceFaces, placed, tiered(tiers),
      damage: hero.baseDamage, caster: caster, maxHealth: hero.maxHealth);
  return after - now;
}

/// The bot with a Hexborn taken takes a gamble card whatever its back says
/// (its worst is a Dud or a Hex that pays).
bool towerBotGamblesFreely(TowerRun run) =>
    towerHoldsRare(run, towerRareHexborn);
