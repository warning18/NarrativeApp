// QA guard: the Flurry's two hits land as one blow, and a critical on either
// is the blow's. A critical on the second alone was dealt and never said (the
// oaths' playthrough: 15 told, 19 landed, no "Critical!").
// The page tells the sure minimum: a blow over it held a critical.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  testWidgets('a Flurry over what the page told is said critical',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    var over = 0;
    final unsaid = <String>[];
    for (final seed in [1, 2, 3]) {
      final scene = await openStill(
          tester,
          Still('flurry', (_) async {}, calling: 'rogue', seed: seed, faces: [
            attack('None', 9)
          ], foes: [
            ('slum_thug', foe('slum_thug', health: 900))
          ], session: const {
            'luck': 40,
            'maxHealth': 900,
            'currentHealth': 900
          }),
          AppLanguage.en,
          '',
          size: const Size(384, 832));
      for (var round = 1; round <= 6; round++) {
        await scene.roll();
        final told = tester
            .widget<FightFoePlate>(find.byType(FightFoePlate).first)
            .preview;
        final before = scene.hits.length;
        await scene.confirm();
        await scene.until(
            () => scene.hits.skip(before).any((h) => h.target.isFoe), 60);
        final blow = scene.hits.skip(before).firstWhere((h) => h.target.isFoe);
        if (told > 0 && blow.amount > told) {
          over++;
          if (!blow.crit) {
            unsaid.add('seed $seed round $round: $told told, ${blow.amount}');
          }
        }
        await scene.until(() => scene.page.canRoll);
      }
    }
    expect(over, greaterThan(0), reason: 'no critical fell: nothing checked');
    expect(unsaid, isEmpty, reason: unsaid.join('\n'));
  });
}
