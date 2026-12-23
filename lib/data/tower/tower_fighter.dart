// The clan fighter (v2.10.453, the user's go on the favour study): once a
// climb swears its oath, one of the clan's fighters joins it for the floors
// after the oath: [towerFighterFloors], or [towerFighterRankFloors] when
// the climb began at clan rank [towerFighterRank] or more with that clan
// (TowerRun.clanRanks). It fights beside the hero: its own die rolled at
// the same moment as the hero's, its face played (no reroll, no keep), the
// foes may aim at it. Fallen, it is out for the rest of that fight and back
// at full health on the next floor (a fall costs no floor). A new climb's
// rule (TowerRun.clanFighter); the Green Descent's too (its floors are its
// depths). Pure, as the rest of lib/data/tower/.

import '../sim_companions.dart' show SimAlly, simCompanionAlly;
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';
import 'tower_tables.dart' show TowerRewardKind;

/// Whether a climb begun now has the clan fighter: on.
const bool towerClanFighterOn = true;

/// The floors the fighter stays after the oath, and at clan rank
/// [towerFighterRank] or more (favour 60, about six climbs sworn to it).
const int towerFighterFloors = 2;
const int towerFighterRankFloors = 3;
const int towerFighterRank = 3;

/// The floor [run] took its oath on (its first clan oath), or null.
int? towerOathFloorOf(TowerRun run) {
  final floors = [
    for (final MapEntry(:key, :value) in run.taken.entries)
      if (value.kind == TowerRewardKind.clanOath) key,
  ]..sort();
  return floors.isEmpty ? null : floors.first;
}

/// How many floors [run]'s fighter stays: [towerFighterRankFloors] at the
/// sworn clan's rank [towerFighterRank] (as the climb began), else
/// [towerFighterFloors].
int towerFighterStayOf(TowerRun run) =>
    (run.clanRanks[run.mainClanId] ?? 0) >= towerFighterRank
        ? towerFighterRankFloors
        : towerFighterFloors;

/// Whether [run]'s fighter fights on [floor]: the floors after its oath,
/// for [towerFighterStayOf] floors.
bool towerFighterAt(TowerRun run, int floor) {
  if (!run.clanFighter) return false;
  final oath = towerOathFloorOf(run);
  return oath != null &&
      floor > oath &&
      floor <= oath + towerFighterStayOf(run);
}

/// The floors [run]'s fighter has left, this one included (0 when none).
int towerFighterFloorsLeftOf(TowerRun run) {
  final oath = towerOathFloorOf(run);
  if (!run.clanFighter || oath == null) return 0;
  final last = oath + towerFighterStayOf(run);
  return run.floor > oath && run.floor <= last ? last - run.floor + 1 : 0;
}

/// The companion who fights for [run]'s clan: drawn by the climb's seed
/// among companions.json's (the guide Vica left out), as the favour study
/// measured it. A clan's own fighter waits for Narrative's choice.
String? towerFighterCompanionOf(TowerRun run, TowerData data) {
  final ids = [
    for (final id in data.companions.keys)
      if (id != 'vica' && data.companions[id] is Map) id,
  ]..sort();
  return ids.isEmpty ? null : ids[run.seed % ids.length];
}

/// What the screen shows of [run]'s fighter on its floor: the companion,
/// the clan it fights for, the floors left (this one included), its
/// health at the fight's start (full) and its die; null when none fights.
typedef TowerFighter = ({
  String companionId,
  String clanId,
  int floorsLeft,
  int maxHealth,
  String dieId,
});

/// [run]'s fighter on its current floor (towerFighterAt), or null.
TowerFighter? towerFighterOf(TowerRun run, TowerData data, {int? level}) {
  if (!towerFighterAt(run, run.floor)) return null;
  final ally = towerFighterAllyOf(run, data, level: level);
  final id = towerFighterCompanionOf(run, data);
  if (ally == null || id == null) return null;
  final record = data.companions[id] as Map;
  return (
    companionId: id,
    clanId: run.mainClanId,
    floorsLeft: towerFighterFloorsLeftOf(run),
    maxHealth: ally.maxHealth,
    dieId: record['signatureDiceId']?.toString() ?? '',
  );
}

/// [run]'s fighter as the fight plays it (full health, the hero's [level]),
/// or null on a floor without one.
SimAlly? towerFighterAllyOf(TowerRun run, TowerData data, {int? level}) {
  if (!towerFighterAt(run, run.floor)) return null;
  final id = towerFighterCompanionOf(run, data);
  if (id == null) return null;
  return simCompanionAlly(id, data.companions[id] as Map<String, dynamic>,
      level: level ?? 1,
      races: data.races,
      professions: data.professions,
      gameConfig: data.gameConfig,
      dice: data.dice,
      skills: data.skills);
}
