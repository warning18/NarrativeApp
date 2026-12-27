// The pouch screen as built (rules 7, behind towerPouchLive): the table's
// pouches as tall card backs with their emblems, a tap opens one and its cards
// come on the table with a small header; a loot table and a Level Up table.
// English at 412 px, French at 360 px. Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_packet.dart'
    show towerPacketHeightFor, towerPacketsOn;
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show towerPouchBackHeight, towerPouchHeightOf, towerPouchSmallHeight;
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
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

  TowerRun loot() {
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    return towerAfterFight(
      start.copyWith(floor: 3),
      data,
      won: true,
      healthLeft: start.health,
    );
  }

  TowerRun levelUp([String calling = 'warrior']) {
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: calling,
      rules: 7,
      data: data,
    );
    return start.copyWith(
      floor: 12,
      status: TowerStatus.choosing,
      table: TowerTableKind.levelUp,
    );
  }

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('the pouch step and an opened pouch, loot and Level Up', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    for (final (name, make, lang, width)
        in <(String, TowerRun Function(), AppLanguage, double)>[
          ('loot', loot, AppLanguage.en, 412),
          ('levelup', levelUp, AppLanguage.en, 412),
          ('loot', loot, AppLanguage.fr, 360),
          ('levelup', levelUp, AppLanguage.fr, 360),
          ('levelup-mage', () => levelUp('mage'), AppLanguage.en, 412),
          ('levelup-mage', () => levelUp('mage'), AppLanguage.fr, 360),
        ]) {
      final run = make();
      expect(run.atPouchStep, isTrue);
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
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerFloorScreen(),
            ),
          ),
        ),
      );
      Future<void> settle([int n = 30]) =>
          settleRounds(tester, rounds: n, realMs: 20);
      Future<void> shot(String file) async {
        if (shots == null) return;
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/pouch-$name-${lang.name}-${width.toInt()}-$file.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      final why = '$name ${lang.name}';
      await settle();
      expect(
        find.byKey(const Key('tower_pouch_step')),
        findsOneWidget,
        reason: why,
      );
      expect(find.byKey(const Key('tower_pouch_0')), findsOneWidget);
      expect(find.byKey(const Key('tower_pouch_2')), findsOneWidget);
      expect(
        find.byKey(const Key('tower_card_0')),
        findsNothing,
        reason: 'no card before a pouch is opened',
      );
      expect(tester.takeException(), isNull, reason: why);
      await shot('1-pouches');

      await tester.tap(find.byKey(const Key('tower_pouch_0')));
      await settle();
      await openClan(tester);
      await settle();
      expect(
        find.byKey(const Key('tower_pouch_step')),
        findsNothing,
        reason: why,
      );
      expect(
        find.byKey(const Key('tower_pouch_opened')),
        findsOneWidget,
        reason: why,
      );
      // The marker has no size and no words: nothing says "pouch opened"
      // (the user's note: "we just did it").
      expect(
        tester.getSize(find.byKey(const Key('tower_pouch_opened'))).height,
        0,
        reason: why,
      );
      expect(find.textContaining('pouch opened'), findsNothing, reason: why);
      expect(find.textContaining('ouverte'), findsNothing, reason: why);
      expect(
        find.byKey(const Key('tower_card_0')),
        findsOneWidget,
        reason: why,
      );
      expect(tester.takeException(), isNull, reason: why);
      await shot('2-opened');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a climb without pouches shows no pouch step', (tester) async {
    towerPouchOverride = false;
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      rules: 7,
      data: data,
    );
    expect(start.pouches, isFalse);
    final run = towerAfterFight(
      start.copyWith(floor: 3),
      data,
      won: true,
      healthLeft: start.health,
    );
    expect(run.atPouchStep, isFalse);
    expect(run.offer, isNotEmpty);
  });

  testWidgets('a taller card back keeps its width and takes its height', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TowerCardBack(key: Key('face'), name: 'Gift'),
              TowerCardBack(key: Key('tall'), height: towerPouchBackHeight),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('face'))),
      const Size(towerStyledCardWidth, towerStyledCardHeight),
    );
    expect(
      tester.getSize(find.byKey(const Key('tall'))),
      const Size(towerStyledCardWidth, towerPouchBackHeight),
    );
  });

  test('a loot pouch is the shorter back, a clan\'s the tall one', () {
    for (final kind in TowerPouchKind.values) {
      final h = towerPouchHeightOf(TowerPouch(kind: kind, id: kind.name));
      // Packets keep their picture's shape: a clan's (46 x 102) is the
      // taller, a loot packet's (46 x 88) the shorter.
      expect(
        h,
        towerPacketsOn
            ? towerPacketHeightFor(
                TowerPouch(kind: kind, id: kind.name),
                towerStyledCardWidth,
              )
            : kind == TowerPouchKind.clan
            ? towerPouchBackHeight
            : towerPouchSmallHeight,
        reason: kind.name,
      );
      if (towerPacketsOn && kind != TowerPouchKind.clan) {
        expect(
          h,
          lessThan(
            towerPouchHeightOf(
              const TowerPouch(kind: TowerPouchKind.clan, id: 'crows'),
            ),
          ),
        );
      }
    }
    expect(towerPouchSmallHeight / towerPouchBackHeight, closeTo(0.72, 0.01));
  });
}
