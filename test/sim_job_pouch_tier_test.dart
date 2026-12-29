import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentNodeOf;
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'support/tower_data.dart';

// A simulator job for the "better pouch" look: one line a loot table the
// bot meets with pouches: the seed, the calling, descent (1/0), the floor
// (a Descent's depth), the table's tier, then each pouch's kind and the
// tier it deals at (towerPouchDealtTierOf; '-' for none). Skipped unless
// RN is set. RU none / all, RDESC 1 for descents, RS first seed, ROUT.
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('pouch tier job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final out = StringBuffer();
    for (var s = s0; s < s0 + n; s++) {
      playTowerRun(
          seed: s,
          data: data,
          descent: e['RDESC'] == '1',
          progress: e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress(),
          pouchChoice: (run, pouches, bot) {
            if (pouches.isEmpty || pouches.first.kind == TowerPouchKind.clan) {
              return bot;
            }
            final where =
                run.isDescent ? (descentNodeOf(run)?.depth ?? 0) : run.floor;
            out.writeln('$s ${run.professionId} ${run.isDescent ? 1 : 0} '
                '$where ${pouches.first.tier} '
                '${[
              for (final p in pouches)
                '${p.kind.name}:${towerPouchDealtTierOf(run, p) ?? '-'}'
            ].join(' ')}');
            return bot;
          });
    }
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
