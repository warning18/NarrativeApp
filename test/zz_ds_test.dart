import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/sim_combat.dart'
    show simSkillExtras, debugSimExtras;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'support/tower_data.dart';

// RC calling|any, RU all|none, RD 1 descent, RS/RN seeds, RX 1 extras,
// RG 1 guardian pay, RSKY 1 descent sky, RDS "18:1.3,24:1.4", RP perks.
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('ds', timeout: Timeout.none, () {
    simSkillExtras = e['RX'] == '1';
    descentSkyStudy = e['RSKY'] == '1';
    if (e['RG'] == '1' || e['RG'] == '2') {
      towerRewardKindOverride = (d) => switch (d) {
            6 || 18 => TowerFloorKind.warden,
            12 || 24 => TowerFloorKind.boss,
            _ => TowerFloorKind.fight,
          };
    }
    // Perks at the guardians, the cards' rarity as today.
    if (e['RG'] == '2') towerRarityKindOverride = (d) => towerBudgetOf(d).kind;
    final ds = e['RDS'] ?? '';
    if (ds.isNotEmpty) {
      descentDepthScale = {
        for (final part in ds.split(','))
          int.parse(part.split(':')[0]): double.parse(part.split(':')[1]),
      };
    }
    final perks = (e['RP'] ?? '').isEmpty ? null : e['RP']!.split(',');
    final out = File(e['ROUT']!).openWrite();
    final from = int.parse(e['RS'] ?? '1'), n = int.parse(e['RN'] ?? '8000');
    final rc = e['RC'];
    final progress =
        e['RU'] == 'none' ? const TowerProgress() : towerAllUnlocked;
    for (var s = from; s < from + n; s++) {
      final r = playTowerRun(
          seed: s,
          data: data,
          progress: progress,
          professionId: rc == null || rc == 'any' ? null : rc,
          heat: 0,
          perks: perks,
          descent: e['RD'] == '1');
      out.writeln(
          '$s ${r.status == TowerStatus.won ? 1 : 0} ${r.floorReached} ${r.professionId}');
    }
    out.writeln('# extras $debugSimExtras');
    return out.close();
  });
}
