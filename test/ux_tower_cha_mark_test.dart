// The stat a parley is rolled with, shown where it acts (the user's pick,
// 2 Dec 2026: Charisma only in a talk, nothing in a fight): a small plate by
// the odds, "CHA", "WIS" or "DEX" as the floor's parley asks (Core: Charisma
// one parley in three), a sentence on a tap. PICTURES (UX_SHOTS=<folder>):
// the parley card at 412 in English and 360 in French.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/widgets/ability_radar.dart'
    show abilityAbbrevKey;
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  TowerRun run(int seed, int floor) => TowerRun(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        floor: floor,
        health: 40,
        events: towerPeacefulEvents,
      );

  /// A seed and floor holding a parley whose talk is rolled with [ability].
  (int, int)? parleyWith(String ability) {
    for (var seed = 1; seed < 400; seed++) {
      for (var floor = 2; floor < 29; floor++) {
        final r = run(seed, floor);
        if (towerEventKindOf(r) == TowerEventKind.parley &&
            towerEventOf(r, data)?.ability == ability) {
          return (seed, floor);
        }
      }
    }
    return null;
  }

  // One test for every case (a second one in a file leaks state).
  testWidgets('the parley card names the stat its talk is rolled with', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final key = GlobalKey();
    for (final (lang, width) in <(AppLanguage, double)>[
      (AppLanguage.en, 412),
      (AppLanguage.fr, 360),
    ]) {
      for (final ability in ['charisma', 'wisdom', 'dexterity']) {
        final abbrev = trFor(lang, abilityAbbrevKey(ability));
        final at = parleyWith(ability);
        expect(at, isNotNull, reason: 'a parley rolled with $ability');
        final r = run(at!.$1, at.$2);
        SharedPreferences.resetStatic();
        SharedPreferences.setMockInitialValues({
          'tower_run_v1': jsonEncode(r.toJson()),
          'app_language': lang.name,
          'tutorial_enabled': false,
        });
        usePhone(tester, Size(width, 1000));
        final container = ProviderContainer(
          overrides: [towerDataProvider.overrideWith((ref) async => data)],
        );
        addTearDown(container.dispose);
        await container.read(appLanguageProvider.notifier).setLanguage(lang);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: key,
              child: const MaterialApp(home: TowerFloorScreen()),
            ),
          ),
        );
        for (var i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        await dismissPopins(tester);
        final why = '${lang.name} $ability';
        final mark = find.byKey(const Key('tower_parley_ability_mark'));
        expect(mark, findsOneWidget, reason: why);
        expect(
          find.descendant(of: mark, matching: find.text(abbrev)),
          findsOneWidget,
          reason: '$why: the plate reads $abbrev',
        );
        // It sits by the odds, not over them.
        expect(
          tester.getRect(find.byKey(const Key('tower_parley_chance'))).right,
          lessThanOrEqualTo(tester.getRect(mark).left),
          reason: '$why: the plate is to the right of the percentage',
        );
        // A tap says it.
        await tester.tap(mark);
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byKey(const Key('tower_parley_ability_tip')),
          findsOneWidget,
          reason: '$why: the sentence',
        );
        expect(
          find.textContaining(
            lang == AppLanguage.en
                ? 'counts in this roll'
                : 'compte dans ce jet',
          ),
          findsWidgets,
          reason: '$why: the sentence is in the player\'s language',
        );
        // A second tap puts it away.
        await tester.tap(mark);
        await tester.pump();
        expect(
          find.byKey(const Key('tower_parley_ability_tip')),
          findsNothing,
          reason: '$why: the sentence goes on a second tap',
        );
        await tester.tap(mark);
        await tester.pump();

        if (shots != null && ability == 'charisma') {
          Directory(shots).createSync(recursive: true);
          await tester.runAsync(() async {
            final b = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await b.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File('$shots/cha-parley-${lang.name}-${width.toInt()}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        expect(tester.takeException(), isNull, reason: why);
      }
    }
  });
}
