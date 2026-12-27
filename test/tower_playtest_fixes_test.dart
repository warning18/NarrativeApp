// The Player's second playtest (docs/playtest/tower-fun-2026-12.md, 4
// December 2026), Core's fixes: the trial switches read after a restart, no
// empty reward step on a floor met again (tower_events_test), and the door
// step saying when its landing holds an Elite.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test(
    'a restart: the rules are played, whatever an old switch saved',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.resetStatic();
      // Switched on in an earlier session; this one has not opened Settings.
      SharedPreferences.setMockInitialValues({
        'tower_mage_mana': true,
        'tower_one_stat_card': true,
        'tower_short_wardens': true,
        'tower_early_die': true,
        'tower_early_embers': true,
        'tower_cheap_merchant': true,
        'tower_fresh_doors': false,
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final run = await container
          .read(towerProvider.notifier)
          .start(data: data, raceId: 'human', professionId: 'mage', seed: 7);
      expect(run.mageMana, isTrue);
      expect(run.oneStatCard, isTrue);
      expect(run.shortWardens, isTrue);
      expect(run.earlyDie, isTrue);
      expect(run.earlyEmbers, isTrue);
      expect(run.cheapMerchant, isTrue);
      // A rule of the game since v2.10.201: an old saved "off" is ignored.
      expect(run.freshDoors, isTrue);
      expect(run.freshBargains, isTrue);
    },
  );

  test('the door step says when its landing holds an Elite', () {
    var seen = 0;
    for (var seed = 1; seed <= 200; seed++) {
      for (var k = 0; k < towerForkFloors.length; k++) {
        final fork = towerForkFloors[k];
        final run = towerDealDoors(
          towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            data: data,
          ).copyWith(floor: fork + 1, crest: fork),
          data: data,
        );
        final view = towerDoorViewOf(run, data);
        if (view == null) continue;
        final landing = towerFloorOf(run, data);
        expect(view.landingElite, landing.elite);
        expect(view.landingElitePack, landing.elitePack);
        if (view.landingElite) seen++;
      }
    }
    expect(seen, greaterThan(0), reason: 'no Elite landing met');
  });
}
