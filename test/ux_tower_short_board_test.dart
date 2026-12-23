// A phone under 700 px tall (320 x 640, 2.10.432): the dice board is short,
// and nothing lies over the die (no Kept strip for a lone die since the zones
// round; the hint is left out when the board has no room for it).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets(
      'on a short phone nothing lies over the die, and there is no strip',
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
    // No strip on a lone die; the hint, when the board has room for it, never
    // lies over the die.
    expect(find.byKey(const Key('tower_kept_strip')), findsNothing);
    expect(find.byKey(const Key('tower_kept_hint')), findsNothing);
    final die = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('die_cube_'));
    expect(die, findsWidgets);
    final dieRect = tester.getRect(die.first);
    for (final t in find.textContaining('die').evaluate()) {
      final r = tester.getRect(find.byWidget(t.widget));
      expect(r.overlaps(dieRect), isFalse,
          reason: 'no word lies over the die: ${(t.widget as Text).data}');
    }
  });
}
