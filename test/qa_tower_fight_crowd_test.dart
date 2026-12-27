// QA guard for the Tower's fight page (the user, 24 December 2026: "don't
// crowd the enemies"): with one, two and three foes, on a small French phone,
// no figure and no plate lies over another, and all stand on the screen, as
// the hand waits, as it is aimed and as the foes strike.
//
// QA_CROWD_ONLY=<text>: only the scenes whose name holds it.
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

final _all = Platform.environment['QA_CROWD_ALL'] == '1';
final _shots = Platform.environment['QA_CROWD_SHOTS'];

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
        '${descent ? 'descent' : 'tower'} $foes foe${foes > 1 ? 's' : ''}'
        '${_all ? ' floor ${run.floor}' : ''}',
        () => run,
      );
    }

    for (var seed = 1; seed <= (_all ? 40 : 60); seed++) {
      final mode = descent ? 'descent' : 'tower';
      if (!_all && kept.keys.where((k) => k.startsWith(mode)).length == 3) {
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

/// What stands on the page now, by name.
Map<String, Rect> _standing(WidgetTester tester) {
  final out = <String, Rect>{};
  void add(String what, bool Function(String key) test) {
    for (final e in keyed(test).evaluate()) {
      final box = e.renderObject;
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      out['$what ${(e.widget.key! as ValueKey<String>).value}'] =
          MatrixUtils.transformRect(
            box.getTransformTo(null),
            Offset.zero & box.size,
          );
    }
  }

  add('figure', (k) => k.startsWith('simple_foe_enemy_') || k == 'simple_hero');
  add(
    'plate',
    (k) => k.startsWith('enemy_slot_') || k.startsWith('party_slot_'),
  );
  return out;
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
  test('the scenes have one, two and three foes in both modes', () {
    for (final mode in ['tower', 'descent']) {
      for (final foes in ['1 foe', '2 foes', '3 foes']) {
        expect(
          scenes.keys.where((k) => k.startsWith('$mode $foes')),
          isNotEmpty,
          reason: '$mode, $foes',
        );
      }
    }
  });

  // One test for all: the page keeps its figures' pictures, and a picture
  // loaded in one test never comes in the next.
  testWidgets('nobody stands over another, French, on a small phone', (
    tester,
  ) async {
    final wrong = <String>[];
    for (final size in [
      const Size(360, 640),
      if (_all) ...[const Size(360, 800), const Size(412, 860)],
    ]) {
      for (final MapEntry(key: name, value: saved) in scenes.entries) {
        if (!name.contains(Platform.environment['QA_CROWD_ONLY'] ?? '')) {
          continue;
        }
        final title = '$name, ${size.width.round()}x${size.height.round()} FR';
        wrong.addAll([
          for (final w in await _crowded(tester, title, saved, size))
            '$title, $w',
        ]);
      }
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 20)));
}

/// Plays one round of [saved]'s fight and tells what stands over what.
Future<Set<String>> _crowded(
  WidgetTester tester,
  String title,
  TowerRun saved,
  Size size,
) async {
  final onError = FlutterError.onError;
  final rig = Rig152(
    tester,
    _shots ?? Directory.systemTemp.path,
    AppLanguage.fr,
  )..screen = title;
  rig.listen();
  final run = saved.copyWith(health: towerHeroOf(saved, data152).maxHealth);
  await rig.boot(runPrefs152(run), size: size, fightSeed: 3);
  await rig.openTower();
  await rig.settle(14);
  for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
    if (rig.has(k)) await rig.tapKey(k);
  }
  FightPageDriver page() => FightPageDriver.of(tester, AppLanguage.fr);
  final fight = keyed(
    (k) => k.startsWith('tower_fight') && !k.contains('faces'),
  );
  // A floor that is still scrolling may let the first tap by.
  for (var i = 0; i < 4 && !page().canRoll; i++) {
    if (fight.evaluate().isNotEmpty) {
      await tester.ensureVisible(fight.first);
      await tester.pump();
      await tester.tap(fight.first, warnIfMissed: false);
      await rig.settle(12);
    }
    await page().enter();
    await rig.settle(12);
  }

  final wrong = <String>{};
  var looked = 0;
  final foes = towerFloorOf(run, data152).enemyIds.length;
  void look(String when) {
    final all = _standing(tester).entries.toList();
    final giant = keyed((k) => k.startsWith('colossus_scene_'));
    if (giant.evaluate().isNotEmpty) return; // A page of its own.
    if (all.where((e) => e.key.startsWith('plate enemy')).length < foes) {
      return;
    }
    looked++;
    // A clear gap between a foe's feet and the hero's head (UX-2, 24 Dec).
    final hero = all
        .where((e) => e.key == 'figure simple_hero')
        .map((e) => e.value)
        .firstOrNull;
    if (hero != null) {
      for (final f in all.where(
        (e) => e.key.startsWith('figure simple_foe_'),
      )) {
        final across = f.value.right > hero.left && f.value.left < hero.right;
        if (across && f.value.bottom > hero.top - 3) {
          wrong.add(
            '$when: ${f.key} stands on the hero\'s head '
            '(feet ${f.value.bottom.round()}, head ${hero.top.round()})',
          );
        }
      }
    }
    final screen = (Offset.zero & size).inflate(1);
    for (final (i, a) in all.indexed) {
      if (screen.expandToInclude(a.value) != screen) {
        wrong.add('$when: ${a.key} leaves the screen (${a.value})');
      }
      for (final b in all.skip(i + 1)) {
        // The hero's own plate stands at his shoulder: the page's design.
        if ({a.key, b.key}.every(
          (k) => k == 'figure simple_hero' || k.startsWith('plate party_slot_'),
        )) {
          continue;
        }
        final over = a.value.intersect(b.value);
        if (over.width <= 1 || over.height <= 1) continue;
        wrong.add(
          '$when: ${a.key} and ${b.key} share '
          '${over.width.round()}x${over.height.round()}',
        );
      }
    }
  }

  Future<void> until(bool Function() done, [String? when]) async {
    for (var i = 0; i < 300 && !done(); i++) {
      if (when != null && i % 4 == 0) look(when);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 3)),
      );
    }
  }

  await until(() => page().canRoll);
  look('waiting for Roll');
  await page().roll();
  await until(() => page().canConfirm);
  look('the die on the table');
  if (_shots != null) {
    await rig.shot(title.replaceAll(RegExp('[ ,]+'), '-'), audit: false);
  }
  // A giant fills the screen: a page of its own, with nothing to crowd.
  final giant = keyed((k) => k.startsWith('colossus_scene_'))
      .evaluate()
      .isNotEmpty;
  await page().confirm();
  await until(() => page().foesTurn, 'the blow');
  await until(() => page().canRoll, 'the foes\' turn');
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
  FlutterError.onError = onError;
  if (!giant && looked < 2) {
    wrong.add('the page was not seen ($looked looks, ${rig.errors})');
  }
  return wrong..addAll(rig.errors.where((e) => e.contains('overflowed')));
}
