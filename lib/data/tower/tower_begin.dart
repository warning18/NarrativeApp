// The one place a new run begins, for the app (TowerNotifier's start) and the
// simulator (playTowerRun) alike, so that the two never drift apart again.
// Until v2.10.54x the app built a descent from towerStart and its map, never
// through descentStart, so none of the Descent's rules since v2.10.452 (the
// gate, the Empty Face, the retune, the foretold sky, the update, the rank
// floor, the stun rule, the Treasure) reached a player, while the simulator
// played them all.

import 'tower_descent.dart' show descentStart;
import 'tower_discovery.dart' show towerOathsLateFor;
import 'tower_first_legate.dart';
import 'tower_floor9_stall.dart';
import 'tower_grudges.dart' show towerWithPast;
import 'tower_hero.dart' show TowerData;
import 'tower_progress.dart';
import 'tower_run.dart';
import 'tower_tables.dart';
import 'tower_upper_slope.dart';

/// A new climb, or a new descent when [descent], as [progress]'s player
/// begins it: the hero, unlocks, perks and Heat ([towerStart], or
/// [descentStart] with every Descent rule of [rules]), then every start
/// switch the climb keeps (the first Legate, floor 21's slope, the oath's
/// pace, the December fixes, floor 9's merchant), then the record's past
/// ([towerWithPast]: the rivals' reasons and the encounter memory).
///
/// [masteryPoints] and [favour], when given, set the mastery die and the
/// clan ranks as the run begins (the simulator's); the app sets them after,
/// from its own switches.
TowerRun towerBeginRun({
  required int seed,
  required String raceId,
  required String professionId,
  required TowerProgress progress,
  required TowerData data,
  bool descent = false,
  String clanId = '',
  Iterable<String> clanPool = towerStartClanPool,
  int heat = 0,
  Iterable<String>? perks,
  String friend = '',
  int rules = towerRulesLive,
  int events = towerEventsLive,
  int masteryPoints = 0,
  Map<String, int> favour = const {},
  bool conditionsOpen = true,
}) {
  var run = descent
      ? descentStart(
          seed: seed,
          raceId: raceId,
          professionId: professionId,
          clanId: clanId,
          clanPool: clanPool,
          startUnlocks: progress.startUnlocks,
          unlocksOwned: progress.unlocksOwned,
          heat: heat,
          perks: perks ?? progress.wornPerks,
          friend: friend,
          rules: rules,
          masteryPoints: masteryPoints,
          favour: favour,
          data: data,
        )
      : towerStart(
          seed: seed,
          raceId: raceId,
          professionId: professionId,
          clanId: clanId,
          clanPool: clanPool,
          startUnlocks: progress.startUnlocks,
          unlocksOwned: progress.unlocksOwned,
          // The discovery (tower_discovery.dart): a new player's oaths wait
          // for floor 10's boss.
          oathsLate: towerOathsLateFor(progress),
          events: events,
          heat: heat,
          perks: perks ?? progress.wornPerks,
          friend: friend,
          rules: rules,
          masteryPoints: masteryPoints,
          favour: favour,
          data: data,
        );
  run = run.copyWith(
    // The first Legate (tower_first_legate.dart): softer until a climb has
    // gone past floor 10.
    firstLegate: !descent && towerFirstLegateFor(progress),
    // Floor 21 as a slope (tower_upper_slope.dart).
    upperSlope: towerUpperSlopeOn,
    // The oath's own pace and the fourth clans (v2.10.447).
    clanOathPace: towerClanOathPaceOn,
    // The December review's rule fixes.
    decFixes: towerDecFixesOn,
    wardRanks: towerWardRanksOn,
    // The merchant of floor 9 (tower_floor9_stall.dart).
    floor9Stall: !descent && towerFloor9StallOn,
    // The story's feature ladder, read once as a descent begins: with the
    // conditions shut, its map tells none and its fights play none.
    descentConditionsShut: descent && !conditionsOpen,
  );
  // Rivals with a reason (tower_grudges.dart): the record's past copied in.
  return towerWithPast(run, progress);
}
