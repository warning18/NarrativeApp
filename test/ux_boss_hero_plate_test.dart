// The hero's plate on a boss floor (the user's "increase a bit the size of the
// player frame so the user can see the effect below health"): the boss layout
// gives it at least 92 px, so the row of its effects shows in full.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart'
    show InkSlantPanel;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() {
    InkSprites.reset();
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });
  testWidgets(
      'on a boss floor the hero\'s plate is tall enough for its effects',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/ux_boss_plate', AppLanguage.en);
    await rig.boot(runPrefs152(climb152(1, events: 0).copyWith(floor: 5)),
        size: const Size(360, 780));
    await rig.openTower();
    for (var i = 0; i < 100; i++) {
      if (find.byType(FightScreen).evaluate().isNotEmpty) break;
      if (rig.has('tower_ambush_banner')) {
        await tester.tap(find.byKey(const Key('tower_ambush_banner')));
      } else if (rig.has('tower_fight')) {
        await rig.tapKey('tower_fight');
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    for (var k = 0; k < 20; k++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.ensureVisible(find.byKey(const Key('fight_enter_battle')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('fight_enter_battle')));
    await tester.pump(const Duration(milliseconds: 200));
    for (var k = 0; k < 40; k++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The foe's panel above, the hero's under it: his is never cut short.
    final panels = find.byType(InkSlantPanel);
    expect(panels, findsAtLeastNWidgets(2));
    final heroH = tester.getSize(panels.at(1)).height;
    expect(heroH, greaterThanOrEqualTo(92),
        reason: 'the hero\'s plate on a boss floor is $heroH px: his effects '
            'row (below his health) would be cut');
  });
}
