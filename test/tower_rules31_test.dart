// Rules 31, the foretold sky (issue #1917; the user's rule: the weather can
// be anticipated): an ordinary floor rolls no field anomaly of its own any
// more. Only the sky the box tells and the guardians' storm are left. A
// climb begun before keeps its surprises; a descent begun since has none
// (TowerRun.descentForetold), one begun before keeps them.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb({int rules = towerRulesLive}) => towerStart(
      seed: 1, raceId: 'human', professionId: 'mage', data: data, rules: rules);

  TowerRun descent({int rules = towerRulesLive}) => descentStart(
      seed: 1, raceId: 'human', professionId: 'mage', data: data, rules: rules);

  /// (anomalies on ordinary floors, storms) over [seeds] climbs of [rules].
  (int, int) count(int seeds,
      {int rules = towerRulesLive, bool foretold = false}) {
    var plain = 0, storms = 0;
    for (var seed = 1; seed <= seeds; seed++) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final w =
            towerFightWeatherFor(seed, floor, rules: rules, foretold: foretold);
        if (w.anomaly == null) continue;
        if (w.stormCertain) {
          storms++;
        } else {
          plain++;
        }
      }
    }
    return (plain, storms);
  }

  test('live and the newest', () {
    // Rules 32 (the Descent's update) is live and the newest: rules 31's
    // foretold sky holds for every climb since (tower_rules32_test.dart).
    expect(towerRulesLive, greaterThanOrEqualTo(towerForetoldSkyRules));
    expect(towerRulesMax, greaterThanOrEqualTo(towerForetoldSkyRules));
    expect(towerForetoldSkyRules, 31);
  });

  test('an ordinary floor rolls no anomaly; the storms stay, told', () {
    // Rules 36, the last before rules 37 cleared floors 1 to 5 (and their
    // floor-5 storm): the same skies as rules 30's.
    final (plain, storms) = count(400, rules: 36);
    expect(plain, 0);
    expect(storms, greaterThan(200), reason: 'about one storm a climb');
    // Rules 30 rolled its surprises on the same skies, and the same storms.
    final (plain30, storms30) = count(400, rules: 30);
    expect(plain30, greaterThan(1000));
    expect(storms30, storms);
  });

  test('every anomaly a climb meets is one its box foretold', () {
    for (var seed = 1; seed <= 200; seed++) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final w = towerFightWeatherFor(seed, floor);
        if (w.anomaly != null) {
          expect(w.stormCertain, isTrue, reason: 'seed $seed floor $floor');
        }
      }
    }
  });

  test('the sky itself is the same as rules 30', () {
    for (var seed = 1; seed <= 50; seed++) {
      for (var floor = 1; floor <= towerTop; floor++) {
        // Rules 36: rules 37 clears floors 1 to 5 (tower_rules37_test.dart).
        final now = towerFightWeatherFor(seed, floor, rules: 36);
        final before = towerFightWeatherFor(seed, floor, rules: 30);
        expect(now.sky.kind, before.sky.kind);
        expect(now.sky.storm, before.sky.storm);
        expect(now.effects.effectKey, before.effects.effectKey);
        expect(now.snowstorm, before.snowstorm);
      }
    }
  });

  test('a climb begun on rules 30 keeps its surprises', () {
    final old = climb(rules: 30);
    expect(old.rules, 30);
    expect(count(400, rules: old.rules).$1, greaterThan(1000));
  });

  test('a descent begun now has no surprise; one begun before keeps them', () {
    final now = descent();
    expect(now.isDescent, isTrue);
    expect(now.descentForetold, isTrue);
    expect(now.rules, lessThan(towerForetoldSkyRules),
        reason: 'the Descent keeps its own rules; the flag says it');
    expect(count(400, rules: now.rules, foretold: true).$1, 0);
    final before = descent(rules: 30);
    expect(before.descentForetold, isFalse);
    expect(count(400, rules: before.rules).$1, greaterThan(1000));
    // A save from before the flag existed: none.
    final json = now.toJson()..remove('descentForetold');
    expect(TowerRun.fromJson(json).descentForetold, isFalse);
  });

  test('the flag round-trips and a Tower climb never carries it', () {
    final d = descent();
    final again = TowerRun.fromJson(
        jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>);
    expect(again.descentForetold, isTrue);
    expect(climb().descentForetold, isFalse);
  });

  test("the fight of a descent begun now plays the foretold sky", () {
    final d = descent();
    for (var depth = 2; depth <= 20; depth++) {
      final w = towerRunWeatherAt(d.copyWith(floor: depth), depth);
      if (w?.anomaly != null) {
        expect(w!.stormCertain, isTrue, reason: 'depth $depth');
      }
    }
  });
}
