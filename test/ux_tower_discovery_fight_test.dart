// Discovering the Tower, the fight board: on a first climb the hero's odds
// plates and the kept-dice strip are not on the board; they come with the
// third fight (the plates) and with the first die kept (the strip). "Show
// everything" has them all from the start.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  setUp(() => towerDiscoveryOn = true);
  tearDown(() => towerDiscoveryOn = false);

  testWidgets('the board of a first fight is bare; Show everything has it all',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(7, events: 0).copyWith(floor: 2);
    for (final all in [false, true]) {
      final rig = Rig152(tester, '/tmp/discovery', AppLanguage.en);
      rig.listen();
      await rig.boot({
        ...runPrefs152(run),
        'tower_discovery_v1':
            '{"unlocked":["stats","gear","dice","gold","weather"]}',
        if (all) 'tower_show_all': true,
      }, size: const Size(384, 832), fightSeed: 7);
      await rig.openTower();
      await rig.tapKey('tower_fight', rounds: 14);
      final enter = find.textContaining('Enter Battle');
      // The page before the fight, while there is one (gone in v2.10.522).
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter.last);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(enter.last);
      }
      await rig.settle(70);
      await tester.tap(find.textContaining('Roll Dice').last);
      await rig.settle(60);
      expect(rig.has('tower_odds_dodge'), all, reason: 'odds, all=$all');
      expect(rig.has('tower_kept_strip'), all, reason: 'kept strip, all=$all');
      // A die kept brings the strip, for good.
      if (!all) {
        await tester.tap(find.byKey(const Key('die_tile_player')));
        await rig.settle(10);
        await tester.tap(find.byKey(const Key('die_tile_player')));
        await rig.settle(14);
        expect(rig.has('tower_kept_strip'), isTrue, reason: 'first keep');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)));
    }
  });
}
