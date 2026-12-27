// The Tower's rules 2 (docs/simulation/tower-levelup-loot.md, the user's
// decisions on Core's proposal): Level Up gives cards, floors give loot.
//
// - Tower XP: each floor won pays [towerXpFor] (2 an ordinary floor, 3 an
//   Elite, 4 a warden or a boss); a level every [towerXpPerLevel], from
//   [towerXpStart]. The XP a level is the power knob.
// - A level gained is a Level Up table: three distinct cards, one clan's
//   gift, a skill or a rank-up, a die or a spell (towerOfferFor's levelUp).
//   A skill or a rank-up taken nudges its stat by one ([towerNudgeStatOf]),
//   at most [towerNudgeStatCap] in a stat and [towerNudgeClimbCap] a climb.
//   No stat picks.
// - A floor won is a loot table: three distinct cards drawn by weight among
//   gear, a bundle of potions and a purse of coins, at the tier of the
//   story's chest roll shifted by the floor's band ([towerLootFor]). Pyre's
//   floors 13 and 23 deal none.
// - The clans' tables and the boon floors are gone: one clan's card sits on
//   every Level Up table. The oath: on rules 3 its own step after the loot
//   ([towerOathOwnStepOf]); on rules 2 as before (in front of a Level Up
//   table, else alone after the loot).
//
// Only a climb with TowerRun.rules 2 plays these; a climb on rules 1 (every
// one saved before the field) plays the stat picks, the spoils chest, the
// boons and the clans' tables as before. Pure, as the rest of the Tower.

import 'tower_discovery.dart' show towerOathsOpenIn;
import 'dart:math';

import '../../combat/loot_box.dart';
import '../../combat/stat_rules.dart' show damageStatOf;
import '../sim_combat.dart' show SimCharacter;
import 'descent_stops.dart' show descentTrainingsOf;
import 'tower_coins.dart';
import 'descent_map.dart' show DescentNodeKind;
import 'tower_descent.dart' show descentNodeOf, towerFloorEmptiedOf;
import 'tower_doors.dart' show towerDoorCoinsOf, towerKeepDoorTiers;
import 'tower_events.dart' show towerAfterEvent, towerOpenStore;
import 'tower_floors.dart';
import 'tower_gear_choice.dart'
    show towerAskGear, towerGearChoiceOn, towerTwinGearWaiting;
import 'tower_hero.dart';
import 'tower_pouch.dart'
    show
        towerClanStatChoices,
        towerPouchesOf,
        towerPurseCatchId,
        towerPurseCatchShare;
import 'tower_rare_cards.dart';
import 'tower_rewards.dart';
import 'tower_rules4.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

// ---------------------------------------------------------------------------
// Tower XP and the levels.

/// The Tower XP a climb starts with on rules 2: with [towerXpPerLevel] 4,
/// the first floor won is the first level, and the climb gains about
/// today's 17 levels by floor 29.
const int towerXpStart = 2;

/// The Tower XP a level costs on rules 2: the power knob (3, about 23 Level
/// Ups a climb; 4, today's 17; 5, about 14).
const int towerXpPerLevel = 4;

/// Rules 3, the survival curve (docs/simulation/tower-difficulty-survival.md):
/// no Tower XP at the start, so the first Level Up comes after floor 3; the
/// first level costs [towerSurvivalXpPerLevel] and each level after it one
/// more every [towerSurvivalXpGrowthEvery] levels (5, 6, 6, 7, 7, 8 ...):
/// about 9 Level Ups for a climb that wins.
const int towerSurvivalXpStart = 0;
const int towerSurvivalXpPerLevel = 5;
const int towerSurvivalXpGrowthEvery = 2;

/// The Tower XP a climb on rules [rules] starts with.
int towerXpStartOf(int rules) =>
    rules >= towerSurvivalRules ? towerSurvivalXpStart : towerXpStart;

/// The Tower XP level [level] costs to leave on rules [rules] (level 1 to 2
/// is level 1's): [towerXpPerLevel] on rules 2, growing on rules 3.
int towerXpCostOf(int level, {required int rules}) =>
    rules >= towerSurvivalRules
        ? towerSurvivalXpPerLevel + level ~/ towerSurvivalXpGrowthEvery
        : towerXpPerLevel;

/// The Tower XP an ordinary floor won pays, an Elite's (a lone foe made
/// Elite by the floor, a shortcut's Elite or Elite pack), a warden's and a
/// boss's.
const int towerXpFight = 2;
const int _towerXpElite = 3;
const int towerXpWarden = 4;
const int _towerXpBoss = 4;

/// The Tower XP [floor] pays when won for the first time. (An Elite the
/// fight rolls on its own, beside the floor's, is not known here: it pays
/// as an ordinary floor.)
int towerXpFor(TowerFloor floor) => switch (floor.kind) {
      TowerFloorKind.warden => towerXpWarden,
      TowerFloorKind.boss => _towerXpBoss,
      TowerFloorKind.fight =>
        floor.elitePaysXp || floor.elitePack ? _towerXpElite : towerXpFight,
    };

/// The level a climb on rules [rules] stands at with [xp] Tower XP (its
/// start included).
int towerXpLevelOf(int xp, {required int rules}) {
  if (rules < towerSurvivalRules) return 1 + max(0, xp) ~/ towerXpPerLevel;
  var level = 1, need = towerXpCostOf(1, rules: rules);
  while (xp >= need) {
    level++;
    need += towerXpCostOf(level, rules: rules);
  }
  return level;
}

/// [run]'s Tower XP: the start and every floor's.
int towerXpOf(TowerRun run) =>
    towerXpStartOf(run.rules) + run.xp.values.fold<int>(0, (n, x) => n + x);

/// The Level Ups [run] has been dealt (each a card taken, refused, or an
/// oath in its place).
///
/// A descent's trainings (a rest's Train, an inscription read; #1771) sit in
/// TowerRun.levelUps too and are no Level Up: left out
/// (descentTrainingsOf).
int towerLevelUpsTaken(TowerRun run) =>
    run.levelUps.values.fold<int>(0, (n, cards) => n + cards.length) -
    descentTrainingsOf(run);

/// The Level Ups [run] has earned and not yet been dealt: on rules 2 only.
int towerLevelUpsPending(TowerRun run) => run.rules < 2 || run.isOver
    ? 0
    : max(
        0,
        towerXpLevelOf(towerXpOf(run), rules: run.rules) -
            1 -
            towerLevelUpsTaken(run));

/// The draw of [run]'s next Level Up table on TowerStream.boon (its number
/// in the climb): the same table on a reload.
int towerLevelUpDraw(TowerRun run) => towerLevelUpsTaken(run) + 1;

// ---------------------------------------------------------------------------
// The stat nudges.

/// The most points the nudges give one stat, and a climb, on rules 2.
const int towerNudgeStatCap = 4;
const int towerNudgeClimbCap = 10;

/// The same on rules 3 (the survival curve: 3 and 6).
const int towerSurvivalNudgeStatCap = 3;
const int towerSurvivalNudgeClimbCap = 6;

/// The most points the nudges give one stat on rules [rules].
int towerNudgeStatCapOf(int rules) =>
    rules >= towerSurvivalRules ? towerSurvivalNudgeStatCap : towerNudgeStatCap;

/// The most points the nudges give a climb on rules [rules].
int towerNudgeClimbCapOf(int rules) => rules >= towerSurvivalRules
    ? towerSurvivalNudgeClimbCap
    : towerNudgeClimbCap;

/// The stat a skill of [skill]'s record nudges for a hero of
/// [professionId] (the first rule that matches): a support skill (it heals,
/// blocks, guards, cleanses or reflects, and hits at ×1.0 or less)
/// Constitution, Wisdom if Light or Water; Weaken, Perception; a calling's
/// own skill, that calling's damage stat; Fire, Electricity, Void, Ice and
/// Water, Intelligence; Wind, Dexterity; Earth, Strength; Light, Wisdom;
/// then Poison, Dexterity; Stun, Strength; else the hero's damage stat
/// ([fallback] for a calling with none).
String towerNudgeStatOf(Map<String, dynamic> skill, String professionId,
    {String fallback = 'wisdom'}) {
  num n(String key) => (skill[key] as num?) ?? 0;
  bool set(String key) {
    final v = skill[key];
    return v != null && v != false && v != '' && v != 0;
  }

  final element = skill['element']?.toString() ?? '';
  final support = (n('healAmount') > 0 ||
          set('healAll') ||
          n('blockAmount') > 0 ||
          n('guardMultiplier') > 0 ||
          set('cleanse') ||
          n('reflectMagnitude') > 0 ||
          n('reflectDuration') > 0) &&
      ((skill['damageMultiplier'] as num?) ?? 1.0) <= 1.0;
  if (support) {
    return element == 'Light' || element == 'Water' ? 'wisdom' : 'constitution';
  }
  final statuses = {
    skill['inflictsStatus']?.toString() ?? '',
    skill['inflictsStatus2']?.toString() ?? '',
  };
  if (statuses.contains('Weaken')) return 'perception';
  final calling = skill['restrictedProfessionID']?.toString() ?? '';
  if (calling.isNotEmpty) {
    final stat = damageStatOf(calling);
    return stat.isEmpty ? fallback : stat;
  }
  switch (element) {
    case 'Fire' || 'Electricity' || 'Void' || 'Ice' || 'Water':
      return 'intelligence';
    case 'Wind':
      return 'dexterity';
    case 'Earth':
      return 'strength';
    case 'Light':
      return 'wisdom';
  }
  if (statuses.contains('Poison')) return 'dexterity';
  if (statuses.contains('Stun')) return 'strength';
  final own = damageStatOf(professionId);
  return own.isEmpty ? fallback : own;
}

/// [hero] given the nudge of [card] (a skill or a rank-up; any other card
/// none): one point to its stat ([towerNudgeStatOf]) while that stat has
/// had fewer than its cap and the climb fewer than its cap on rules
/// [rules] ([towerNudgeStatCapOf], [towerNudgeClimbCapOf]; counted in SimCharacter.pickedPoints, which rules
/// 2 keeps for the nudges alone). Returns the stat raised, or null.
///
/// Rules 7's clan stat card (TowerReward(statPick, id: stat, clan: a
/// clan), tower_pouch.dart): its point while the stat has had fewer than its
/// cap, counted against that cap only, never the climb's (kept apart,
/// [towerStatCardPointsOf]); on rules 7 a skill's nudge reads those points
/// against the stat's cap too.
String? towerNudgeOn(SimCharacter hero, TowerReward card, TowerData data,
    {required int rules}) {
  if (card.kind == TowerRewardKind.statPick &&
      card.clan.isNotEmpty &&
      rules >= towerKnobRules) {
    final stat = card.id;
    if (stat.isEmpty ||
        (hero.pickedPoints[stat] ?? 0) + towerStatCardPointsOf(hero, stat) >=
            towerNudgeStatCapOf(rules)) {
      return null;
    }
    hero.trainingTaken[_towerStatCardKey(stat)] =
        towerStatCardPointsOf(hero, stat) + 1;
    hero.addAbilities({stat: 1});
    return stat;
  }
  if (card.kind != TowerRewardKind.skill &&
      card.kind != TowerRewardKind.rankUp) {
    return null;
  }
  final skill = data.skills[card.id];
  if (skill is! Map<String, dynamic>) return null;
  final stat =
      towerNudgeStatOf(skill, hero.professionId, fallback: hero.preferredStat);
  final total = hero.pickedPoints.values.fold<int>(0, (n, p) => n + p);
  if (total >= towerNudgeClimbCapOf(rules) ||
      (hero.pickedPoints[stat] ?? 0) +
              (rules >= towerKnobRules
                  ? towerStatCardPointsOf(hero, stat)
                  : 0) >=
          towerNudgeStatCapOf(rules)) {
    return null;
  }
  hero.pickedPoints[stat] = (hero.pickedPoints[stat] ?? 0) + 1;
  hero.addAbilities({stat: 1});
  return stat;
}

/// Where a hero keeps the points rules 7's clan stat cards gave [stat]
/// (SimCharacter.trainingTaken, which the Tower's rules 2 and up use for
/// nothing else: copied with the hero, never in the nudges' climb cap).
String _towerStatCardKey(String stat) => 'tower_stat_card:$stat';

/// The points rules 7's clan stat cards gave [hero]'s [stat].
int towerStatCardPointsOf(SimCharacter hero, String stat) =>
    hero.trainingTaken[_towerStatCardKey(stat)] ?? 0;

// ---------------------------------------------------------------------------
// The loot table.

/// The cards a loot table deals.
const int towerLootCards = 3;

/// The weights a loot card is drawn with: gear, a bundle, a purse (one
/// purse a table at most; a kind with none left gives its draw to the
/// others).
/// (The proposal's 45 / 30 / 25 took the coins a climb from 49 to 87 with
/// every unlock: 50 / 35 / 15 and the small purses below keep them near
/// 60.)
const int _towerLootGearWeight = 50;
const int _towerLootBundleWeight = 35;
const int _towerLootPurseWeight = 15;

/// The tier steps a loot table's chest roll is raised, by band (floors
/// 1-10, 11-20, 21-29) on rules 2: the gear knob.
const List<int> towerLootTierShift = [0, 1, 2];

/// The same on rules 3 (the survival curve).
const List<int> towerSurvivalLootTierShift = [0, 0, 1];

/// The tier shift by band on rules [rules].
List<int> towerLootTierShiftOf(int rules) => rules >= towerSurvivalRules
    ? towerSurvivalLootTierShift
    : towerLootTierShift;

/// The bundles by chest tier (wooden to void): two of each, the second
/// dealt only beside the first. Potions as the story counts them (a major
/// two), then antidotes.
const List<List<(int, int)>> towerLootBundles = [
  [(1, 0), (0, 1)],
  [(1, 1), (2, 0)],
  [(3, 0), (2, 1)],
  [(4, 0), (3, 1)],
  [(4, 1), (5, 0)],
];

/// A purse's coins by chest tier (wooden to void), and the coins it adds
/// for each band above the first (0: the tier shift by band raises it
/// already). The proposal's 3 / 4 / 6 / 9 / 12 and +2 a band nearly tripled
/// the coins a climb; these keep them near today's (the floors' own coins,
/// towerCoinsFor, unchanged).
const List<int> towerLootPurse = [1, 1, 2, 2, 3];
const int _towerLootPurseBand = 0;

/// The id of the bundle of [potions] and [antidotes] ("p2a1").
String towerBundleId(int potions, int antidotes) => 'p${potions}a$antidotes';

/// The potions and antidotes of bundle [id] (towerBundleId); none for an id
/// that is not one.
({int potions, int antidotes}) towerBundleOf(String id) {
  final m = RegExp(r'^p(\d+)a(\d+)$').firstMatch(id);
  if (m == null) return (potions: 0, antidotes: 0);
  return (potions: int.parse(m.group(1)!), antidotes: int.parse(m.group(2)!));
}

/// The band (0, 1, 2) of [floor] for the loot: floors 1-10, 11-20, 21-30.
int towerLootBandOf(int floor) => ((floor - 1) ~/ 10).clamp(0, 2);

/// The chest context of [floor]'s loot for a hero of [luck] (the story's
/// chest roll: an Elite or a warden as an Elite, a boss's never below
/// Gold), its tier raised [towerLootTierShiftOf] its rules for the band
/// and [tierBonus] more (rules 4: Keen eye, a Gilded gamble, Old friend).
LootContext towerLootContextOf(TowerFloor floor,
        {int luck = 0,
        Iterable<String> ownedItemIds = const [],
        String preferredScalingStat = '',
        int tierBonus = 0,
        int descentGear = 0}) =>
    LootContext(
      descentGear: descentGear,
      chapter: floor.chapter,
      playerLuck: luck,
      isElite:
          floor.elite || floor.elitePack || floor.kind == TowerFloorKind.warden,
      hasBossOrUnique: floor.kind == TowerFloorKind.boss,
      enemyCount: floor.enemyIds.length,
      affixCount: floor.affixes.length,
      tierShift:
          towerLootTierShiftOf(floor.rules)[towerLootBandOf(floor.floor)] +
              tierBonus,
      preferredScalingStat: preferredScalingStat,
      ownedItemIds: ownedItemIds.toList(),
    );

/// The loot table of [floor] won: its tier from the story's chest roll
/// (towerLootContextOf, d100 drawn with [random], the floor's spoils stream
/// when not given), then [towerLootCards] cards, each drawn by weight among
/// gear (gearWeightsFor the tier, not owned, not on the table), a bundle
/// (the tier's, [towerLootBundles]) and a purse ([towerLootPurse], one a
/// table): never the same card twice, always three (the two bundles and
/// the purse are always there to give). [avoid] (a reroll's last cards)
/// keeps those gear pieces off while others are left. [tierBonus] raises
/// the chest tier (towerLootContextOf); [cardCount] cards in place of
/// [towerLootCards] (rules 4's Fourth card). [fillerCut] (rules 10,
/// tower_rare_cards.dart, the user's cut B): the dead bundles
/// (towerFillerDeadBundles) and filler gear (towerFillerGear) never drawn,
/// live cards in their places (a dead bundle only when nothing else is left
/// to fill the table).
List<TowerReward> towerLootFor({
  required int seed,
  required TowerFloor floor,
  int luck = 0,
  Iterable<String> ownedItemIds = const [],
  String preferredScalingStat = '',
  required Map<String, dynamic> items,
  Random? random,
  Set<String> avoid = const {},
  int tierBonus = 0,
  int cardCount = towerLootCards,
  bool fillerCut = false,
  int descentGear = 0,
}) {
  final drawn = random ?? towerRandom(seed, floor.floor, TowerStream.spoils);
  final context = towerLootContextOf(floor,
      luck: luck,
      ownedItemIds: ownedItemIds,
      preferredScalingStat: preferredScalingStat,
      tierBonus: tierBonus,
      descentGear: descentGear);
  final tier = towerLootTierFor(context, drawn);
  if (descentTrace != null) {
    final k =
        'f${floor.floor} ch${floor.chapter} ${tier.name} shift${context.tierShift}';
    descentTrace![k] = (descentTrace![k] ?? 0) + 1;
  }
  final weights = gearWeightsFor(context, items, tier);
  // Rules 10's filler cut (refilled): the filler gear and the dead bundles
  // never drawn, live cards in their places.
  final refill = fillerCut;
  if (refill) weights.removeWhere((id, _) => towerFillerGear.contains(id));
  final gear = (weights.keys.where((id) => !avoid.contains(id)).isEmpty
      ? weights.keys.toList()
      : weights.keys.where((id) => !avoid.contains(id)).toList())
    ..sort();
  final bundles = [
    for (final (p, a) in towerLootBundles[tier.index])
      if (!refill || !towerFillerDeadBundles.contains(towerBundleId(p, a)))
        towerBundleId(p, a),
  ];
  // The filler cut's dead bundle comes back only to fill the third place
  // with no gear left (always three).
  final spare = [
    for (final (p, a) in towerLootBundles[tier.index])
      if (refill && towerFillerDeadBundles.contains(towerBundleId(p, a)))
        towerBundleId(p, a),
  ];
  final cards = <TowerReward>[];
  var purse = false;
  while (cards.length < cardCount) {
    final options = <TowerRewardKind, int>{
      if (gear.isNotEmpty) TowerRewardKind.gear: _towerLootGearWeight,
      if (bundles.isNotEmpty) TowerRewardKind.bundle: _towerLootBundleWeight,
      if (!purse) TowerRewardKind.purse: _towerLootPurseWeight,
    };
    if (options.isEmpty && spare.isNotEmpty) {
      bundles.add(spare.removeLast());
      continue;
    }
    if (options.isEmpty) break;
    final total = options.values.fold<int>(0, (n, w) => n + w);
    var roll = drawn.nextInt(total);
    var kind = options.keys.first;
    for (final MapEntry(:key, :value) in options.entries) {
      if (roll < value) {
        kind = key;
        break;
      }
      roll -= value;
    }
    switch (kind) {
      case TowerRewardKind.gear:
        final id = _pickWeighted(gear, weights, drawn);
        gear.remove(id);
        cards.add(TowerReward(TowerRewardKind.gear, id: id));
      case TowerRewardKind.bundle:
        cards.add(TowerReward(TowerRewardKind.bundle,
            id: bundles.removeAt(0), amount: tier.index));
      default:
        purse = true;
        cards.add(TowerReward(TowerRewardKind.purse,
            amount: towerPurseCoinsOf(tier, floor.floor)));
    }
  }
  return cards;
}

/// The chest tier of a loot table in [context], d100 drawn with [random].
ChestTier towerLootTierFor(LootContext context, Random random) => finalTierFor(
    context, tierForRoll(fortuneRollFor(context, 1 + random.nextInt(100))));

/// A purse's coins at [tier] on [floor]: [towerLootPurse], and
/// [_towerLootPurseBand] for each band above the first.
int towerPurseCoinsOf(ChestTier tier, int floor) =>
    towerLootPurse[tier.index] + _towerLootPurseBand * towerLootBandOf(floor);

String _pickWeighted(
    List<String> ids, Map<String, double> weights, Random random) {
  final total = ids.fold<double>(0, (n, id) => n + (weights[id] ?? 0));
  var r = random.nextDouble() * total;
  for (final id in ids) {
    r -= weights[id] ?? 0;
    if (r <= 0) return id;
  }
  return ids.last;
}

/// The loot table of [run]'s floor (towerLootFor with its hero: Luck, the
/// gear owned, the calling's stat), as the floor was fought (a shortcut's
/// Elite too). [random] and [avoid] as towerLootFor's; [tierBonus] on top
/// of the perk's (rules 4: towerLootTierBonusOf, towerLootCardsOf).
List<TowerReward> towerRunLootFor(
    TowerRun run, TowerData data, SimCharacter hero,
    {Random? random, Set<String> avoid = const {}, int tierBonus = 0}) {
  final cards = towerLootFor(
    seed: run.seed,
    floor: towerFloorOf(run, data),
    luck: hero.luck,
    ownedItemIds: hero.ownedItemIds,
    preferredScalingStat:
        (data.professions[run.professionId] as Map?)?['preferredScalingStat']
                ?.toString() ??
            '',
    items: data.items,
    random: random,
    avoid: avoid,
    tierBonus: tierBonus +
        towerLootTierBonusOf(run) +
        (run.isDescent && descentGearStudy & 32 != 0
            ? (run.floor >= 13
                ? 2
                : run.floor >= 7
                    ? 1
                    : 0)
            : 0),
    cardCount: towerLootCardsOf(run),
    fillerCut: run.fillerCut,
    descentGear: run.isDescent ? descentGearStudy : 0,
  );
  return descentTreasureCards(run, data, hero, cards);
}

/// The study's Treasure rule (descentGearStudy bit 64): on a Treasure of
/// [descentTreasureDepth] or deeper, [cards]' first gear card (else its last
/// card) is the next step up for the hero's weakest slot
/// ([descentTreasureUpgradeOf]); unchanged when nothing beats it.
List<TowerReward> descentTreasureCards(
    TowerRun run, TowerData data, SimCharacter hero, List<TowerReward> cards) {
  if (!run.isDescent || descentGearStudy & 64 == 0 || cards.isEmpty) {
    return cards;
  }
  final node = descentNodeOf(run);
  if (node == null ||
      node.kind != DescentNodeKind.treasure ||
      node.depth < descentTreasureDepth) {
    return cards;
  }
  final floor2 = descentGearStudy & 512 != 0;
  final up = descentTreasureUpgradeOf(hero, data.items,
      plain: descentGearStudy & 128 != 0, floor2: floor2);
  if (up == null || cards.any((c) => c.id == up)) return cards;
  int numberOf(String id) {
    final m = data.items[id];
    if (m is! Map) return 0;
    return max((m['armor'] as num?)?.toInt() ?? 0,
        (m['attackDamage'] as num?)?.toInt() ?? 0);
  }

  // Bit 512: never in place of a piece as good or better already drawn.
  bool replaceable(TowerReward c) =>
      !floor2 ||
      c.kind != TowerRewardKind.gear ||
      numberOf(c.id) < numberOf(up);
  var at =
      cards.indexWhere((c) => c.kind == TowerRewardKind.gear && replaceable(c));
  if (at < 0) at = cards.lastIndexWhere(replaceable);
  if (at < 0) return cards;
  final i = at;
  return [
    for (var k = 0; k < cards.length; k++)
      k == i ? TowerReward(TowerRewardKind.gear, id: up) : cards[k],
  ];
}

/// Whether [run] stands on a deep Treasure whose table deals its cards at
/// once (the study's bit 256 with the Treasure rule's bit 64).
bool descentTreasureOnTable(TowerRun run) {
  if (!run.isDescent || descentGearStudy & 320 != 320) return false;
  final node = descentNodeOf(run);
  return node != null &&
      node.kind == DescentNodeKind.treasure &&
      node.depth >= descentTreasureDepth;
}

/// The study's Treasure rule (descentGearStudy bit 64): from this depth on.
int descentTreasureDepth = 7;

/// The next step up for [hero]'s weakest slot (the lowest number worn among
/// the weapon, top, bottom, head and feet; a tie in that order): the item of
/// that slot with the smallest number above it, any chapter, not owned; null
/// when nothing in the game beats it.
String? descentTreasureUpgradeOf(SimCharacter hero, Map<String, dynamic> items,
    {bool plain = false, bool floor2 = false}) {
  int numberOf(String id) {
    final m = items[id];
    if (m is! Map) return 0;
    return max((m['armor'] as num?)?.toInt() ?? 0,
        (m['attackDamage'] as num?)?.toInt() ?? 0);
  }

  String? weakest;
  var low = 1 << 30;
  for (final slot in const ['Head', 'Foot', 'Bottom', 'Top', 'Weapon']) {
    final worn = hero.equippedBySlot[slot];
    var n = worn == null ? 0 : numberOf(worn);
    // [floor2] (bit 512): an empty slot counts as wearing a +1, so the step
    // up is never below +2.
    if (floor2 && n < 1) n = 1;
    if (n < low) {
      low = n;
      weakest = slot;
    }
  }
  String? best;
  var bestN = 1 << 30;
  for (final MapEntry(:key, :value) in items.entries) {
    if (value is! Map || value['isEquippable'] != true) continue;
    // [plain] (bit 128): the Descent's own plain steps drawn too, and
    // preferred to another piece of the same number.
    final own = value['descentOnly'] == true;
    if (own && !plain) continue;
    if (value['equipSlot']?.toString() != weakest) continue;
    if (hero.ownedItemIds.contains(key)) continue;
    final n = numberOf(key);
    if (n <= low) continue;
    final bestOwn =
        best != null && (items[best] as Map?)?['descentOnly'] == true;
    if (n < bestN ||
        (n == bestN &&
            (own && !bestOwn || own == bestOwn && key.compareTo(best!) < 0))) {
      bestN = n;
      best = key;
    }
  }
  return best;
}

/// The Descent's gear study (LootContext.descentGear): 0 as shipped.
int descentGearStudy = 0;

/// The study's trace: table contexts counted (null: off).
Map<String, int>? descentTrace;

// ---------------------------------------------------------------------------
// The oath.

/// The oath its own step on [rules] (rules 3, the user's call: "Its own
/// Yes/No screen"): on the floor it is due, after the loot and before the
/// Level Ups, Swear or Not now (a mark, as today); never a card of a Level
/// Up table, and swearing never spends a level. Rules 2 deals it on every
/// floor won once it is due (standing [towerOathStep], or the late oath of
/// towerPityOathFloorOf): in front of that floor's first Level Up table
/// when one is dealt (taken, it takes that level's card, as it took the
/// clans' gifts), else on a table of its own after the loot (taken, it
/// costs nothing; refused, a mark).
bool towerOathOwnStepOf(int rules) => rules >= towerSurvivalRules;

// ---------------------------------------------------------------------------
// The moves.

/// [run] after its fight of its floor was won on rules 2 (towerAfterFight;
/// [leveled] is [run] choosing, its rival's result set): the floor's Tower
/// XP paid (its levels' max health added to [healthLeft]), its coins, the

/// The coins [run]'s floor pays when won (towerAfterFightRules2): the
/// floor's own (towerCoinsFor), a hexed floor's with Hexborn, and the Elite
/// door's. The confirm sheet shows the same (the flow note's F6). [floor],
/// [run]'s floor as fought, when already built (towerFloorOf).
int towerFloorCoinsOf(TowerRun run, TowerData data, {TowerFloor? floor}) =>
    towerCoinsFor(floor ?? towerFloorOf(run, data)) +
    towerHexbornCoinsOf(run) +
    towerDoorCoinsOf(run);

/// recovery, then the first table dealt ([towerDealTable] from the loot).
TowerRun towerAfterFightRules2(TowerRun run, TowerRun leveled, TowerData data,
    {required int healthLeft,
    required int maxHealthBefore,
    required int potions,
    required int antidotes}) {
  final fought = towerFloorOf(run, data);
  final paid = leveled.copyWith(
    xp: {...run.xp, run.floor: towerXpFor(fought)},
    potions: potions,
    antidotes: antidotes,
  );
  final hero = towerHeroOf(paid, data);
  // Rules 10's Hexborn: a hexed floor pays one coin more; rules 12's Elite
  // door, towerDoorEliteCoins.
  final coins = towerFloorCoinsOf(run, data, floor: fought);
  final health = (healthLeft +
          hero.maxHealth -
          maxHealthBefore +
          (hero.maxHealth *
                  towerRecoveryShareFor(run.heat,
                      rules: run.rules, floor: run.floor))
              .round() +
          (hero.maxHealth * towerSecondWindShareOf(run)).round())
      .clamp(1, hero.maxHealth);
  hero.currentHealth = health;
  return towerDealTable(
      paid.copyWith(
          coins: run.coins + coins,
          coinsEarned: run.coinsEarned + coins,
          health: health),
      data,
      hero,
      TowerTableKind.loot);
}

/// The next floor whose win deals [run]'s loot table, from the floor being
/// climbed (itself when it deals it): on rules 17 every
/// [towerLootEvery] floors from [towerLootEveryFirst] (towerLootFloorOf),
/// before it the floor itself. Null when none is left, and in a descent.
/// What the screens' "next loot on floor N" reads.
int? towerNextLootFloor(TowerRun run) {
  if (run.isDescent) return null;
  for (var floor = max(1, run.floor); floor < towerTop; floor++) {
    if (towerLootFloorOf(run.rules, floor)) return floor;
  }
  return null;
}

/// [run] (choosing) with the next table of its floor on it, from [from]:
/// the loot table (none on Pyre's empty floors), then, on rules 3
/// ([towerOathOwnStepOf]), the oath's own step (Swear or Not now, the
/// floor's oath not yet dealt, not on Pyre's empty floors), then a Level Up
/// table while one is earned and not dealt. On rules 2 the oaths due sit in
/// front of the Level Up table unless [oathShown] (the floor's oath already
/// dealt), and come alone after the Level Ups otherwise. The offer empty (TowerRun.table null) when
/// none is left: towerPick then moves on. [hero] is [run]'s hero as it
/// stands.
TowerRun towerDealTable(
    TowerRun run, TowerData data, SimCharacter hero, TowerTableKind from,
    {bool oathShown = false}) {
  // A door's finer chest on a floor with no loot table waits for the next
  // one (towerKeepDoorTiers, the December review).
  if (from == TowerTableKind.loot) run = towerKeepDoorTiers(run);
  final empty = towerFloorEmptiedOf(run);
  final ownStep = towerOathOwnStepOf(run.rules);
  // Rules 7's pouches (tower_pouch.dart): the table's pouches shown, no card
  // yet (TowerRun.atPouchStep); towerOpenPouch deals the cards.
  TowerRun? pouchStep(TowerTableKind table) {
    if (!run.pouches) return null;
    // The study's bit 256: a deep Treasure deals its three cards at once,
    // the upgrade one of them (descentTreasureCards), no pouch first.
    if (table == TowerTableKind.loot && descentTreasureOnTable(run)) {
      return null;
    }
    final step = run.copyWith(
        offer: const [],
        table: table,
        clearPouch: true,
        clearGamble: true,
        gambleOutcomes: const []);
    return towerPouchesOf(step, data).isEmpty ? null : step;
  }

  if (from == TowerTableKind.loot &&
      !empty &&
      towerLootFloorOf(run.rules, run.floor)) {
    if (pouchStep(TowerTableKind.loot) case final step?) return step;
    final cards = towerRunLootFor(run, data, hero);
    if (cards.isNotEmpty) {
      return _dealt(run, cards, TowerTableKind.loot, hero, data);
    }
  }
  TowerRun? oathAlone() {
    if (oathShown || empty) return null;
    final oaths = towerOathCardsFor(
      hero: towerHeroView(run, hero),
      clanPool: run.clanPool,
      standing: towerOathStandingOf(run, data),
      oathStep: towerOathStepOf(run),
      oathOpen: run.clanIds.isEmpty && towerOathsOpenIn(run),
      floor: run.floor,
      heat: run.heat,
      oathSooner: run.wears(towerPerkEarlyWord) ? towerEarlyWordFloors : 0,
    );
    return oaths.isEmpty
        ? null
        : run.copyWith(offer: oaths, table: TowerTableKind.oath);
  }

  if (ownStep && from != TowerTableKind.oath) {
    if (oathAlone() case final step?) return step;
  }
  if ((ownStep || from != TowerTableKind.oath) &&
      towerLevelUpsPending(run) > 0) {
    if (pouchStep(TowerTableKind.levelUp) case final step?) return step;
    final cards = towerRunOfferFor(run, data, run.floor, hero,
        levelUp: true, levelUpOaths: !ownStep && !oathShown);
    if (cards.isNotEmpty) {
      return _dealt(run, cards, TowerTableKind.levelUp, hero, data);
    }
  }
  if (!ownStep) {
    if (oathAlone() case final alone?) return alone;
  }
  return run.copyWith(offer: const [], clearTable: true);
}

/// [run] with [cards] on the table as [table]; on rules 4 dealt with its
/// gamble and stat-pick cards (towerDealRoundTwo), the gamble's outcome
/// saved apart; on rules 10 a Level Up table with its rare and fuse cards
/// at the end (towerDealRareCards, [hero] the hero as it stands).
TowerRun _dealt(TowerRun run, List<TowerReward> cards, TowerTableKind table,
    SimCharacter hero, TowerData data) {
  List<TowerReward> rare(List<TowerReward> offer) =>
      table == TowerTableKind.levelUp
          ? towerDealRareCards(run, offer, hero, data)
          : offer;
  if (!towerRoundTwoOf(run.rules)) {
    return run.copyWith(offer: rare(cards), table: table);
  }
  final dealt = towerDealRoundTwo(run, cards, table);
  return run.copyWith(
      offer: rare(dealt.offer),
      table: table,
      gambleOutcome: dealt.outcome,
      clearGamble: dealt.outcome == null);
}

/// The cards of [run]'s table drawn again with [random] (towerReroll on
/// rules 2): the loot table's, or the Level Up table's (its oaths dealt
/// again in front: the reroll keeps those on the table); the cards shown
/// kept off while others are left.
List<TowerReward> towerRedrawTable(
    TowerRun run, TowerData data, SimCharacter hero, Random random) {
  final avoid = {for (final c in run.offer) c.id};
  return switch (run.table) {
    TowerTableKind.loot =>
      towerRunLootFor(run, data, hero, random: random, avoid: avoid),
    TowerTableKind.levelUp => towerRunOfferFor(run, data, run.floor, hero,
        levelUp: true, random: random, avoid: avoid),
    _ => const [],
  };
}

/// [run] with loot card [card] taken: gear to the hero (worn when better),
/// a bundle's potions to the bag (what passes towerBagCapOf drunk at once,
/// each healing the story's potion) and its antidotes, a purse's coins in
/// hand (and earned). [hero] is given the gear and the healing.
TowerRun towerTakeLoot(
    TowerRun run, TowerReward card, SimCharacter hero, TowerData data) {
  var next = run.copyWith(loot: {...run.loot, run.floor: card});
  switch (card.kind) {
    case TowerRewardKind.gear:
      towerApplyReward(hero, card, data);
    case TowerRewardKind.bundle:
      final bundle = towerBundleOf(card.id);
      final bag = run.potions + bundle.potions;
      final drunk = max(0, bag - towerBagCapOf(run));
      // Rules 10's Overflow (tower_rare_cards.dart): double, and a coin each.
      hero.currentHealth = min(
          hero.maxHealth, hero.currentHealth + towerOverflowHealOf(run, drunk));
      final paid = towerOverflowCoinsOf(run, drunk);
      next = next.copyWith(
          potions: bag - drunk, antidotes: run.antidotes + bundle.antidotes);
      if (paid > 0) {
        next = next.copyWith(
            coins: next.coins + paid, coinsEarned: next.coinsEarned + paid);
      }
    case TowerRewardKind.purse:
      next = next.copyWith(
          coins: run.coins + card.amount,
          coinsEarned: run.coinsEarned + card.amount);
      // Rules 7's Purse pouch: the large purse's catch, health lost.
      if (card.id == towerPurseCatchId) {
        hero.currentHealth = max(
            1,
            hero.currentHealth -
                (hero.maxHealth * towerPurseCatchShare).round());
      }
    default:
      break;
  }
  return next;
}

/// The stats the stat card [index] of [run]'s offer lets the player choose
/// between: null, every stat (the Level Up's own stat pick); a clan's card,
/// towerClanStatChoices (the card's own stat alone before v2.10.450).
List<String>? towerStatChoicesOf(TowerRun run, TowerData data, int index) {
  if (index < 0 || index >= run.offer.length) return null;
  final card = run.offer[index];
  if (card.kind != TowerRewardKind.statPick || card.clan.isEmpty) return null;
  return towerClanStatChoices(card.clan, card.id, run.professionId,
      towerHeroOf(run, data).preferredStat,
      pace: run.clanOathPace);
}

/// [run] after its table on rules 2 (towerPick): card [index] taken, or
/// none (null). The loot table's card goes to the hero (towerTakeLoot; all
/// refused, a mark), then the Level Ups. A Level Up's card is given with
/// its nudge (towerNudgeOn); an oath in front is sworn in its place (the
/// level's card gone); refused, the level is spent. The oath alone sworn,
/// or refused for a mark. Then the next table ([towerDealTable]); with none
/// left, on to the next floor, its event and store as on rules 1.
///
/// Rules 4 (tower_rules4.dart): the gamble card resolves its outcome
/// (towerTakeLootGamble, towerTakeLevelUpGamble; TowerRun.lastGamble says
/// what it was); the stat-pick card raises [stat] (one of
/// towerStatPickStats; none given, the hero's damage stat; another,
/// refused: [run] as it is), saved as TowerReward(statPick, id: stat).
TowerRun towerPickRules2(TowerRun run, TowerData data, int? index,
    {SimCharacter? hero, String? stat}) {
  final built = hero ?? towerHeroOf(run, data);
  var card = index != null && index >= 0 && index < run.offer.length
      ? run.offer[index]
      : null;
  if (card != null &&
      card.kind == TowerRewardKind.statPick &&
      card.clan.isEmpty) {
    final chosen = stat ?? towerBotStatChoice(built);
    if (!towerStatPickStats.contains(chosen)) return run;
    card = TowerReward(TowerRewardKind.statPick, id: chosen);
  } else if (card != null &&
      card.kind == TowerRewardKind.statPick &&
      run.clanOathPace) {
    // A clan's stat card (v2.10.450): the chosen stat among the clan's
    // own (towerClanStatChoices), the bot's its damage stat when offered;
    // anything else, the card's stat.
    final choices = towerClanStatChoices(
        card.clan, card.id, run.professionId, built.preferredStat,
        pace: true);
    final want = stat ?? towerBotStatChoice(built);
    final chosen = choices.contains(want) ? want : card.id;
    card = TowerReward(TowerRewardKind.statPick, id: chosen, clan: card.clan);
  }
  // A Gamble pouch of face-down cards (rules 7): each card's own outcome.
  // Rules 10's Hexborn: a Wound or a Spill is a Hex (towerHexbornOutcome).
  final gamble = card != null && card.kind == TowerRewardKind.gamble
      ? towerHexbornOutcome(
          run,
          (run.gambleOutcomes.length == run.offer.length
                  ? run.gambleOutcomes[index!]
                  : run.gambleOutcome) ??
              TowerGambleOutcome.dud)
      : null;
  var next = run;
  TowerTableKind? from;
  var oathShown = false;
  void refuse() {
    if (run.offer.isNotEmpty) {
      next = next.copyWith(
          refused: {...run.refused, run.floor},
          coins: next.coins + towerRefusalCoinsOf(run),
          coinsEarned: next.coinsEarned + towerRefusalCoinsOf(run));
    }
  }

  switch (run.table) {
    case TowerTableKind.loot:
      if (card == null) {
        refuse();
      } else if (gamble != null) {
        next = towerTakeLootGamble(run, gamble, built, data);
      } else {
        next = towerTakeLoot(run, card, built, data);
      }
      from = TowerTableKind.levelUp;
    case TowerTableKind.levelUp:
      final level = [...?run.levelUps[run.floor]];
      if (card != null && card.kind == TowerRewardKind.clanOath) {
        towerApplyReward(built, card, data, bag: run.dieChoice != null);
        level.add(null);
        next = run.copyWith(taken: {...run.taken, run.floor: card});
      } else if (gamble != null) {
        next = towerTakeLevelUpGamble(run, gamble, built, data, level);
      } else {
        level.add(card);
        if (card != null) {
          towerApplyReward(built, card, data, bag: run.dieChoice != null);
          towerNudgeOn(built, card, data, rules: run.rules);
        } else if (run.pouches) {
          // Not now on a pouch's cards (rules 7): a mark, as the loot's.
          refuse();
        }
      }
      next = next.copyWith(levelUps: {...run.levelUps, run.floor: level});
      from = TowerTableKind.levelUp;
      oathShown = true;
    case TowerTableKind.oath:
      if (card == null) {
        refuse();
      } else {
        towerApplyReward(built, card, data, bag: run.dieChoice != null);
        next = run.copyWith(taken: {...run.taken, run.floor: card});
      }
      // Its own step (rules 3): the floor's Level Ups come after it.
      if (towerOathOwnStepOf(run.rules)) {
        from = TowerTableKind.oath;
        oathShown = true;
      }
    case null:
      break;
  }
  next = next.copyWith(health: built.currentHealth.clamp(1, built.maxHealth));
  // The pouch closes with its table (rules 7).
  if (run.pouches) {
    next = next.copyWith(clearPouch: true, gambleOutcomes: const []);
  }
  if (towerRoundTwoOf(run.rules)) {
    // The table closes: its gamble's outcome goes, the reveal stays.
    next = next.copyWith(
        clearGamble: true, lastGamble: gamble, clearLastGamble: gamble == null);
  }
  // The gear choice (tower_gear_choice.dart): the loot card's gear waits for
  // the player (towerEquip, towerDiscard), the table left as it was, before
  // the floor's next table is dealt.
  if (run.table == TowerTableKind.loot && towerGearChoiceOn) {
    final got = next.loot[run.floor];
    if (card != null && got != null && got.kind == TowerRewardKind.gear) {
      return towerAskGear(
          next, data, TowerPendingGear(floor: run.floor, itemId: got.id));
    }
    // A Twin whose first card is no gear: its second asks at once (#1822).
    if (card != null) {
      if (towerTwinGearWaiting(next) case final twin?) {
        return towerAskGear(next, data, twin);
      }
    }
  }
  return towerAfterTable(run, next, data, built, from, oathShown: oathShown);
}

/// [next] ([chose] after its table's card, [hero] its hero now) with the
/// floor's next table dealt ([towerDealTable] from [from]), or, with none
/// left, on to the next floor, its event and store as on rules 1.
/// towerPickRules2's end, and the gear choice's (towerEquip, towerDiscard).
TowerRun towerAfterTable(TowerRun chose, TowerRun next, TowerData data,
    SimCharacter hero, TowerTableKind? from,
    {bool oathShown = false}) {
  if (from != null) {
    final dealt = towerDealTable(next, data, hero, from, oathShown: oathShown);
    if (dealt.hasTable) return dealt;
    next = dealt;
  }
  return towerOpenStore(
      chose,
      towerAfterEvent(
          chose,
          next.copyWith(
            status: TowerStatus.climbing,
            floor: chose.floor + 1,
            offer: const [],
            clearTable: true,
            clearShortcut: true,
            clearParley: true,
          ),
          data),
      data: data);
}
