// One start for the app and the simulator (tower_begin.dart): a climb or a
// descent begun by the app's TowerNotifier is the run the simulator begins
// for the same player and seed. Until v2.10.54x the app built a descent
// without descentStart, so none of the Descent's rules since v2.10.452
// reached a player while the simulator played them all.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/feature_unlocks.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart'
    show descentStopKindOf;
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart'
    show towerStartPoolFor;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  Future<TowerRun> appStart(int seed, {required bool descent}) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(towerProvider.notifier).start(
        data: data,
        raceId: 'human',
        professionId: 'warrior',
        seed: seed,
        descent: descent);
  }

  TowerRun begun(int seed, {required bool descent}) => towerBeginRun(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        progress: const TowerProgress(),
        data: data,
        descent: descent,
        clanPool:
            towerStartPoolFor(const TowerProgress(), 'human', 'warrior', data),
      );

  for (final descent in [false, true]) {
    test(
        'the app begins the same ${descent ? 'descent' : 'climb'} as the '
        'simulator', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      for (final seed in [3, 9, 41]) {
        final app = await appStart(seed, descent: descent);
        expect(app.toJson(), begun(seed, descent: descent).toJson(),
            reason: 'seed $seed');
      }
    });
  }

  test("a new descent carries every Descent rule of today's", () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final run = await appStart(5, descent: true);
    expect(run.isDescent, isTrue);
    expect(run.rules, towerDescentRules);
    expect(run.descentGate, isTrue);
    expect(run.emptyFace, isTrue);
    expect(run.descentRetune, isTrue);
    expect(run.descentForetold, isTrue);
    expect(run.descentUpdate, isTrue);
    expect(run.eliteTold, isTrue);
    expect(run.stunRule, isTrue);
    expect(run.treasureRule, isTrue);
    expect(run.memoryRule, isTrue);
  });

  // The story's feature ladder, shut or open, changes nothing since 2.10.546
  // (the user's yes of 28 December 2026: the Descent's conditions for every
  // player, as the Tower's): every new descent tells them on its map and each
  // fight plays what its map told. (In 2.10.541 to 545 a shut ladder told
  // none and played none: TowerRun.descentConditionsShut, kept by such a
  // save.)
  test(
      'the ladder shut or open: the map tells what the fight plays, and '
      'tells it for everyone', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final open in [false, true]) {
      SharedPreferences.setMockInitialValues({});
      // The story's session as the app holds it (detached: no save read).
      final container = ProviderContainer(overrides: [
        playerSessionProvider.overrideWith(
            (ref) => PlayerSessionNotifier.detached(PlayerSession.fromJson({
                  'raceId': 'human',
                  'professionId': 'warrior',
                  'flags': [
                    featureLadderFlag,
                    if (open) GameFeature.conditions.flag,
                  ],
                }))),
      ]);
      addTearDown(container.dispose);
      expect(
          container
              .read(playerSessionProvider)
              .featureOpen(GameFeature.conditions),
          open);
      var told = 0;
      for (final seed in [3, 9, 41, 77]) {
        final run = await container.read(towerProvider.notifier).start(
            data: data,
            raceId: 'human',
            professionId: 'warrior',
            seed: seed,
            descent: true);
        expect(run.descentConditionsShut, isFalse);
        expect(TowerRun.fromJson(run.toJson()).descentConditionsShut, isFalse);
        final map = descentMapOfRun(run);
        for (final node in map.nodes.values) {
          if (descentStopKindOf(node) != null) continue;
          final path = <String>[node.id];
          var up = node;
          while (up.depth > 1) {
            up = map.nodes.values.firstWhere(
                (p) => p.depth == up.depth - 1 && p.next.contains(up.id));
            path.insert(0, up.id);
          }
          final here = run.copyWith(
              floor: node.depth, path: path, status: TowerStatus.climbing);
          final floor = descentFloorOf(here, data);
          final page = descentNodeConditionOf(run, node, data);
          final modifiers = towerFightScreen(here, floor, {
            for (final id in floor.enemyIds)
              id: data.enemies[id] as Map<String, dynamic>,
          }).modifiers;
          expect(modifiers.conditionTold, isTrue);
          expect(modifiers.forcedCondition, page,
              reason: 'open $open seed $seed ${node.id}');
          expect(towerConditionOf(here, floor), page);
          if (page != null) told++;
        }
      }
      expect(told, greaterThan(5), reason: 'ladder open: $open');
    }
  });
}
