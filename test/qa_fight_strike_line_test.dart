// QA guard (third pass on the new fight page, 24 December 2026): what the
// foes' turn did, told in words at the foes' feet, never covers the hero's
// health. A burn that bites and a blow make two lines; in French, on a small
// phone, they hid the number whole.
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

  for (final size in const [Size(360, 640), Size(360, 800)]) {
    testWidgets(
      'French, ${size.width.round()}x${size.height.round()}: a burn and a '
      'blow leave the hero\'s health to read',
      (tester) async {
        final scene = await openStill(
          tester,
          Still(
            'strike-line',
            (_) async {},
            faces: [attack('Fire')],
            foes: [
              (
                'slum_thug',
                {
                  ...foe('slum_thug', health: 200, move: 'fireball'),
                  'enemyName': 'Voyou des bas-quartiers',
                },
              ),
            ],
          ),
          AppLanguage.fr,
          '',
          size: size,
        );
        await scene.round();
        final lines = keyed((k) => k.startsWith('simple_struck_line'))
            .evaluate()
            .length;
        expect(lines, greaterThan(1), reason: 'the burn and the blow are told');
        final health = tester.getRect(
          find.descendant(
            of: keyed((k) => k.startsWith('party_slot_')),
            matching: keyed((k) => k == 'fight_plate_hp'),
          ),
        );
        for (var i = 0; i < lines; i++) {
          final line = tester.getRect(
            keyed((k) => k.startsWith('simple_struck_line')).at(i),
          );
          expect(
            line.overlaps(health),
            isFalse,
            reason: 'line ${i + 1} at $line lies on the health at $health',
          );
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }
}
