import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentStartAsApp;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;
import 'support/tower_data.dart';

// A simulator job for rules 34, the stun rule (#1842): plays the live rules,
// so its wins must be those of the measure on the same seeds
// (claude/core-2-stun-measure, RG=1 RH=calling). Skipped unless RN is set.
// RC calling (or any), RU all/none, RR rules (the live ones), RDESC 1 for
// descents, RHEAT the Heat, RS first seed, RN count, ROUT out file.
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('descent start job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    descentStartAsApp = e['RAPP'] == '1';
    var wins = 0, floors = 0;
    String? header;
    for (var s = s0; s < s0 + n; s++) {
      final run = playTowerRun(
          seed: s,
          data: data,
          professionId: e['RC'] == 'any' ? null : e['RC'],
          rules: int.parse(e['RR'] ?? '$towerRulesLive'),
          heat: int.parse(e['RHEAT'] ?? '0'),
          descent: e['RDESC'] == '1',
          progress:
              e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress());
      header ??=
          'app ${e['RAPP']} gate ${run.descentGate} treasure ${run.treasureRule} '
          'heat ${run.heat} descent ${run.isDescent} unlocks ${e['RU']} '
          'calling ${e['RC']} seeds $s0..${s0 + n - 1}';
      floors += run.floor;
      if (run.status == TowerStatus.won) wins++;
    }
    File(e['ROUT']!)
        .writeAsStringSync('$header | n $n wins $wins floors $floors\n');
  });
}
