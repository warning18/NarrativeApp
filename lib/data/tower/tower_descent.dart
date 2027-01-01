// The Green Descent's run (Descent PR 2, docs/proposals/descent-rules.md
// §2–§3): a TowerRun in TowerMode.descent, its way down the map
// (descent_map.dart) saved as the path it took. Behind [descentOn], on
// since v2.10.256 (after the first win); a Tower climb plays and saves as
// before.
//
// A descent is the Tower's run with a map in place of the stairs:
// - its floor is its depth (1 to descentDepths): what the Tower keys by
//   floor (the cards taken, the levels, the spoils) it keys by depth;
// - after a node is won and its table taken, the run stands on the next
//   depth with no node chosen yet ([descentNeedsRoute]): the player picks
//   one of the ways down ([descentWaysOf], [descentStep]);
// - the floor events and the doors stay the Tower's: a descent has its
//   own nodes instead (events 0, so no door either);
// - the last depth won wins the run ([towerTopOf]).
//
// A node's strength is a stand-in's: the Tower's floor of about the same
// place in its first 20 floors ([descentStandInFloor]), drawn for the
// node's lane so two nodes of a depth differ, an elite node as the Tower's
// Elite door (towerShortcutFloor). Its foes are the Descent's own
// ([descentFoesOf], Descent PR 3); the curve is tuned in PR 6.
// Event, rest, shop and treasure nodes fight too until PR 5 gives them
// their own screens.

import 'dart:math' show min;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/fight_numbers.dart' show eliteChance;
import '../../combat/fight_opening.dart' show rollFightElite;
import 'descent_map.dart';
import '../../combat/battlefield_condition.dart';
import 'descent_stops.dart'
    show descentGiftsOn, descentStopKindOf, descentStoreWaiting;
import 'tower_events.dart' show towerShortcutFloor;
import 'tower_floors.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';
import 'tower_tables.dart';

/// Whether the Green Descent can be started: on since v2.10.256 (the
/// user's go), behind the discovery's first win
/// (tower_discovery.dart, TowerFeature.descent).
const bool descentLive = true;

/// Tests, and the player's "try the Green Descent" setting (Settings, the
/// Tower's rows): on until the flip, null to follow [descentLive].
bool? descentOverride;

/// Whether the Green Descent is on.
bool get descentOn => descentOverride ?? descentLive;

/// The last floor of [run]: the Tower's top, or a descent's last depth.
int towerTopOf(TowerRun run) => run.isDescent ? descentDepths : towerTop;

/// [run]'s map (a descent), rebuilt from its seed and map rules.
DescentMap descentMapOfRun(TowerRun run) =>
    descentMapOf(run.seed, rules: run.descentRules);

/// The newest rules a descent plays: 16. Rules 17 (towerLootEveryRules: the
/// loot every 3 floors, the foes retuned for it) is the climb's; the
/// Descent's curve (Descent PR 6) was tuned on 16 and keeps its nodes'
/// loot.
const int towerDescentRules = towerLootEveryRules - 1;

/// Whether a descent begun now plays the gate ([TowerRun.descentGate],
/// v2.10.452): on.
const bool descentGateOn = true;

/// Tests only: false starts a descent as before rules 28's dice.
@visibleForTesting
bool? descentEmptyFaceOverride;

/// Tests only: in place of the rules asked, whether a descent begun now
/// meets rules 30's Descent scales (TowerRun.descentRetune).
@visibleForTesting
bool? descentRetuneOverride;

/// Tests only: in place of the rules asked, whether a descent begun now
/// plays rules 31's foretold sky (TowerRun.descentForetold).
@visibleForTesting
bool? descentForetoldOverride;

/// Tests only: in place of the rules asked, whether a descent begun now
/// plays rules 32's update (TowerRun.descentUpdate).
@visibleForTesting
bool? descentUpdateOverride;

/// Tests only: in place of [descentGateOn] (a descent begun before it).
@visibleForTesting
bool? descentGateOverride;

/// A gated descent's counterweight (v2.10.452, the user's yes to option A
/// + 10%): its foes strike this much harder from its stand-in floor 11
/// (depth 13 of 24), as rule 21's step does on a climb. A descent begun
/// before plays without it.
const double descentLateFoeDamage = 1.10;

/// The simulator only: in place of [descentLateFoeDamage].
@visibleForTesting
double? descentLateFoeDamageOverride;

/// The simulator only: a descent begun as the app began one until now
/// (towerStart and its map, none of descentStart's flags).
@visibleForTesting
bool descentStartAsApp = false;

/// A new descent: the Tower's start ([towerStart], so the same hero,
/// unlocks, perks, Heat and trials), its map's way in as the first node.
/// No floor events and so no doors: the map's nodes take their place.
TowerRun descentStart({
  required int seed,
  required String raceId,
  required String professionId,
  String clanId = '',
  Iterable<String> clanPool = towerStartClanPool,
  Iterable<String> startUnlocks = const [],
  int unlocksOwned = 0,
  int heat = 0,
  Iterable<String> perks = const [],
  String friend = '',
  int rules = towerRulesLive,
  int masteryPoints = 0,
  Map<String, int> favour = const {},
  int mapRules = descentRulesLive,
  required TowerData data,
}) {
  // The Descent was tuned on rules 16: rules 17's loot every 3 floors and
  // its retune are the climb's (towerDescentRules).
  final asked = rules;
  rules = min(rules, towerDescentRules);
  final run = towerStart(
    seed: seed,
    raceId: raceId,
    professionId: professionId,
    clanId: clanId,
    clanPool: clanPool,
    startUnlocks: startUnlocks,
    unlocksOwned: unlocksOwned,
    events: 0,
    heat: heat,
    perks: perks,
    friend: friend,
    rules: rules,
    masteryPoints: masteryPoints,
    favour: favour,
    data: data,
  );
  // The measure of the app's start (it never called descentStart): none of
  // the flags below.
  if (descentStartAsApp) {
    return run.copyWith(
      mode: TowerMode.descent,
      path: [descentMapOf(seed, rules: mapRules).entry.id],
      descentRules: mapRules,
    );
  }
  return TowerRun.fromJson({
    ...run.toJson(),
    // The gate (v2.10.452): cores and quiet first depths, new descents.
    if (descentGateOverride ?? descentGateOn) 'descentGate': true,
    // The condition told before the fight (v2.10.541), new descents.
    if (descentConditionToldOverride ?? true) 'descentConditionTold': true,
    // Rules 28's dice: a descent begun now (the Descent keeps rules 16).
    if (descentEmptyFaceOverride ?? true) 'emptyFace': true,
    // Rules 30's Descent scales, for a descent begun on rules 30 or later.
    if (descentRetuneOverride ?? asked >= towerDescentRetuneRules)
      'descentRetune': true,
    // Rules 31's foretold sky, for a descent begun on rules 31 or later.
    if (descentForetoldOverride ?? asked >= towerForetoldSkyRules)
      'descentForetold': true,
    // Rules 32's update, for a descent begun on rules 32 or later.
    if (descentUpdateOverride ?? asked >= towerDescentUpdateRules)
      'descentUpdate': true,
    // Rules 33's rank floor (TowerRun.rankFloor, read off eliteTold, which a
    // descent's map leaves alone: towerEliteToldFloorOf skips a descent).
    if (asked >= towerEliteToldRules) 'eliteTold': true,
    // Rules 34's stun rule, for a descent begun on rules 34 or later.
    if (asked >= towerStunRules) 'stunRule': true,
    // Rules 35's Treasure, for a descent begun on rules 35 or later.
    if (asked >= towerTreasureRules) 'treasureRule': true,
    // Rules 36's encounter memory, for a descent begun on rules 36 or later.
    if (asked >= towerMemoryRules) 'memoryRule': true,
    // Rules 37's quiet start, for a descent begun on rules 37 or later.
    if (descentClearStartOverride ?? asked >= towerClearStartRules)
      'clearStart': true,
    // Rules 38's oaths, for a descent begun on rules 38 or later.
    if (descentOathTermsOverride ?? asked >= towerOathTermsRules)
      'oathTerms': true,
    // Rules 39's peoples' skills, for a descent begun on rules 39 or later.
    if (descentPeopleSkillsOverride ?? asked >= towerPeopleSkillsRules)
      'peopleSkills': true,
    // Rules 40's goblin machine, for a descent begun on rules 40 or later.
    if (asked >= towerGoblinMachineRules) 'goblinMachine': true,
  }).copyWith(
    mode: TowerMode.descent,
    path: [descentMapOf(seed, rules: mapRules).entry.id],
    descentRules: mapRules,
  );
}

/// Whether a high Heat empties [floor] of [run], the one it stands on by
/// default (towerHeatEmptyFloorsOf): never a cache of the Descent, a branch
/// chosen for its table (#1830).
bool towerFloorEmptiedOf(TowerRun run, [int? floor]) {
  final at = floor ?? run.floor;
  return towerHeatEmptyFloorsOf(run.heat).contains(at) &&
      !(run.isDescent &&
          at == run.floor &&
          descentNodeOf(run)?.kind == DescentNodeKind.treasure);
}

/// The node [run] stands on (a descent; null on a Tower climb, or before a
/// way down is chosen).
DescentNode? descentNodeOf(TowerRun run) {
  if (!run.isDescent || run.path.length != run.floor) return null;
  return descentMapOfRun(run).nodes[run.path.last];
}

/// Whether [run] waits for its next node: a descent climbing on a depth
/// whose node is not chosen yet (its table taken, one depth down).
bool descentNeedsRoute(TowerRun run) =>
    run.isDescent &&
    run.status == TowerStatus.climbing &&
    run.path.length < run.floor;

/// The ways down from where [run] stands: the nodes below its last one
/// (none on a Tower climb, or while it stands on its node).
List<DescentNode> descentWaysOf(TowerRun run) => descentNeedsRoute(run)
    ? descentMapOfRun(run).nextOf(run.path.last)
    : const [];

/// [run] taking the way down to [nodeId]: added to its path, the node's
/// fight next. [run] as it is if that way is not one of [descentWaysOf].
///
/// [data]: the hero is read for a gift that needs it (the den's potion with
/// the bag full, drunk at once).
TowerRun descentStep(TowerRun run, String nodeId, {TowerData? data}) {
  if (!descentWaysOf(run).any((n) => n.id == nodeId)) return run;
  // A stop's store waiting by its fire comes first: Leave, then the way down
  // (descentStoreWaiting, v2.10.452).
  if (descentStoreWaiting(run)) return run;
  // What the stops above leave for this depth (descent_stops.dart).
  return descentGiftsOn(run.copyWith(path: [...run.path, nodeId]), run.floor,
      data: data);
}

/// The Tower floor a descent's [depth] fights as, until Descent PR 3: the
/// single depths the Tower's wardens and bosses (the way in its first
/// floor), the others the Tower's ordinary floor of about the same place
/// in the first 20 floors.
int descentStandInFloor(int depth) {
  const singles = {1: 1, 6: 5, 12: 10, 18: 15, 24: 20};
  if (singles[depth] case final floor?) return floor;
  var floor = (depth * 20 / descentDepths).round().clamp(1, 19);
  if (towerBudgetOf(floor).kind != TowerFloorKind.fight) floor--;
  return floor;
}

/// The seed a node's foes are drawn with: the run's own on a single depth,
/// mixed with the lane on the others, so two nodes of a depth differ and a
/// node is the same whichever path reaches it.
int descentNodeSeed(int seed, DescentNode node) =>
    node.single ? seed : (seed ^ ((node.lane + 1) * 0x2545F491)) & 0x7fffffff;

/// The Green Descent's own foes (Narrative's roster,
/// docs/proposals/descent-foes.md; enemies.json's `descentOnly`), drawn on
/// its ordinary nodes, by stretch (descentStretchOf): the early beasts at the
/// top, the plants and the Crows below, the relic-hunters and the old lamps
/// at the bottom.
const List<List<String>> descentFoePools = [
  [
    'descent_howler_pack',
    'descent_leafcutters',
    'descent_jaguar',
    'descent_thorn_liana',
  ],
  [
    'descent_howler_pack',
    'descent_jaguar',
    'descent_thorn_liana',
    'descent_caiman',
    'descent_strangler_fig',
    'descent_crow_expedition',
  ],
  [
    'descent_caiman',
    'descent_strangler_fig',
    'descent_crow_expedition',
    'descent_relic_hunters',
    'descent_lantern_husk',
  ],
  [
    'descent_strangler_fig',
    'descent_caiman',
    'descent_crow_expedition',
    'descent_relic_hunters',
    'descent_lantern_husk',
  ],
];

/// The foes of the single depths: the two gates' wardens (one drawn by the
/// seed), the mid boss and the heart.
const Map<int, List<String>> descentGuardians = {
  6: ['descent_moss_warden', 'descent_stone_sentinel'],
  12: ['descent_bone_keeper'],
  18: ['descent_waking_finger'],
  24: ['descent_gardener'],
};

/// The strength of a descent's fights (Descent PR 6, the curve): on top of
/// the stand-in floor's, by depth, so the guardians and the stretches below
/// them hold the descent near the Tower's (the bot about 20 to 25% wins
/// with every unlock, Heat 0: 22.7% at 1.15, 45.3% at 1, 10.2% at 1.3).
const double descentFoeScale = 1.15;

/// A depth's own factor in place of [descentFoeScale] (none today; the
/// sweep's TOWER_SWEEP_DSCALE tries them).
@visibleForTesting
Map<int, double> descentDepthScale = const {};

/// Rules 32 (#1859): the last guardians harder, the depths after the gate
/// softer, in place of [descentFoeScale] for a descent begun on rules 32
/// (TowerRun.descentUpdate). The guardians of 18 and 24 were rests (0.4 to
/// 4.3% of the descents that met them ended there); now 1 to 12%.
const Map<int, double> descentDepthScale32 = {
  18: 1.30,
  19: 1.08,
  20: 1.12,
  24: 1.35,
};

/// [depth]'s strength factor ([descentDepthScale], else, for a descent on
/// rules 32 ([update]), [descentDepthScale32], else [descentFoeScale]).
double descentScaleOf(int depth, {bool update = false}) =>
    descentDepthScale[depth] ??
    (update ? descentDepthScale32[depth] : null) ??
    descentFoeScale;

/// The foes of [node] in the descent of [seed], drawn the way a Tower floor
/// draws them: on a single depth its guardian; elsewhere one foe of the
/// stretch's pool, or, where the stand-in floor fights a pack
/// ([packSize] above 1), that many of one pack foe. The way in draws from
/// the first stretch's pool. Ids missing from [enemies] are left out (a
/// table without the Descent's foes keeps the stand-in's).
List<String> descentFoesOf(
    int seed, DescentNode node, Map<String, dynamic> enemies,
    {required int packSize}) {
  final random =
      towerRandom(descentNodeSeed(seed, node), node.depth, TowerStream.foes);
  if (descentGuardians[node.depth] case final guardians? when node.depth > 1) {
    final known = [
      for (final id in guardians)
        if (enemies.containsKey(id)) id,
    ];
    return known.isEmpty ? const [] : [known[random.nextInt(known.length)]];
  }
  final pool = [
    for (final id in descentFoePools[descentStretchOf(node.depth)])
      if (enemies.containsKey(id)) id,
  ];
  if (pool.isEmpty) return const [];
  final packs = [
    for (final id in pool)
      if ((enemies[id] as Map?)?['packEligible'] == true) id,
  ];
  if (packSize > 1 && packs.isNotEmpty) {
    final id = packs[random.nextInt(packs.length)];
    return [for (var i = 0; i < packSize; i++) id];
  }
  final singles = [
    for (final id in pool)
      if (!packs.contains(id)) id,
  ];
  final from = singles.isEmpty ? pool : singles;
  return [from[random.nextInt(from.length)]];
}

/// The fight of [run]'s node (towerFloorOf for a descent). Before a way down
/// is chosen, the first way's (a preview; the screens choose first). The
/// stand-in floor sets the strength (its band, curve, affixes and Elite
/// roll); the Descent's own foes ([descentFoesOf]) fight it.
TowerFloor descentFloorOf(TowerRun run, TowerData data) {
  final map = descentMapOfRun(run);
  final node = descentNodeOf(run) ??
      (descentWaysOf(run).firstOrNull ?? map.nodes[run.path.last]!);
  final fought = _descentNodeFloor(run, node, data);
  // The calm first fight (tower_calm_first.dart) plays at the way in.
  return run.calmFirst && node.depth == 1 ? fought.calmed() : fought;
}

/// Whether [node] of [run]'s map is fought as an Elite: an elite node, or
/// a fight node whose lone foe is one (its stand-in floor's Elite, or the
/// fight's own chance settled ahead, #1860). The map shows its skull then, so it never says
/// "Fight" for an Elite. The calm first fight is never one.
bool descentNodeIsElite(TowerRun run, DescentNode node, TowerData data) {
  if (run.calmFirst && node.depth == 1) return false;
  final floor = _descentNodeFloor(run, node, data);
  return floor.elite || floor.elitePack;
}

/// Tests only: in place of a new descent's told conditions (null: told).
@visibleForTesting
bool? descentConditionToldOverride;

/// Tests only: false begins a descent as one begun before rules 37 (no
/// clear first stretch, TowerRun.clearStart); null, by its rules.
@visibleForTesting
bool? descentClearStartOverride;

/// Tests only: false begins a descent as one begun before rules 38 (its
/// old oath, TowerRun.oathTerms); null, by its rules.
@visibleForTesting
bool? descentOathTermsOverride;

/// Tests only: false begins a descent as one begun before rules 39 (no
/// peoples' skills, TowerRun.peopleSkills); null, by its rules.
@visibleForTesting
bool? descentPeopleSkillsOverride;

/// The battlefield condition [node]'s fight on [run]'s map is fought under,
/// told before it (v2.10.541, TowerRun.descentConditionTold; the user's yes):
/// drawn from the node's own seed (descentNodeSeed: two ways at one depth
/// apart) on its own stream, by the odds the fight rolled with until now
/// (rollBattlefieldCondition: a quarter of fights, no Ambush rolled on the
/// quiet first depths, none on the calm first fight). Null for none, a stop
/// (no fight), a descent begun before, or with the conditions not open
/// ([conditionsOpen]: the feature ladder's, as the fight reads it).
BattlefieldCondition? descentNodeConditionOf(
    TowerRun run, DescentNode node, TowerData data,
    {bool conditionsOpen = true}) {
  if (!run.descentConditionTold || !conditionsOpen) return null;
  if (descentStopKindOf(node) != null) return null;
  final fought = _descentNodeFloor(run, node, data);
  return descentConditionFor(
      run, node, run.calmFirst && node.depth == 1 ? fought.calmed() : fought);
}

/// [node]'s told condition for its fight [floor] (descentNodeConditionOf,
/// the fight's towerConditionOf).
BattlefieldCondition? descentConditionFor(
    TowerRun run, DescentNode node, TowerFloor floor) {
  if (!run.descentConditionTold || run.descentConditionsShut || floor.calm) {
    return null;
  }
  if (floor.ambush) return BattlefieldCondition.ambush;
  return rollBattlefieldCondition(
      enemyCount: floor.enemyIds.length,
      random: towerRandom(descentNodeSeed(run.seed, node), node.depth,
          TowerStream.descentCondition),
      ambush: !floor.modifiersFor(run.professionId).noAmbush);
}

/// [floor] of Fight node [node] with its Elite settled here, not as the fight
/// opens (#1860): a lone foe with no forced affix is one on the same chance
/// ([eliteChance]), drawn from the node's own seed, so the map tells it.
TowerFloor _eliteTold(TowerRun run, DescentNode node, TowerFloor floor) {
  final elite = rollFightElite(
    enemies: [
      for (final id in floor.enemyIds) MapEntry(id, const <String, dynamic>{}),
    ],
    forceElite: floor.elite,
    forcedAffixes: floor.affixes.isNotEmpty,
    chance: eliteChance,
    random: towerRandom(
        descentNodeSeed(run.seed, node), node.depth, TowerStream.descentElite),
  );
  return floor.withEliteTold(elite);
}

/// [node]'s fight on [run]'s map, before the calm first fight.
TowerFloor _descentNodeFloor(TowerRun run, DescentNode node, TowerData data) {
  final standIn = towerFloorsFor(
    descentNodeSeed(run.seed, node),
    data.enemies,
    heat: run.heat,
    rules: run.rules,
    armour: run.armourMeter,
  )[descentStandInFloor(node.depth) - 1];
  final foes = descentFoesOf(run.seed, node, data.enemies,
      packSize: standIn.enemyIds.length);
  final floor = foes.isEmpty
      ? standIn
      : TowerFloor(
          floor: standIn.floor,
          kind: standIn.kind,
          chapter: standIn.chapter,
          extra: standIn.extra,
          enemyIds: List.unmodifiable(foes),
          affixes: standIn.affixes,
          elite: standIn.elite && foes.length == 1,
          events: standIn.events,
          heat: standIn.heat,
          rules: standIn.rules,
          foeScale: standIn.foeScale *
              descentScaleOf(node.depth, update: run.descentUpdate) *
              (run.treasureRule && node.depth >= descentTreasureDepth
                  ? descentTreasureFoeScale
                  : 1),
          armour: standIn.armour,
          quietEarly: run.descentGate,
          lateDamage: run.descentGate
              ? descentLateFoeDamageOverride ?? descentLateFoeDamage
              : 1.0,
        );
  if (node.kind == DescentNodeKind.elite) return towerShortcutFloor(floor);
  // Rules 32 (#1860): a Fight node's Elite settled ahead, so the map tells it.
  return node.kind == DescentNodeKind.fight && run.descentUpdate
      ? _eliteTold(run, node, floor)
      : floor;
}
