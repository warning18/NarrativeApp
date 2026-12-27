import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;
import 'support/tower_data.dart';

// A simulator job (#1842): the rounds the hero loses to a stun or a freeze.
// Skipped unless RN is set. RC calling (or any: drawn by the seed), RU all/none, RDESC 1 for descents, RHEAT the Heat (0),
// RG 1 for the proposed rule (no two lost rounds in a row), RH and RD the
// foes' health and damage times from floor RF (6) on, RS first seed,
// RN count, ROUT out file (one line, raw counts, so files add up).
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('stun job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    simStunGuard = e['RG'] == '1';
    // RH=calling: one number per calling, as proposed.
    final perCalling = e['RH'] == 'calling';
    simCounterByCalling = perCalling
        ? const {
            'warrior': 1.02,
            'mage': 1.03,
            'rogue': 1.01,
            'cleric': 1.03,
            'ranger': 1.01,
          }
        : const {};
    simCounterHealth = perCalling ? 1 : double.parse(e['RH'] ?? '1');
    simCounterDamage = double.parse(e['RD'] ?? '1');
    simCounterFrom = int.parse(e['RF'] ?? '6');
    var wins = 0, floors = 0, rounds = 0, lost = 0;
    var any = 0, two = 0, three = 0, longest = 0, deaths = 0, deathsTwo = 0;
    String? header;
    for (var s = s0; s < s0 + n; s++) {
      var runLost = 0, runMax = 0, streak = 0, fightMax = 0;
      var lastFightMax = 0;
      simOnHeroRound = (round, isLost) {
        if (round == 1) streak = fightMax = 0;
        rounds++;
        streak = isLost ? streak + 1 : 0;
        if (isLost) runLost++;
        fightMax = max(fightMax, streak);
        runMax = max(runMax, streak);
      };
      final run = playTowerRun(
          seed: s,
          data: data,
          professionId: e['RC'] == 'any' ? null : e['RC'],
          rules: towerRulesLive,
          descent: e['RDESC'] == '1',
          heat: int.parse(e['RHEAT'] ?? '0'),
          progress: e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress(),
          onFight: (r, f) => lastFightMax = fightMax);
      header ??= 'rules ${run.rules} heat ${run.heat} descent ${run.isDescent} '
          'guard $simStunGuard health ${perCalling ? 'calling' : simCounterHealth} '
          'damage $simCounterDamage from $simCounterFrom unlocks ${e['RU']} calling ${e['RC']} '
          'seeds $s0..${s0 + n - 1}';
      lost += runLost;
      floors += run.floor;
      longest = max(longest, runMax);
      if (runLost > 0) any++;
      if (runMax >= 2) two++;
      if (runMax >= 3) three++;
      if (run.status == TowerStatus.won) {
        wins++;
      } else {
        deaths++;
        if (lastFightMax >= 2) deathsTwo++;
      }
    }
    simOnHeroRound = null;
    simStunGuard = false;
    simCounterHealth = simCounterDamage = 1;
    simCounterFrom = 6;
    simFoeHealthNow = 1;
    simCounterByCalling = const {};
    File(e['ROUT']!).writeAsStringSync(
        '$header | n $n wins $wins floors $floors rounds $rounds lost $lost '
        'any $any two $two three $three longest $longest deaths $deaths '
        'deathsTwo $deathsTwo\n');
  });
}
