// The floor page's foes, read before the die is picked (#1862, the user's
// rule: the foes always show). Nothing stands on a foe in the frame: each
// foe's weakness and wind-up sit on one line under it, inside the page, at
// 384 and 360 wide with the phone's bars, for one foe, three foes and the
// two giants; the giants, who have no fight sprite, show their head and
// shoulders there (the frame stood empty on floors 15 and 25).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_bands.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

/// A climb on [floor] with three dice, so the page offers the die choice.
TowerRun _climb(int seed, int floor) {
  final at = towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      clanId: 'vigil',
      unlocksOwned: 0,
      events: towerEventsLive,
      data: data152);
  return at.copyWith(
      floor: floor,
      crest: floor - 1,
      dieChoice: towerHeroOf(at, data152).diceId,
      taken: {
        0: const TowerReward(TowerRewardKind.clanOath, id: 'vigil')
      },
      levelUps: {
        6: const [
          TowerReward(TowerRewardKind.rare, id: towerRareSpareDie),
          TowerReward(TowerRewardKind.die, id: 'lantern_die'),
        ],
      });
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  // (name, seed, floor, a giant's id or null, foes)
  const cases = [
    ('one foe', 3, 9, null, 1),
    ('three foes', 7, 22, null, 3),
    ('the Lantern giant', 3, 15, 'tower_lantern_giant', 1),
    ('the Banner shroud', 3, 25, 'tower_banner_shroud', 1),
  ];

  for (final size in const [Size(384, 832), Size(360, 640)]) {
    for (final (name, seed, floor, giant, foes) in cases) {
      testWidgets('${size.width.toInt()}: $name', (tester) async {
        await tester.runAsync(loadAppFonts);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final rig = Rig152(tester, '/tmp/foe_line', AppLanguage.fr);
        await rig.boot(runPrefs152(_climb(seed, floor)), size: size);
        usePhone(tester, size, bars: (24, 48));
        await rig.settle(6);
        await rig.tapKey('menu_tower');
        Navigator.of(tester.element(find.byType(TowerStartScreen))).push(
            MaterialPageRoute<void>(builder: (_) => const TowerFloorScreen()));
        await rig.settle(20);
        for (var i = 0; i < 3; i++) {
          if (find
              .textContaining('Touchez pour continuer')
              .evaluate()
              .isEmpty) {
            break;
          }
          await tester.tapAt(Offset(size.width / 2, size.height / 2));
          await rig.settle(12);
        }
        if (find.text('Compris').evaluate().isNotEmpty) {
          await tester.tap(find.text('Compris').first, warnIfMissed: false);
          await rig.settle(8);
        }
        await rig.settle(6);

        final band = find.byType(InkFoeBand);
        expect(band, findsOneWidget, reason: '$name: the foes\' frame');
        await tester.ensureVisible(band);
        await rig.settle(4);
        final frame = tester.getRect(band);
        // The frame (150 dp) on top, the line under it.
        final frameBottom = frame.top + 150;
        final line = find.byKey(const Key('tower_foe_line'));
        expect(line, findsOneWidget, reason: '$name: the line under it');
        final l = tester.getRect(line);
        expect(l.top, greaterThanOrEqualTo(frameBottom),
            reason: '$name: the line $l stands under the frame $frame');
        expect(l.left, greaterThanOrEqualTo(0));
        expect(l.right, lessThanOrEqualTo(size.width));

        // Every wind-up plate and weakness mark lies on the line, none in the
        // frame.
        for (final e in find
            .byWidgetPredicate((w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>)
                    .value
                    .startsWith('tower_windup_plate_'))
            .evaluate()) {
          final r = tester.getRect(find.byWidget(e.widget));
          expect(r.top, greaterThanOrEqualTo(frameBottom - 0.5),
              reason: '$name: a wind-up $r on a foe (frame $frame)');
        }
        for (final e in find
            .descendant(of: band, matching: find.byType(Icon))
            .evaluate()) {
          final r = tester.getRect(find.byWidget(e.widget));
          expect(r.top, greaterThanOrEqualTo(frameBottom - 0.5),
              reason: '$name: a weakness mark $r on a foe (frame $frame)');
        }

        // A giant shows in its frame, head and shoulders, inside it.
        if (giant != null) {
          final g = find.byKey(Key('tower_foe_giant_$giant'));
          expect(g, findsOneWidget, reason: '$name: the giant in its frame');
          final r = tester.getRect(g);
          expect(r.top, greaterThanOrEqualTo(frame.top));
          expect(r.bottom, lessThanOrEqualTo(frameBottom + 0.5));
        }
        // Several foes: a tap on the frame or the line says the whole words.
        if (foes > 1) {
          expect(find.byKey(const Key('tower_foe_line_tip')), findsOneWidget);
        }
        expect(tester.takeException(), isNull, reason: name);
      });
    }
  }
}
