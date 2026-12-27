// QA guard (issue #1616, found by the Tower L3 of v2.10.338, fixed in
// v2.10.341): the Stranger's map scrap shows what the landings hold. It read the
// seed's own draw before, and 64% of the events it listed never came (a rival
// on floors 1 and 2, setbacks and parleys on floors that hold none). This
// plays climbs on the live rules with the bot, reads the scrap at the start
// (the whole tower ahead) and compares it with the events the climbs met.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart'
    show towerEventKindOf;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';
import 'support/tower_sweep.dart';

void main() {
  final data = towerDataFromAssets();
  const seeds = 300;
  const kinds = {'test', 'shortcut', 'parley', 'rival'};

  test(
    'the map scrap shows what the climbs meet, and no rival below floor 4',
    () {
      var shown = 0, came = 0, met = 0, metShown = 0, early = 0;
      final wrong = <String, int>{};
      for (var seed = 1; seed <= seeds; seed++) {
        final rec = sweepClimb(
          seed,
          0,
          'greedy',
          'all',
          towerAllUnlocked,
          'warrior',
          data,
          false,
        );
        final reach = rec['floorReached'] as int;
        final played = <int, String>{};
        for (final e in rec['events'] as List) {
          if (e['planned'] == true && kinds.contains(e['kind'])) {
            played[e['from'] as int] = e['kind'] as String;
          }
        }
        final run = towerStart(
          seed: seed,
          raceId: rec['race'] as String,
          professionId: 'warrior',
          events: towerEventsLive,
          rules: towerRulesLive,
          data: data,
        ).copyWith(mapUntil: towerTop);
        for (final line in towerMapScrapOf(run, data)) {
          if (line.floor > reach) continue;
          final shownKind = line.event?.name;
          final real = played[line.floor];
          if (real != null) met++;
          if (shownKind == null || !kinds.contains(shownKind)) continue;
          shown++;
          if (shownKind == 'rival' && line.floor < 4) early++;
          if (real == shownKind) {
            came++;
            metShown++;
          } else {
            final k = '$shownKind->${real ?? 'none'}';
            wrong[k] = (wrong[k] ?? 0) + 1;
          }
        }
      }
      // ignore: avoid_print
      print('SCRAP shown $shown came $came met $met wrong $wrong early $early');
      expect(early, 0, reason: 'a rival is shown below floor 4');
      expect(shown, greaterThan(200), reason: 'the scrap shows almost nothing');
      // Read from the start, before the climb's own turns (a shortcut that
      // skips floors, a door taken, the setbacks left) move some: 80% came
      // since v2.10.341, 36% before.
      expect(
        came / shown,
        greaterThan(0.7),
        reason: 'the scrap lists events that never come: $wrong',
      );
      expect(
        metShown / met,
        greaterThan(0.7),
        reason: 'the climbs met events the scrap did not list',
      );
    },
  );

  test('on each floor the scrap line is the landing\'s own event', () {
    var checked = 0;
    for (var seed = 1; seed <= 200; seed++) {
      final base = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        events: towerEventsLive,
        rules: towerRulesLive,
        data: data,
      ).copyWith(mapUntil: towerTop);
      for (final line in towerMapScrapOf(base, data)) {
        if (line.floor >= towerTop) continue;
        final landing = towerEventKindOf(base.copyWith(floor: line.floor));
        if (landing == null) continue;
        checked++;
        expect(
          line.event,
          landing,
          reason:
              'seed $seed floor ${line.floor}: the landing holds '
              '$landing, the scrap shows ${line.event}',
        );
      }
    }
    expect(checked, greaterThan(300), reason: 'too few landings checked');
  });
}
