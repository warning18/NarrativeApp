import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive, towerUnlocks;
import 'support/tower_data.dart';

// A simulator job for rules 36, the encounter memory
// (docs/simulation/encounter-memory.md): series of RG (20) games a player,
// the record's memory carried from one to the next (TowerProgress.afterRun),
// nothing else of the record (its unlocks, kills and best floor stay those
// of RU). One line a game: the seed, won or not, the floor reached, then
// what it showed (TowerRun.seen). Skipped unless RN is set. RU new / mid /
// all, RC a calling (any by default), RDESC 1 for descents, RR rules (the
// live ones; 35 for none), RS first seed, RN count, ROUT out file.
TowerProgress _progressOf(String? u) => switch (u) {
      'all' => towerAllUnlocked,
      // An average player: the unlocks of 20 marks or less, best floor 14.
      'mid' => TowerProgress(unlocked: {
          for (final u in towerUnlocks)
            if (u.cost <= 20) u.id
        }, bestFloor: 14),
      _ => const TowerProgress(),
    };

void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('memory job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final perPlayer = int.parse(e['RG'] ?? '20');
    final base = _progressOf(e['RU']);
    var progress = base;
    final out = StringBuffer();
    for (var s = s0; s < s0 + n; s++) {
      if ((s - s0) % perPlayer == 0) progress = base;
      final run = playTowerRun(
          seed: s,
          data: data,
          professionId: e['RC'] == null || e['RC'] == 'any' ? null : e['RC'],
          rules: int.parse(e['RR'] ?? '$towerRulesLive'),
          descent: e['RDESC'] == '1',
          progress: progress);
      final after = progress.afterRun(run);
      progress = base.copyWith(
          memorySince: after.memorySince, memoryMet: after.memoryMet);
      final won = run.status == TowerStatus.won ? 1 : 0;
      out.writeln('$s $won ${run.floorReached} '
          '${(run.seen.toList()..sort()).join(' ')}');
    }
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
