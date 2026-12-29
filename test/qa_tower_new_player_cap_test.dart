// QA guard: the new-player cap. A climb with no unlocks, played by the bot
// (the honest bot: the face the app offers, the four fight conditions), wins
// at most 5% of the time on the live rules and events (the user's decision
// of 28 December 2026, with the simulator playing the app's fight:
// docs/simulation/sim-app-fight.md; was 4% from 24 December 2026, 2%
// before). Read on seeds 1 to 8,000 (about
// +/-0.4 points), in its own file so CI's runners share the load: on 2,000
// seeds a top near 3.7% flickered against the cap. At 3.7% the error is
// about 0.21 points: a red just over 4.0% is re-read on other seeds
// (TOWER_CAP_FIRST) before anyone retunes. Gated with the simulator tests
// (tool/sim_gate.txt): CI runs it when a change can move it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

const _seeds = 8000;
const _cap = 0.05;

void main() {
  final data = towerDataFromAssets();

  test('a new player (no unlocks) wins at most 5% of climbs', () {
    final first =
        int.tryParse(Platform.environment['TOWER_CAP_FIRST'] ?? '') ?? 1;
    var won = 0;
    final byCalling = <String, (int, int)>{}, byPeople = <String, (int, int)>{};
    void tally(Map<String, (int, int)> m, String key, bool win) {
      final (w, n) = m[key] ?? (0, 0);
      m[key] = (w + (win ? 1 : 0), n + 1);
    }

    for (var seed = first; seed < first + _seeds; seed++) {
      final run =
          playTowerRun(seed: seed, data: data, progress: const TowerProgress());
      final win = run.status == TowerStatus.won;
      if (win) won++;
      tally(byCalling, run.professionId, win);
      tally(byPeople, run.raceId, win);
    }
    String line(Map<String, (int, int)> m) => [
          for (final k in m.keys.toList()..sort())
            '$k ${(100 * m[k]!.$1 / m[k]!.$2).toStringAsFixed(1)}% '
                '(${m[k]!.$2})',
        ].join(', ');
    final share = won / _seeds;
    expect(share, lessThanOrEqualTo(_cap),
        reason: 'the top with no unlocks on $_seeds seeds from $first: '
            '${(100 * share).toStringAsFixed(2)}%; by calling: '
            '${line(byCalling)}; by people: ${line(byPeople)}');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
