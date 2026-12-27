// The fire scene and the floor's content never lie on each other (QA's L3 of
// 2.10.498, finding 6, and the manager's round of 25 December): at 320, 360
// and 384 wide with the phone's bars, the step's content ends above the
// banner's words, the words above the banner, and the banner and the hero
// stand below the content, by the fire, at a cleared floor, by a merchant's
// fire and in the Green Descent. The names show only where they fit. The
// content's foot fades, and a red condition tag is read whole at rest.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireFloor, towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_content_foot.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  TowerRun cleared(TowerRun base, int floor) {
    final at = base.copyWith(floor: floor);
    final full = at.copyWith(health: towerHeroOf(at, data152).maxHealth);
    return towerAfterFight(
      full,
      data152,
      won: true,
      healthLeft: full.health,
    ).copyWith(offer: const []);
  }

  final cases = <(String, TowerRun Function())>[
    ('one foe', () => climb152(1).copyWith(floor: 2)),
    ('a cleared floor', () => cleared(climb152(1), 2)),
    ('a pack', () => climb152(2).copyWith(floor: 9)),
    (
      'a merchant',
      () => findEvent152(TowerEventKind.merchant, [2, 3, 4, 6, 7, 8])!,
    ),
    (
      'the Descent',
      () {
        // The first depth whose landing is by the fire (a plain fight, no
        // event).
        for (var seed = 1; seed < 20; seed++) {
          final start = descentStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            data: data152,
          );
          for (var depth = 1; depth < 8; depth++) {
            final run = start.copyWith(floor: depth);
            if (towerBonfireFloor(run, data152) &&
                towerEventOf(run, data152) == null) {
              return run;
            }
          }
        }
        throw StateError('no Descent landing by the fire');
      },
    ),
  ];

  for (final size in const [Size(320, 640), Size(360, 640), Size(384, 832)]) {
    for (final (name, make) in cases) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}: $name', (
        tester,
      ) async {
        towerBonfireOn = true;
        addTearDown(() => towerBonfireOn = false);
        descentOverride = true;
        addTearDown(() => descentOverride = null);
        await tester.runAsync(loadAppFonts);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final rig = Rig152(tester, '/tmp/fire_room', AppLanguage.fr);
        await rig.boot(runPrefs152(make()), size: size);
        usePhone(tester, size, bars: (24, 48));
        await rig.settle(6);
        await rig.tapKey('menu_tower');
        Navigator.of(tester.element(find.byType(TowerStartScreen))).push(
          MaterialPageRoute<void>(builder: (_) => const TowerFloorScreen()),
        );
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
        final banner = find.byKey(const Key('tower_foe_banner'));
        expect(banner, findsOneWidget, reason: '$name: the fire scene is up');
        final b = tester.getRect(banner);
        // The scene inside the page, above the phone's bar.
        expect(
          b.bottom,
          lessThanOrEqualTo(size.height - 48 - 12 + 0.5),
          reason: '$name: banner $b',
        );
        // Fire B (2.10.521): the page may have no content at all; what it
        // has (the red tags) never lies on the banner or the hero.
        final foot = towerContentFoot.value ?? 0;
        expect(foot, lessThanOrEqualTo(b.top), reason: '$name: content on $b');
        final hero = find.byKey(const Key('tower_hero_tap'));
        if (hero.evaluate().isNotEmpty) {
          final h = tester.getRect(hero);
          expect(
            foot,
            lessThanOrEqualTo(h.top),
            reason: '$name: content on the hero $h',
          );
          expect(
            h.bottom,
            lessThanOrEqualTo(size.height - 48 - 12 + 0.5),
            reason: '$name: hero $h',
          );
        }
        // The step's foot fades rather than cuts (505).
        expect(find.byKey(const Key('tower_step_fade')), findsOneWidget);
        // A red condition tag ("Les ennemis frappent d'abord") is read whole
        // at rest, above the content's foot (the manager's check at 360; at
        // 320 the text wraps longer: there the foot fades and scrolls).
        if (size.width >= 360) {
          for (final tag
              in find
                  .byWidgetPredicate(
                    (w) =>
                        w.key is ValueKey<String> &&
                        (w.key! as ValueKey<String>).value.startsWith(
                          'tower_condition_',
                        ),
                  )
                  .evaluate()) {
            final r = tester.getRect(find.byWidget(tag.widget));
            // Whole, and clear of the flag (fire B: under the top strip).
            expect(
              r.bottom,
              lessThanOrEqualTo(b.top + 0.5),
              reason: '$name: the condition tag $r on the banner $b',
            );
            expect(
              r.top,
              greaterThanOrEqualTo(0),
              reason: '$name: the condition tag $r is cut',
            );
          }
        }
        for (final k in ['tower_foe_banner_word', 'tower_foe_banner_names']) {
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) continue;
          final r = tester.getRect(f);
          expect(
            r.top,
            greaterThanOrEqualTo(foot - 0.5),
            reason: '$name: $k $r on the content (foot $foot)',
          );
          expect(
            r.bottom,
            lessThanOrEqualTo(b.top + 0.5),
            reason: '$name: $k $r on the banner $b',
          );
          expect(
            r.right,
            lessThanOrEqualTo(size.width - 10 + 0.5),
            reason: '$name: $k $r at the edge',
          );
        }
      });
    }
  }
}
