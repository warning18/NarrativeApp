// QA tool, not a guard: writes ready-made saves for the hand checks, each one
// step before what has to be looked at (a boss, three foes, a merge card, a
// clan's oath...), so that nobody climbs twenty floors to see it. The climbs
// are the bot's own, with their gear, skills and health as they were.
//
// QA_SAVES=<folder> [QA_SAVES_CALLINGS=warrior,mage] [QA_SAVES_SEEDS=60]
//   flutter test test/qa_tower_make_saves_test.dart
//
// QA_SAVES_PLAN=<file>: only the saves it lists, one a line, "<calling>
// <what> <seed>" (as an index.txt names them: "mage tower_boss15 1"). The
// climb of that seed first; when the bot no longer gets there (the rules have
// changed), the next seeds, up to 200 more, and the index says so. The five
// players' second round: docs/qa/players-round-two.txt.
//
// It writes <folder>/<name>/prefs.json, which qa_tower_hand_test.dart opens
// as it is (QA_HAND=<folder>/<name>), and <folder>/index.txt.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

void main() {
  final out = Platform.environment['QA_SAVES'];
  final env = Platform.environment;

  test('ready-made saves', () {
    final data = towerDataFromAssets();
    final callings =
        (env['QA_SAVES_CALLINGS'] ?? 'warrior,mage,rogue,cleric,ranger').split(
          ',',
        );
    final seeds = int.parse(env['QA_SAVES_SEEDS'] ?? '60');
    final planFile = env['QA_SAVES_PLAN'];
    final plan = planFile == null
        ? null
        : [
            for (final line in File(planFile).readAsLinesSync())
              if (line.trim().isNotEmpty && !line.startsWith('#'))
                line.trim().split(RegExp(r'\s+')),
          ];
    final index = File('$out/index.txt')..createSync(recursive: true);
    index.writeAsStringSync('');
    // What is played: every calling in both modes over the seeds, or one job
    // a line of the plan.
    final jobs = [
      if (plan == null)
        for (final calling in callings)
          (calling: calling, what: null as String?, first: 1, last: seeds)
      else
        for (final [calling, what, seed, ...] in plan)
          (
            calling: calling,
            what: what as String?,
            first: int.parse(seed),
            last: int.parse(seed) + 200,
          ),
    ];
    for (final job in jobs) {
      final calling = job.calling;
      final kept = <String>{};
      void keep(String what, TowerRun run, String why) {
        if (job.what != null && what != job.what) return;
        final name = '${calling}_$what';
        if (!kept.add(name)) return;
        final prefs = File('$out/$name/prefs.json')
          ..createSync(recursive: true);
        prefs.writeAsStringSync(
          jsonEncode({
            towerRunPrefsKey: jsonEncode(run.toJson()),
            towerMarksPrefsKey: jsonEncode({
              'marks': 50,
              'bestFloor': 30,
              'runs': 25,
              'wins': 1,
            }),
            'tutorial_enabled': false,
            'tower_inventory_hint_seen': true,
          }),
        );
        index.writeAsStringSync(
          '$name seed ${run.seed} ${run.isDescent ? 'depth' : 'floor'} '
          '${run.floor}: $why'
          '${job.what != null && run.seed != job.first ? ' (seed ${job.first} asked: not reached)' : ''}\n',
          mode: FileMode.append,
        );
      }

      for (final descent in [false, true]) {
        final mode = descent ? 'descent' : 'tower';
        if (job.what != null && !job.what!.startsWith(mode)) continue;
        // [run] when a fight is its next step (a descent takes the bot's way).
        void fightAhead(TowerRun run) {
          if (descentNeedsRoute(run)) {
            run = descentStep(run, towerBotWayOf(run, data).id);
          }
          if (run.status != TowerStatus.climbing ||
              run.pendingGear != null ||
              descentStopPending(run)) {
            return;
          }
          final floor = towerFloorOf(run, data);
          final foes = floor.enemyIds;
          final who = foes.join(', ');
          if (floor.kind != TowerFloorKind.fight) {
            keep('${mode}_boss${run.floor}', run, who);
          } else if (run.floor > 6) {
            keep('${mode}_${foes.length}foes', run, who);
            // The late floors' ordinary fights, seldom reached by hand.
            if (run.floor >= 16) keep('${mode}_late', run, who);
          }
        }

        for (var seed = job.first; seed <= job.last; seed++) {
          if (job.what != null && kept.isNotEmpty) break;
          playTowerRun(
            seed: seed,
            data: data,
            professionId: calling,
            progress: towerAllUnlocked,
            descent: descent,
            pouchChoice: sweepPouchChoice,
            choice: (run) {
              for (final (kind, what) in [
                (TowerRewardKind.fuse, 'merge'),
                (TowerRewardKind.clanOath, 'oath'),
              ]) {
                if (run.offer.any((c) => c.kind == kind)) {
                  keep(
                    '${mode}_$what',
                    run,
                    [for (final c in run.offer) c.kind.name].join(', '),
                  );
                }
              }
              final index = run.offer.isEmpty
                  ? null
                  : sweepBotIndex(run, towerHeroOf(run, data), data);
              fightAhead(towerBotGear(towerPick(run, data, index), data));
              return index;
            },
            // Told after the fight: a floor that deals nothing leaves the run
            // at the foot of the next one.
            onFight: (run, _) => fightAhead(run),
          );
        }
      }
      if (job.what != null && kept.isEmpty) {
        fail('${job.calling} ${job.what}: not reached by 200 seeds');
      }
    }
  }, skip: out == null ? 'a tool: QA_SAVES=<folder>' : null);
}
