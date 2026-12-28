// One voice at a time (2.10.541, the manager's call on QA's 540 pages): while
// a floor's arrival notice is up, Vica's tip ("Double-tap your hero…") waits;
// it comes once the notice is closed. Tower and Descent.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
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
    ('the Tower\'s first floor', () => climb152(1)),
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
}
