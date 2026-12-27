import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

// A simulator job for the rules 33 measure (docs/simulation/elite-told.md),
// skipped unless RN is set. RC calling (or any), RU all/none, RR rules,
// RDESC 1 for descents, RCOUNT 1 to count the rank cards, RS first seed,
// RN count, ROUT out file. The out file's first line and the log say the
// rules and the rank floor the runs played, so a job on the wrong code
// shows it.
//
//   RC=mage RU=all RR=33 RS=1 RN=1000 ROUT=/tmp/m.txt \
//     flutter test test/sim_job_elite_told_test.dart
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test(
    'elite told job',
    timeout: Timeout.none,
    skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false,
    () {
      final n = int.parse(e['RN']!);
      final s0 = int.parse(e['RS'] ?? '1');
      final rules = int.parse(e['RR']!);
      final calling = e['RC'] == 'any' ? null : e['RC'];
      var tableRanks = 0, tableEmpty = 0, takenRanks = 0, takenEmpty = 0;
      var wins = 0, floors = 0, elites = 0, eliteLost = 0, fights = 0;
      final out = StringBuffer();
      String? header;
      for (var s = s0; s < s0 + n; s++) {
        final run = playTowerRun(
          seed: s,
          data: data,
          professionId: calling,
          rules: rules,
          descent: e['RDESC'] == '1',
          progress: e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress(),
          onTable: e['RCOUNT'] != '1'
              ? null
              : (r, i) {
                  final ranks = [
                    for (final c in r.offer)
                      if (c.kind == TowerRewardKind.rankUp) c.id,
                  ];
                  if (ranks.isEmpty) return;
                  final view = towerHeroView(r, towerHeroOf(r, data));
                  for (final id in ranks) {
                    tableRanks++;
                    if (!towerRankGains(id, view, data.skills)) tableEmpty++;
                  }
                  if (i != null &&
                      i < r.offer.length &&
                      r.offer[i].kind == TowerRewardKind.rankUp) {
                    takenRanks++;
                    if (!towerRankGains(r.offer[i].id, view, data.skills)) {
                      takenEmpty++;
                    }
                  }
                },
          onFight: (r, f) {
            fights++;
            if (f.elite && !f.elitePack && !f.shortcut) {
              elites++;
              if (!f.won) eliteLost++;
            }
          },
        );
        if (header == null) {
          header =
              '# rules ${run.rules} rankFloor ${run.rankFloor} '
              'eliteTold ${run.eliteTold} descent ${run.isDescent} '
              'calling ${calling ?? 'any'} unlocks ${e['RU']} seeds $s0..${s0 + n - 1}';
          out.writeln(header);
          // ignore: avoid_print
          print(header);
        }
        final won = run.status == TowerStatus.won;
        if (won) wins++;
        floors += run.floor;
        out.writeln('$s ${won ? 1 : 0} ${run.floor} ${run.professionId}');
      }
      File(e['ROUT']!).writeAsStringSync(
        '$out# wins $wins of $n = ${(100 * wins / n).toStringAsFixed(2)}% '
        'avgFloor ${(floors / n).toStringAsFixed(2)} fights $fights '
        'elites $elites eliteLost $eliteLost tableRanks $tableRanks tableEmpty $tableEmpty takenRanks $takenRanks takenEmpty $takenEmpty\n',
      );
    },
  );
}
