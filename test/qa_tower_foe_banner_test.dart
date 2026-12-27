// QA guard (the user's bug of 9 December 2026: on the Tower's "Choose a clan"
// pantheon step the bonfire's next-foe banner (TowerFoeBanner, placed by
// towerBannerPos in tower_floor_screen.dart) was drawn over the pantheon):
// the foe banner belongs to the bonfire scene only. With the bonfire on, an
// ordinary floor's landing shows the scene and the banner (so the guard
// checks something), and none of the floor's choices shows the banner: the
// pouches face down, their cards, the Level Up's pantheon, the door fork.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_pantheon.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart';

/// A floor won whose Level Up table is up with its clans hung as banners
/// (the pantheon), found with the engine: the loot table's pouch opened and
/// its first card taken, the gear put on, until the Level Up's pouches stand.
TowerRun? _pantheon() {
  for (var seed = 1; seed < 80; seed++) {
    for (final floor in [4, 7, 10, 13, 16, 19]) {
      // The floors before it won (their XP kept), so the hero levels up here.
      final base = guardClimb(seed, events: 0);
      final xp = {
        for (var f = 1; f < floor; f++)
          f: towerXpFor(towerFloorOf(base.copyWith(floor: f), guardData)),
      };
      var run = guardWon(base.copyWith(xp: xp), floor);
      for (var i = 0; i < 8; i++) {
        if (run.status != TowerStatus.choosing) break;
        if (run.pendingGear != null) {
          run = towerEquip(run, guardData);
        } else if (run.atPouchStep) {
          if (run.table == TowerTableKind.levelUp &&
              towerPantheonFits(towerPouchesOf(run, guardData))) {
            return run;
          }
          run = towerOpenPouch(run, guardData, 0);
        } else if (run.offer.isNotEmpty) {
          run = towerPick(run, guardData, 0);
        } else {
          break;
        }
      }
    }
  }
  return null;
}

void main() {
  freshBundlePerTest();
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  /// The real app on [run], the Tower opened, the arrival pop-in tapped away.
  Future<Rig152> open(WidgetTester tester, TowerRun run) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/qa_foe_banner', AppLanguage.en);
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await tester.tapAt(const Offset(5, 500));
    await rig.settle(10);
    return rig;
  }

  testWidgets('the bonfire scene shows the next foe\'s banner', (tester) async {
    final run = climb152(7, calling: 'mage', events: 0).copyWith(floor: 2);
    final rig = await open(tester, run);
    expect(rig.has('tower_bonfire'), isTrue, reason: 'the scene is not up');
    expect(
      rig.has('tower_foe_banner'),
      isTrue,
      reason: 'the bonfire shows no foe banner',
    );
  });

  testWidgets('the pouches, face down and opened: no foe banner', (
    tester,
  ) async {
    final run = guardWon(guardClimb(3, events: 0), 4);
    expect(run.atPouchStep, isTrue, reason: 'the case needs the pouch step');
    final rig = await open(tester, run);
    expect(rig.has('tower_pouch_step'), isTrue, reason: 'the step is not up');
    expect(rig.has('tower_bonfire'), isFalse);
    expect(
      rig.has('tower_foe_banner'),
      isFalse,
      reason: 'a foe banner over the face-down pouches',
    );
    expect(await rig.tapKey('tower_pouch_0'), isTrue);
    await rig.settle(10);
    expect(rig.has('tower_card_0'), isTrue, reason: 'the cards are not up');
    expect(
      rig.has('tower_foe_banner'),
      isFalse,
      reason: 'a foe banner over the pouch\'s cards',
    );
  });

  testWidgets('the Level Up\'s pantheon: no foe banner', (tester) async {
    final run = _pantheon();
    expect(run, isNotNull, reason: 'no pantheon step in the seeds searched');
    final rig = await open(tester, run!);
    expect(
      rig.has('tower_pantheon'),
      isTrue,
      reason: 'the pantheon is not up (floor ${run.floor})',
    );
    expect(
      rig.has('tower_foe_banner'),
      isFalse,
      reason: 'a foe banner over the pantheon',
    );
  });

  testWidgets('the door fork: no foe banner', (tester) async {
    final rig = await open(
      tester,
      guardFork(0, const ['shrine', 'cache', 'parley']),
    );
    expect(rig.has('tower_door_step'), isTrue, reason: 'no door step');
    expect(rig.has('tower_bonfire'), isFalse);
    expect(
      rig.has('tower_foe_banner'),
      isFalse,
      reason: 'a foe banner over the doors',
    );
  });
}
