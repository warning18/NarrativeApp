import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/sim_combat.dart'
    show simCounterByCalling, simCounterFrom, simCounterHealth, simStunGuard;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart'
    show descentGearStudy, descentTreasureDepth;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind, towerRulesLive;
import 'support/tower_data.dart';

// A simulator job (#1842, "after 12 depths the gear is still mostly +1"):
// what gear a climb wears and finds, by depth. Skipped unless RN is set.
// RC calling, RS first seed, RN count, RR rules (the live ones by default),
// RDESC 1 for descents, RU all/none, ROUT out file. RG the Descent's gear
// study (descentGearStudy: 0 as shipped, 1 the existing +2 and up let in,
// 2 the Descent's own pieces, 3 both).
//
// A piece's number is the larger of its armour and its attack: the "+1" of
// its card. WORN is read as the depth's fight is played, before that depth's
// own loot. FOUND is each gear card taken, by the depth it was taken on,
// a Treasure's apart. Raw counts, so files add up.
//
//   RC=mage RU=all RDESC=1 RS=1 RN=1000 ROUT=/tmp/mage-1.txt \
//     flutter test test/sim_job_descent_gear_test.dart
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  int numberOf(String id) {
    final m = data.items[id] as Map<String, dynamic>? ?? const {};
    int n(String k) => (m[k] as num?)?.toInt() ?? 0;
    return max(n('armor'), n('attackDamage'));
  }

  String rarityOf(String id) =>
      '${(data.items[id] as Map<String, dynamic>?)?['rarity'] ?? '?'}';

  test('descent gear job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final rules = int.parse(e['RR'] ?? '$towerRulesLive');
    final descent = e['RDESC'] == '1';
    descentGearStudy = int.parse(e['RG'] ?? '0');
    descentTreasureDepth = int.parse(e['RT'] ?? '7');
    descentStudyFoeScale = double.parse(e['RF'] ?? '1');
    descentStudyFoeFrom = int.parse(e['RFD'] ?? '1');
    // RSTUN 1: Core-2's stun rule (claude/core-2-stun-measure @0aa4c28c1),
    // no two lost rounds in a row, foes' health per calling from depth 6.
    final stun = e['RSTUN'] == '1';
    simStunGuard = stun;
    simCounterByCalling = stun
        ? {
            'warrior': 1.02,
            'mage': 1.03,
            'rogue': 1.01,
            'cleric': double.parse(e['RSC'] ?? '1.03'),
            'ranger': 1.01,
          }
        : const {};
    simCounterHealth = 1;
    simCounterFrom = 6;
    // By depth: fights read, then pieces worn by number (0, 1, 2, 3, 4+).
    final fights = <int, int>{}, wins = <String, int>{};
    final worn = <int, List<int>>{}, wornRare = <int, Map<String, int>>{};
    final found = <String, List<int>>{};
    List<int> row(Map<Object, List<int>> m, Object k) =>
        m[k] ??= List.filled(5, 0);
    String? header;
    for (var s = s0; s < s0 + n; s++) {
      final seen = <int>{};
      final run = playTowerRun(
          seed: s,
          data: data,
          professionId: e['RC'],
          rules: rules,
          descent: descent,
          progress: e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress(),
          onFight: (r, f) {
            if (!seen.add(f.floor)) return;
            fights[f.floor] = (fights[f.floor] ?? 0) + 1;
            for (final id in towerHeroOf(r, data).equippedItemIds) {
              row(worn, f.floor)[min(4, numberOf(id))]++;
              final rare = wornRare[f.floor] ??= {};
              rare[rarityOf(id)] = (rare[rarityOf(id)] ?? 0) + 1;
            }
          });
      header ??= '# rules ${run.rules} descent ${run.isDescent} '
          'decFixes ${run.decFixes} unlocks ${e['RU'] ?? 'none'} '
          'calling ${e['RC']} gear $descentGearStudy depth $descentTreasureDepth foes $descentStudyFoeScale from $descentStudyFoeFrom stun ${e['RSTUN'] ?? '0'} cleric ${e['RSC'] ?? '1.03'} '
          'seeds $s0..${s0 + n - 1}';
      wins['${run.status == TowerStatus.won}'] =
          (wins['${run.status == TowerStatus.won}'] ?? 0) + 1;
      final map = descent ? descentMapOfRun(run) : null;
      for (final MapEntry(key: depth, value: card) in run.loot.entries) {
        if (card.kind != TowerRewardKind.gear) continue;
        final chest = map != null &&
            depth >= 1 &&
            depth <= run.path.length &&
            map.nodes[run.path[depth - 1]]?.kind == DescentNodeKind.treasure;
        row(found, '${chest ? 'TREASURE' : 'FIGHT'} $depth')[
            min(4, numberOf(card.id))]++;
      }
    }
    final out = StringBuffer('$header\n# wins ${wins['true'] ?? 0} of $n\n'
        '# WORN depth fights | pieces of number 0 1 2 3 4+ | by rarity\n');
    for (final d in fights.keys.toList()..sort()) {
      out.writeln('WORN $d ${fights[d]} ${row(worn, d).join(' ')} '
          '${wornRare[d] ?? const {}}');
    }
    out.writeln('# FOUND kind depth | pieces of number 0 1 2 3 4+');
    for (final k in found.keys) {
      out.writeln('FOUND $k ${found[k]!.join(' ')}');
    }
    // ignore: avoid_print
    print(header);
    File(e['ROUT']!).writeAsStringSync('$out');
  });
}
