// QA guard (third pass on the new fight page, 24 December 2026): a foe that
// fell is gone from the page by the hero's next turn, and stays gone: two
// players saw the dead stand among the living, their plates back at each spell.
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

  testWidgets('one foe of three falls: its figure and its plate go for good', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'fallen',
        (_) async {},
        faces: [attack('None', 6)],
        foes: [
          ('street_bandit', foe('street_bandit', health: 200)),
          ('white_soldier', foe('white_soldier', health: 200)),
          ('demon_imp', foe('demon_imp', health: 2)),
        ],
        session: const {'maxHealth': 200, 'currentHealth': 200},
      ),
      AppLanguage.en,
      '',
    );
    await scene.roll();
    await scene.page.aimAt(2);
    await scene.confirm();
    await scene.until(() => scene.page.canRoll);
    expect(
      scene.now['foes']!.split(', ').last,
      contains(' 0/'),
      reason: 'the third foe fell',
    );

    final seen = <String>[];
    void look(String when) {
      if (keyed((k) => k == 'enemy_slot_enemy_2').evaluate().isNotEmpty) {
        seen.add('$when: its plate');
      }
      final figure = keyed((k) => k == 'simple_foe_enemy_2');
      if (figure.evaluate().isEmpty) return;
      final fade = find.ancestor(
        of: figure,
        matching: find.byType(AnimatedOpacity),
      );
      if (tester.widget<AnimatedOpacity>(fade.first).opacity > 0) {
        seen.add('$when: its figure');
      }
    }

    look('at the next turn');
    // A whole round more: the other foes' effects play.
    await scene.roll();
    look('the die on the table');
    await scene.confirm();
    for (var i = 0; i < 400 && !scene.page.canRoll; i++) {
      await scene.tick();
      if (i % 4 == 0) look('while the round plays');
    }
    expect(seen.toSet(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
