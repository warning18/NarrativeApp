// The new skies (rules 29) between a phone's status and navigation bars, in
// French, on the whole app: the floor's page (the sky's box, the storm's line,
// the main button) and the fight under each of the five weathers (the sky's
// name, the hero and every foe painted). WX_SHOTS=<folder> saves the pictures.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_painted.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

void main() {
  final shots = Platform.environment['WX_SHOTS'];
  final data = towerDataFromAssets();
  setUpAll(loadAppFonts);
  setUp(() {
    towerDiscoveryOn = false;
    // Each test loads its own data and pictures.
    rootBundle.clear();
    InkSprites.reset();
  });

  /// The first climb under [sky] on [floor], with nothing to choose there
  /// before its fight.
  TowerRun under(WeatherKind sky, int floor) {
    for (var seed = 1; seed < 4000; seed++) {
      var run = towerStart(
        seed: seed,
        data: data,
        raceId: 'human',
        professionId: 'warrior',
      ).copyWith(floor: floor, status: TowerStatus.climbing);
      // Every fork below passed by.
      while (towerDoorPending(run)) {
        run = run.copyWith(doors: [...run.doors, towerDoorSkipped]);
      }
      if (towerSkiesAhead(run).firstOrNull?.kind == sky &&
          towerEventKindOf(run) == null &&
          towerPendingPicks(run) == 0 &&
          towerLandingStepOf(run, data) == TowerLandingStep.fight &&
          towerFloorOf(run, data).enemyIds.length == (floor > 10 ? 2 : 1)) {
        return run;
      }
    }
    fail('no climb under $sky on floor $floor');
  }

  // One test for the five skies: the page keeps a figure's loading for the
  // whole process, and one begun in a test never comes to the next.
  testWidgets('five skies: the floor and its fight, between the bars', (
    tester,
  ) async {
    final wrong = <String>[];
    for (final (sky, floor, storm) in [
      (WeatherKind.rain, 3, true),
      (WeatherKind.fog, 3, false),
      (WeatherKind.dust, 13, true),
      (WeatherKind.ash, 13, false),
      (WeatherKind.snow, 23, false),
    ]) {
      final run = under(sky, floor);
      for (final (screen, bars) in const [
        (Size(360, 640), (24.0, 48.0)),
        (Size(360, 780), (41.0, 48.0)),
        (Size(384, 832), (41.0, 48.0)),
      ]) {
        mockTts();
        SharedPreferences.setMockInitialValues({
          'tutorial_enabled': false,
          'app_language': 'fr',
          'combat_dice_speed': 'normal',
          'tower_auto_first_roll': false,
          ...runPrefs152(run),
        });
        usePhone(tester, screen, bars: bars);
        final page = Rect.fromLTRB(
          0,
          bars.$1,
          screen.width,
          screen.height - bars.$2,
        );
        final where =
            '${sky.name}, ${screen.width.round()}x${screen.height.round()}';
        void inside(String what, Rect r) {
          if (r.top < page.top - 1 || r.bottom > page.bottom + 1) {
            wrong.add('$where: the $what leaves the page ($r, $page)');
          }
        }

        final scene = Scene(
          tester,
          '${sky.name}-${screen.width.round()}x${screen.height.round()}',
          AppLanguage.fr,
          shots ?? '',
          GlobalKey(),
        );
        // The floor's page.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            child: RepaintBoundary(key: scene.boundary, child: const MyApp()),
          ),
        );
        await settleRounds(tester, rounds: 14, realMs: 60);
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(
              MaterialPageRoute<void>(builder: (_) => const TowerFloorScreen()),
            );
        await settleRounds(tester, rounds: 14, realMs: 60);
        final box = find.byKey(const Key('tower_sky_box'));
        final fight = keyed(
          (k) => k.startsWith('tower_fight') && !k.contains('faces'),
        );
        await scene.until(
          () => box.evaluate().isNotEmpty && fight.evaluate().isNotEmpty,
        );
        inside('fight button', tester.getRect(fight.first));
        await tester.ensureVisible(box);
        await scene.tick(6);
        final foot = tester.getRect(fight.first).top;
        final sheet = tester.getRect(box);
        inside('sky box', sheet);
        if (sheet.bottom > foot + 1) {
          wrong.add(
            '$where: the sky box ends at ${sheet.bottom.round()}, '
            'under the fight button (${foot.round()})',
          );
        }
        expect(
          find.byKey(const Key('tower_sky_storm')),
          storm ? findsOneWidget : findsNothing,
        );
        if (shots != null) await scene.shot('floor');

        // Its fight.
        await tester.tap(fight.first);
        await settleRounds(tester, rounds: 12, realMs: 50);
        await scene.page.enter();
        await scene.until(() => scene.page.canRoll);
        await settleRounds(tester, rounds: 6, realMs: 60);
        final name = find.text(trFor(AppLanguage.fr, 'weather_${sky.name}'));
        expect(name, findsWidgets, reason: '$where: the sky is not named');
        inside('sky\'s name', tester.getRect(name.first));
        final hero = tester.getRect(find.byKey(const Key('simple_hero')));
        inside('hero', hero);
        for (var i = 0; i < (floor > 10 ? 2 : 1); i++) {
          final plate = tester.getRect(find.byKey(Key('enemy_slot_enemy_$i')));
          inside('plate $i', plate);
          // (On the smallest phone a foe's three-line name takes its plate up
          // to the sky's label: the label's margin, never its letters.)
          final over = plate.intersect(tester.getRect(name.first));
          if (over.width > 1 && over.height > 6) {
            wrong.add(
              '$where: plate $i lies on the sky\'s name '
              '(${over.height.round()} high)',
            );
          }
        }
        // Every fighter is really painted, whole, on the page: not only its
        // box, which stands there before the sprite is loaded.
        final fighters = [
          'simple_hero',
          for (var i = 0; i < (floor > 10 ? 2 : 1); i++) 'simple_foe_enemy_$i',
        ];
        expect(
          await figuresLoaded(tester, fighters),
          isTrue,
          reason: '$where: a fighter has no sprite',
        );
        final seen = await figuresPainted(tester, scene.boundary, fighters);
        for (final MapEntry(key: who, value: share) in seen.entries) {
          if (share < .9) {
            wrong.add('$where: only ${(share * 100).round()} % of $who shows');
          }
        }
        if (shots != null) await scene.shot('fight');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      }
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
