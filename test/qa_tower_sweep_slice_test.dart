// QA guard: a short slice of the Tower sweep on every PR (the full sweep,
// test/qa_tower_sweep_test.dart, runs only when QA runs it). Three hundred
// and sixty climbs on the bot, at Heat 0, 3 and 5, with no unlock and with every
// one, the bot's own way, a random one and a refusing one, on the live ruleset and events,
// with the sweep's checks at every choice: no exception or stuck climb, coins,
// health, potions and floor in range, no check or gear step left pending, no
// table that holds the same gift twice, every card taken is granted, a
// gamble reveals what it drew, and every eighth seed saved and read back at
// each choice gives the same run. A change to a ruleset, to the bot or to a
// table that breaks any of these fails here, the day it lands; once with the
// app's switches and once with rules 7's pouches on.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';

import 'support/tower_sweep.dart';
import 'support/tower_data.dart';

void main() {
  tearDownAll(() {
    towerPouchOverride = null;
    towerLootPouchOverride = null;
  });
  _slice(
    '360 Tower climbs on the live rules: no problem found',
    pouches: false,
  );
  // Rules 7's pouches are off in the app until their screen ships; the climbs
  // are checked with them on too, so that they are sound the day they are.
  _slice(
    '360 Tower climbs with the pouches on: no problem found',
    pouches: true,
  );
}

void _slice(String name, {required bool pouches}) {
  test(name, () {
    towerPouchOverride = pouches ? true : null;
    towerLootPouchOverride = pouches ? true : null;
    final data = towerDataFromAssets();
    final problems = <String>[];
    var climbs = 0, floors = 0, won = 0;
    for (var seed = 1; seed <= 20; seed++) {
      for (final heat in const [0, 3, 5]) {
        for (final policy in const ['greedy', 'random', 'refuse']) {
          for (final unlocks in const ['none', 'all']) {
            final progress = unlocks == 'all'
                ? towerAllUnlocked
                : const TowerProgress();
            final callings = progress.professions.toList()..sort();
            final rec = jsonDecode(
              jsonEncode(
                sweepClimb(
                  seed,
                  heat,
                  policy,
                  unlocks,
                  progress,
                  callings[seed % callings.length],
                  data,
                  seed % 4 == 0,
                ),
              ),
            ) as Map<String, dynamic>;
            climbs++;
            floors += (rec['floorReached'] as int?) ?? 0;
            if (rec['status'] == 'won') won++;
            final id =
                'seed $seed heat $heat $policy $unlocks '
                '${rec['calling']}';
            if (rec['error'] != null) problems.add('$id: ${rec['error']}');
            for (final p in (rec['problems'] as List)) {
              problems.add('$id: $p');
            }
          }
        }
      }
    }
    expect(climbs, 360);
    expect(floors / climbs, greaterThan(5), reason: 'the climbs went nowhere');
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
    // ignore: avoid_print
    print(
      'SLICE $climbs climbs, $won won, ${(floors / climbs).round()} '
      'floors on average',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
