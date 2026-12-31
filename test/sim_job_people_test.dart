import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart'
    show
        debugPeopleRanger,
        debugPeopleRogue,
        debugRogueVoidEdge,
        debugRogueVowMode,
        debugRogueWorth;
        debugPeopleRanger,
        debugPeopleRogue,
        debugRogueVowMode,
        debugRogueVoidEdge,
        debugRogueWorth;
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/sim_combat.dart' as sim
    show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;

import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepClimb;

// A simulator job for the peoples' skills (rules 39, people_core.dart).
// Skipped unless RN is set. RR the rules (live by default), RC a calling and
// RRACE a race (any by default), RU none/all, RDESC 1 for descents,
// RCAREFUL greedy/spell for the careful player's sweep (every unlock, RC's
// calling), RS first seed, RN count, ROUT out file. One line a climb: seed,
// won, floor reached, race, calling; the rules' counts last, as a comment.
void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('people job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final rules = int.parse(e['RR'] ?? '$towerRulesLive');
    final careful = e['RCAREFUL'];
    if (careful != null) simSpellFirst = true;
    sim.debugPeopleStats.clear();
    // RRANGER=1: the ranger's people skills on (their switch is off).
    debugPeopleRanger = e['RRANGER'] == '1';
    // RROGUE=1: the rogue's people skills on; RVOW its vow mode (0, 1, 2);
    // RVEDGE=1 the voidkin's blow may be the Edge strike; RRWORTH the bot's
    // weight; RSET=id:mod:mult,... a skill's numbers.
    debugPeopleRogue = e['RROGUE'] == '1';
    debugRogueVowMode = int.parse(e['RVOW'] ?? '0');
    debugRogueVoidEdge = e['RVEDGE'] == '1';
    if (e['RRWORTH'] case final v?) debugRogueWorth = double.parse(v);
    for (final part in (e['RSET'] ?? '').split(',')) {
      final f = part.split(':');
      if (f.length != 3) continue;
      final m = Map<String, dynamic>.from(data.skills[f[0]] as Map);
      m['damageMod'] = int.parse(f[1]);
      m['damageMultiplier'] = double.parse(f[2]);
      data.skills[f[0]] = m;
    }
    final out = StringBuffer();
    try {
      for (var s = s0; s < s0 + n; s++) {
        if (careful != null) {
          final climb = sweepClimb(
              s, 0, careful, 'all', towerAllUnlocked, e['RC']!, data, false,
              rules: rules);
          out.writeln('$s ${climb['status'] == 'won' ? 1 : 0} '
              '${climb['floorReached']} - ${e['RC']}');
        } else {
          final run = playTowerRun(
              seed: s,
              data: data,
              raceId: e['RRACE'],
              professionId:
                  e['RC'] == null || e['RC'] == 'any' ? null : e['RC'],
              descent: e['RDESC'] == '1',
              rules: rules,
              progress:
                  e['RU'] == 'all' ? towerAllUnlocked : const TowerProgress());
          out.writeln('$s ${run.status == TowerStatus.won ? 1 : 0} '
              '${run.floorReached} ${run.raceId} ${run.professionId}');
        }
      }
    } finally {
      simSpellFirst = false;
    }
    out.writeln('# people ${sim.debugPeopleStats}');
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
