import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart'
    show TowerGearFallback, debugGearFallback, towerGearPouchFallback;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;
import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepClimb;

// A simulator job for the study of QA's docs/qa/descent-540.md: the
// simulator's fight brought in line with the app's (sim_combat.dart's
// simEchoFaces, simMomentum, simWardBite, simBonusRolls). Skipped unless RN
// is set. RAPP: the behaviours on, any of 'echo,momentum,ward,bonus' (or
// 'all'); RU none/all, RC a calling (any by default), RDESC 1 for descents,
// RCAREFUL greedy/spell for the careful player's sweep (every unlock, RC's
// calling), RS first seed, RN count, ROUT out file. One line a climb: seed,
// won, floor reached.
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('app fight job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final on = (e['RAPP'] ?? 'all').split(',').toSet();
    bool want(String k) => on.contains('all') || on.contains(k);
    simEchoFaces = want('echo');
    simMomentum = want('momentum');
    simWardBite = want('ward');
    simBonusRolls = want('bonus');
    towerGearPouchFallback = switch (e['RGPF']) {
      '0' => TowerGearFallback.none,
      'd' => TowerGearFallback.down,
      _ => TowerGearFallback.up,
    };
    debugGearFallback.clear();
    // The oaths' numbers for a tuning run: ROATHNUM 'key=a,b,c/key=n'.
    for (final part in (e['ROATHNUM'] ?? '').split('/')) {
      if (!part.contains('=')) continue;
      final [key, value] = part.split('=');
      final v = value.split(',').map(num.parse).toList();
      void ints(List<int> l) {
        for (var i = 0; i < 3; i++) {
          l[i] = v[i].toInt();
        }
      }

      switch (key) {
        case 'dominion':
          ints(oathDominionAttack);
        case 'allhits':
          oathDominionAllHits = v[0] != 0;
        case 'compactcost':
          oathCompactCost = OathCompactCost.values[v[0].toInt()];
        case 'dombl':
          oathDominionBlockShare = v[0].toDouble();
        case 'domcost':
          oathDominionCost = OathDominionCost.values[v[0].toInt()];
        case 'dieattwo':
          oathDieAtTwo = v[0] != 0;
        case 'rolls':
          oathDominionRollsLess = v[0].toInt();
        case 'vigil':
          ints(oathVigilHeal);
        case 'hitless':
          oathVigilHitLess = v[0].toInt();
        case 'compact':
          for (var i = 0; i < 3; i++) {
            oathCompactThorns[i] = v[i].toDouble();
          }
        case 'compacthitless':
          oathCompactHitLess = v[0].toInt();
        case 'healshare':
          oathCompactHealShare = v[0].toDouble();
        case 'mire':
          ints(oathMirePoison);
        case 'cgain':
          oathCompactGain = OathCompactGain.values[v[0].toInt()];
        case 'cstore':
          oathCompactStoreShare = [for (final x in v.take(3)) x.toDouble()];
          oathCompactRiposteShare = [...oathCompactStoreShare];
        case 'cburst':
          oathCompactBurstAt = [for (final x in v.take(3)) x.toInt()];
        case 'mirecap':
          oathMireStackCap = v[0].toInt();
        case 'vigilcost':
          oathVigilHitLessByLevel = [for (final x in v.take(3)) x.toInt()];
        case 'mirefoeturns':
          oathMireFoeTurns = v[0].toInt();
        case 'domskill':
          oathDominionSkill = [for (final x in v.take(3)) x.toInt()];
        case 'nooaths':
          debugNoOaths = v[0] != 0;
        case 'mireturns':
          oathMirePoisonTurns = v[0].toInt();
        case 'mirestart':
          oathMireStartPoison = v[0].toInt();
        case 'crowsrate':
          oathCrowsRate = v[0].toInt();
        case 'crowsholds':
          ints(oathCrowsHolds);
        case 'penpower':
          ints(oathPenitentsPower);
        case 'penhealth':
          oathPenitentsHealth = v[0].toInt();
        case 'pendiscount':
          ints(oathPenitentsDiscount);
        case 'pengain':
          oathPenitentsGain = OathPenitentsGain.values[v[0].toInt()];
        case 'penfree':
          oathPenitentsFreeSpells = v[0].toInt();
      }
    }
    debugOathParts = switch (e['ROATH']) {
      'gain' => TowerOathParts.gainOnly,
      'cost' => TowerOathParts.costOnly,
      'none' => TowerOathParts.none,
      _ => TowerOathParts.both,
    };
    final careful = e['RCAREFUL'];
    if (careful != null) simSpellFirst = true;
    final out = StringBuffer();
    try {
      for (var s = s0; s < s0 + n; s++) {
        if (careful != null) {
          final climb = sweepClimb(
              s, 0, careful, 'all', towerAllUnlocked, e['RC']!, data, false);
          out.writeln('$s ${climb['status'] == 'won' ? 1 : 0} '
              '${climb['floorReached']}');
        } else {
          final run = playTowerRun(
              seed: s,
              data: data,
              professionId:
                  e['RC'] == null || e['RC'] == 'any' ? null : e['RC'],
              descent: e['RDESC'] == '1',
              rules: int.parse(e['RRULES'] ?? '$towerRulesLive'),
              clanId: e['RCLAN'],
              progress:
                  e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress());
          const keys = [
            'fights', 'rounds', 'dealt', 'taken', //
            'gainActs', 'gainAmt', 'costActs', 'costAmt',
          ];
          out.writeln('$s ${run.status == TowerStatus.won ? 1 : 0} '
              '${run.floorReached}'
              '${e['RSTATS'] == '1' ? ' ${run.mainClanId.isEmpty ? '-' : run.mainClanId} ${keys.map((k) => debugOathStats[k] ?? 0).join(' ')}' : ''}');
          debugOathStats.clear();
        }
      }
    } finally {
      simEchoFaces = simMomentum = simWardBite = simBonusRolls = true;
      simSpellFirst = false;
    }
    out.writeln(
        '# ${debugSimAppFight.entries.map((x) => '${x.key}=${x.value}').join(' ')}');
    out.writeln('# oathhits ${debugOathHits['hits'] ?? 0} '
        '${debugOathHits['atOne'] ?? 0}');
    out.writeln(
        '# gf ${debugGearFallback.entries.map((x) => '${x.key}=${x.value}').join(' ')}');
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
