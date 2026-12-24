// QA guard for the Tower's fight page, where the foes face the player: every
// foe a climb of the Tower or the Green Descent can meet has a picture seen
// from the front (White Soldier and Wreck Scavenger stood sideways, 24
// December 2026), or is a giant with a page of its own.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show colossusPageOf;

import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

void main() {
  test('every foe of the Tower and the Descent has a front view', () {
    final data = towerDataFromAssets();
    final met = <String, String>{};
    for (final descent in [false, true]) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        for (var seed = 1; seed <= 30; seed++) {
          playTowerRun(
              seed: seed,
              data: data,
              professionId: calling,
              progress: towerAllUnlocked,
              descent: descent,
              pouchChoice: sweepPouchChoice,
              onFight: (run, _) {
                for (final id in towerFloorOf(run, data).enemyIds) {
                  met.putIfAbsent(
                      id,
                      () => '${descent ? 'Descent' : 'Tower'}, '
                          'floor ${run.floor}');
                }
              });
        }
      }
    }
    expect(met.length, greaterThan(20), reason: 'the climbs met few foes');
    bool front(String id) => [
          'assets/visuals/foes_front/${id}_south.png',
          'assets/visuals/boss_south/$id.png',
          'assets/visuals/descent/foes/${id}_south.png',
        ].any((path) => File(path).existsSync());
    expect({
      for (final e in met.entries)
        if (!front(e.key) &&
            colossusPageOf(e.key, tower: true, foes: 1) == null)
          e.key: e.value,
    }, isEmpty, reason: 'these foes have no picture seen from the front');
  });
}
