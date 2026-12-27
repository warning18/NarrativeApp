// UX guard (the health display): after every round the plates show the real health.
// Based on QA's crowd guard for the Tower's fight page (the user, 24 December 2026: "don't
// crowd the enemies"): with one, two and three foes, on a small French phone,
// no figure and no plate lies over another, and all stand on the screen, as
// the hand waits, as it is aimed and as the foes strike.
//
// QA_CROWD_ALL=1 plays every scene the bot meets (each floor's plate with each
// number of foes) at 360x640, 360x800 and 412x860; QA_CROWD_SHOTS=<folder>
// keeps the pictures.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

/// A run standing before a fight of each kind: by mode and number of foes, and
/// with [_all] by floor too.
Map<String, TowerRun> _scenes() {
  final kept = <String, TowerRun>{};
  for (final descent in [false, true]) {
    void look(TowerRun at) {
      var run = at;
      if (descent && descentNeedsRoute(run)) {
        run = descentStep(run, towerBotWayOf(run, data152).id);
      }
      if (run.status != TowerStatus.climbing ||
          run.pendingGear != null ||
          descentStopPending(run) ||
          towerLandingStepOf(run, data152) != TowerLandingStep.fight) {
        return;
      }
      final foes = towerFloorOf(run, data152).enemyIds.length;
      kept.putIfAbsent(
        '${descent ? 'descent' : 'tower'} $foes foe${foes > 1 ? 's' : ''}',
        () => run,
      );
    }

    for (var seed = 1; seed <= 60; seed++) {
      final mode = descent ? 'descent' : 'tower';
      if (kept.keys.where((k) => k.startsWith(mode)).length == 3) {
        break;
      }
      playTowerRun(
        seed: seed,
        data: data152,
        professionId: 'warrior',
        progress: towerAllUnlocked,
        descent: descent,
        pouchChoice: sweepPouchChoice,
        onTable: (run, i) =>
            look(towerBotGear(towerPick(run, data152, i), data152)),
        onFight: (run, _) => look(run),
      );
    }
  }
  return kept;
}

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  final scenes = _scenes();
  final three = scenes.entries.firstWhere((e) => e.key.startsWith('tower 3'));

  for (final fast in [false, true]) {
    testWidgets(
      'three foes, ${fast ? 'with' : 'without'} fast taps: after each round '
      'the plates show the real health',
      (tester) async {
        final onError = FlutterError.onError;
        final rig = Rig152(tester, Directory.systemTemp.path, AppLanguage.en)
          ..screen = 'hp display';
        rig.listen();
        try {
          final run = three.value.copyWith(
            health: towerHeroOf(three.value, data152).maxHealth,
          );
          await rig.boot(
            runPrefs152(run),
            size: const Size(360, 800),
            fightSeed: 3,
          );
          await rig.openTower();
          await rig.settle(14);
          for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
            if (rig.has(k)) await rig.tapKey(k);
          }
          final fight = keyed(
            (k) => k.startsWith('tower_fight') && !k.contains('faces'),
          );
          if (fight.evaluate().isNotEmpty) {
            await tester.ensureVisible(fight.first);
            await tester.pump();
            await tester.tap(fight.first, warnIfMissed: false);
            await rig.settle(12);
          }
          FightPageDriver page() => FightPageDriver.of(tester, AppLanguage.en);
          await page().enter();

          Future<void> until(bool Function() done) async {
            for (var i = 0; i < 400 && !done(); i++) {
              if (fast && page().foesTurn && i % 6 == 0) await page().hurry();
              await tester.pump(const Duration(milliseconds: 50));
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 3)),
              );
            }
          }

          final wrong = <String>[];
          for (var round = 1; round <= 3; round++) {
            await until(() => page().canRoll);
            if (!page().canRoll) break;
            await page().roll();
            await until(() => page().canConfirm);
            await page().confirm();
            await until(() => page().foesTurn);
            await until(() => page().canRoll);
            // Every number and bar has had its time.
            await tester.pump(const Duration(seconds: 6));
            final plates = [
              for (final p in keyed(
                (k) => k.startsWith('enemy_slot_'),
              ).evaluate())
                (p.widget.key! as ValueKey<String>).value,
            ];
            for (final key in plates) {
              if (find.byKey(ValueKey(key)).evaluate().isEmpty) continue;
              final shown = find
                  .descendant(
                    of: find.byKey(ValueKey(key)),
                    matching: find.byKey(const ValueKey('fight_plate_hp')),
                  )
                  .evaluate()
                  .map((e) => e.widget)
                  .whereType<Text>()
                  .map((t) => t.data)
                  .firstOrNull;
              await tester.longPress(
                find.byKey(ValueKey(key)),
                warnIfMissed: false,
              );
              await tester.pump(const Duration(milliseconds: 700));
              final sheet = find
                  .textContaining(RegExp(r'^HP \d+ / \d+'))
                  .evaluate()
                  .map((e) => (e.widget as Text).data!)
                  .firstOrNull;
              await page().closeSheet();
              if (shown == null || sheet == null) continue;
              final m = RegExp(r'^HP (\d+) / (\d+)').firstMatch(sheet)!;
              final real = '${m[1]}/${m[2]}';
              if (shown != real) {
                wrong.add('round $round, $key: shows $shown, is $real');
              }
            }
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
          FlutterError.onError = onError;
          // ignore: avoid_print
          if (rig.errors.isNotEmpty) print('RIG ERRORS: ${rig.errors}');
          expect(wrong, isEmpty, reason: wrong.join('\n'));
        } catch (e, st) {
          FlutterError.onError = onError;
          // ignore: avoid_print
          print('TEST BODY FAILED: $e\n$st\nRIG: ${rig.errors}');
          rethrow;
        }
      },
      timeout: const Timeout(Duration(minutes: 6)),
    );
  }
}
