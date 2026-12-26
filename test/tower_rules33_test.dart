// Rules 33, the Tower's Elite told (QA's floor 2, seed 681102426): a climb
// begun on rules 33 settles each floor's Elite before its fight
// (towerEliteToldFloorOf), on the same chance the fight's opening drew, from
// the floor's own stream, so the banner tells it and the win pays it; the
// fight then draws none. A climb begun before keeps its draw.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show isRandomDrawEnemy;
import 'package:narrative_data_app/combat/fight_numbers.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun at(int seed, int floor, {int rules = towerEliteToldRules}) =>
      towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
              rules: rules,
              unlocksOwned: towerAllUnlocked.unlocksOwned)
          .copyWith(floor: floor);

  test('rules 33 is the newest, not yet live; a new climb carries it', () {
    expect(towerRulesMax, towerEliteToldRules);
    expect(towerRulesLive, lessThan(towerEliteToldRules));
    expect(at(1, 1).eliteTold, isTrue);
    expect(at(1, 1, rules: 32).eliteTold, isFalse);
    // Saved and read back.
    final run = at(3, 4);
    expect(TowerRun.fromJson(run.toJson()).eliteTold, isTrue);
    expect(TowerRun.fromJson(at(3, 4, rules: 32).toJson()).eliteTold, isFalse);
  });

  test('the Elite settled ahead, on the same chance, the fight drawing none',
      () {
    var drawable = 0, elites = 0;
    for (var seed = 1; seed <= 400; seed++) {
      for (var floor = 2; floor <= 30; floor++) {
        final run = at(seed, floor);
        final floorOf = towerFloorOf(run, data);
        // Every floor's Elite is settled: the fight draws none.
        expect(floorOf.eliteTold, isTrue, reason: 'seed $seed floor $floor');
        expect(floorOf.modifiersFor('warrior').eliteTold, isTrue);
        // The same floor on rules 32: the plan as it was, the draw left to
        // the fight.
        final old = towerFloorOf(at(seed, floor, rules: 32), data);
        expect(old.eliteTold, isFalse);
        // A floor the plan made Elite stays one; nothing else changes.
        if (old.elite) expect(floorOf.elite, isTrue);
        expect(floorOf.enemyIds, old.enemyIds);
        expect(floorOf.affixes, old.affixes);
        // The settled Elite pays as an Elite.
        expect(floorOf.elitePays, floorOf.elite);
        // The floors where the fight would have drawn.
        if (!old.elite &&
            old.enemyIds.length == 1 &&
            isRandomDrawEnemy(old.enemyIds.first) &&
            old.affixes.isEmpty &&
            !old.calm) {
          drawable++;
          if (floorOf.elite) elites++;
        }
        // Settled once for good: the same answer however often it is read.
        expect(towerFloorOf(run, data).elite, floorOf.elite);
      }
    }
    // The same chance as the fight's own draw, within noise.
    expect(drawable, greaterThan(1000));
    expect(elites / drawable, closeTo(eliteChance, 0.03),
        reason: '$elites of $drawable');
  });

  test('the calm first fight and a descent are untouched', () {
    for (var seed = 1; seed <= 50; seed++) {
      final first = towerFloorOf(at(seed, 1), data);
      expect(first.elite, isFalse);
    }
  });

  test('the measure\'s a0: settled, told, paid as today', () {
    towerEliteToldPaidOverride = false;
    addTearDown(() => towerEliteToldPaidOverride = null);
    var unpaid = 0;
    for (var seed = 1; seed <= 200; seed++) {
      for (var floor = 2; floor <= 30; floor++) {
        final run = at(seed, floor);
        final f = towerFloorOf(run, data);
        final planned = towerFloorOf(at(seed, floor, rules: 32), data).elite;
        if (f.elite && !planned) {
          unpaid++;
          expect(f.elitePays, isFalse);
        }
        if (planned) expect(f.elitePays, isTrue);
      }
    }
    expect(unpaid, greaterThan(0));
  });

  test('how often a told Elite could be talked past (a parley)', () {
    var told = 0, parley = 0;
    for (var seed = 1; seed <= 400; seed++) {
      for (var floor = 2; floor <= 30; floor++) {
        final run = at(seed, floor);
        final f = towerFloorOf(run, data);
        final old = towerFloorOf(at(seed, floor, rules: 32), data);
        if (!f.elite || old.elite) continue;
        told++;
        if (towerEventKindOf(run) == TowerEventKind.parley) parley++;
      }
    }
    // ignore: avoid_print
    print('told Elites $told, on a parley floor $parley');
    expect(told, greaterThan(0));
  });
}
