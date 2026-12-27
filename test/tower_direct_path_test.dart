// The direct path fire → fight (2.10.522, the user's go): the fight page
// opens waiting on its first roll; until then Back leaves it and nothing is
// spent, nothing begun; the die may be picked again there. Core's half:
// - Back before the first roll (towerLeaveFight): the run as it was, its
//   fight no longer open; once begun, nothing to leave;
// - nothing can be re-rolled by going back: the fight opened again, after a
//   Back or on another die, meets the same foes, Elite, ground, sky, storm
//   and dice seed (towerFightSeedOf reads neither the die nor the pages);
// - the app closed before the first roll opens the same fight again, no
//   restart counted; closed after it, the fight starts again as it began;
// - the die picked again only before the first roll (towerRepickDie);
// - a floor with a real choice keeps it (towerChoiceBeforeFight);
// - every floor effect a stable id, an Elite pack its own words.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun at(int seed, int floor) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        // A die in the bag beside the one in play, to pick again.
        startUnlocks: const ['flame_die'],
        unlocksOwned: towerAllUnlocked.unlocksOwned,
      ).copyWith(floor: floor, fightOpen: true);

  /// Everything the fight of [run]'s floor is set up with, but the die.
  String fightOf(TowerRun run) {
    final floor = towerFloorOf(run, data);
    final weather = towerFightWeatherOf(run, floor);
    return [
      floor.enemyIds.join(','),
      floor.elite,
      floor.elitePack,
      floor.affixes.join(','),
      floor.foeScale,
      towerConditionOf(run, floor),
      weather?.sky.kind,
      weather?.anomaly?.anomaly.id,
      towerFightSeedOf(run),
    ].join(' | ');
  }

  test('Back before the first roll: the run as it was, its fight closed', () {
    final open = at(3, 4);
    final left = towerLeaveFight(open);
    expect(left.fightOpen, isFalse);
    expect(left.fightBegun, isFalse);
    expect(
      {...left.toJson()}..remove('fightOpen'),
      {...open.toJson()}..remove('fightOpen'),
    );
    // Once begun there is nothing to leave.
    final begun = towerBeginFight(open);
    expect(begun.fightBegun, isTrue);
    expect(identical(towerLeaveFight(begun), begun), isTrue);
  });

  test('nothing is re-rolled by going back, or by another die', () {
    var repicked = 0;
    for (var seed = 1; seed <= 40; seed++) {
      for (final floor in [1, 4, 5, 9, 12, 15, 22, 30]) {
        final open = at(seed, floor);
        final first = fightOf(open);
        // Back, then the fire's banner again.
        final again = towerLeaveFight(open).copyWith(fightOpen: true);
        expect(fightOf(again), first, reason: 'seed $seed floor $floor');
        // Another die from the bag, picked on the page.
        final dice = towerDiceOf(open, data);
        for (final die in dice.where((d) => !d.inPlay)) {
          final other = towerRepickDie(open, data, die.id);
          expect(other.dieChoice, die.id);
          expect(
            fightOf(other),
            first,
            reason: 'seed $seed floor $floor die ${die.id}',
          );
          repicked++;
        }
      }
    }
    expect(repicked, greaterThan(0), reason: 'no bag with two dice');
  });

  test('the die is picked again only before the first roll', () {
    final open = at(2, 6);
    final other = towerDiceOf(open, data).where((d) => !d.inPlay).firstOrNull;
    if (other == null) return;
    final begun = towerBeginFight(open);
    expect(identical(towerRepickDie(begun, data, other.id), begun), isTrue);
  });

  test('the app closed before the first roll: the same page, no restart', () {
    final open = at(5, 7);
    // Loading: a fight open but not begun is not one to restart.
    final loaded = towerResumeFight(open);
    expect(identical(loaded, open), isTrue);
    expect(loaded.fightOpen, isTrue);
    expect(loaded.fightRestarts, 0);
    // Closed after the first roll: it starts again as it began, counted.
    final resumed = towerResumeFight(towerBeginFight(open));
    expect(resumed.fightOpen, isTrue);
    expect(resumed.fightBegun, isFalse);
    expect(resumed.fightRestarts, 1);
    expect(fightOf(resumed), fightOf(open));
  });

  test('a floor with a real choice keeps it; else the fight is next', () {
    for (var seed = 1; seed <= 60; seed++) {
      for (var floor = 1; floor <= 30; floor++) {
        final run = at(seed, floor).copyWith(fightOpen: false);
        final step = towerLandingStepOf(run, data);
        final choice = towerChoiceBeforeFight(run, data);
        expect(
          choice,
          step == TowerLandingStep.fight ? isNull : step,
          reason: 'seed $seed floor $floor',
        );
      }
    }
  });

  test('a floor\'s setback told on the banner, rolled after the win', () {
    var told = 0, onFloor2 = 0;
    for (var seed = 1; seed <= 80; seed++) {
      for (var floor = 1; floor <= 30; floor++) {
        final run = at(seed, floor).copyWith(fightOpen: false);
        final event = towerEventOf(run, data);
        final banner = towerSetbackOnBanner(run, data);
        final holds = event?.kind == TowerEventKind.test &&
            !event!.revisit &&
            event.setbacksLeft > 0 &&
            towerLandingStepOf(run, data) == TowerLandingStep.fight;
        expect(banner != null, holds, reason: 'seed $seed floor $floor');
        if (banner == null) continue;
        told++;
        if (floor == 2) onFloor2++;
        // What the banner tells is what the check's card will roll.
        expect(banner.ability, isNotNull);
        expect(banner.dc, event!.dc);
        expect(banner.modifier, event.modifier);
        expect(banner.chance, event.chance);
        expect(banner.fallTo, event.fallTo);
        // No step before the fight, nothing rolled: the fight comes first.
        expect(towerChoiceBeforeFight(run, data), isNull);
        expect(run.checkPending, isFalse);
        // Once the fight is begun the banner is gone.
        expect(towerSetbackOnBanner(towerBeginFight(run), data), isNull);
      }
    }
    expect(told, greaterThan(0), reason: 'no setback met');
    expect(onFloor2, greaterThan(0), reason: 'no setback on floor 2');
  });

  test('every floor effect a stable id; an Elite pack its own words', () {
    var packs = 0;
    void check(TowerRun run, String where) {
      final effects = towerFloorEffectsOf(run, data);
      final ids = [for (final e in effects) e.id];
      expect(ids.toSet().length, ids.length, reason: '$where: $ids');
      final f = towerFloorOf(run, data);
      if (f.elitePack && !f.elite) {
        packs++;
        final e = effects.firstWhere(
          (e) => e.id == 'elite_pack',
          orElse: () => throw TestFailure('$where: no elite_pack in $ids'),
        );
        expect(e.kind, TowerFloorEffectKind.elite);
        expect(e.nameKey, 'tower_floor_elite_pack');
      }
    }

    for (var seed = 1; seed <= 40; seed++) {
      for (var floor = 1; floor <= 30; floor++) {
        check(at(seed, floor), 'seed $seed floor $floor');
      }
      // The Descent's Elite nodes, where packs are Elites (towerShortcutFloor).
      final start = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      for (final node in descentMapOfRun(start).nodes.values) {
        if (node.depth < 2) continue;
        check(
          start.copyWith(
            floor: node.depth,
            path: [for (var d = 1; d < node.depth; d++) '', node.id],
          ),
          'descent $seed ${node.id}',
        );
      }
    }
    expect(packs, greaterThan(0), reason: 'no Elite pack met');
  });
}
