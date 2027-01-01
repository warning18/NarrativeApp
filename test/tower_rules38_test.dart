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
import 'package:narrative_data_app/data/tower/tower_stun_rule.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('live and the newest', () {
    // Rules 39 (the peoples' skills, 2.10.565) is live over it.
    expect(towerRulesLive, 39);
    expect(towerRulesMax, 39);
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

  // 2.10.564 (the user's choice of 30 December 2026, option 1): on a climb
  // begun on rules 38, from floor 6, the foes' health times rules 34's and
  // this, by calling, sworn or not; floors 1 to 5, a climb begun before and
  // the Descent keep theirs.
  test('the oaths\' counterweight: by calling, new climbs, from floor 6', () {
    const want = {
      'warrior': 1.03,
      'mage': 1.05,
      'rogue': 1.0,
      'cleric': 1.02,
      'ranger': 1.03,
    };
    expect(towerOathFoeHealth, want);
    for (final MapEntry(key: calling, value: times) in want.entries) {
      TowerRun start({int? rules, bool descent = false}) =>
          (descent ? descentStart : towerStart)(
              seed: 7,
              raceId: 'human',
              professionId: calling,
              data: data,
              rules: rules ?? towerRulesLive);
      for (final floor in [1, 5, 6, 20]) {
        final stun = floor < 6 ? 1.0 : towerStunFoeHealth[calling]!;
        final descentStun = floor < 6 ? 1.0 : descentStunFoeHealth[calling]!;
        expect(towerStunFoeHealthOf(start().copyWith(floor: floor)),
            floor < 6 ? 1.0 : stun * times,
            reason: '$calling floor $floor');
        expect(towerStunFoeHealthOf(start(rules: 37).copyWith(floor: floor)),
            stun);
        expect(
            towerStunFoeHealthOf(start(descent: true).copyWith(floor: floor)),
            descentStun);
      }
    }
  });
}
