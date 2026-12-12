// QA: the saved runs the Tower's layer guards open the real app on
// (test/qa_tower_weather_layer_test.dart, qa_tower_season_layer_test.dart):
// a plain landing, a floor just won (its pouches and cards), a door fork, the
// store behind the merchant's door, a setback's card. Built with the engine,
// never by hand.
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'tower_data.dart';

final TowerData guardData = towerDataFromAssets();

TowerRun guardClimb(int seed,
        {int events = towerEventsLive, int rules = towerRulesLive}) =>
    towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        events: events,
        rules: rules,
        data: guardData);

/// [base] having just won [floor], its hand still to be picked.
TowerRun guardWon(TowerRun base, int floor) {
  final at = base.copyWith(floor: floor);
  final run = at.copyWith(health: towerHeroOf(at, guardData).maxHealth);
  return towerAfterFight(run, guardData, won: true, healthLeft: run.health);
}

/// A plain landing (one Fight button) whose own sky is fog: found with the
/// engine, no override.
TowerRun guardFogLanding() {
  for (var seed = 1; seed < 400; seed++) {
    final sky = towerSkyFor(seed, 2);
    if (sky.kind == WeatherKind.fog && !sky.storm) {
      return guardClimb(seed, events: 0).copyWith(floor: 2);
    }
  }
  throw StateError('no seed deals fog on floor 2');
}

/// The landing of fork [k] with [doors] dealt.
TowerRun guardFork(int k, List<String> doors,
        {List<String> taken = const []}) =>
    towerDealDoors(
        guardClimb(5).copyWith(
            floor: towerForkFloors[k] + 1,
            crest: towerForkFloors[k],
            doors: taken,
            doorOffer: doors,
            health: 15,
            coins: 60),
        data: guardData);

/// A floor won and its choices made as the engine plays them (the first
/// pouch opened, its first card taken, the gear put on), or null when the
/// floor asks for more than that.
TowerRun? _played(TowerRun run) {
  for (var i = 0; i < 8; i++) {
    if (run.status != TowerStatus.choosing || run.checkPending) return run;
    if (run.pendingGear != null) {
      run = towerEquip(run, guardData);
    } else if (run.atPouchStep) {
      run = towerOpenPouch(run, guardData, 0);
    } else if (run.offer.isEmpty) {
      return null;
    } else {
      run = towerPick(run, guardData, 0);
    }
  }
  return null;
}

/// The first landing where a setback's test waits, its card on the floor.
/// The floors go up to 29: on rules 17 only every third floor deals a loot
/// table, and the early ones with a test have none to pick from.
TowerRun? guardTestLanding() {
  for (var seed = 1; seed < 150; seed++) {
    for (var floor = 1; floor < 30; floor++) {
      final run = _played(guardWon(guardClimb(seed), floor));
      if (run != null && run.checkPending) return run;
    }
  }
  return null;
}

/// [run] at Heat [heat] (copyWith has no heat).
TowerRun guardWithHeat(TowerRun run, int heat) =>
    TowerRun.fromJson({...run.toJson(), 'heat': heat});

/// A floor won, its first pouch opened, and the first card of the hand a
/// piece of gear of the highest rarity the tables hold (Relic, else Rare): a
/// rare card, which the season's fall is let over.
TowerRun guardRareHand() {
  var run = guardWon(guardClimb(3), 4);
  if (run.atPouchStep) run = towerOpenPouch(run, guardData, 0);
  String? pick;
  for (final rarity in const ['relic', 'rare']) {
    for (final e in guardData.items.entries) {
      final row = e.value as Map;
      if (row['equipSlot'] != null &&
          '${row['rarity']}'.toLowerCase() == rarity) {
        pick ??= e.key;
      }
    }
  }
  if (pick == null) throw StateError('no rare piece of gear in the tables');
  return run.copyWith(offer: [
    TowerReward(TowerRewardKind.gear, id: pick),
    ...run.offer.skip(1),
  ]);
}
