// The Tower's door step and the rail's fork marks (rules 12, switched off in
// the app): on a fork's landing the three doors come before the fight, one is
// chosen and taken, the rail opens the fork and keeps the door taken. English
// at 412 px, French at 360 px. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart'
    show TowerEventKind, TowerEventResult;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart'
    show towerProvider;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  setUp(() => towerDoorsOverride = true);
  tearDown(() => towerDoorsOverride = null);

  // A climb whose first fork holds a Rest door (the board shows one).
  final seed = [
    for (var s = 1; s < 200; s++)
      if (towerDoorDrawOf(s, 0).contains('rest')) s,
  ].first;

  // A climb whose third fork holds a shortcut door (Maps' fourth moment).
  final shortSeed = [
    for (var s = 1; s < 400; s++)
      if (towerDoorDrawOf(s, 2).contains('shortcut')) s,
  ].first;

  TowerRun landing(int floor, {List<String> doors = const [], int? withSeed}) {
    final start = towerStart(
      seed: withSeed ?? seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: 12,
      data: data,
    );
    expect(start.doorsOn, isTrue);
    // Hurt, so a Rest door has something to heal.
    return towerDealDoors(
      start.copyWith(
        floor: floor,
        doors: doors,
        health: 15,
        status: TowerStatus.climbing,
      ),
    );
  }

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets(
    'the door step comes before the fight, the rail marks the forks',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      for (final (lang, width) in <(AppLanguage, double)>[
        (AppLanguage.en, 412),
        (AppLanguage.fr, 360),
      ]) {
        // Fork 0's landing (floor 4): the doors are up.
        final run = landing(4);
        expect(towerDoorPending(run), isTrue);
        final view = towerDoorViewOf(run, data)!;
        expect(view.doors, hasLength(3));
        SharedPreferences.setMockInitialValues({
          'app_language': lang.name,
          'tower_run_v1': jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, Size(width, 860));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container.read(appLanguageProvider.notifier).setLanguage(lang);
        final key = GlobalKey();
        Future<void> open() async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: RepaintBoundary(
                key: key,
                child: MaterialApp(
                  theme: buildAppTheme(
                    container
                        .read(appPaletteProvider)
                        .schemeFor(Brightness.light),
                  ),
                  home: const TowerFloorScreen(),
                ),
              ),
            ),
          );
          await settleRounds(tester, rounds: 25, realMs: 20);
        }

        Future<void> shot(String name) async {
          if (shots == null) return;
          Directory(shots).createSync(recursive: true);
          await tester.runAsync(() async {
            final b = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await b.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File('$shots/door-$name-${lang.name}-${width.toInt()}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }

        await open();
        final why = lang.name;
        expect(
          find.byKey(const Key('tower_door_step')),
          findsOneWidget,
          reason: why,
        );
        expect(
          find.byKey(const Key('tower_fight')),
          findsNothing,
          reason: '$why: the doors come before the fight',
        );
        for (final i in [0, 1, 2]) {
          expect(find.byKey(Key('tower_door_$i')), findsOneWidget, reason: why);
        }
        expect(view.doors.map((d) => d.id), contains('rest'));
        // The figures under a door's line: the heal of the Rest door.
        expect(
          find.byWidgetPredicate(
            (w) => '${w.key}'.contains('tower_door_figures_rest'),
          ),
          findsOneWidget,
          reason: '$why: the Rest door says what it heals',
        );
        // A door that is a roll shows the stat it is made with.
        for (final d in view.doors) {
          expect(
            find.byKey(Key('tower_door_ability_${d.id}')),
            d.ability != null && d.chance != null
                ? findsOneWidget
                : findsNothing,
            reason: '$why: the ${d.id} door\'s stat mark',
          );
        }
        expect(find.byKey(const Key('tower_door_floor')), findsOneWidget);
        // The card tables and the stall's boons wait behind the doors.
        expect(find.byKey(const Key('tower_stall_boon_table')), findsNothing);
        expect(
          find.byWidgetPredicate((w) => '${w.key}'.contains('tower_table_')),
          findsNothing,
          reason: 'tower_table_: no card table under the door step',
        );
        expect(find.byKey(const Key('tower_ladder_forks')), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('tower_door_take')))
              .onPressed,
          isNull,
          reason: '$why: nothing taken before a door is chosen',
        );
        expect(tester.takeException(), isNull, reason: why);
        await tester.tap(find.byKey(const Key('tower_door_1')));
        await tester.pump();
        await shot('step');
        await tester.tap(find.byKey(const Key('tower_door_take')));
        await settleRounds(tester, rounds: 25, realMs: 20);
        final after = container.read(towerProvider).value?.run;
        expect(after, isNotNull);
        expect(after!.doors, [view.doors[1].id], reason: why);
        expect(
          find.byKey(const Key('tower_door_step')),
          findsNothing,
          reason: '$why: the door is taken, the floor follows',
        );
        await shot('taken');
        // Later on: two doors taken (a market, a rest), the third fork's doors
        // up on floor 13, the three still to come as flat marks.
        await container
            .read(towerProvider.notifier)
            .setRun(landing(13, doors: ['merchant', 'rest']));
        await open();
        expect(
          find.byKey(const Key('tower_door_step')),
          findsOneWidget,
          reason: '$why: the third fork',
        );
        await shot('late');
        // A shortcut door taken at floor 13 and won: the floors it skipped
        // carry a slash, the arrow runs from the door to where it landed.
        final fork = landing(
          13,
          doors: ['merchant', 'rest'],
          withSeed: shortSeed,
        );
        final index = towerDoorViewOf(
          fork,
          data,
        )!
            .doors
            .indexWhere((d) => d.id == 'shortcut');
        expect(index, greaterThanOrEqualTo(0));
        // What Core's landing leaves (_land): floor 13 fought through the
        // shortcut door and won, the climb on floor 15, floor 14 jumped over.
        final took = towerTakeDoor(fork, data, index);
        final run2 = took.copyWith(
          floor: 15,
          crest: 14,
          skippedFloors: const [14],
          status: TowerStatus.climbing,
          lastEvent: const TowerEventResult(
            kind: TowerEventKind.shortcut,
            passed: true,
            from: 13,
            to: 15,
          ),
        );
        await container.read(towerProvider.notifier).setRun(run2);
        await open();
        for (final n in run2.skippedFloors) {
          expect(
            find.byKey(Key('tower_ladder_skipped_$n')),
            findsOneWidget,
            reason: '$why: floor $n carries the slash',
          );
        }
        await shot('skipped');
      }
      expect(tester.takeException(), isNull);
    },
  );
}
