// A phone under 700 px tall (320 x 640, 2.10.432): the dice board is short,
// so its hint is said in the Kept strip and nothing lies over the die.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_screens_152.dart';

void main() {
  pinTodaysFightPage();
  testWidgets('the hint goes in the Kept strip on a short phone',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/ux_short_board', AppLanguage.en);
    final run = climb152(7, race: 'voidkin', calling: 'rogue', events: 0)
        .copyWith(floor: 3);
    await rig.boot({...runPrefs152(run), 'fight_face_tip_seen': true},
        size: const Size(320, 640), fightSeed: 7);
    await rig.openTower();
    await rig.tapKey('tower_fight', rounds: 14);
    final enter = find.textContaining('Enter Battle');
    if (enter.evaluate().isNotEmpty) {
      await tester.ensureVisible(enter.last);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(enter.last);
    }
    await rig.settle(70);
    final hint = find.byKey(const Key('tower_kept_hint'));
    expect(hint, findsOneWidget);
    final strip = tester.getRect(find.byKey(const Key('tower_kept_strip')));
    expect(strip.contains(tester.getCenter(hint)), isTrue,
        reason: 'the hint is in the strip, under the board');
  });
}
