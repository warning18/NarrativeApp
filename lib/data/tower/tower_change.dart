// What a move changed in a Tower climb (the flow note's F1 and F2,
// docs/proposals/tower-transitions-flow.md): the floor, the health, the
// coins, the XP, the cards gained, the event's result and the door taken,
// worked out by comparing the run before a move with the run after it, so
// the screens can show a change as it happens instead of jumping to it. With
// the hero's health (current and max) and what a Rest door would fill it to.
// Read-only: nothing here changes a run. Pure, as the rest of
// lib/data/tower/.

import 'dart:math' show min;

import 'tower_doors.dart' show towerDoorRestHealOf;
import 'tower_events.dart' show TowerEventResult;
import 'tower_hero.dart';
import 'tower_rewards.dart';
import 'tower_run.dart';
import 'tower_tables.dart' show TowerRewardKind;

/// A fight's effect on the hero's health: [damage] taken in the fight, and
/// [recovery], the health the floor won gave back after it (the floor's
/// recovery, a level's max health). Set by the floor screen's fight.
class TowerFightHealth {
  const TowerFightHealth({required this.damage, required this.recovery});

  final int damage;
  final int recovery;
}

/// One move's change of a climb ([towerChangeOf]).
class TowerChange {
  const TowerChange({
    required this.floorFrom,
    required this.floorTo,
    required this.healthFrom,
    required this.healthTo,
    required this.coinsFrom,
    required this.coinsTo,
    required this.xpFrom,
    required this.xpTo,
    this.gained = const [],
    this.event,
    this.door,
    this.fight,
  });

  final int floorFrom;
  final int floorTo;
  final int healthFrom;
  final int healthTo;
  final int coinsFrom;
  final int coinsTo;

  /// The Tower XP of the whole climb, before and after.
  final int xpFrom;
  final int xpTo;

  /// The cards the move gained (taken on a table, a loot card, a stall's
  /// boon), in the order the run holds them.
  final List<TowerReward> gained;

  /// The event's result the move made (a check rolled, a parley, a rival's
  /// time); null when none.
  final TowerEventResult? event;

  /// The door taken by the move (an id of towerDoorIds); null when none.
  final String? door;

  /// The fight's damage and the recovery after it, when the move was a
  /// floor's fight; null otherwise.
  final TowerFightHealth? fight;

  int get healthDelta => healthTo - healthFrom;
  int get coinsDelta => coinsTo - coinsFrom;
  int get xpDelta => xpTo - xpFrom;
  bool get floorChanged => floorTo != floorFrom;

  /// Whether nothing a screen shows moved.
  bool get isEmpty =>
      !floorChanged &&
      healthDelta == 0 &&
      coinsDelta == 0 &&
      xpDelta == 0 &&
      gained.isEmpty &&
      event == null &&
      door == null &&
      fight == null;
}

int _xpOf(TowerRun run) => run.xp.values.fold(0, (sum, xp) => sum + xp);

/// The cards [after] holds that [before] does not, floor by floor (taken,
/// loot, level-ups, stall boons).
List<TowerReward> _gained(TowerRun before, TowerRun after) {
  List<TowerReward> all(TowerRun run) => [
        for (final floor in run.taken.keys.toList()..sort()) run.taken[floor]!,
        for (final floor in run.loot.keys.toList()..sort()) run.loot[floor]!,
        for (final floor in run.levelUps.keys.toList()..sort())
          for (final card in run.levelUps[floor]!)
            if (card != null) card,
        for (final id in run.goblinCards)
          TowerReward(TowerRewardKind.goblin, id: id),
        for (final floor in run.stallBoons.keys.toList()..sort())
          run.stallBoons[floor]!,
        for (final floor in run.stallExtra.keys.toList()..sort())
          for (final card in run.stallExtra[floor]!)
            // A sealed piece answered (worn, set aside) is no new card.
            card.kind == TowerRewardKind.gear && card.amount != 0
                ? TowerReward(card.kind, id: card.id, clan: card.clan)
                : card,
      ];
  final left = all(before);
  final gained = <TowerReward>[];
  for (final card in all(after)) {
    // Each card of before is matched once: a second copy gained shows.
    if (!left.remove(card)) gained.add(card);
  }
  return gained;
}

/// What the move from [before] to [after] changed; null when there was no
/// run before (a new climb) or nothing a screen shows moved. [fight], the
/// fight's health when the move was a floor's fight.
TowerChange? towerChangeOf(TowerRun? before, TowerRun after,
    {TowerFightHealth? fight}) {
  if (before == null) return null;
  final door =
      after.doors.length > before.doors.length ? after.doors.last : null;
  final event = after.lastEvent != null && after.lastEvent != before.lastEvent
      ? after.lastEvent
      : null;
  final change = TowerChange(
    floorFrom: before.floor,
    floorTo: after.floor,
    healthFrom: before.health,
    healthTo: after.health,
    coinsFrom: before.coins,
    coinsTo: after.coins,
    xpFrom: _xpOf(before),
    xpTo: _xpOf(after),
    gained: _gained(before, after),
    event: event,
    door: door,
    fight: fight,
  );
  return change.isEmpty ? null : change;
}

/// [run]'s hero's health now and at most (towerHeroOf's max health).
({int current, int max}) towerHealthOf(TowerRun run, TowerData data) {
  final max = towerHeroOf(run, data).maxHealth;
  return (current: min(run.health, max), max: max);
}

/// The health a Rest door on [run]'s fork would bring the hero to
/// (towerTakeDoor's rest: [towerDoorRestHealOf], up to the max).
int towerRestFillOf(TowerRun run, TowerData data) {
  final hero = towerHeroOf(run, data);
  return min(hero.maxHealth, run.health + towerDoorRestHealOf(hero, run.heat));
}
