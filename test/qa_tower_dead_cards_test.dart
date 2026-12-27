// QA guard (the roguelike checklist's "no filler in the pool"): a card the
// bot's own rule never takes, however often it is dealt, is a dead card. The
// ruleset-6 sweep found the Level Up table's spell card dealt 25,036 times in
// 7,200 climbs and taken 0 (taken by force it raised the top from 10.8% to
// 14.3%, so it is a good card the rule never wants). This plays 240 climbs
// (40 seeds x Heat 0, 3, 5 x no unlocks and every unlock) on the bot's own
// rule and lists the cards dealt at least 300 times and taken never. The list
// is pinned (empty since v2.10.62): a NEW dead card fails the test the day it
// lands, and the spell card must stay taken. A gamble's bad outcome (a dud, a wound) is not a
// card kind here (the card is the gamble), so it is not listed.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';

import 'support/tower_sweep.dart';
import 'support/tower_data.dart';

/// None: the spell card was the one (docs/qa/tower-sweep-2.10.56.md), until
/// v2.10.62's K4 made the bot take a spell first. A line goes here for a
/// card that stays dead on purpose.
const _knownDead = <String>{};

void main() {
  test('no card is dealt a lot and taken never (the pinned list is empty)', () {
    final data = towerDataFromAssets();
    final dealt = <String, int>{}, taken = <String, int>{};
    for (var seed = 1; seed <= 40; seed++) {
      for (final heat in const [0, 3, 5]) {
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
                'greedy',
                unlocks,
                progress,
                callings[seed % callings.length],
                data,
                false,
              ),
            ),
          ) as Map<String, dynamic>;
          expect(rec['error'], isNull);
          for (final o in rec['offers'] as List) {
            final table = o['table'];
            for (final c in o['cards'] as List) {
              dealt['$table:$c'] = (dealt['$table:$c'] ?? 0) + 1;
            }
            if (o['took'] != null) {
              taken['$table:${o['took']}'] =
                  (taken['$table:${o['took']}'] ?? 0) + 1;
            }
          }
        }
      }
    }
    final dead = {
      for (final e in dealt.entries)
        if (e.value >= 300 && (taken[e.key] ?? 0) == 0) e.key,
    };
    final summary = [
      for (final e in dealt.entries) '${e.key} ${taken[e.key] ?? 0}/${e.value}',
    ]..sort();
    expect(
      dead,
      _knownDead,
      reason: 'dealt and taken (240 greedy climbs): ${summary.join(', ')}',
    );
    expect(
      dealt['levelUp:spell'] ?? 0,
      greaterThan(300),
      reason:
          'the spell card is not dealt enough to be seen: the guard '
          'has gone blind; $summary',
    );
    expect(
      taken['levelUp:spell'] ?? 0,
      greaterThan(0),
      reason: 'the bot takes the spell card again (K4): $summary',
    );
  });
}
