// QA guard: the pouch step (live since v2.10.84) on the small phones the
// Tower is held to: 320 x 568 French at 1.3x text, 360 x 740 English at 1.3x,
// 320 x 568 English. test/ux_tower_pouch_screen_test.dart holds the step at
// 412 English and 360 French at normal text; this adds the small ones. For the
// loot table and two Level Up tables (a warrior and a mage), the pouches
// shown, then one opened: nothing overflows, every pouch is whole on the
// screen (inside its width) and every card of the opened pouch can be tapped.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/overflow.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();
  setUp(() => towerPouchOverride = true);
  tearDown(() => towerPouchOverride = null);

  TowerRun loot() {
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    return towerAfterFight(
      start.copyWith(floor: 4),
      data,
      won: true,
      healthLeft: start.health,
    );
  }

  TowerRun levelUp(String calling) =>
      towerStart(
        seed: 5,
        raceId: 'human',
        professionId: calling,
        data: data,
      ).copyWith(
        floor: 12,
        status: TowerStatus.choosing,
        table: TowerTableKind.levelUp,
      );

  testWidgets('the pouch step fits the small phones, shown and opened', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final overflows = captureOverflows();
    var seen = 0;
    for (final (name, make) in <(String, TowerRun Function())>[
      ('loot', loot),
      ('levelup-warrior', () => levelUp('warrior')),
      ('levelup-mage', () => levelUp('mage')),
    ]) {
      for (final (size, lang, scale) in const [
        (Size(320, 568), AppLanguage.fr, 1.3),
        (Size(360, 740), AppLanguage.en, 1.3),
        (Size(320, 568), AppLanguage.en, 1.0),
      ]) {
        final id =
            '$name ${size.width.toInt()}x${size.height.toInt()} '
            '${lang.name} x$scale';
        final run = make();
        expect(run.atPouchStep, isTrue, reason: id);
        SharedPreferences.setMockInitialValues({
          'app_language': lang.name,
          'tower_run_v1': jsonEncode(run.toJson()),
          'tutorial_enabled': false,
        });
        usePhone(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container.read(appLanguageProvider.notifier).setLanguage(lang);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerFloorScreen(),
            ),
          ),
        );
        Future<void> settle() => settleRounds(tester, rounds: 30, realMs: 20);
        await settle();
        expect(
          find.byKey(const Key('tower_pouch_step')),
          findsOneWidget,
          reason: id,
        );
        // Every pouch whole on the screen, side to side.
        for (var i = 0; i < 4; i++) {
          final f = find.byKey(Key('tower_pouch_$i'));
          if (f.evaluate().isEmpty) break;
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(-0.5), reason: '$id pouch $i');
          expect(
            r.right,
            lessThanOrEqualTo(size.width + 0.5),
            reason: '$id pouch $i',
          );
          seen++;
        }
        await tester.tap(find.byKey(const Key('tower_pouch_0')));
        await settle();
        await openClan(tester);
        await settle();
        expect(
          find.byKey(const Key('tower_pouch_opened')),
          findsOneWidget,
          reason: id,
        );
        for (var i = 0; i < 4; i++) {
          final f = find.byKey(Key('tower_card_$i'));
          if (f.evaluate().isEmpty) break;
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(-0.5), reason: '$id card $i');
          expect(
            r.right,
            lessThanOrEqualTo(size.width + 0.5),
            reason: '$id card $i',
          );
        }
        expect(tester.takeException(), isNull, reason: id);
        await tester.pumpWidget(const SizedBox());
      }
    }
    expect(seen, greaterThan(20), reason: 'the walk saw too few pouches');
    expect(overflows, isEmpty, reason: overflows.toSet().take(8).join('\n'));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
