// QA guard: the new-player cap. A climb with no unlocks, played by the bot
// (the honest bot: the face the app offers, the four fight conditions), wins
// at most 4% of the time on the live rules and events (the user's decision
// of 24 December 2026, the cap was 2%). Read on seeds 1 to 8,000 (about
// +/-0.4 points), in its own file so CI's runners share the load: on 2,000
// seeds a top near 3.7% flickered against the cap.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

const _seeds = 8000;
const _cap = 0.04;

void main() {
  final data = towerDataFromAssets();

  test('a new player (no unlocks) wins at most 4% of climbs', () {
    var won = 0;
    for (var seed = 1; seed <= _seeds; seed++) {
      final run =
          playTowerRun(seed: seed, data: data, progress: const TowerProgress());
      if (run.status == TowerStatus.won) won++;
    }
    final share = won / _seeds;
    expect(share, lessThanOrEqualTo(_cap),
        reason: 'the top with no unlocks on $_seeds seeds: '
            '${(100 * share).toStringAsFixed(2)}%');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
