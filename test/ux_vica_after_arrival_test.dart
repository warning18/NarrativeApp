// One voice at a time (2.10.541, the manager's call on QA's 540 pages): while
// a floor's arrival notice is up, Vica's tip ("Double-tap your hero…") waits;
// it comes once the notice is closed. Tower and Descent.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind;
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart' show InkPopupNotice;
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

/// A descent begun as the app begins one, walked down (each fight won) to
/// its first arrival that tells three rows with a storm.
TowerRun _stormyDescent() {
  var run = towerBeginRun(
      seed: 1,
      raceId: 'human',
      professionId: 'ranger',
      progress: const TowerProgress(),
      data: data152,
      descent: true);
  for (var guard = 0; guard < 80 && !run.isOver; guard++) {
    if (descentNeedsRoute(run)) {
      final ways = descentWaysOf(run);
      run = descentStep(
          run,
          ways
              .firstWhere((n) => n.kind == DescentNodeKind.fight,
                  orElse: () => ways.first)
              .id,
          data: data152);
    } else if (run.status == TowerStatus.climbing) {
      final fx = towerArrivalEffectsOf(run, towerFloorEffectsOf(run, data152));
      if (fx.length >= 3 &&
          fx.any((e) => e.kind == TowerFloorEffectKind.storm)) {
        return run;
      }
      final full = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
      run = towerAfterFight(full, data152, won: true, healthLeft: full.health);
    } else if (run.status == TowerStatus.choosing) {
      run = run.atPouchStep
          ? towerOpenPouch(run, data152, 0)
          : towerPick(run, data152, null);
    }
  }
  throw StateError('no stormy arrival');
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerBonfireOn = true;
    towerArrivalWeatherStays = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerArrivalWeatherStays = false;
  });

  for (final (name, make) in <(String, TowerRun Function())>[
    ('a Descent guardian in a storm', _stormyDescent),
    // Begun on rules 36: its first floor still has weather to tell (rules
    // 37 clears a new climb's floors 1 to 5; her tip is the first floor's,
    // so floor 6 can't hold this case).
    ('the Tower\'s first floor (rules 36)', () => climb152(1, rules: 36)),
  ]) {
    testWidgets('$name: Vica waits for the arrival notice', (tester) async {
      await tester.runAsync(loadAppFonts);
      const size = Size(360, 640);
      final rig = Rig152(tester, '/tmp/ux_vica_after_arrival', AppLanguage.en);
      await rig.boot(runPrefs152(make(), arrival: true), size: size);
      usePhone(tester, size, bars: (24, 48));
      await rig.openTower();
      await rig.settle(30);
      expect(find.byKey(const Key('tower_arrival')), findsOneWidget,
          reason: 'the arrival notice is up');
      expect(find.byKey(const Key('tower_inventory_hint')), findsNothing,
          reason: 'no tip over the notice');
      final ok = find.byKey(const Key('tower_arrival_ok'));
      await tester.tap(ok.evaluate().isNotEmpty
          ? ok
          : find.byKey(const Key('tower_arrival_tap')));
      await rig.settle(30);
      expect(find.byKey(const Key('tower_arrival')), findsNothing);
      expect(find.byKey(const Key('tower_inventory_hint')), findsOneWidget,
          reason: 'her tip comes once the notice is closed');
    });
  }

  // Rules 37: the first floor is plain and clear, nothing to announce, so
  // no arrival notice and Vica's tip comes at once.
  testWidgets('the Tower\'s first floor: no notice, the tip at once',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    const size = Size(360, 640);
    final rig = Rig152(tester, '/tmp/ux_vica_after_arrival', AppLanguage.en);
    await rig.boot(runPrefs152(climb152(1), arrival: true), size: size);
    usePhone(tester, size, bars: (24, 48));
    await rig.openTower();
    await rig.settle(30);
    expect(find.byKey(const Key('tower_arrival')), findsNothing,
        reason: 'nothing to announce on a plain first floor');
    expect(find.byKey(const Key('tower_inventory_hint')), findsOneWidget,
        reason: 'her tip comes at once');
  });

  // A hero with two dice (QA on 541): the floor's Fight buttons are the dice,
  // and the tip lies on none of them.
  testWidgets('the tip by the fire at 384 with two dice: on no die button',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    const size = Size(384, 832);
    final base = _stormyDescent();
    final run = base.copyWith(taken: {
      ...base.taken,
      1: const TowerReward(TowerRewardKind.die, id: 'iron_die'),
    });
    expect(towerDiceOf(run, data152).length, 2, reason: 'two dice');
    final rig = Rig152(tester, '/tmp/ux_vica_after_arrival', AppLanguage.fr);
    await rig.boot(runPrefs152(run, arrival: true), size: size);
    usePhone(tester, size, bars: (24, 48));
    await rig.openTower();
    await rig.settle(30);
    final ok = find.byKey(const Key('tower_arrival_ok'));
    await tester.tap(ok.evaluate().isNotEmpty
        ? ok
        : find.byKey(const Key('tower_arrival_tap')));
    await rig.settle(30);
    final tip = tester.getRect(find
        .ancestor(
            of: find.byKey(const Key('tower_vica_line_text')),
            matching: find.byType(InkPopupNotice))
        .first);
    for (final d in towerDiceOf(run, data152)) {
      final f = find.byKey(Key('tower_fight_${d.id}'));
      expect(f, findsOneWidget);
      expect(tip.overlaps(tester.getRect(f)), isFalse, reason: d.id);
    }
  });

  // Where the tip sits (the manager's check on 541's pictures): on a tall
  // phone it lies low, in the scene between the page's words and the foe's
  // flag, on nothing the player reads; on a short one there is no such room
  // and it stays under the bar.
  for (final (size, low) in const [
    (Size(384, 832), true),
    (Size(360, 640), false)
  ]) {
    testWidgets(
        'the tip by the fire at ${size.width.toInt()}: '
        '${low ? 'low, over nothing read' : 'under the bar'}', (tester) async {
      await tester.runAsync(loadAppFonts);
      final rig = Rig152(tester, '/tmp/ux_vica_after_arrival', AppLanguage.fr);
      await rig.boot(runPrefs152(_stormyDescent(), arrival: true), size: size);
      usePhone(tester, size, bars: (24, 48));
      await rig.openTower();
      await rig.settle(30);
      final ok = find.byKey(const Key('tower_arrival_ok'));
      await tester.tap(ok.evaluate().isNotEmpty
          ? ok
          : find.byKey(const Key('tower_arrival_tap')));
      await rig.settle(30);
      // The line's card: its text's frame.
      final tip = tester.getRect(find
          .ancestor(
              of: find.byKey(const Key('tower_vica_line_text')),
              matching: find.byType(InkPopupNotice))
          .first);
      final health = tester.getRect(find.byKey(const Key('tower_health')));
      if (low) {
        expect(tip.top, greaterThan(health.bottom),
            reason: 'under the health and the red tags');
        for (final k in ['tower_foe_banner_word', 'tower_foe_banner']) {
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) continue;
          expect(tip.overlaps(tester.getRect(f)), isFalse, reason: k);
        }
      } else {
        expect(tip.bottom, lessThan(health.top),
            reason: 'no room in the scene: under the bar, as before');
      }
    });
  }
}
