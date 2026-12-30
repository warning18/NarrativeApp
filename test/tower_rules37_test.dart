// Rules 37, a quiet start (the user's feedback on 2.10.548: "Rain appear too
// early, first fight should be standard (no ambush, normal weather ...)").
// A climb begun on rules 37 has a clear sky on floors 1 to 5; a descent begun
// since (TowerRun.clearStart) on depths 1 to 6. The later stretches are the
// same skies as before, seed for seed. The first fight stays the calm one
// (tower_calm_first.dart): no ambush, no condition, no anomaly. A climb or a
// descent begun before keeps its skies.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart'
    show towerRunSkyOf;
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  // The user's climb of 2.10.548: rain on floors 1 to 5 under rules 36.
  const userSeed = 1851774021;

  test('live and the newest', () {
    // Rules 38 (the oaths, 2.10.561) is live and keeps the clear start.
    expect(towerRulesLive, 38);
    expect(towerRulesMax, 38);
    expect(towerClearStartRules, 37);
  });

  test("the user's seed: rain on floors 1 to 5 before, clear now", () {
    for (var f = 1; f <= 5; f++) {
      expect(towerSkyFor(userSeed, f, rules: 36).kind, WeatherKind.rain);
      expect(towerSkyFor(userSeed, f).kind, WeatherKind.clear);
    }
  });

  test("a climb begun on rules 36 keeps its sky: the user's rain", () {
    final old = towerStart(
        seed: userSeed,
        raceId: 'human',
        professionId: 'cleric',
        data: data,
        rules: 36);
    expect(old.clearStart, isFalse);
    for (var f = 1; f <= 5; f++) {
      expect(towerRunSkyOf(old, f).kind, WeatherKind.rain, reason: 'floor $f');
    }
    expect(towerRunWeatherAt(old.copyWith(floor: 1), 1)?.sky.kind,
        WeatherKind.rain);
  });

  test('floors 1 to 5 clear on every seed; from floor 6 the same skies', () {
    for (var seed = 0; seed < 300; seed++) {
      for (var f = 1; f <= towerTop; f++) {
        final now = towerSkyFor(seed, f);
        final before = towerSkyFor(seed, f, rules: 36);
        if (f <= towerSkyStretch) {
          expect(now.kind, WeatherKind.clear, reason: 'seed $seed floor $f');
          expect(now.storm, isFalse);
        } else {
          expect(now.kind, before.kind, reason: 'seed $seed floor $f');
          expect(now.storm, before.storm);
        }
      }
    }
  });

  test('a descent begun now: depths 1 to 6 clear, the rest as before', () {
    for (var seed = 0; seed < 300; seed++) {
      final before = descentSkyKindsOf(seed);
      final now = descentSkyKindsOf(seed, clearStart: true);
      expect(now.first, WeatherKind.clear, reason: 'seed $seed');
      expect(now.skip(1), before.skip(1), reason: 'seed $seed');
      for (var d = 1; d <= descentSkyStretch; d++) {
        expect(
            descentSkyFor(seed, d, clearStart: true).kind, WeatherKind.clear);
      }
    }
  });

  test('a climb and a descent begun now carry it; a save keeps it', () {
    final climb = towerStart(
        seed: 7, raceId: 'human', professionId: 'cleric', data: data);
    expect(climb.clearStart, isTrue);
    expect(climb.rules, towerRulesLive);
    final descent = descentStart(
        seed: 7,
        raceId: 'human',
        professionId: 'cleric',
        data: data,
        rules: towerRulesLive);
    expect(descent.clearStart, isTrue);
    final again = TowerRun.fromJson(
        jsonDecode(jsonEncode(descent.toJson())) as Map<String, dynamic>);
    expect(again.clearStart, isTrue);
    expect(
        towerStart(
                seed: 7,
                raceId: 'human',
                professionId: 'cleric',
                data: data,
                rules: 36)
            .clearStart,
        isFalse);
    expect(
        descentStart(
                seed: 7,
                raceId: 'human',
                professionId: 'cleric',
                data: data,
                rules: 36)
            .clearStart,
        isFalse);
  });

  test("the run's sky and the fight's weather read it", () {
    final climb = towerStart(
        seed: userSeed, raceId: 'human', professionId: 'cleric', data: data);
    final descent = descentStart(
        seed: userSeed,
        raceId: 'human',
        professionId: 'cleric',
        data: data,
        rules: towerRulesLive);
    for (final run in [climb, descent]) {
      expect(towerRunSkyOf(run, 1).kind, WeatherKind.clear);
      final weather = towerRunWeatherAt(run, 1);
      if (weather != null) {
        expect(weather.sky.kind, WeatherKind.clear);
        expect(weather.anomaly, isNull);
      }
    }
  });

  test('the first fight is a plain one: no ambush, no condition', () {
    for (var seed = 0; seed < 100; seed++) {
      final run = towerStart(
          seed: seed, raceId: 'human', professionId: 'cleric', data: data);
      final floor = towerFloorOf(run, data);
      expect(floor.floor, 1);
      expect(floor.ambush, isFalse, reason: 'seed $seed');
      expect(towerConditionOf(run, floor), isNull, reason: 'seed $seed');
      final weather = towerFightWeatherOf(run, floor);
      expect(weather?.anomaly, isNull, reason: 'seed $seed');
      expect(weather?.sky.kind ?? WeatherKind.clear, WeatherKind.clear);
    }
  });
}
