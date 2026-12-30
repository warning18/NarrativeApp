// Rules 38, the oaths' second version (the user's yes of 30 December 2026,
// 2.10.561): a clan's oath gives a gain and a cost in the fight that grow at
// the guardians of floors 15 and 25 (a descent's depths 12 and 18); the
// clan's die comes at step II. A climb or a descent begun before keeps its
// old oath (its die from the start, the half-price stall, the free parley).
// The numbers: tower_oath_terms.dart; the fight: tower_oath_compact_test,
// tower_oath_preview_test; an old save: qa_old_oath_save_test.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_oaths.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('live and the newest', () {
    expect(towerRulesLive, 38);
    expect(towerRulesMax, 38);
    expect(towerOathTermsRules, 38);
    expect(towerOathsSetAside, {'penitents'});
  });

  TowerRun climb({int? rules, String? clanId}) => towerStart(
      seed: 7,
      raceId: 'human',
      professionId: 'warrior',
      clanId: clanId ?? '',
      data: data,
      rules: rules ?? towerRulesLive);

  test('a climb and a descent begun now carry it; before, and a save, keep',
      () {
    expect(climb().oathTerms, isTrue);
    expect(climb(rules: 37).oathTerms, isFalse);
    final descent = descentStart(
        seed: 7,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        rules: towerRulesLive);
    expect(descent.oathTerms, isTrue);
    TowerRun again(TowerRun r) => TowerRun.fromJson(
        jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>);
    expect(again(climb()).oathTerms, isTrue);
    expect(again(descent).oathTerms, isTrue);
    // A save written before rules 38 has no field: the old oath.
    final old = climb().toJson()..remove('oathTerms');
    expect(TowerRun.fromJson(old).oathTerms, isFalse);
  });

  test('the oath grows at the guardians of floors 15 and 25 (depths 12, 18)',
      () {
    final sworn = climb(clanId: 'vigil');
    expect(towerOathTermsOf(sworn, floor: 1)!.level, 1);
    expect(towerOathTermsOf(sworn, floor: 15)!.level, 1);
    expect(towerOathTermsOf(sworn, floor: 16)!.level, 2);
    expect(towerOathTermsOf(sworn, floor: 25)!.level, 2);
    expect(towerOathTermsOf(sworn, floor: 26)!.level, 3);
    expect(towerOathLevelAt(13, descent: true), 2);
    expect(towerOathLevelAt(19, descent: true), 3);
    expect(towerOathNextGrowth(1), 15);
    expect(towerOathNextGrowth(26), isNull);
    // Sworn on an older climb: no terms, the old oath.
    expect(
        towerOathTermsOf(climb(rules: 37, clanId: 'vigil'), floor: 16), isNull);
    // Never sworn: none.
    expect(towerOathTermsOf(climb(), floor: 16), isNull);
  });

  test('the set-aside oath is never offered on rules 38', () {
    expect(climb().oathPool, isNot(contains('penitents')));
  });
}
