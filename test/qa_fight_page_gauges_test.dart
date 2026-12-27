// QA guard (the new fight page's release, 24 December 2026): each calling's
// gauge (Fury, Edge, Fire, Aim) stands whole in the die's
// strip on a small French phone and on a larger one, clear of the buttons, and
// a tap on it says its rule. The old page's twin: ux_core_bar_*.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  for (final (calling, key) in [
    ('warrior', 'simple_fury_tap'),
    ('rogue', 'simple_gauge_tap'),
    ('cleric', 'simple_gauge_tap'),
    ('ranger', 'simple_gauge_tap'),
  ]) {
    testWidgets('$calling: the gauge stands whole and says its rule', (
      tester,
    ) async {
      for (final (size, lang) in [
        (const Size(360, 640), AppLanguage.fr),
        (const Size(412, 860), AppLanguage.en),
      ]) {
        final scene = await openStill(
          tester,
          Still(
            'gauge',
            (_) async {},
            calling: calling,
            faces: [attack()],
            foes: [('street_bandit', foe('street_bandit', health: 300))],
          ),
          lang,
          '',
          size: size,
        );
        await scene.roll();
        final gauge = keyed((k) => k == key);
        expect(gauge, findsOneWidget, reason: '$calling at $size');
        final at = tester.getRect(gauge);
        final page = Offset.zero & size;
        expect(
          page.contains(at.topLeft) && page.contains(at.bottomRight),
          isTrue,
          reason: '$calling at $size: $at',
        );
        for (final k in [
          'colossus_reroll',
          'colossus_keep',
          'die_tile_player',
        ]) {
          expect(
            tester.getRect(keyed((x) => x == k)).overlaps(at),
            isFalse,
            reason: '$calling at $size: it lies on $k',
          );
        }
        expect(tester.takeException(), isNull);
        final before = scene.page.said();
        await tester.tapAt(Offset(at.left + 12, at.center.dy));
        await scene.tick(8);
        expect(
          scene.page.said().difference(before),
          isNotEmpty,
          reason: '$calling: a tap says nothing',
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      }
    });
  }
}
