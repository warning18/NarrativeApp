// QA guard (B2 and B7 of docs/qa/tower-round-qa.md): what a ruleset flip must
// not break. A climb in progress keeps the rules it began on (v2.10.56), so
// a player's save can be on any rules from 1 to the live one; and the flip
// to a new live number (rules 7 is the pouches' ruleset) must leave the old
// ones working.
//
//  1. Every rules from 3 to the live one has its own test file
//     (test/tower_rulesN_test.dart), the live number is inside what the
//     engine knows, and the live pin names it.
//  2. A climb on EVERY rules the game still plays (towerRulesPlayable to
//     the live one), on the bot, with and without unlocks, with the rules of
//     v2.10.200 on as the game starts a climb, plays to its end with the
//     sweep's checks at every choice (no exception or stuck climb, numbers in
//     range, no pending gear or check, no repeated gift) and is saved and
//     read back at every choice, giving the same run (coins, floor, health,
//     potions, Heat, gifts, hero, offer).
//  3. An OLD SAVE: the same, on every rules from 1, for a climb begun before
//     v2.10.200, which keeps the seven rules off for good (TowerRun.skillFace,
//     riskyGamble, presence, coinSink, calmFirst, clanRanks, and the record's
//     clan pool). An old save is the one state the sweep of the live rules
//     never produces. THIS TEST NEEDS THE OFF BRANCH: it starts its climbs
//     with the seven test switches off, the only way a test can make such a
//     save (sweepClimb starts the climb itself). When Core deletes the rules'
//     off code it goes with it, or stays as a reader of saved old climbs.
//
// Rules 1 is not in 2: the game starts no climb on it and closes one as it
// loads (towerRetireOldRules), and a rules-1 climb started now with the skill
// face on trips the sweep's "what was taken was granted" check on its boon
// tables (a skill declined or replaced on its face is lost by design,
// towerLostSkillsOf; the check does not know it).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_presence.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

import 'support/tower_sweep.dart';

void main() {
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

  final data = towerDataFromAssets();

  /// 24 climbs on each rules from [first] to the live one (12 seeds, with
  /// and without unlocks, Heat 0 and 3, the greedy and the random bot):
  /// the sweep's problems, and the climbs played.
  ({List<String> problems, int climbs}) climbsFrom(int first) {
    final problems = <String>[];
    var climbs = 0;
    for (var rules = first; rules <= towerRulesLive; rules++) {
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
    return (problems: problems, climbs: climbs);
  }

  /// A climb as the game starts one now, on [rules].
  TowerRun started(int rules) => towerStart(
      seed: 1,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
      rules: rules);

  test(
      'a climb on every playable rules, the rules of v2.10.200 on, runs to '
      'its end and reads back at each choice', () {
    // The switches are the game's: a climb begun now plays the seven rules,
    // on any rules, and its save says so.
    for (var rules = towerRulesPlayable; rules <= towerRulesLive; rules++) {
      final run = started(rules);
      expect((
        run.skillFace,
        run.riskyGamble,
        run.presence,
        run.coinSink,
        run.calmFirst
      ), (
        true,
        true,
        true,
        true,
        true
      ), reason: 'rules $rules');
      final back = TowerRun.fromJson(
          jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
      expect((
        back.skillFace,
        back.riskyGamble,
        back.presence,
        back.coinSink,
        back.calmFirst
      ), (
        true,
        true,
        true,
        true,
        true
      ), reason: 'rules $rules, read back');
    }
    expect(towerClansOpenOn && towerClanRankOn, isTrue);
    final played = climbsFrom(towerRulesPlayable);
    expect(played.climbs, (towerRulesLive - towerRulesPlayable + 1) * 24);
    expect(played.problems, isEmpty,
        reason: '\n${played.problems.take(12).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 3)));

  // NEEDS THE OFF BRANCH (see 3 in the header): the seven switches off for
  // these climbs only, put back whatever happens.
  test(
      'an old save, begun before v2.10.200, on every rules from 1 runs to '
      'its end and reads back at each choice', () {
    towerSkillFaceOverride = false;
    towerRiskyGambleOverride = false;
    towerPresenceOverride = false;
    towerCoinSinkOverride = false;
    towerCalmFirstOverride = false;
    towerClansOpenOverride = false;
    towerClanRankOverride = false;
    try {
      // The save of such a climb names none of the seven rules, and reads
      // back with all of them off whatever the game's switches say.
      final old = started(towerRulesLive).toJson();
      for (final key in const [
        'skillFace',
        'riskyGamble',
        'presence',
        'coinSink',
        'calmFirst',
        'clanRanks'
      ]) {
        expect(old.containsKey(key), isFalse, reason: 'an old save has $key');
      }
      towerSkillFaceOverride = null;
      towerRiskyGambleOverride = null;
      towerPresenceOverride = null;
      towerCoinSinkOverride = null;
      towerCalmFirstOverride = null;
      final back = TowerRun.fromJson(
          jsonDecode(jsonEncode(old)) as Map<String, dynamic>);
      expect((
        back.skillFace,
        back.riskyGamble,
        back.presence,
        back.coinSink,
        back.calmFirst
      ), (
        false,
        false,
        false,
        false,
        false
      ), reason: 'an old save takes a rule of v2.10.200 as it loads');
      expect(back.clanRanks, isEmpty);
      towerSkillFaceOverride = false;
      towerRiskyGambleOverride = false;
      towerPresenceOverride = false;
      towerCoinSinkOverride = false;
      towerCalmFirstOverride = false;
      final played = climbsFrom(1);
      expect(played.climbs, towerRulesLive * 24);
      expect(played.problems, isEmpty,
          reason: '\n${played.problems.take(12).join('\n')}');
    } finally {
      towerSkillFaceOverride = null;
      towerRiskyGambleOverride = null;
      towerPresenceOverride = null;
      towerCoinSinkOverride = null;
      towerCalmFirstOverride = null;
      towerClansOpenOverride = null;
      towerClanRankOverride = null;
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
