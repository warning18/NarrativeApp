// A warrior on Tower floor 5 whose die lands the Tower Face: Confirm must stay
// offered and the round must go on. Until v2.10.438 the face was a Steady
// Guard that locked as it landed (no die left on the board, only Confirm);
// from v2.10.439 it lands as a tile like any face. Found as the ~50 % flake of
// ux_dice_board_test (Core, 18 Dec). Fixed fightRandomProvider seeds; the
// test reads `QA_TF_PROBE=1` to list which seeds land the face.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// Seeds whose first roll lands the Tower Face (found with QA_TF_PROBE=1).
/// v2.10.393 (the foes throw their own dice first, drawing from the same
/// random): re-probed; these were 2, 6 and 11.
const _faceSeeds = <int>[11, 22, 24];

Future<void> _boot(WidgetTester tester, int fightSeed) async {
  await tester.runAsync(loadAppFonts);
  mockTts();
  final data = towerDataFromAssets();
  final run =
      towerStart(seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: 5, events: 0, crest: 0);
  SharedPreferences.setMockInitialValues({
    towerRunPrefsKey: jsonEncode(run.toJson()),
    'tutorial_enabled': false,
  });
  usePhone(tester, const Size(412, 860));
  await tester.pumpWidget(ProviderScope(
    overrides: [fightRandomProvider.overrideWithValue(() => Random(fightSeed))],
    child: const MyApp(),
  ));
  Future<void> settle([int n = 8]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  Future<void> tapKey(String k) async {
    final f = find.byKey(Key(k));
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first);
    await settle(10);
  }

  await settle(12);
  final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  await tester.runAsync(
      () => c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en));
  await settle(4);
  await tapKey('menu_tower');
  await tapKey('tower_continue');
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

Future<void> _tapRoll(WidgetTester tester) async {
  bool enabled() => FightPageDriver.of(tester).canRoll;
  for (var i = 0; i < 100 && !enabled(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(enabled(), isTrue, reason: 'Roll never became enabled');
  await FightPageDriver.of(tester).roll();
  for (var i = 0; i < 40; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _tiles = find.byWidgetPredicate((w) =>
    w.key is ValueKey &&
    '${(w.key as ValueKey).value}'.startsWith('die_tile_'));
bool _confirm(WidgetTester tester) => FightPageDriver.of(tester).canConfirm;

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  if (Platform.environment['QA_TF_PROBE'] == '1') {
    testWidgets('probe: which seeds land the Tower Face', (tester) async {
      final hits = <int>[];
      for (var s = 1; s <= 24; s++) {
        await _boot(tester, s);
        await _tapRoll(tester);
        final noDie = _tiles.evaluate().isEmpty;
        // ignore: avoid_print
        print('PROBE seed $s tiles ${_tiles.evaluate().length} '
            'confirm ${_confirm(tester)}');
        if (noDie && _confirm(tester)) hits.add(s);
        await tester.pumpWidget(const SizedBox());
      }
      // ignore: avoid_print
      print('PROBE hits $hits');
    });
    return;
  }

  for (final seed in _faceSeeds) {
    testWidgets(
        'the Tower Face lands (seed $seed): Confirm stays, the round goes on',
        (tester) async {
      await _boot(tester, seed);
      await _tapRoll(tester);
      // v2.10.439: the Tower Face no longer keeps itself (carver_bastion.dart;
      // QA's play of 2.10.411, about one round in five ended on it). It
      // lands as a die tile the player may still reroll; until 2.10.438 it
      // locked as it landed and these seeds left no tile:
      //   expect(_tiles, findsNothing, reason: '... in the kept strip');
      // A face that keeps itself is story's Steady now, proven by
      // steady_keeps_itself_test.
      expect(_tiles, findsWidgets,
          reason: 'seed $seed lands the Tower Face, which no longer locks');
      expect(_confirm(tester), isTrue, reason: 'Confirm is offered');
      await FightPageDriver.of(tester).confirm();
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      // The round went on: Roll is back (or the fight is won), no stuck board.
      expect(
          await FightPageDriver.wait(
              tester,
              (page) =>
                  page.canRoll ||
                  find.textContaining('Victory').evaluate().isNotEmpty ||
                  find.byType(FightScreen).evaluate().isEmpty),
          isTrue,
          reason: 'after Confirm the next round never opened');
    });
  }
}
