// The Tower's signals (issues #1849, #1850, #1855, #1729): a foe that flees
// says so, a frozen foe reads FROZEN, a race won is told above the doors, a
// Warden beaten gets its line, and the stall gives its real reason.
// Pictures with UX_SHOTS=<folder>.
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
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_store_refusal.dart';
import 'package:narrative_data_app/screens/tower/tower_warden_word.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/foe_flight.dart';
import 'package:narrative_data_app/widgets/pool_meter.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 200, child: child)),
      ),
    );

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  tearDown(() => towerDoorsOverride = null);

  test('the stall says coins only when coins are short', () {
    TowerStoreGood good(TowerStoreGoodKind kind, String id, int price) =>
        TowerStoreGood(
          kind: kind,
          id: id,
          price: price,
          amount: 1,
          soldOut: false,
          affordable: false,
        );
    // 205 coins, a candle at 10 and health already full (the issue's case).
    final candle = good(TowerStoreGoodKind.rareWare, 'relic_light', 10);
    expect(towerStallShort(candle, 205), isFalse);
    expect(towerStallRefusalKey(candle, 205), 'tower_merchant_no_use_health');
    expect(towerStallRefusalKey(candle, 4), 'tower_merchant_poor');
    expect(
      towerStallRefusalKey(
        good(TowerStoreGoodKind.rareWare, 'skill_fuse', 10),
        205,
      ),
      'tower_merchant_no_use_fuse',
    );
    // A salve refused at full health (2.10.460) says so.
    expect(
      towerStallRefusalKey(good(TowerStoreGoodKind.salve, 'salve', 3), 205),
      'tower_merchant_no_use_health',
    );
    expect(
      towerStallRefusalKey(good(TowerStoreGoodKind.potions, 'potions', 4), 205),
      'tower_merchant_no_use_bag',
    );
    expect(
      towerStallRefusalKey(
        good(TowerStoreGoodKind.rareWare, 'dice_clan', 10),
        205,
      ),
      'tower_merchant_no_use',
    );
  });

  test('the Warden\'s line is for a Warden\'s floor of the Tower', () {
    final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    expect(towerWardenWordShows(run.copyWith(floor: 5)), isTrue);
    expect(towerWardenWordShows(run.copyWith(floor: 4)), isFalse);
    expect(towerWardenWordShows(run.copyWith(floor: 10)), isFalse);
    // Its floor's mark and the Warden's own.
    expect(towerWardenMarksOf(run.copyWith(floor: 5)), greaterThan(1));
  });

  testWidgets('frost pips read FROZEN when the Chill went into a freeze', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const FrostPips(stacks: 2, cap: 3)));
    await tester.pumpWidget(
      _wrap(const FrostPips(stacks: 0, cap: 3, frozen: true)),
    );
    await tester.pump();
    expect(find.text('FROZEN'), findsOneWidget);
    expect(find.text('FROST MELTED'), findsNothing);
    // The ice gone: the count again, and no "melted" for a thaw.
    await tester.pumpWidget(_wrap(const FrostPips(stacks: 0, cap: 3)));
    await tester.pump();
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('FROST MELTED'), findsNothing);
  });

  testWidgets('a foe that flees shows its word, then keeps its tag', (
    tester,
  ) async {
    Widget card(bool fled) => _wrap(
          FoeFlight(
            fled: fled,
            word: 'Flees!',
            tag: 'Fled',
            child: const SizedBox(height: 60, child: Text('Harbour Rat')),
          ),
        );
    await tester.pumpWidget(card(false));
    expect(find.byKey(const Key('foe_flees_word')), findsNothing);
    expect(find.byKey(const Key('foe_fled_tag')), findsNothing);
    await tester.pumpWidget(card(true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Flees!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('foe_flees_word')), findsNothing);
    expect(find.text('FLED'), findsOneWidget);
    expect(find.text('Harbour Rat'), findsOneWidget);
  });

  testWidgets('the pack-break line shows once, for a moment', (tester) async {
    Widget line(bool broken) =>
        _wrap(PackBreakLine(broken: broken, text: 'The pack breaks.'));
    await tester.pumpWidget(line(false));
    expect(find.text('The pack breaks.'), findsNothing);
    await tester.pumpWidget(line(true));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The pack breaks.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('The pack breaks.'), findsNothing);
  });

  // One test for both pages (a second one in a file leaks the first's state).
  testWidgets(
    'a race won is told above the doors, a Warden beaten on its page',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      final seed = [
        for (var s = 1; s < 200; s++)
          if (towerDoorDrawOf(s, 1).isNotEmpty) s,
      ].first;
      for (final lang in [AppLanguage.en, AppLanguage.fr]) {
        for (final scene in ['race', 'warden']) {
          towerDoorsOverride = true;
          late final TowerRun run;
          if (scene == 'race') {
            // A rival outrun on floor 6: floor 7 skipped, the fork of floor 8.
            final start = towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              rules: 12,
              data: data,
            );
            run = towerDealDoors(
              start.copyWith(
                floor: 8,
                health: 30,
                status: TowerStatus.climbing,
                lastEvent: const TowerEventResult(
                  kind: TowerEventKind.rival,
                  passed: true,
                  from: 6,
                  to: 8,
                ),
              ),
            );
            expect(towerDoorPending(run), isTrue);
          } else {
            final start = towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              rules: towerRulesLive,
              data: data,
            ).copyWith(floor: 5);
            run = towerAfterFight(
              start,
              data,
              won: true,
              healthLeft: start.health,
              rounds: 6,
            );
          }
          SharedPreferences.setMockInitialValues({
            'app_language': lang.name,
            'tower_run_v1': jsonEncode(run.toJson()),
            'tutorial_enabled': false,
          });
          usePhone(tester, const Size(360, 800));
          final container = ProviderContainer();
          addTearDown(container.dispose);
          await container.read(appLanguageProvider.notifier).setLanguage(lang);
          final key = GlobalKey();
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
          if (shots != null) {
            Directory(shots).createSync(recursive: true);
            await tester.runAsync(() async {
              final b = key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
              final image = await b.toImage(pixelRatio: 2);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              File('$shots/signal-$scene-${lang.name}.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          }
          final why = '$scene ${lang.name}';
          if (scene == 'race') {
            expect(
              find.byKey(const Key('tower_door_step')),
              findsOneWidget,
              reason: why,
            );
            expect(
              find.byKey(const Key('tower_event_result')),
              findsOneWidget,
              reason: '$why: the race won, above the doors',
            );
            expect(
              find.textContaining(
                lang == AppLanguage.en ? 'outrun your rival' : 'devancez',
              ),
              findsOneWidget,
              reason: why,
            );
          } else {
            expect(
              find.byKey(const Key('tower_warden_word')),
              findsOneWidget,
              reason: why,
            );
          }
        }
      }
    },
  );
}
