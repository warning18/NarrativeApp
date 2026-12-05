// The Green Descent's run (Descent PR 2, docs/proposals/descent-rules.md
// §2–§3): a TowerRun in TowerMode.descent, its way down the map
// (descent_map.dart) saved as the path it took. Behind [descentOn], off:
// no screen starts one yet, and a Tower climb plays and saves as before.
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
// Until Descent PR 3 brings the Descent's own foes and budgets, a node
// fights a stand-in: the Tower's floor of about the same strength
// ([descentStandInFloor]), drawn for the node's lane so two nodes of a
// depth differ, an elite node as the Tower's Elite door (towerShortcutFloor).
// Event, rest, shop and treasure nodes fight too until PR 5 gives them
// their own screens.

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'descent_map.dart';
import 'tower_events.dart' show towerShortcutFloor;
import 'tower_floors.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';
import 'tower_tables.dart';

/// Whether the Green Descent can be started (Descent PR 6 switches it on,
/// once the numbers are agreed).
const bool descentLive = false;

@visibleForTesting
bool? descentOverride;

/// Whether the Green Descent is on.
bool get descentOn => descentOverride ?? descentLive;

/// The last floor of [run]: the Tower's top, or a descent's last depth.
int towerTopOf(TowerRun run) => run.isDescent ? descentDepths : towerTop;

/// [run]'s map (a descent), rebuilt from its seed and map rules.
DescentMap descentMapOfRun(TowerRun run) =>
    descentMapOf(run.seed, rules: run.descentRules);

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
  return run.copyWith(
    mode: TowerMode.descent,
    path: [descentMapOf(seed, rules: mapRules).entry.id],
    descentRules: mapRules,
  );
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
TowerRun descentStep(TowerRun run, String nodeId) {
  if (!descentWaysOf(run).any((n) => n.id == nodeId)) return run;
  return run.copyWith(path: [...run.path, nodeId]);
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

/// The fight of [run]'s node (towerFloorOf for a descent). Before a way down
/// is chosen, the first way's (a preview; the screens choose first).
TowerFloor descentFloorOf(TowerRun run, TowerData data) {
  final map = descentMapOfRun(run);
  final node = descentNodeOf(run) ??
      (descentWaysOf(run).firstOrNull ?? map.nodes[run.path.last]!);
  final floor = towerFloorsFor(
    descentNodeSeed(run.seed, node),
    data.enemies,
    heat: run.heat,
    rules: run.rules,
  )[descentStandInFloor(node.depth) - 1];
  final fought =
      node.kind == DescentNodeKind.elite ? towerShortcutFloor(floor) : floor;
  // The calm first fight (tower_calm_first.dart) plays at the way in.
  return run.calmFirst && node.depth == 1 ? fought.calmed() : fought;
}
