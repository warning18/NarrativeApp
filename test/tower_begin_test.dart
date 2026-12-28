// One start for the app and the simulator (tower_begin.dart): a climb or a
// descent begun by the app's TowerNotifier is the run the simulator begins
// for the same player and seed. Until v2.10.54x the app built a descent
// without descentStart, so none of the Descent's rules since v2.10.452
// reached a player while the simulator played them all.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show towerDescentRules;
import 'package:narrative_data_app/data/tower/tower_clans_open.dart'
    show towerStartPoolFor;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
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
}
