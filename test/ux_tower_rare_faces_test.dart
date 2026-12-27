// Rules 10's cards as drawn (R1, off in the app): a rare rule card and the
// fuse card as the fourth card of an opened clan pouch, at 412 px English and
// 360 px French. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerStyledCardFor;
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart'
    show inkDark;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/tower_data.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  setUp(() => towerPouchOverride = true);
  tearDown(() => towerPouchOverride = null);

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('a rare card and the fuse card as the fourth card of a pouch', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final fuseId = (data.merges.keys.toList()..sort()).first;
    final extras = <(String, TowerReward)>[
      for (final id in towerRareCardIds)
        (id, TowerReward(TowerRewardKind.rare, id: id)),
      ('fuse', TowerReward(TowerRewardKind.fuse, id: fuseId)),
    ];
    for (final (lang, width) in <(AppLanguage, double)>[
      (AppLanguage.en, 412),
      (AppLanguage.fr, 360),
    ]) {
      for (final (name, extra) in extras) {
        final start = towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          rules: 7,
          data: data,
        );
        final table = start.copyWith(
          floor: 17,
          status: TowerStatus.choosing,
          table: TowerTableKind.levelUp,
        );
        final opened = towerOpenPouch(table, data, 0);
        expect(opened.pouch, isNotNull);
        final run = opened.copyWith(offer: [...opened.offer, extra]);
        SharedPreferences.setMockInitialValues({
          'app_language': lang.name,
          'tower_run_v1': jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, Size(width, 1100));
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
        await settleRounds(tester, rounds: 30, realMs: 20);
        final why = '$name ${lang.name}';
        expect(tester.takeException(), isNull, reason: why);
        expect(
          find.byKey(const Key('tower_card_3')),
          findsOneWidget,
          reason: '$why: four cards',
        );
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
            File('$shots/rare-$name-${lang.name}-${width.toInt()}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        if (name == extras.first.$1) {
          // The five faces side by side, at card size.
          await tester.pumpWidget(const SizedBox());
          final sheet = GlobalKey();
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: RepaintBoundary(
                key: sheet,
                child: MaterialApp(
                  theme: buildAppTheme(
                    container
                        .read(appPaletteProvider)
                        .schemeFor(Brightness.light),
                  ),
                  home: Scaffold(
                    backgroundColor: inkDark,
                    body: Center(
                      child: Consumer(
                        builder: (context, ref, _) => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (_, card) in extras)
                              towerStyledCardFor(ref, run, data, card),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await settleRounds(tester, rounds: 10, realMs: 20);
          expect(tester.takeException(), isNull, reason: '$why: faces');
          if (shots != null) {
            await tester.runAsync(() async {
              final b =
                  sheet.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await b.toImage(pixelRatio: 2);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              File('$shots/faces-${lang.name}-${width.toInt()}.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          }
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
