// QA tool: what a round of three foes under the snow costs on the Tower's
// fight page and on today's: the seconds from Confirm to the next Roll, the
// taps a turn takes, and the work of a frame (build, layout and paint; then
// the picture drawn). Not played in CI: a debug build on a shared machine, so
// only the two pages' ratio means anything.
//
// QA_PACE_ROUND=1: the seconds of a plain round against 1, 2 and 3 foes.
//   QA_PACE=1 QA_PACE_RUN=<prefs.json> flutter test \
//       test/qa_fight_page_pace_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart' show data152;

/// The seconds of a plain round against [foes] foes: your blow, their turn.
Future<String> _round(
  WidgetTester tester,
  int foes, {
  bool taps = false,
}) async {
  final s = await openStill(
    tester,
    Still(
      'pace',
      (_) async {},
      faces: [attack()],
      foes: [
        for (final id in [
          'street_bandit',
          'white_soldier',
          'demon_imp',
        ].take(foes))
          (id, foe(id, health: 300)),
      ],
      session: const {'maxHealth': 300, 'currentHealth': 300},
    ),
    AppLanguage.en,
    '',
  );
  final blow = <int>[], turn = <int>[];
  for (var round = 0; round < 3; round++) {
    await s.roll();
    await s.page.confirm();
    var ms = 0, mine = -1;
    while (ms < 60000 && !(mine >= 0 && s.page.canRoll)) {
      if (taps && ms % 320 == 0) await s.page.hurry();
      await tester.pump(const Duration(milliseconds: 16));
      ms += 16;
      if (ms % 160 == 0) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
      }
      if (mine < 0 && s.page.foesTurn) mine = ms;
    }
    blow.add(mine);
    turn.add(ms - mine);
  }
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
  String each(List<int> l) =>
      [for (final v in l) (v / 1000).toStringAsFixed(1)].join(' ');
  return '$foes foes${taps ? ', tapping' : ''}: your blow ${each(blow)} s, '
      'the foes\' turn ${each(turn)} s';
}

void main() {
  if (Platform.environment['QA_PACE_ROUND'] == '1') {
    testWidgets('a plain round against one, two and three foes', (
      tester,
    ) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      for (final page in [false, true]) {
        simpleFightPage = page;
        for (final (foes, taps) in [
          (1, false),
          (2, false),
          (3, false),
          (3, true),
        ]) {
          // ignore: avoid_print
          print(
            '${page ? 'NEW  ' : 'TODAY'} '
            '${await _round(tester, foes, taps: taps)}',
          );
        }
      }
    }, timeout: const Timeout(Duration(minutes: 20)));
    return;
  }
  if (Platform.environment['QA_PACE'] != '1') {
    test('the pace is measured only with QA_PACE=1', () {});
    return;
  }
  testWidgets('a round of three foes under the snow, both pages', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    // A climb of the bot's (QA_PACE_RUN, a prefs.json of
    // qa_tower_make_saves_test), so the hero lives through the round; its
    // first floor 21 (snow in all seasons) that holds three foes.
    final prefs = jsonDecode(
      File(Platform.environment['QA_PACE_RUN']!).readAsStringSync(),
    ) as Map<String, dynamic>;
    final saved = jsonDecode(
      prefs.entries.firstWhere((e) => e.key.endsWith('tower_run_v1')).value
          as String,
    ) as Map<String, dynamic>;
    late TowerRun run;
    for (var seed = 1; seed < 400; seed++) {
      run = TowerRun.fromJson({...saved, 'seed': seed, 'floor': 21});
      run = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
      final floor = towerFloorOf(run, data152);
      if (floor.kind == TowerFloorKind.fight &&
          !floor.ambush &&
          floor.enemyIds.length == 3) {
        break;
      }
    }
    String line(String what, List<int> us) {
      final s = [...us]..sort();
      return '$what: ${s.length} frames, middle ${s[s.length ~/ 2] / 1000} ms, '
          'slowest tenth ${s[s.length * 9 ~/ 10] / 1000} ms, '
          'worst ${s.last / 1000} ms';
    }

    for (final pass in [0, 1, 0, 1]) {
      simpleFightPage = pass == 1;
      final page = pass == 1 ? 'NEW  ' : 'TODAY';
      final s = await openStillRun(tester, 'pace', run, AppLanguage.en, '/tmp');
      final work = <int>[], draw = <int>[];
      Future<int> steps(bool Function() done) async {
        var ms = 0;
        while (!done() && ms < 40000) {
          final watch = Stopwatch()..start();
          await tester.pump(const Duration(milliseconds: 16));
          work.add(watch.elapsedMicroseconds);
          ms += 16;
          if (ms % 160 == 0) {
            await tester.runAsync(() async {
              final object =
                  s.boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final watch = Stopwatch()..start();
              final ui.Image image = await object.toImage(pixelRatio: 2);
              await image.toByteData();
              draw.add(watch.elapsedMicroseconds);
              image.dispose();
            });
          }
        }
        return ms;
      }

      await s.page.roll();
      final toConfirm = await steps(() => s.page.canConfirm);
      await s.page.confirm();
      await steps(() => !s.page.canConfirm);
      final toRoll = await steps(() => s.page.canRoll || s.won != null);
      // ignore: avoid_print
      print(
        '$page (${towerHeroOf(run, data152).maxHealth} health) Roll to Confirm ${toConfirm / 1000} s, Confirm to Roll '
        '${toRoll / 1000} s (won ${s.won}) | ${line('work', work)} | '
        '${line('drawing', draw)}',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
