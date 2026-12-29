// QA guard (the user's feedback on v2.10.302, fixed in v2.10.303): between an
// ambush's pop-in and its fight the floor's old screen never shows, not for
// one frame. Two ways into an ambush on the live rules, played through the
// real app and logged frame by frame from the first one the pop-in is up:
//  - the banner of an ambush floor (floors 2 and 3), then the fight;
//  - the skill check's pop-in (Face it) whose landing is the fight.
// UX's ux_tower_check_flow_test holds the check on rules 4 and the popins guard
// (qa_tower_popins_test) counts the banner's frames; neither looks at what
// shows between the pop-in and the fight.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/screens/tower/tower_check_roll.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart'
    show towerPouchOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  freshBundlePerTest();
  setUp(() {
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
    towerPouchOverride = null;
  });

  /// Frame by frame from the first one [cover] is up until the fight page is:
  /// every frame holds a cover or the fight. Returns the log.
  Future<String> watch(WidgetTester tester, Rig152 rig, List<String> cover,
      {int frames = 160}) async {
    final log = <String>[];
    var covered = false, fought = false;
    for (var i = 0; i < frames && !fought; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      // A failed check's alert waits for a tap (it does not close by itself).
      if (rig.has('tower_check_tap') && !fought) {
        await tester.tap(find.byKey(const Key('tower_check_roll')));
      }
      final up = cover.any(rig.has);
      final fight = find.byType(FightScreen).evaluate().isNotEmpty;
      if (up) covered = true;
      if (covered) {
        log.add('${up ? 'C' : '.'}${fight ? 'F' : '.'}');
        fought = fight;
        if (!up && !fight) {
          fail('a frame of the old screen between the pop-in and the fight: '
              '${log.join(' ')}');
        }
      }
    }
    expect(covered, isTrue, reason: 'the pop-in was never up');
    expect(fought, isTrue, reason: 'the fight never opened: ${log.join(' ')}');
    return log.join(' ');
  }

  for (final floor in [2, 3]) {
    testWidgets('ambush floor $floor: the banner stays up until the fight',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
      final run = climb152(21, events: 0, rules: 21).copyWith(floor: floor);
      expect(towerAmbushFloor(run), isTrue);
      final rig = Rig152(tester, '/tmp/qa_old_frame', AppLanguage.en);
      await rig.boot(runPrefs152(run, arrival: true),
          size: const Size(384, 832));
      await rig.openTower();
      await watch(tester, rig, ['tower_ambush_banner']);
    });
  }

  /// A won floor of the live rules whose next step is a skill check that ends
  /// in the fight (found by scanning: the roll is the run's own).
  TowerRun? findCheck() {
    for (var seed = 1; seed < 80; seed++) {
      for (final floor in [4, 5, 6, 7, 8, 9]) {
        final at = climb152(seed).copyWith(floor: floor);
        final hp = at.copyWith(health: towerHeroOf(at, data152).maxHealth);
        var next =
            towerAfterFight(hp, data152, won: true, healthLeft: hp.health);
        for (var i = 0; i < 8 && next.status == TowerStatus.choosing; i++) {
          if (next.checkPending) break;
          next = next.pendingGear != null
              ? towerDiscard(next, data152)
              : towerPick(next, data152, next.offer.isEmpty ? null : 0);
        }
        if (!next.checkPending) continue;
        if (towerCheckAmbushOf(towerResolveCheck(next, data152), data152)) {
          return next;
        }
      }
    }
    return null;
  }

  testWidgets('a skill check that ends in the fight: no old screen between',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    towerPouchOverride = false;
    final run = findCheck();
    expect(run, isNotNull, reason: 'no check ending in the fight in 80 seeds');
    final rig = Rig152(tester, '/tmp/qa_old_frame', AppLanguage.en);
    await rig.boot(runPrefs152(run!), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(10);
    await dismissPopins(tester);
    expect(rig.has('tower_event_face'), isTrue, reason: 'no Face it button');
    expect(await rig.tapKey('tower_event_face'), isTrue);
    await watch(tester, rig, ['tower_check_roll', 'tower_ambush_banner'],
        frames: 240);
  });
}
