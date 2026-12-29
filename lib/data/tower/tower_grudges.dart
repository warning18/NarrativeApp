// Rivals with a reason (rules 22, the user's call of 12 December 2026: "a
// 10% chance of a rival attacking you if you beat the same monster
// multiple times, or antagonise a clan during the run or your previous
// run"). The rival's draw stays (towerRivalShare of the floors where a
// skip fits), but from rules 22 it holds only:
// - from floor [towerRivalFirstFloor] (never on floors 1 to 3), and
// - while a reason holds (towerRivalReasonOf):
//   - a clan's grudge: a clan the climb has antagonised, or the last climb
//     ended antagonised with: its gifts' rivals' gifts taken have cost it
//     [towerAntagonisedStanding] standing or more (towerAntagonisedOf);
//   - a hunter's grudge: the same foe (its enemy id) slain
//     [towerHunterKills] times or more over every climb, this one included
//     (TowerProgress.kills, copied in as the climb begins, and
//     TowerRun.slain).
// A climb begun on rules 21 keeps its rivals as they were drawn.

import 'tower_clans.dart' show TowerClanTables, towerClanRipple;
import 'tower_progress.dart';
import 'tower_run.dart';
import 'tower_tables.dart' show towerQuietEarlyRules;

/// The first rules whose rivals need a reason.
const int towerGrudgeRules = towerQuietEarlyRules;

/// The first floor a rival may hold from rules [towerGrudgeRules].
const int towerRivalFirstFloor = 4;

/// The standing a clan has lost to the gifts taken from its rivals in a
/// climb at which it is antagonised.
const int towerAntagonisedStanding = 2;

/// The times the same foe is slain, over every climb, at which its kin
/// come as a rival: about two climbs' worth of a foe met often, so a first
/// climb seldom meets one and a seasoned player meets today's rate.
const int towerHunterKills = 10;

/// Why a rival comes (towerRivalReasonOf).
enum TowerRivalReasonKind {
  /// A clan antagonised this climb or the last ([TowerRivalReason.id]: the
  /// clan).
  clan,

  /// The same foe slain [towerHunterKills] times or more ([id]: its enemy
  /// id).
  hunter,
}

/// A rival's reason: its kind and the clan or foe it names (the card's
/// line, Narrative's words: `tower_rival_reason_clan` with `{clan}`,
/// `tower_rival_reason_hunter` with `{enemy}`).
class TowerRivalReason {
  const TowerRivalReason(this.kind, this.id);
  final TowerRivalReasonKind kind;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is TowerRivalReason && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}

/// The clans [run]'s cards have antagonised: each gift's clan's rivals
/// lose standing (towerClanRipple), counted without the floor at 0, and a
/// clan that has lost [towerAntagonisedStanding] or more is antagonised.
Set<String> towerAntagonisedOf(TowerRun run, TowerClanTables tables) {
  final lost = <String, int>{};
  for (final card in towerStandingCardsOf(run)) {
    if (card.clan.isEmpty) continue;
    for (final MapEntry(:key, :value) in towerClanRipple(
      card.clan,
      tables,
      heat: run.heat,
    ).entries) {
      if (value < 0) lost[key] = (lost[key] ?? 0) - value;
    }
  }
  return {
    for (final MapEntry(:key, :value) in lost.entries)
      if (key.isNotEmpty && value >= towerAntagonisedStanding) key,
  };
}

/// [run] with its antagonised clans brought up to date (as its cards are
/// taken, towerOpenStore).
TowerRun towerNoteAntagonised(TowerRun run, TowerClanTables tables) {
  final now = towerAntagonisedOf(run, tables);
  return now.length == run.antagonised.length &&
          now.containsAll(run.antagonised)
      ? run
      : run.copyWith(antagonised: now);
}

/// [run] with the foes [enemyIds] of a fight won added to its slain.
TowerRun towerNoteSlain(TowerRun run, Iterable<String> enemyIds) {
  if (enemyIds.isEmpty) return run;
  final slain = {...run.slain};
  for (final id in enemyIds) {
    if (id.isEmpty) continue;
    slain[id] = (slain[id] ?? 0) + 1;
  }
  return run.copyWith(slain: slain);
}

/// [run] as it begins, with [progress]'s past copied in: the foes slain in
/// every climb before and the clans the last one antagonised.
TowerRun towerWithPast(TowerRun run, TowerProgress progress) {
  // Rules 36's encounter memory (tower_memory.dart): the record's weights
  // frozen as the run begins, a run of the memory's only.
  final memory = run.memoryRule
      ? progress.memoryWeightsFor(descent: run.isDescent)
      : const <String, double>{};
  final withMemory = memory.isEmpty ? run : run.copyWith(memory: memory);
  return progress.kills.isEmpty && progress.lastAntagonised.isEmpty
      ? withMemory
      : withMemory.copyWith(
          pastKills: progress.kills,
          pastAntagonised: progress.lastAntagonised,
        );
}

/// The reason a rival may come on [run]'s floor, or null when none holds:
/// a clan's grudge first (this climb's antagonised clans, then the last
/// climb's, in name order), then the foe slain the most once it reaches
/// [towerHunterKills] (ties in name order).
TowerRivalReason? towerRivalReasonOf(TowerRun run) {
  final clans = [
    ...(run.antagonised.toList()..sort()),
    ...(run.pastAntagonised.difference(run.antagonised).toList()..sort()),
  ];
  if (clans.isNotEmpty) {
    return TowerRivalReason(TowerRivalReasonKind.clan, clans.first);
  }
  String? best;
  var most = 0;
  final ids = {...run.pastKills.keys, ...run.slain.keys}.toList()..sort();
  for (final id in ids) {
    final n = (run.pastKills[id] ?? 0) + (run.slain[id] ?? 0);
    if (n > most) {
      most = n;
      best = id;
    }
  }
  return best != null && most >= towerHunterKills
      ? TowerRivalReason(TowerRivalReasonKind.hunter, best)
      : null;
}

/// Whether a rival drawn on [run]'s floor may hold: always before rules
/// [towerGrudgeRules]; from them, from floor [towerRivalFirstFloor] and
/// with a reason (towerRivalReasonOf).
bool towerRivalHolds(TowerRun run) =>
    run.rules < towerGrudgeRules ||
    (run.floor >= towerRivalFirstFloor && towerRivalReasonOf(run) != null);
