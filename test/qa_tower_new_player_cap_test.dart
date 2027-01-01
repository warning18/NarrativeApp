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
//
// The same climbs read the median floor with no unlocks, held to the band
// of qa_tower_sim_test.dart (8 to 16; moved here from its 500 guard seeds
// in v2.10.565, QA's yes of 1 January 2027). The true median sits at the
// band's edge: 16 on these seeds 1 to 8,000, with 51.7% stopping at floor 16
// or lower on rules 39 (52.3% on rules 38, the people's skills off); 16 on
// 16,000 climbs too (51.2%); seeds 1 to 500 alone read 17. If it reads 17
// here one day, that is a question for the user, not for a longer sample.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

const _seeds = 8000;
const _cap = 0.05;
const _medianFloor = (min: 8, max: 16);

int _median(List<int> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

void main() {
  final data = towerDataFromAssets();

  test(
      'a new player (no unlocks) wins at most 5% of climbs; the median '
      'floor is 8 to 16', () {
    final first =
        int.tryParse(Platform.environment['TOWER_CAP_FIRST'] ?? '') ?? 1;
    var won = 0;
    final floors = <int>[];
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
      floors.add(run.floorReached);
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
    final median = _median(floors);
    final atMost16 = floors.where((f) => f <= 16).length / _seeds;
    expect(median, inInclusiveRange(_medianFloor.min, _medianFloor.max),
        reason: 'the median floor with no unlocks on $_seeds seeds from '
            '$first: $median (${(100 * atMost16).toStringAsFixed(1)}% stop '
            'at floor 16 or lower)');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
