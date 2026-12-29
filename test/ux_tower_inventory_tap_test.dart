// A double tap of the seated hero at the bonfire opens his panel, the
// inventory one ribbon away (2.10.555); a single tap does nothing, and the first-run hint
// names the gesture until it has been used.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_panel.dart';

void main() {
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  testWidgets('a double tap of the hero opens the inventory', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(7, calling: 'mage', events: 0).copyWith(floor: 2);
    final rig = Rig152(tester, '/tmp/ux_inventory_tap', AppLanguage.en);
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(10);
    expect(rig.has('tower_bonfire'), isTrue);
    expect(rig.has('tower_inventory_hint'), isTrue,
        reason: 'the first-run hint names the gesture');
    // A tap anywhere reads it away (and does nothing else).
    await tester.tap(find.byKey(const Key('tower_vica_line_tap')));
    await rig.settle(6);
    expect(rig.has('tower_inventory_hint'), isFalse);
    final hero = find.byKey(const Key('tower_hero_tap'));
    expect(hero, findsOneWidget);
    await tester.tap(hero);
    await rig.settle(6);
    expect(towerPanelOpen(), isFalse, reason: 'one tap does not open it');
    await tester.tap(hero);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(hero);
    await rig.settle(10);
    // The panel opens on Stats (2.10.555); the Gear is its ribbon.
    expect(rig.has('tower_bookmark_panel_stats'), isTrue);
    await openTowerTab(tester, 'gear');
    await rig.settle(10);
    expect(rig.has('tower_bookmark_panel_gear'), isTrue);
    expect(rig.has('tower_inventory_niche'), isTrue);
  });
}
