// The user on 2.10.548 (floor 10, the Blank Judge, a cleric): "On boss we
// don't see the fire accumulation?". The giants' page showed the Descent's
// old "Watchfire 0" count in place of the Kindler's fire bar, so the fire
// the die kindles never showed. It shows the same bar as the other pages.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('the Kindler sees its fire bar on the Blank Judge\'s page',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final run = climb152(5, calling: 'cleric').copyWith(floor: 10);
    final scene = await openStillRun(tester, 'judge', run, AppLanguage.en, '');
    await settleRounds(tester, rounds: 30, realMs: 60);
    await scene.roll();
    expect(find.byKey(const Key('colossus_foe_sheet')), findsOneWidget,
        reason: 'the giants\' page');
    expect(find.byKey(const Key('colossus_old_core')), findsNothing);
    // The bar's title, as on the other floors ("FIRE 1/15").
    expect(find.textContaining('FIRE'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
