// QA guard (B2 and B7 of docs/qa/tower-round-qa.md): what a ruleset flip must
// not break. A climb in progress keeps the rules it began on (v2.10.56), so
// a player's save can be on any rules from 1 to the live one; and the flip
// to a new live number (rules 7 is the pouches' ruleset) must leave the old
// ones working.
//
//  1. Every rules from 3 to the live one has its own test file
//     (test/tower_rulesN_test.dart), the live number is inside what the
//     engine knows, and the live pin names it.
//  2. A climb on EVERY rules from 1 to the live one, on the bot, with and
//     without unlocks, plays to its end with the sweep's checks at every
//     choice (no exception or stuck climb, numbers in range, no pending gear
//     or check, no repeated gift) and is saved and read back at every
//     choice, giving the same run (coins, floor, health, potions, Heat,
//     gifts, hero, offer). An old save is the one state the sweep of the
//     live rules never produces.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

import 'support/tower_sweep.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  test(
      'every ruleset up to the live one has its test, and the live one is known',
      () {
    expect(towerRulesLive, inInclusiveRange(1, towerRulesMax));
    for (var n = 3; n <= towerRulesLive; n++) {
      expect(File('test/tower_rules${n}_test.dart').existsSync(), isTrue,
          reason: 'rules $n is live or was and has no test/tower_rules${n}_'
              'test.dart: the flip to rules $towerRulesLive needs one');
    }
    expect(File('test/qa_tower_live_pin_test.dart').readAsStringSync(),
        contains('towerRulesLive'),
        reason: 'the live pin must follow the live rules');
  });

  test('a climb on every rules runs to its end and reads back at each choice',
      () {
    final data = towerDataFromAssets();
    final problems = <String>[];
    var climbs = 0;
    for (var rules = 1; rules <= towerRulesLive; rules++) {
      for (var seed = 1; seed <= 12; seed++) {
        for (final unlocks in const ['none', 'all']) {
          final progress =
              unlocks == 'all' ? towerAllUnlocked : const TowerProgress();
          final callings = progress.professions.toList()..sort();
          final rec = jsonDecode(jsonEncode(sweepClimb(
              seed,
              seed % 3 == 0 ? 3 : 0,
              seed.isEven ? 'greedy' : 'random',
              unlocks,
              progress,
              callings[seed % callings.length],
              data,
              true,
              rules: rules))) as Map<String, dynamic>;
          climbs++;
          final id = 'rules $rules seed $seed $unlocks ${rec['calling']}';
          if (rec['error'] != null) problems.add('$id: ${rec['error']}');
          for (final p in (rec['problems'] as List)) {
            problems.add('$id: $p');
          }
        }
      }
    }
    expect(climbs, towerRulesLive * 24);
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
