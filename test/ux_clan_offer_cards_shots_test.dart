// The clans' offer as built (v2.6.0, docs/simulation/tower-clan-offers.md):
// three clans' gifts on the cards (each its clan, what it moves and the
// standing), and, with a clan at the oath's step, its oath; and the floor-15
// oath of a climb with none at that step (#1153). English at
// 412 px, French at 360 px, with no overflow; pictures with
// UX_SHOTS=<folder>. UX restyles the cards; this is the look as built.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_line.dart'
    show TowerOathPips;
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
    events: 0,
    rules: 2,
  );
  final shots = Platform.environment['UX_SHOTS'];

  // The gifts of the three start clans; and a run whose Mire stands at the
  // oath's step (three of its gifts taken), its oath on the table.
  final gifts = start.copyWith(
    status: TowerStatus.choosing,
    table: TowerTableKind.levelUp,
    offer: const [
      TowerReward(TowerRewardKind.skill, id: 'second_wind', clan: 'mire'),
      TowerReward(TowerRewardKind.skill, id: 'shadow_step', clan: 'dominion'),
      TowerReward(TowerRewardKind.skill, id: 'void_blast', clan: 'penitents'),
    ],
  );
  final oath = start.copyWith(
    floor: 4,
    status: TowerStatus.choosing,
    table: TowerTableKind.levelUp,
    // On rules 2 a clan's gift is a Level Up card (TowerRun.levelUps).
    levelUps: {
      for (var f = 1; f <= 3; f++)
        f: const [
          TowerReward(TowerRewardKind.skill, id: 'human_resolve', clan: 'mire'),
        ],
    },
    offer: const [
      TowerReward(TowerRewardKind.clanOath, id: 'mire'),
      TowerReward(TowerRewardKind.skill, id: 'shadow_step', clan: 'dominion'),
    ],
  );

  // The floor-15 oath (#1153): an unsworn run at floor 16 (floor 15 is a
  // boon floor), the Mire at 4, none at the oath's step: the highest-standing
  // clan's oath dealt as built by towerAfterFight.
  // On rules 2 the loot table comes first; none taken, the Level Up table
  // follows with the oath in front.
  final pity = towerPick(
    towerAfterFight(
      start.copyWith(
        floor: 16,
        levelUps: {
          for (var f = 1; f <= 2; f++)
            f: const [
              TowerReward(
                TowerRewardKind.skill,
                id: 'human_resolve',
                clan: 'mire',
              ),
            ],
        },
      ),
      data,
      won: true,
      healthLeft: start.health,
    ),
    data,
    null,
  );

  testWidgets('the clans\' offer and the oath, English and French', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final (lang, width) in [
      (AppLanguage.en, 412.0),
      (AppLanguage.fr, 360.0),
      (AppLanguage.en, 360.0),
      (AppLanguage.fr, 412.0),
    ]) {
      for (final (name, run) in [
        ('gifts', gifts),
        ('oath', oath),
        ('pity', pity),
      ]) {
        SharedPreferences.setMockInitialValues({
          'app_language': lang.name,
          'tower_run_v1': jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, Size(width, 900));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container.read(appLanguageProvider.notifier).setLanguage(lang);
        final key = GlobalKey();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                key: UniqueKey(),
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
        Future<void> settle([int n = 30]) =>
            settleRounds(tester, rounds: n, realMs: 20);

        await settle();
        for (
          var i = 0;
          i < 20 &&
              find.byKey(const Key('tower_card_0')).evaluate().isEmpty &&
              find
                  .byKey(const Key('tower_oath_moment_mire'))
                  .evaluate()
                  .isEmpty;
          i++
        ) {
          final level = find.byType(LevelUpScreen);
          if (level.evaluate().isNotEmpty) {
            Navigator.of(tester.element(level)).pop();
          }
          final take = find.byKey(const Key('loot_sheet_take'));
          if (take.evaluate().isNotEmpty) await tester.tap(take);
          await settle(5);
        }
        // The head walks to its notch, then the rail gives the cards its room.
        await settle(25);
        final error = tester.takeException();
        if (shots != null) {
          Directory(shots).createSync(recursive: true);
          await tester.runAsync(() async {
            final b =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await b.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File('$shots/floor16-$name-${lang.name}-${width.toInt()}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        expect(error, isNull, reason: '$name ${lang.name}');
        // The floor-15 oath is the oath moment of rules 2 (its own screen:
        // the standing, the die, Swear and Not now), not a card on the table.
        expect(
          find.byKey(
            Key(name == 'pity' ? 'tower_oath_moment_mire' : 'tower_card_0'),
          ),
          findsOneWidget,
          reason: '$name ${lang.name}',
        );
        if (name == 'pity') {
          expect(
            find.text('4/$towerOathStep'),
            findsOneWidget,
            reason: 'the Mire stands at 4',
          );
          expect(
            find.byKey(const Key('tower_oath_swear_mire')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('tower_oath_not_now')), findsOneWidget);
        }
        if (name == 'gifts') {
          // (The frame title of the plain table of rules 1 is not on the
          // styled table of rules 2: its cards carry the standing line.)
          expect(find.byKey(const Key('tower_offer_frame')), findsNothing);
          // v2.10.450 (UX-2's oath line): before an oath a gift card shows
          // the oath's way, its word and pips (tower_oath_line.dart), no
          // longer the standing line.
          expect(find.byType(TowerOathPips), findsWidgets);
        } else if (name == 'oath') {
          // The styled card sets the kind in capitals.
          final kind = trFor(lang, 'tower_kind_oath').toLowerCase();
          expect(
            find.byWidgetPredicate(
              (w) => w is Text && (w.data ?? '').toLowerCase() == kind,
            ),
            findsWidgets,
          );
        } else {
          expect(
            run.offer.first,
            const TowerReward(TowerRewardKind.clanOath, id: 'mire'),
          );
        }
      }
    }
  });
}
