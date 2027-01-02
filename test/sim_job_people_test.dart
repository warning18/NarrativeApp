import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/goblin_device.dart';
import 'package:narrative_data_app/combat/goblin_machine.dart';
import 'package:narrative_data_app/data/sim_combat.dart';
import 'package:narrative_data_app/data/sim_combat.dart' as sim
    show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_goblin_offers.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart' show towerHeroOf;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;

import 'support/goblin_devices.dart';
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
    // RSET=id:mod:mult,...: a skill's numbers.
    for (final part in (e['RSET'] ?? '').split(',')) {
      final f = part.split(':');
      if (f.length != 3) continue;
      final m = Map<String, dynamic>.from(data.skills[f[0]] as Map);
      m['damageMod'] = int.parse(f[1]);
      m['damageMultiplier'] = double.parse(f[2]);
      data.skills[f[0]] = m;
    }
    // The goblin's machine (rules 40): RGAT the parts the bot fires at, RGMAX
    // the most, RGCUT the risk off, RGREAD=0 a bot that
    // reads nothing, RGAT=9 by the situation, RGN the numbers
    // (risk=0/5/...;hammer=...; an unnamed list keeps the first figure).
    if (e['RGAT'] != null) simGoblinFireAt = int.parse(e['RGAT']!);
    if (e['RGAT'] == '9') simGoblinSituation = true;
    // RGOFF: the clans' cards dealt (ids, 'none'), RGCH their chance.
    if (e['RGMAX'] != null || e['RGCUT'] != null) {
      simGoblinKit = GoblinKit(
          maxParts: int.parse(e['RGMAX'] ?? '$goblinMaxParts'),
          steadyHands: int.parse(e['RGCUT'] ?? '0'));
    }
    if (e['RGOFF'] != null) {
      towerGoblinOffersOnly = e['RGOFF']!.split(',').toSet();
    }
    if (e['RGCH'] != null) towerGoblinOfferChance = double.parse(e['RGCH']!);
    if (e['RGREAD'] == '0') simGoblinReads = false;
    if (e['RGN'] != null) {
      final set = {
        for (final part in e['RGN']!.split(';'))
          part.split('=').first: [
            for (final v in part.split('=').last.split('/')) int.parse(v),
          ],
      };
      final was = e['RGFIRST'] == '1' ? goblinFirstNumbers : goblinNumbers;
      goblinNumbers = GoblinNumbers(
        risk: set['risk'] ?? was.risk,
        hammer: set['hammer'] ?? was.hammer,
        arrow: set['arrow'] ?? was.arrow,
        stink: set['stink'] ?? was.stink,
        heal: set['heal'] ?? was.heal,
        ink: set['ink'] ?? was.ink,
        spell: set['spell'] ?? was.spell,
        weaken: set['weaken']?.first ?? was.weaken,
        hurt: set['hurt'] ?? was.hurt,
        inkLost: set['inkLost'] ?? was.inkLost,
      );
    }
    if (e['RDEV'] != null) devicesFromSpec(data.skills, e['RDEV']!);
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
              '${run.floorReached} ${run.raceId} ${run.professionId} '
              '${towerHeroOf(run, data).unlockedSkillIds.any((id) => goblinDeviceOf(data.skills[id]) != null) ? 1 : 0}');
        }
      }
    } finally {
      simSpellFirst = false;
    }
    out.writeln('# people ${sim.debugPeopleStats}');
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
