// The Tower's discovery (tower_discovery.dart): the oaths after the first
// floor-10 boss, the Marks shop after the first climb ended, Heat and the
// Green Descent after the first win; read from the progress already kept.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_discovery.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerDiscoveryOverride = null);

  bool open(TowerFeature f, TowerProgress p, {TowerRun? run}) =>
      towerFeatureUnlocked(f, p, run: run);

  test('a new player: every feature waits', () {
    const fresh = TowerProgress();
    for (final f in TowerFeature.values) {
      expect(open(f, fresh), isFalse, reason: f.name);
    }
    expect(towerOathsLateFor(fresh), isTrue);
  });

  test('each opens at its moment, from the progress already kept', () {
    // A first climb ended (a death on floor 6): the Marks shop.
    const died = TowerProgress(runs: 1, bestFloor: 6);
    expect(open(TowerFeature.marksShop, died), isTrue);
    expect(open(TowerFeature.oaths, died), isFalse);
    expect(open(TowerFeature.heat, died), isFalse);
    // A climb past floor 10's boss (reached floor 11): the oaths.
    const past = TowerProgress(runs: 2, bestFloor: 11);
    expect(open(TowerFeature.oaths, past), isTrue);
    expect(towerOathsLateFor(past), isFalse);
    expect(open(TowerFeature.descent, past), isFalse);
    // A win: Heat and the Green Descent (and everything).
    const won = TowerProgress(runs: 3, wins: 1, bestFloor: 30);
    for (final f in TowerFeature.values) {
      expect(open(f, won), isTrue, reason: f.name);
    }
  });

  test('a save already past these points counts as unlocked', () {
    final old = TowerProgress.fromJson(
      jsonDecode('{"marks":40,"bestFloor":24,"runs":9,"wins":2}')
          as Map<String, dynamic>,
    );
    for (final f in TowerFeature.values) {
      expect(open(f, old), isTrue, reason: f.name);
    }
  });

  test('the first climb: the oaths open once floor 10 is won', () {
    final run = towerStart(
      seed: 4,
      raceId: 'human',
      professionId: 'warrior',
      clanId: 'vigil',
      oathsLate: true,
      data: data,
    );
    expect(run.oathsLate, isTrue);
    // No oath sworn at the start while they wait.
    expect(
      run.taken.values.where((r) => r.kind == TowerRewardKind.clanOath),
      isEmpty,
    );
    expect(towerOathsOpenIn(run.copyWith(floor: 9)), isFalse);
    expect(towerOathsOpenIn(run.copyWith(floor: 10)), isTrue);
    expect(
      open(
        TowerFeature.oaths,
        const TowerProgress(),
        run: run.copyWith(floor: 10),
      ),
      isTrue,
    );
    // Saved with the climb; a climb saved before it reads false.
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.oathsLate, isTrue);
    final before = Map<String, dynamic>.from(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    )..remove('oathsLate');
    expect(TowerRun.fromJson(before).oathsLate, isFalse);
  });

  test('a climb not held back keeps its start oath and every floor', () {
    final run = towerStart(
      seed: 4,
      raceId: 'human',
      professionId: 'warrior',
      clanId: 'vigil',
      data: data,
    );
    expect(run.oathsLate, isFalse);
    expect(towerOathsOpenIn(run.copyWith(floor: 1)), isTrue);
  });

  test('the discovery off: everything open, nothing held back', () {
    towerDiscoveryOverride = false;
    const fresh = TowerProgress();
    for (final f in TowerFeature.values) {
      expect(open(f, fresh), isTrue, reason: f.name);
    }
    expect(towerOathsLateFor(fresh), isFalse);
  });
}
