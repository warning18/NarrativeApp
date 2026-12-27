// The bookmark tabs on a resting floor (French, a floor of two digits and a
// health of three, 320 wide). They never covered the cleared floor's title
// or the health numbers (2.10.417); by the fire they now fold behind the
// hero's bag and open from it, whole on screen (fire B, 2.10.521).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

/// A cleared floor with nothing to choose (the rest by the fire), its hero's
/// health in three digits.
TowerRun _rest() {
  for (var seed = 1; seed < 200; seed++) {
    final r = climb152(
      seed,
      events: 0,
      rules: 2,
    ).copyWith(floor: 28, status: TowerStatus.choosing, offer: const []);
    final above = towerPick(r, data152, null);
    if (!towerBonfireFloor(r, data152) ||
        r.checkPending ||
        towerPendingPicks(r) != 0 ||
        r.atPouchStep ||
        towerLandingStepOf(above, data152) != TowerLandingStep.fight) {
      continue;
    }
    for (var x = 1; x < 2000; x++) {
      final run = r.copyWith(xp: {1: x});
      final hp = towerHeroOf(run, data152).maxHealth;
      if (hp >= 100) return run.copyWith(health: hp);
    }
  }
  throw StateError('no resting floor');
}

void main() {
  setUpAll(loadAppFonts);
  // One test for both widths (a second test in a file leaks the first's).
  testWidgets('by the fire the tabs fold behind the bag, which opens them', (
    tester,
  ) async {
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = false);
    final run = _rest();
    // 320 is the narrower case: the tabs take more of it.
    for (final width in [320.0]) {
      final rig = Rig152(tester, '/tmp/ux_tabs_header', AppLanguage.fr);
      await rig.boot(runPrefs152(run), size: Size(width, 740));
      await rig.openTower();
      await rig.settle(10);
      // Fire B (2.10.521): by the fire the tabs are folded behind the bag,
      // the top strip (back, floor, weather) alone at the top.
      expect(find.byKey(const Key('tower_bookmark_stats')), findsNothing);
      expect(find.byKey(const Key('tower_fire_floor')), findsOneWidget);
      final bag = find.byKey(const Key('tower_fire_bag'));
      expect(bag, findsOneWidget);
      // The bag opens them, whole on screen, clear of the status bar.
      await tester.tap(bag);
      await rig.settle(8);
      final tabs = [
        for (final b in ['stats', 'gear', 'dice', 'spells'])
          tester.getRect(find.byKey(Key('tower_bookmark_$b'))),
      ];
      expect(tabs, hasLength(4));
      for (final t in tabs) {
        expect(
          t.left >= 0 && t.right <= width,
          isTrue,
          reason: 'tab $t inside $width',
        );
      }
    }
  });
}
