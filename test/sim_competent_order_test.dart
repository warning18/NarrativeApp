// The competent player loses fewer tries than the typical one (sim_policy.dart,
// docs/simulation/typical-player.md), read summed over story seeds 7 to 24,
// four runs a seed (a warrior, a mage, a rogue, a ranger), as
// sim_competent_test.dart's whole runs. Per seed the two are a coin flip
// under the app's fight (the simulator's default since 28 December 2026:
// seed 7 lost 3 typical against 17 competent, seed 29 25 against 5).
// Summed over these seeds competent is ahead, by less than the noise: seeds
// 7 to 24, 218 typical against 199 competent (mean gap 1.06 a seed, standard
// error 1.7); seeds 7 to 36, 380 against 323 (1.9, standard error 1.5). So
// this is a pin on fixed seeds, not a proof: if a rule change turns it red,
// read seeds 7 to 36 before changing a rule or this test. Its own file, so
// another CI runner takes it.
// What the competent player's die rating misses (momentum, Echo) is in
// docs/simulation/competent-die-rating.md.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/sim_policy.dart';
import 'package:narrative_data_app/screens/playthrough_simulator_screen.dart';

import 'support/sim_world.dart';

void main() {
  final story = simStory();
  final tables = simTables();
  final config = simGameConfig();

  int lost(SimPolicy policy, int seed) {
    var n = 0;
    for (final r in simulatePlaythroughs(
      story,
      tables: tables,
      gameConfig: config,
      plan: const [
        (strategy: SimStrategy.random, raceId: null, professionId: 'warrior'),
        (strategy: SimStrategy.favorGood, raceId: null, professionId: 'mage'),
        (strategy: SimStrategy.favorEvil, raceId: null, professionId: 'rogue'),
        (
          strategy: SimStrategy.maximizeGold,
          raceId: null,
          professionId: 'ranger'
        ),
      ],
      seed: seed,
      policy: policy,
    )) {
      for (final c in r.byChapter.values) {
        n += c.attempts - c.won;
      }
    }
    return n;
  }

  test(
      'the competent player loses fewer tries than the typical one, summed '
      'over seeds 7 to 24', () {
    var typical = 0, competent = 0;
    final bySeed = <String>[];
    for (var seed = 7; seed <= 24; seed++) {
      final t = lost(SimPolicy.typical, seed);
      final c = lost(SimPolicy.competent, seed);
      typical += t;
      competent += c;
      bySeed.add('$seed: $t/$c');
    }
    expect(competent, lessThan(typical),
        reason: 'typical/competent by seed: ${bySeed.join(', ')}');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
