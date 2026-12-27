// The floors a Tower climb skipped (TowerRun.skippedFloors), for the doors'
// rail: the floor after a rival beaten in time, the k floors of a shortcut
// taken and won, a door's rival or shortcut (rules 12, onto a gate). A fall
// and a parley passed skip nothing; a skipped floor won after a fall leaves. Saved under 'skipped' (omitted when
// empty); a save from before reads none.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  // The rule as it rolls when the run moves on (the event modal off).
  setUp(() => towerEventModalOverride = false);
  tearDown(() {
    towerEventModalOverride = null;
    towerDoorsOverride = null;
  });
  final data = towerDataFromAssets();

  /// [seed]'s rules-1 run standing on [floor] (climbing), full health.
  TowerRun at(int seed, int floor, {int events = 1}) {
    final run = towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      events: events,
      data: data,
      rules: 1,
    ).copyWith(floor: floor);
    return run.copyWith(health: towerHeroOf(run, data).maxHealth);
  }

  /// The first (seed, floor) of seeds 1.. holding an event of [kind].
  List<(int, int)> floorsOf(
    TowerEventKind kind, {
    int count = 10,
    int events = 1,
  }) {
    final found = <(int, int)>[];
    for (var seed = 1; found.length < count && seed < 2000; seed++) {
      for (var floor = 1; floor < towerTop; floor++) {
        if (towerEventKindOf(at(seed, floor, events: events)) == kind) {
          found.add((seed, floor));
        }
      }
    }
    return found;
  }

  TowerRun roundTrip(TowerRun run) =>
      TowerRun.fromJson(jsonDecode(jsonEncode(run.toJson())));

  test('a new climb skipped nothing, and saves no key for it', () {
    final run = at(1, 1);
    expect(run.skippedFloors, isEmpty);
    expect(run.toJson(), isNot(contains('skipped')));
  });

  test('a rival beaten in time records the floor it jumped', () {
    final rivals = floorsOf(TowerEventKind.rival);
    expect(rivals, isNotEmpty);
    for (final (seed, floor) in rivals) {
      final run = at(seed, floor);
      final won = towerAfterFight(
        run,
        data,
        won: true,
        healthLeft: run.health,
        rounds: towerRivalRounds,
      );
      final next = towerPick(won, data, null);
      expect(next.floor, floor + 2, reason: '$seed f$floor');
      expect(next.skippedFloors, [floor + 1], reason: '$seed f$floor');
      // Too slow: the climb as usual, nothing skipped.
      final slow = towerPick(
        towerAfterFight(
          run,
          data,
          won: true,
          healthLeft: run.health,
          rounds: towerRivalRounds + 1,
        ),
        data,
        null,
      );
      expect(slow.floor, floor + 1);
      expect(slow.skippedFloors, isEmpty);
    }
  });

  test('a shortcut taken and won records its k floors', () {
    final shortcuts = floorsOf(TowerEventKind.shortcut);
    expect(shortcuts, isNotEmpty);
    for (final (seed, floor) in shortcuts) {
      final run = at(seed, floor);
      final view = towerEventOf(run, data)!;
      final taken = towerChooseShortcut(run, data, true);
      final won = towerAfterFight(
        taken,
        data,
        won: true,
        healthLeft: taken.health,
        rounds: 9,
      );
      var next = towerPick(won, data, won.offer.isEmpty ? null : 0);
      final skipped = [for (var f = floor + 1; f < view.landsOn!; f++) f];
      expect(skipped, hasLength(view.skip));
      expect(next.skippedFloors, skipped, reason: '$seed f$floor');
      // The landing card (on the floor below the landing) skips no more.
      if (next.status == TowerStatus.choosing) {
        next = towerPick(next, data, next.offer.isEmpty ? null : 0);
      }
      expect(next.floor, view.landsOn);
      expect(next.skippedFloors, skipped);
      // Declined: nothing skipped.
      final declined = towerChooseShortcut(run, data, false);
      final plain = towerPick(
        towerAfterFight(declined, data, won: true, healthLeft: declined.health),
        data,
        null,
      );
      expect(plain.skippedFloors, isEmpty);
    }
  });

  test('a door\'s shortcut onto the gate records one floor (rules 12)', () {
    towerDoorsOverride = true;
    for (final id in ['shortcut', 'rival']) {
      TowerRun? door;
      for (var seed = 1; seed < 400 && door == null; seed++) {
        final fork = towerDealDoors(
          towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            rules: 12,
            data: data,
          ).copyWith(floor: towerForkFloors[1] + 1),
        );
        final i = towerDoorOfferOf(fork).indexOf(id);
        if (i >= 0) door = towerTakeDoor(fork, data, i);
      }
      expect(door, isNotNull, reason: id);
      final floor = door!.floor;
      final view = towerEventOf(door, data)!;
      // Fork 1's landing is floor 8: the gate of 10 is two floors up.
      expect(view.landsOn, 10);
      final chose = id == 'shortcut'
          ? towerChooseShortcut(door, data, true)
          : door;
      final won = towerAfterFight(
        chose,
        data,
        won: true,
        healthLeft: chose.health,
        rounds: towerRivalRounds,
      );
      // Moved on with no card (rules 2's loot table refused), then the
      // event lands.
      final next = towerAfterEvent(
        won,
        won.copyWith(
          status: TowerStatus.climbing,
          floor: floor + 1,
          offer: const [],
          clearShortcut: true,
        ),
        data,
      );
      expect(next.skippedFloors, [floor + 1], reason: id);
      expect(next.skippedFloors, [9], reason: id);
    }
  });

  test('a fall records nothing', () {
    var falls = 0;
    for (final (seed, floor) in floorsOf(TowerEventKind.test, count: 20)) {
      final run = at(seed, floor);
      final next = towerPick(
        towerAfterFight(run, data, won: true, healthLeft: run.health),
        data,
        null,
      );
      if (next.lastEvent!.passed) continue;
      falls++;
      expect(next.floor, lessThanOrEqualTo(floor));
      expect(next.skippedFloors, isEmpty);
    }
    expect(falls, greaterThan(0));
  });

  test('a skipped floor fought after a fall leaves the list', () {
    final run = at(1, 7).copyWith(skippedFloors: [4, 5, 9]);
    final won = towerAfterFight(
      run.copyWith(floor: 5),
      data,
      won: true,
      healthLeft: run.health,
    );
    expect(won.skippedFloors, [4, 9]);
    // A floor never skipped changes nothing.
    final other = towerAfterFight(
      run.copyWith(floor: 6),
      data,
      won: true,
      healthLeft: run.health,
    );
    expect(other.skippedFloors, [4, 5, 9]);
    // The last one gone: the save holds no key.
    final last = towerAfterFight(
      run.copyWith(floor: 4, skippedFloors: [4]),
      data,
      won: true,
      healthLeft: run.health,
    );
    expect(last.skippedFloors, isEmpty);
    expect(last.toJson().containsKey('skipped'), isFalse);
  });

  test('a parley passed records nothing: its floor was stood on', () {
    var passes = 0;
    for (final (seed, floor) in floorsOf(
      TowerEventKind.parley,
      count: 20,
      events: towerPeacefulEvents,
    )) {
      final talked = towerChooseParley(
        at(seed, floor, events: towerPeacefulEvents),
        data,
        true,
      );
      if (!talked.lastEvent!.passed) continue;
      passes++;
      expect(talked.floor, floor + 1);
      expect(talked.skippedFloors, isEmpty);
    }
    expect(passes, greaterThan(0));
  });

  test('saved and resumed: the floors read back', () {
    final (seed, floor) = floorsOf(TowerEventKind.rival, count: 1).first;
    final run = at(seed, floor);
    final next = towerPick(
      towerAfterFight(
        run,
        data,
        won: true,
        healthLeft: run.health,
        rounds: towerRivalRounds,
      ),
      data,
      null,
    );
    expect(next.toJson()['skipped'], [floor + 1]);
    final loaded = roundTrip(next);
    expect(loaded.skippedFloors, [floor + 1]);
    expect(jsonEncode(loaded.toJson()), jsonEncode(next.toJson()));
    // Sorted and each floor once, however the save holds them.
    final messy = TowerRun.fromJson({
      ...next.toJson(),
      'skipped': [14, 3, 3, 9],
    });
    expect(messy.skippedFloors, [3, 9, 14]);
  });

  test('a save from before (no key) reads none', () {
    final json =
        jsonDecode(jsonEncode(at(5, 7).toJson())) as Map<String, dynamic>;
    expect(json, isNot(contains('skipped')));
    expect(TowerRun.fromJson(json).skippedFloors, isEmpty);
    expect(
      TowerRun.fromJson({...json, 'skipped': 'bad'}).skippedFloors,
      isEmpty,
    );
  });

  test('the bot\'s climbs: exactly the floors its skips jumped, doors too', () {
    var skips = 0;
    for (final rules in [11, 12]) {
      towerDoorsOverride = rules == 12 ? true : null;
      for (var seed = 1; seed <= 40; seed++) {
        final expected = <int>{};
        final run = playTowerRun(
          seed: seed,
          data: data,
          progress: seed.isEven ? towerAllUnlocked : const TowerProgress(),
          rules: rules,
          onEvent: (_, event) {
            if (event is TowerRivalRecord && event.outrun) {
              expected.add(event.floor + 1);
            } else if (event is TowerShortcutRecord && event.landedOn != null) {
              for (var f = event.floor + 1; f < event.landedOn!; f++) {
                expected.add(f);
              }
            }
          },
        );
        expect(
          run.skippedFloors,
          expected.toList()..sort(),
          reason: 'rules $rules seed $seed',
        );
        skips += expected.length;
        // A fork the climb went past without standing on its landing
        // (towerDoorSkipped) has its landing among the floors skipped.
        for (final (k, id) in run.doors.indexed) {
          if (id == towerDoorSkipped) {
            expect(
              run.skippedFloors,
              contains(towerForkFloors[k] + 1),
              reason: 'rules $rules seed $seed fork $k',
            );
          }
        }
        expect(roundTrip(run).skippedFloors, run.skippedFloors);
      }
    }
    expect(skips, greaterThan(0));
  });
}
