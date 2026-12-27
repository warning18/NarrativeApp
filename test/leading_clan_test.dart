// The leading clan (v2.6.0, read by UX's ink accent): in a Tower run, the
// sworn clan, else the highest run standing once it is 4 of 6 or more and
// alone at the top. Otherwise none.

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart'
    show towerPouchOverride;

import 'support/tower_data.dart';

void main() {
  group('a Tower run', () {
    final tower = towerDataFromAssets();
    // A climb without the pouches (on since v2.10.84, where a pouch card
    // gives half the standing): the rule measured is the standing's own.
    towerPouchOverride = false;
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: tower,
    );
    towerPouchOverride = null;
    TowerRun withGifts(Map<int, String> clans) => start.copyWith(
          floor: clans.length + 1,
          taken: {
            ...start.taken,
            for (final MapEntry(:key, :value) in clans.entries)
              key: TowerReward(
                TowerRewardKind.skill,
                id: 'second_wind',
                clan: value,
              ),
          },
        );

    test('none before a clan stands at 4', () {
      expect(towerLeadingClan(start, tower), isNull);
      expect(towerLeadingClan(withGifts({1: 'mire'}), tower), isNull);
    });

    test('two gifts of one clan: it leads', () {
      expect(
        towerLeadingClan(withGifts({1: 'mire', 2: 'mire'}), tower),
        'mire',
      );
    });

    test('the sworn clan leads, whatever the standing', () {
      final sworn = start.copyWith(
        taken: {0: const TowerReward(TowerRewardKind.clanOath, id: 'crows')},
      );
      expect(towerLeadingClan(sworn, tower), 'crows');
    });
  });
}
