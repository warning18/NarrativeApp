// QA guard (#1860, rules 32): what the Descent's map shows is the fight that
// opens. #1860 was closed once on a comparison of the map with the floor's
// data, while the fight itself still rolled an Elite of its own as it opened:
// so here every fight is opened, on the real fight screen, with a random that
// lets every chance fall, and asked what it settled.
//
// For descents begun on today's rules, on every node that is fought:
// - the map's skull (DescentProgress.kindOf, what descent_map_view.dart
//   draws) stands exactly on the fights that open as an Elite
//   (a pack is an Elite one by its floor, TowerFloor.elitePack: the fight has
//   no word of its own for it);
// - the fight's sky, and its storm, are the sky told for that depth
//   (towerRunSkyOf, what the Descent's pages say);
// - and the forecast told from the way in (towerSkiesAhead, the weather
//   sign's box): the stretch holding that depth has the fight's sky, and its
//   storm stands on that depth exactly when the fight storms.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart'
    show towerSkiesAhead;
import 'package:narrative_data_app/data/tower/tower_weather.dart'
    show towerRunWeatherAt;
import 'package:narrative_data_app/data/tower/tower_stranger.dart'
    show towerRunSkyOf;
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';
import 'package:narrative_data_app/widgets/descent_map_view.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// Every chance falls: a roll the map did not foretell always shows.
class _EveryChance implements Random {
  final _random = Random(1);
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => _random.nextInt(max);
  @override
  bool nextBool() => _random.nextBool();
}

const _seeds = 6;

/// The nodes that are fights: a storm only falls on a guardian's depth.
const _fought = {
  DescentNodeKind.fight,
  DescentNodeKind.elite,
  DescentNodeKind.gate,
  DescentNodeKind.midBoss,
  DescentNodeKind.heart,
};

void main() {
  final data = towerDataFromAssets();

  testWidgets(
    'every fight of the map opens as the map shows it: its Elite, its sky',
    (tester) async {
      mockTts();
      SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
      usePhone(tester, const Size(384, 832));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      bool? elite;
      final heard = container
          .read(fightEventsProvider)
          .rolled
          .listen((e) => elite = e.elite);
      addTearDown(heard.cancel);

      final wrong = <String>[];
      var fights = 0, skulls = 0, hidden = 0, forecastStorms = 0;
      final skies = <String>{};
      for (var seed = 1; seed <= _seeds; seed++) {
        final start = descentStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        );
        expect(
          start.descentUpdate,
          isTrue,
          reason: 'a new descent plays the Descent\'s update',
        );
        final map = descentMapOfRun(start);
        // The forecast as the way in tells it, before the first step.
        final ahead = towerSkiesAhead(start);
        expect(ahead, isNotEmpty, reason: 'seed $seed: no forecast');
        final shown = DescentProgress.ofRun(start, data: data);
        for (final node in map.nodes.values) {
          if (!_fought.contains(node.kind)) continue;
          final run = start.copyWith(
            floor: node.depth,
            path: [for (var d = 1; d < node.depth; d++) '', node.id],
          );
          final floor = descentFloorOf(run, data);
          final screen = towerFightScreen(
              run,
              floor,
              {
                for (final id in floor.enemyIds)
                  id: data.enemies[id] as Map<String, dynamic>,
              },
              data: data);
          elite = null;
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                key: UniqueKey(),
                home: FightScreen(
                  enemyId: screen.enemyId,
                  enemy: screen.enemy,
                  additionalEnemyIds: screen.additionalEnemyIds,
                  additionalEnemies: screen.additionalEnemies,
                  modifiers: screen.modifiers,
                  random: _EveryChance(),
                ),
              ),
            ),
          );
          for (var i = 0; i < 40 && elite == null; i++) {
            await settleRounds(tester, rounds: 1, realMs: 5);
          }
          final where = 'seed $seed, depth ${node.depth}, node ${node.id} '
              '(${floor.enemyIds.join(', ')})';
          expect(elite, isNotNull, reason: '$where: the fight did not open');
          final skull = shown.kindOf(node) == DescentNodeKind.elite;
          final tough = elite! || floor.elitePack;
          if (skull != tough) {
            wrong.add(
              '$where: the map shows a ${skull ? 'skull' : 'plain fight'}'
              ', the fight opens as ${tough ? 'an Elite' : 'a plain one'}',
            );
          }
          final told = towerRunSkyOf(run, node.depth);
          final mods = screen.modifiers;
          // A storm reaches the fight as its anomaly, set and not rolled.
          final fall = mods.forcedAnomaly;
          final fought = '${mods.sky?.name}'
              '${fall == null ? '' : ', ${fall.anomaly.id} from round ${fall.onset}'}';
          if (mods.sky != told.kind || (fall != null) != told.storm) {
            wrong.add(
              '$where: the sky told is ${told.kind.name}'
              '${told.storm ? ', a storm' : ''}, the fight\'s $fought',
            );
          }
          final span = ahead
              .where((s) => s.from <= node.depth && node.depth <= s.until)
              .firstOrNull;
          if (span == null) {
            wrong.add('$where: the forecast says nothing of this depth');
          } else {
            final storm = span.storm?.floor == node.depth ? span.storm : null;
            final storms = storm != null;
            final foretold = '${span.kind.name}'
                '${storm == null ? '' : ', ${storm.id} from round ${storm.onset}'}';
            if (foretold != fought) {
              wrong.add(
                '$where: the forecast tells $foretold, the fight\'s $fought',
              );
            }
            if (storms) forecastStorms++;
          }
          fights++;
          if (skull) skulls++;
          if (skull && node.kind == DescentNodeKind.fight) hidden++;
          skies.add('${told.kind.name}${told.storm ? ' storm' : ''}');
        }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      debugPrint(
        'DESCENT MAP $fights fights, $skulls skulls ($hidden on Fight '
        'nodes), skies $skies, $forecastStorms storms foretold',
      );
      expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
      // The case would check nothing without them.
      expect(fights, greaterThan(100));
      expect(hidden, greaterThan(5));
      expect(skies.length, greaterThan(2));
      expect(forecastStorms, greaterThan(0));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  // The storm half, rare in six descents: over 300 descents, the
  // forecast from the way in names a storm on exactly the depths whose fight
  // storms (towerRunWeatherAt, what the fight's modifiers are built from).
  test("the forecast's storms are the fights' storms, 300 descents", () {
    var storms = 0;
    for (var seed = 1; seed <= 300; seed++) {
      final start = descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'mage',
        data: data,
      );
      final told = {
        for (final span in towerSkiesAhead(start))
          if (span.storm case final storm?) storm.floor,
      };
      for (var depth = 1; depth <= descentDepths; depth++) {
        final fight = towerRunWeatherAt(start.copyWith(floor: depth), depth)!;
        expect(
          told.contains(depth),
          fight.sky.storm,
          reason: 'seed $seed, depth $depth',
        );
        if (fight.sky.storm) {
          storms++;
          expect(fight.stormCertain, isTrue, reason: 'seed $seed, $depth');
        }
      }
    }
    expect(storms, greaterThan(50));
  });
}
