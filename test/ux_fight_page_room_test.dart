// The fight page is drawn in the room the app gives it: the root SafeArea
// (main.dart) takes the status bar, the navigation bar and 12 dp off the
// screen. Counted from the screen's size instead, the hero's figure stood
// below the die strip on a phone with a navigation bar (a user's phone,
// 25 Dec 2026: "the player is hidden") and the hero's plate covered a foe's
// feet. In every state, on every size, with and without bars: the hero's
// figure stands wholly above the strip, and no plate covers a foe's figure.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  // QA's qa_fight_bars_test covers the rolled state of one, two and three
  // foes and a giant on four phones; this file adds what it does not: the
  // user's own phone (384x832), the other states (open, after a blow) and a
  // mage and an orc.
  const phones = [
    (Size(384, 832), (24.0, 56.0)), // the user's, with three buttons
    (Size(360, 640), (24.0, 56.0)),
    (Size(412, 892), (40.0, 24.0)), // a notch and a gesture bar
  ];
  final cases = [('mage', 'human', 1), ('warrior', 'orc', 3)];
  for (final (size, insets) in phones) {
    for (final (calling, race, count) in cases) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()} bars '
          '${insets.$1.toInt()}/${insets.$2.toInt()} $calling vs '
          '$count', (tester) async {
        await tester.runAsync(loadAppFonts);
        await tester.runAsync(loadPhoneSerif);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        final ids = ['harbor_rat', 'demon_imp', 'white_soldier'];
        final still = Still(
          'room',
          (s) async {},
          calling: calling,
          faces: [attack('None', 3)],
          foes: [
            for (var i = 0; i < count; i++)
              (ids[i], foe(ids[i], health: 90, also: const {'damage': 3})),
          ],
          floor: 4,
          session: {'raceId': race},
        );
        final dir = Directory.systemTemp.createTempSync('room');
        addTearDown(() => dir.deleteSync(recursive: true));
        final scene = await openStill(
          tester,
          still,
          AppLanguage.en,
          dir.path,
          size: size,
          bars: insets,
        );
        void check(String when) {
          final strip = tester.getRect(find.byKey(const Key('simple_strip')));
          final hero = tester.getRect(find.byKey(const Key('simple_hero')));
          expect(
            hero.bottom,
            lessThanOrEqualTo(strip.top + 0.5),
            reason:
                '$when: the hero\'s feet are under the strip '
                '(${hero.bottom} > ${strip.top})',
          );
          expect(hero.top, greaterThan(0), reason: '$when: hero on screen');
          final hp = tester.getRect(
            find.byWidgetPredicate((w) => '${w.key}'.contains("party_slot_")),
          );
          final foes = find.byWidgetPredicate(
            (w) => '${w.key}'.startsWith("[<'simple_foe_enemy_"),
          );
          expect(foes, findsNWidgets(count));
          for (final e in foes.evaluate()) {
            final f = tester.getRect(find.byWidget(e.widget));
            expect(
              hp.overlaps(f.deflate(2)),
              isFalse,
              reason: '$when: the hero\'s plate $hp covers a foe $f',
            );
          }
        }

        check('open');
        await scene.roll();
        await scene.confirm();
        await scene.tick(40);
        check('after a blow');
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }
}
