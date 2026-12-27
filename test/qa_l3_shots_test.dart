// QA's L3 read-through pictures of the Tower (drawn only with QA_SHOTS=<folder>;
// without it the file holds one empty test). The real app at 412 x 860, the
// app's fonts, English, a new Tower climb at the floor named:
//   - warrior fights (the Carver's Fury bar and art chips) at floors 5, 14, 25
//   - mage fights (the Drawer's meter, spell chips, PASSIVES and STARTERS) at 3, 14, 25
//   - the floor screens (plates, ink on warden and boss floors)
//   - a contact sheet of the 20 animated bosses and wardens (idle, then attack)
//
//   QA_SHOTS=docs/qa/l3-2.10.365 flutter test test/qa_l3_shots_test.dart
//   QA_SHOTS_ONLY=warrior   draws only the pictures whose name starts with it
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight/fight_boss_anim.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

Future<void> _shot(
  WidgetTester tester,
  GlobalKey key,
  String dir,
  String name,
) async {
  Directory(dir).createSync(recursive: true);
  await tester.runAsync(() async {
    final render =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _real(WidgetTester tester, [int ms = 30, int n = 10]) async {
  for (var i = 0; i < n; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: ms)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Boots the real app on a new Tower climb at [floor]; stops at the floor
/// screen ([intoFight] false) or goes on into the battle.
Future<void> _boot(
  WidgetTester tester,
  GlobalKey key, {
  required String calling,
  required int floor,
  bool intoFight = true,
}) async {
  await tester.runAsync(loadAppFonts);
  mockTts();
  final data = towerDataFromAssets();
  final run = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: calling,
    data: data,
  ).copyWith(floor: floor, events: 0, crest: 0);
  SharedPreferences.setMockInitialValues({
    towerRunPrefsKey: jsonEncode(run.toJson()),
    'tutorial_enabled': false,
  });
  usePhone(tester, const Size(412, 860));
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: const ProviderScope(child: MyApp()),
    ),
  );
  Future<void> settle([int n = 8]) =>
      settleRounds(tester, rounds: n, realMs: 40);
  Future<void> tapKey(String k) async {
    final f = find.byKey(Key(k));
    if (f.evaluate().isEmpty) return;
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first);
    await settle(10);
  }

  await settle(12);
  final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  await tester.runAsync(
    () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en),
  );
  await settle(4);
  await tapKey('menu_tower');
  await tapKey('tower_continue');
  await settle(10);
  if (!intoFight) return;
  await tapKey('tower_fight');
  await settle(12);
  final enter = find.text('Enter Battle');
  if (enter.evaluate().isNotEmpty) {
    await tester.ensureVisible(enter);
    await tester.pump();
    await tester.tap(enter);
    await settle(14);
  }
}

Future<void> _roll(WidgetTester tester) async {
  final roll = find.ancestor(
    of: find.byIcon(Icons.casino),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  for (var i = 0; i < 100; i++) {
    if (roll.evaluate().isNotEmpty &&
        tester.widget<ButtonStyleButton>(roll.first).onPressed != null) {
      break;
    }
    await _real(tester, 100, 1);
  }
  await tester.tap(find.byIcon(Icons.casino));
  await _real(tester, 30, 40);
}

void main() {
  final out = Platform.environment['QA_SHOTS'];
  final only = Platform.environment['QA_SHOTS_ONLY'] ?? '';
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  if (out == null) {
    test('QA_SHOTS draws the L3 pictures', () {});
    return;
  }
  bool want(String n) => n.startsWith(only);

  for (final calling in ['warrior', 'mage']) {
    for (final floor in calling == 'warrior' ? [5, 14, 25] : [3, 14, 25]) {
      final name = '$calling-fight-f$floor';
      if (!want(name)) continue;
      testWidgets(name, (tester) async {
        final key = GlobalKey();
        await _boot(tester, key, calling: calling, floor: floor);
        await _shot(tester, key, out, '$name-1-start');
        await _roll(tester);
        await _shot(tester, key, out, '$name-2-rolled');
        final tile = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              '${(w.key as ValueKey).value}'.startsWith('die_tile_'),
        );
        if (tile.evaluate().isNotEmpty) {
          await tester.tap(tile.first);
          await _real(tester, 30, 12);
          await _shot(tester, key, out, '$name-3-tapped');
        }
        // The strips under the dice scroll: draw them pushed left.
        final anchor = calling == 'mage' ? 'Sharp Stroke' : 'Brace';
        final starter = calling == 'mage' ? 'Full Nib' : null;
        if (find.text(anchor).evaluate().isNotEmpty) {
          await tester.drag(find.text(anchor).first, const Offset(-600, 0));
          await _real(tester, 30, 8);
          if (starter != null && find.text(starter).evaluate().isNotEmpty) {
            await tester.drag(find.text(starter).first, const Offset(-600, 0));
            await _real(tester, 30, 8);
          }
          await _shot(tester, key, out, '$name-4-strips-scrolled');
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final floor in [1, 4, 9, 10, 15, 19, 20, 25, 30]) {
    final name = 'floor-f$floor';
    if (!want(name)) continue;
    testWidgets(name, (tester) async {
      final key = GlobalKey();
      await _boot(
        tester,
        key,
        calling: 'warrior',
        floor: floor,
        intoFight: false,
      );
      await _shot(tester, key, out, name);
      expect(tester.takeException(), isNull);
    });
  }

  if (want('bosses')) {
    for (final attacking in [false, true]) {
      testWidgets('bosses-${attacking ? 'attack' : 'idle'}', (tester) async {
        final key = GlobalKey();
        final ids = bossAnimIds.toList()..sort();
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              color: const Color(0xFF1B1812),
              child: RepaintBoundary(
                key: key,
                child: Wrap(
                  children: [
                    for (final id in ids)
                      SizedBox(
                        width: 124,
                        height: 150,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 124,
                              child: BossAnimFigure(
                                asset: 'assets/visuals/boss_south/$id.png',
                                enemyId: id,
                                attacking: attacking,
                                height: 124,
                              ),
                            ),
                            Text(
                              id,
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        usePhone(tester, const Size(640, 800));
        await _real(tester, 40, 60);
        await tester.pump(Duration(milliseconds: attacking ? 300 : 500));
        await _shot(
          tester,
          key,
          out,
          'bosses-${attacking ? 'attack' : 'idle'}',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
