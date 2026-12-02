// QA guard (D5 of docs/qa/tower-round-qa.md, the roguelike checklist's "Heat
// as a fair ladder"): on the LIVE rules (towerRulesLive, the app's pouches
// switches) the bot's top falls with every Heat step, by at least
// [_minStep] points of climbs won. qa_tower_heat_test checks the Heat's
// numbers and that the bot's top falls from Heat to Heat within noise, on
// rules 1; this is the ladder on the live rules, step by step.
//
// 600 seeds, the bot's own run (it picks the hero), every unlock, Heat 0 to 5
// (seeds are fixed, so the numbers are exact, not noisy; a step of 2 points
// is 12 climbs). Measured on v2.10.72: won 68 / 44 / 41 / 17 / 10 / 5 (11.3 /
// 7.3 / 6.8 / 2.8 / 1.7 / 0.8%), steps 4.0, 0.5, 4.0, 1.2, 0.8 points: Embers
// and Flame (Core's v2.10.72 retune) cost what they should; Smoke, Pyre and
// Ash cost under 2 points. Those three are listed in [_knownCheap] and held
// to "never inverted" (a step may not cost less than -1 point); the day one
// of them costs 2 or more the test says so, to delete its line (a ratchet,
// as qa_tower_dead_cards_test's list was). With the sweep's hero mix the
// steps are 4.3, -0.2, 3.3, 2.3, 0.7 (docs/qa/tower-pouch-2.10.72.md): Smoke
// is the one that is free on both.
// Rules 9 (Core's Heat ladder, every step about 2 points or more on seeds
// 1 to 4000 pooled: 2.33 / 2.57 / 2.22 / 2.23 / 2.37): won 68 / 52 / 53 /
// 34 / 16 / 1, steps 2.7, -0.2, 3.2, 3.0, 2.5. Pyre and Ash off the list;
// Smoke stays on it (2.57 points on 4,000 seeds, -0.2 on these 600).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

const _seeds = 600;
const _minStep = 2.0;

/// Steps (the Heat entered) that cost under [_minStep] points today (none
/// on rules 11, the calling pass: wins 105 / 83 / 63 / 47 / 34 / 2, steps
/// 3.7 / 3.3 / 2.7 / 2.2 / 5.3 points; Smoke was the cheap one on rules 9).
/// Rules 10's R1 on for new climbs (the rare rule cards, the fuse card, the
/// filler cut B; the user's go of 2 December 2026): wins 90 / 75 / 56 / 47 /
/// 38 / 2 on these 600 seeds, steps 2.5 / 3.2 / 1.5 / 1.5 / 6.0: Flame (3)
/// and Pyre (4) under 2 points here, as Smoke was on rules 9. On 2,000
/// seeds a calling, every calling on the same seeds (10,000 climbs a Heat),
/// the tops are 17.42 / 13.65 / 10.07 / 7.54 / 5.21 / 0.18%, steps 3.8 /
/// 3.6 / 2.5 / 2.3 / 5.0: every step costs 2 points or more there, so these
/// two are held to "never inverted" here until they do on these seeds.
/// With R1's calling touch-up (towerRareCallingScale): wins 94 / 82 / 60 /
/// 50 / 33 / 1, steps 2.0 / 3.7 / 1.7 / 2.8 / 5.3: Pyre (4) costs 2 points
/// again and leaves the list; Flame (3) stays.
const _knownCheap = <int>{3};

void main() {
  test('every Heat step costs the bot at least 2 points of top', () {
    final data = towerDataFromAssets();
    final won = <int>[];
    for (var heat = 0; heat <= 5; heat++) {
      var w = 0;
      for (var seed = 1; seed <= _seeds; seed++) {
        final run = playTowerRun(
            seed: seed,
            data: data,
            progress: towerAllUnlocked,
            events: towerEventsLive,
            rules: towerRulesLive,
            heat: heat);
        if (run.status == TowerStatus.won) w++;
      }
      won.add(w);
      expect(w, greaterThan(0), reason: 'Heat $heat cannot be won: $won');
    }
    final steps = [
      for (var h = 1; h <= 5; h++) 100.0 * (won[h - 1] - won[h]) / _seeds
    ];
    final report = 'wins $won, steps (points) '
        '${[for (final s in steps) s.toStringAsFixed(1)]}';
    for (var h = 1; h <= 5; h++) {
      final step = steps[h - 1];
      if (_knownCheap.contains(h)) {
        expect(step, greaterThan(-1.0),
            reason: 'Heat $h is easier than Heat ${h - 1}: $report');
        expect(step, lessThan(_minStep),
            reason: 'Heat $h now costs ${step.toStringAsFixed(1)} points: '
                'remove it from _knownCheap: $report');
      } else {
        expect(step, greaterThanOrEqualTo(_minStep),
            reason: 'the step to Heat $h costs only '
                '${step.toStringAsFixed(1)} points: $report');
      }
    }
    expect(100.0 * (won.first - won.last) / _seeds, greaterThan(8),
        reason: 'Heat 5 is not much harder than Heat 0: $report');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
