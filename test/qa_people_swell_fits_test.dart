// QA: the Naga's swell fits the Roll button and its row of the hero's panel,
// in both languages, on a small phone and with larger text (rules 39).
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

  for (final lang in AppLanguage.values) {
    for (final (size, scale) in const [
      (Size(360, 640), 1.0),
      (Size(360, 640), 1.3),
      (Size(384, 832), 1.0),
    ]) {
      testWidgets('${lang.name} ${size.width}x${size.height} at $scale',
          (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        const skill = 'warrior_naga_wave';
        final scene = await openStill(
            tester,
            Still('swell', (_) async {}, faces: [
              skillFace(skill)
            ], foes: [
              ('street_bandit', foe('street_bandit'))
            ], session: const {
              'raceId': 'elf',
              'unlockedSkillIds': [skill],
              'diceSkillAssignments': {
                'qa_die': {'0': skill},
              },
            }),
            lang,
            '',
            size: size);
        // An overflow fails the test by itself: the button waiting, while the
        // die and the blows play, and waiting again.
        expect(keyed((k) => k.startsWith('heritage_swell_')), findsOneWidget);
        await scene.round();
        // And the hero's panel, where the swell is a row's badge.
        await tester.tap(keyed((k) => k.startsWith('party_slot_')).first);
        await scene.tick(8);
        expect(
            find.descendant(
                of: find.byKey(const Key('fight_effects_panel')),
                matching: keyed((k) => k.startsWith('heritage_swell_'))),
            findsOneWidget);
      });
    }
  }
}
