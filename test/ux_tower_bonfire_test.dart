// The calm floor (the user's idea, approved for ordinary floors only): the hero
// waits by a bonfire in place of the foes' preview, his health under it and
// the next foe a banner by the fire; the ambush chip and the weather tag stay, the flag goes into the fight (no
// Fight button by the fire since v2.10.403). A boss or
// warden floor keeps the foes' preview. Reduce Motion: the fire stands still.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets(
    'a sitting hero by the bonfire, on an ordinary floor and a guardian\'s',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      // Every floor whose next step is its fight has the fire now, a
      // guardian's too (2.10.523: "always the fire").
      for (final (floor, bonfire) in [(2, true), (5, true)]) {
        final run = climb152(
          7,
          calling: 'mage',
          events: 0,
        ).copyWith(floor: floor);
        final rig = Rig152(tester, '/tmp/ux_bonfire', AppLanguage.en);
        rig.listen();
        await rig.boot(
          runPrefs152(run),
          size: const Size(384, 832),
          fightSeed: 7,
        );
        await rig.openTower();
        await tester.tapAt(const Offset(5, 500));
        await rig.settle(10);
        expect(rig.has('tower_bonfire'), bonfire, reason: 'floor $floor');
        // Fire B (2.10.521): by the fire the page says nothing (the scene,
        // its top strip and the flag say it); the health shows over the hero
        // only when hurt (this hero is whole).
        expect(rig.has('tower_bonfire_info'), isFalse, reason: 'no words');
        expect(rig.has('tower_fire_floor'), bonfire, reason: 'the top strip');
        expect(rig.has('tower_hero_figure'), !bonfire, reason: 'the hero band');
        expect(
          rig.has('tower_health'),
          !bonfire,
          reason: 'the floor page keeps its health',
        );
        expect(rig.has('tower_fire_health'), isFalse, reason: 'whole: no bar');
        // By the fire the flag is the way in.
        expect(
          rig.has('tower_fight'),
          !bonfire,
          reason: 'Fight only where there is no flag',
        );
        // The next foe is a banner by the fire (a long press names it, a tap
        // fights), not a line.
        expect(rig.has('tower_foe_banner'), bonfire, reason: 'the next foe');
        expect(find.textContaining('Next: '), findsNothing);
        if (bonfire) {
          await tester.longPress(find.byKey(const Key('tower_foe_banner')));
          await rig.settle(5);
          expect(find.textContaining('Next: '), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
      }

      // Reduce Motion: the fire does not run (pumpAndSettle would never end).
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: TowerBonfireStage(
                band: 1,
                raceId: 'human',
                professionId: 'mage',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tower_bonfire')), findsOneWidget);
    },
  );
}
