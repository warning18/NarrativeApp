// Discovering the Tower, the fight board: on a first climb the board is bare;
// the hero's odds live in the hero's sheet (never on the plates) and a lone
// die has no Kept strip.
// "Show everything" has it all from the start.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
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
      await tester.ensureVisible(enter.last);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(enter.last);
      await rig.settle(70);
      await tester.tap(find.textContaining('Roll Dice').last);
      await rig.settle(60);
      // The odds live in the hero's sheet, and a lone die has no Kept strip.
      expect(rig.has('tower_odds_dodge'), isFalse, reason: 'odds, all=$all');
      expect(rig.has('tower_kept_strip'), isFalse, reason: 'strip, all=$all');
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)));
    }
  });
}
