// The Tower's change event (tower_change.dart, the flow note's F1 and F2):
// what a move changed, worked out from the run before and after it; the
// hero's health and a Rest door's fill; the confirm sheet's coins (F6) as
// the floor really pays them; and the controller's stream of changes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_change.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';

final _data = towerDataFromAssets();

TowerRun _start({int seed = 5}) => towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: _data,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no run before, or nothing moved: no change', () {
    final run = _start();
    expect(towerChangeOf(null, run), isNull);
    expect(towerChangeOf(run, run), isNull);
  });

  test('a fight won: the coins the floor pays, the XP, the fight health', () {
    for (var seed = 1; seed <= 40; seed++) {
      final run = _start(seed: seed).copyWith(floor: 1 + seed % 9);
      final health = towerHealthOf(run, _data);
      expect(health.current, lessThanOrEqualTo(health.max));
      final left = (run.health * 2) ~/ 3;
      final next = towerAfterFight(run, _data, won: true, healthLeft: left);
      final fight = TowerFightHealth(
        damage: run.health - left,
        recovery: next.health - left,
      );
      final change = towerChangeOf(run, next, fight: fight)!;
      // F6: what the confirm sheet shows (read on the run after the fight,
      // as the sheet does) is what the floor paid.
      expect(
        change.coinsDelta,
        towerFloorCoinsOf(next, _data),
        reason: 'seed $seed',
      );
      expect(
        change.coinsDelta,
        towerFloorCoinsOf(run, _data),
        reason: 'seed $seed',
      );
      expect(change.xpDelta, greaterThan(0), reason: 'seed $seed');
      expect(change.fight, same(fight));
      expect(change.healthFrom, run.health);
      expect(change.healthTo, next.health);
      expect(
        change.healthTo,
        change.healthFrom - fight.damage + fight.recovery,
      );
    }
  });

  test('a Rest door: the fill it shows is the health it gives', () {
    for (var seed = 1; seed <= 20; seed++) {
      final hurt = _start(seed: seed).copyWith(
        floor: 4,
        health: 3 + seed,
        status: TowerStatus.climbing,
        doors: const [],
        doorOffer: const ['rest', 'elite', 'rest'],
      );
      final fill = towerRestFillOf(hurt, _data);
      final rested = towerTakeDoor(hurt, _data, 0);
      expect(rested.health, fill, reason: 'seed $seed');
      expect(fill, lessThanOrEqualTo(towerHealthOf(hurt, _data).max));
      final change = towerChangeOf(hurt, rested)!;
      expect(change.door, 'rest');
      expect(change.healthDelta, fill - hurt.health);
      expect(change.fight, isNull);
    }
  });

  test('cards gained: the taken card, once', () {
    final run = _start().copyWith(floor: 3);
    final card = run.taken.isEmpty
        ? null
        : run.taken.values.first; // a run may begin with none
    final pick = towerAfterFight(run, _data, won: true, healthLeft: run.health);
    if (pick.offer.isEmpty) return;
    final next = towerPick(pick, _data, 0);
    final change = towerChangeOf(pick, next)!;
    expect(change.gained, isNotEmpty);
    expect(change.gained, isNot(contains(card)));
  });

  test('the controller: each move saved is a change on its stream', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(towerProvider.notifier);
    final changes = <TowerChange>[];
    final sub = controller.changes.listen(changes.add);
    addTearDown(sub.cancel);
    final run = _start().copyWith(floor: 2);
    await controller.setRun(run);
    await pumpEventQueue();
    // A new climb: nothing to compare.
    expect(changes, isEmpty);
    final left = run.health - 4;
    final next = towerAfterFight(run, _data, won: true, healthLeft: left);
    controller.noteFight(before: run.health, left: left, after: next.health);
    await controller.setRun(next);
    await pumpEventQueue();
    expect(changes, hasLength(1));
    expect(changes.single.fight!.damage, 4);
    expect(changes.single.fight!.recovery, next.health - left);
    expect(changes.single.coinsDelta, next.coins - run.coins);
    // The fight's health goes with its move only.
    final rested = next.copyWith(health: next.health - 1);
    await controller.setRun(rested);
    await pumpEventQueue();
    expect(changes, hasLength(2));
    expect(changes.last.fight, isNull);
    expect(changes.last.healthDelta, -1);
  });
}
