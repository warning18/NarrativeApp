// QA: how fast can a Tower climb be (docs/qa/tower-speed-*.md). Inert without
// TOWER_SPEED_OUT=<file.csv>; then it plays seeds x {no unlocks, every unlock}
// x policies on the live rules (Heat 0) and writes one CSV row a climb with
// what a climb is made of: the rounds and fights, the tables and what was
// taken, the pouch steps, the table rerolls, the events met. The minutes are
// computed afterwards (tool/qa_tower_speed_report.py), so the time model can
// change without a new run.
//
// TOWER_SPEED_COUNT (2000), TOWER_SPEED_FIRST (1), TOWER_SPEED_POUCH
// (live | on | off), TOWER_SPEED_POLICIES (all), TOWER_SPEED_PLAYER (the
// climb's player: in the headless fight the hero's dice are the bot's own, so
// the policies change what happens OUTSIDE the fights: the cards taken, the
// rerolls and boons bought, the pouch opened).
//
// Policies: base (the bot's own, rerolls and boons on), nore (its cards, no
// rerolls and no boon bought), first (the first card of every table), speed
// (the first card that is not a gamble, the first pouch, no rerolls), refuse
// (no card ever), skip_<kind>[+<kind>...] (the bot's own, but a table whose
// pick is one of those kinds is refused).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

const _header =
    'seed,pouch,unlocks,policy,calling,race,status,floor,rounds,'
    'fights,tables_lu,tables_loot,taken,refused,stat_taken,gear_taken,'
    'purse_taken,gamble_taken,pouch_steps,table_rerolls,ev_check,ev_rival,'
    'ev_shortcut,ev_shortcut_declined,ev_parley_talked,ev_parley,'
    'ev_bargain,ev_store,store_buys,coins_earned,decisions';

SweepCustomPick? _custom(String policy) {
  bool nonGamble(TowerReward c) =>
      c.kind != TowerRewardKind.gamble && c.kind != TowerRewardKind.clanOath;
  switch (policy) {
    case 'first':
      return (run, hero, data, bot) => run.offer.isEmpty ? null : 0;
    case 'speed':
      return (run, hero, data, bot) {
        final i = run.offer.indexWhere(nonGamble);
        return i >= 0 ? i : null;
      };
    case 'refuse':
      return (run, hero, data, bot) => null;
  }
  if (policy.startsWith('skip_')) {
    final kinds = policy.substring(5).split('+');
    return (run, hero, data, bot) {
      if (bot == null || bot < 0 || bot >= run.offer.length) return bot;
      return kinds.contains(run.offer[bot].kind.name) ? null : bot;
    };
  }
  return null;
}

void main() {
  final out = Platform.environment['TOWER_SPEED_OUT'];
  if (out == null || out.isEmpty) {
    test('the Tower speed sweep runs only with TOWER_SPEED_OUT', () {});
    return;
  }
  final first = int.parse(sweepEnv('TOWER_SPEED_FIRST', '1'));
  final count = int.parse(sweepEnv('TOWER_SPEED_COUNT', '2000'));
  final pouch = sweepEnv('TOWER_SPEED_POUCH', 'live');
  final policies = sweepEnv(
    'TOWER_SPEED_POLICIES',
    'base,nore,first,speed,refuse,skip_statPick,skip_gear,skip_bundle,'
        'skip_purse,skip_gamble,skip_spell,skip_purse+gamble,'
        'skip_purse+gamble+statPick',
  ).split(',');
  switch (pouch) {
    case 'on':
      towerPouchOverride = true;
      towerLootPouchOverride = true;
    case 'off':
      towerPouchOverride = false;
  }
  final data = towerDataFromAssets();
  // TOWER_SPEED_TRACE=<seed>:<unlocks>:<policy>: the one climb's whole record
  // (offers, fights, events) as JSON in [out], instead of the sweep.
  final trace = Platform.environment['TOWER_SPEED_TRACE'];
  if (trace != null && trace.isNotEmpty) {
    test('one climb, traced', () {
      final parts = trace.split(':');
      final seed = int.parse(parts[0]);
      final unlocks = parts[1];
      final policy = parts[2];
      final progress = unlocks == 'all'
          ? towerAllUnlocked
          : const TowerProgress();
      final callings = progress.professions.toList()..sort();
      final custom = _custom(policy);
      sweepPouchChoice = const {'first', 'speed', 'refuse'}.contains(policy)
          ? (run, pouches, bot) => 0
          : null;
      final rec = sweepClimb(
        seed,
        0,
        custom == null ? 'greedy' : 'custom',
        unlocks,
        progress,
        callings[seed % callings.length],
        data,
        false,
        coins: policy == 'base' ? TowerBotCoins.full : TowerBotCoins.stall,
        custom: custom,
      );
      File(out)
          .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(rec));
    });
    return;
  }
  test('the Tower speed sweep', () {
    final sink = File(out)..createSync(recursive: true);
    sink.writeAsStringSync('$_header\n');
    final lines = StringBuffer();
    var rows = 0;
    for (var seed = first; seed < first + count; seed++) {
      for (final unlocks in const ['none', 'all']) {
        final progress = unlocks == 'all'
            ? towerAllUnlocked
            : const TowerProgress();
        final callings = progress.professions.toList()..sort();
        final calling = callings[seed % callings.length];
        for (final policy in policies) {
          final custom = _custom(policy);
          // The first pouch, without weighing them, for the fast policies.
          sweepPouchChoice = const {'first', 'speed', 'refuse'}.contains(policy)
              ? (run, pouches, bot) => 0
              : null;
          final rec = sweepClimb(
            seed,
            0,
            custom == null ? 'greedy' : 'custom',
            unlocks,
            progress,
            calling,
            data,
            false,
            coins: policy == 'base' ? TowerBotCoins.full : TowerBotCoins.stall,
            custom: custom,
          );
          if (rec['error'] != null) {
            throw StateError('seed $seed $policy $unlocks: ${rec['error']}');
          }
          lines.writeln(_row(seed, pouch, unlocks, policy, rec));
          rows++;
        }
      }
      if (lines.length > 1 << 20) {
        sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
        lines.clear();
      }
    }
    sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
    // ignore: avoid_print
    print('SPEED $rows climbs');
  }, timeout: const Timeout(Duration(minutes: 90)));
}

String _row(
  int seed,
  String pouch,
  String unlocks,
  String policy,
  Map<String, dynamic> rec,
) {
  final fights = (rec['fights'] as List).cast<Map<String, dynamic>>();
  final offers = (rec['offers'] as List).cast<Map<String, dynamic>>();
  final records = (rec['records'] as List).cast<Map<String, dynamic>>();
  var lu = 0, loot = 0, taken = 0, refused = 0;
  var stat = 0, gear = 0, purse = 0, gamble = 0, pouchSteps = 0;
  for (final o in offers) {
    if (o['table'] == 'levelUp') lu++;
    if (o['table'] == 'loot') loot++;
    if (o['dealt'] != null) pouchSteps++;
    final took = o['took'];
    if (took == null) {
      refused++;
    } else {
      taken++;
      if (took == 'statPick') stat++;
      if (took == 'gear') gear++;
      if (took == 'purse') purse++;
      if (took == 'gamble') gamble++;
    }
  }
  int ev(bool Function(Map<String, dynamic>) f) => records.where(f).length;
  final rounds = fights.fold<int>(0, (a, f) => a + (f['rounds'] as int));
  final buys = records
      .where((e) => e['event'] == 'store')
      .fold<int>(0, (a, e) => a + (e['bought'] as List).length);
  return [
    seed,
    pouch,
    unlocks,
    policy,
    rec['calling'],
    rec['race'],
    rec['status'],
    rec['floorReached'],
    rounds,
    fights.length,
    lu,
    loot,
    taken,
    refused,
    stat,
    gear,
    purse,
    gamble,
    pouchSteps,
    rec['rerolls'],
    ev((e) => e['event'] == 'check'),
    ev((e) => e['event'] == 'rival'),
    ev((e) => e['event'] == 'shortcut' && e['taken'] == true),
    ev((e) => e['event'] == 'shortcut' && e['taken'] != true),
    ev((e) => e['event'] == 'parley' && e['talked'] == true),
    ev((e) => e['event'] == 'parley'),
    ev((e) => e['event'] == 'bargain'),
    ev((e) => e['event'] == 'store'),
    buys,
    rec['coinsEarned'],
    rec['decisions'],
  ].join(',');
}
