// The hero's plate on a boss floor (the user's "increase a bit the size of the
// player frame so the user can see the effect below health", then "just need
// the bottom bar of the player panel to be fully horizontal"): the row of his
// effects shows in full, under a straight bottom edge, the boss's panel as it was.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart'
    show InkSlantPanel;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_screens_152.dart';

void main() {
  pinTodaysFightPage();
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
  testWidgets('on a boss floor the hero\'s effects row shows in full',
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
      } else if (find
          .byKey(const Key('tower_foe_banner'))
          .hitTestable()
          .evaluate()
          .isNotEmpty) {
        // By the fire the flag leads to the fight (2.10.523).
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    for (var k = 0; k < 20; k++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The page before the fight, while there is one (gone in v2.10.522).
    if (rig.has('fight_enter_battle')) {
      await tester.ensureVisible(find.byKey(const Key('fight_enter_battle')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('fight_enter_battle')));
    }
    await tester.pump(const Duration(milliseconds: 200));
    for (var k = 0; k < 40; k++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // The foe's panel above, the hero's under it: every chip of the hero's
    // effects row, its count badge included, ends inside the plate's frame
    // with a few px to spare (the badge hangs 5 px below its chip).
    final panels = find.byType(InkSlantPanel);
    expect(panels, findsAtLeastNWidgets(2));
    final plate = tester.getRect(panels.at(1));
    // The frame is drawn 6 px inside the panel's box, 3 px thick.
    final inner = plate.bottom - 6 - 3;
    final chips = find.descendant(
        of: panels.at(1), matching: find.byType(FightEffectChip));
    expect(chips, findsAtLeastNWidgets(1),
        reason: 'the hero has an effects row');
    for (final e in chips.evaluate()) {
      final chip = find.byWidget(e.widget);
      var bottom = tester.getRect(chip).bottom;
      final badge = find.descendant(of: chip, matching: find.byType(Text));
      if (badge.evaluate().isNotEmpty) {
        // The badge: its text, its 0.5 px padding and its 1 px border.
        bottom = tester.getRect(badge.first).bottom + 1.5;
      }
      expect(bottom, lessThanOrEqualTo(inner - 2),
          reason: 'a chip (with its badge) ends at $bottom, the frame\'s '
              'inner edge is at $inner: the frame cuts the effects row');
    }
  });
}
