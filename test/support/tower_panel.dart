// The hero's panel as a player opens it since 2.10.555 (one panel, no tab
// banners): its ribbon when it is open; else the hero's portrait in the top
// right corner (a page without the hero), or a double tap of the hero (by
// the fire).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart'
    show towerHeroFirstOn;

/// The Tower's door as before 2.10.555, the character page only after Enter:
/// for tests whose subject is not the start order. Call it at the start of a
/// test or in setUp; it undoes itself after the test.
void towerDoorWithoutHero() {
  towerHeroFirstOn = false;
  addTearDown(() => towerHeroFirstOn = true);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Whether the hero's panel is open (any tab).
bool towerPanelOpen() => find
    .byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('tower_bookmark_panel_'))
    .evaluate()
    .isNotEmpty;

/// Opens the hero's panel (on Stats), from the portrait or the hero.
Future<void> openTowerPanel(WidgetTester tester) async {
  if (towerPanelOpen()) return;
  final portrait = find.byKey(const Key('tower_hero_portrait'));
  if (portrait.evaluate().isNotEmpty) {
    await tester.ensureVisible(portrait.first);
    await tester.tap(portrait.first, warnIfMissed: false);
  } else {
    final hero = find.byKey(const Key('tower_hero_tap'));
    expect(hero, findsWidgets,
        reason: 'no portrait and no hero to open the panel from');
    await tester.tap(hero.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(hero.first, warnIfMissed: false);
  }
  await _settle(tester);
}

/// Opens the hero's panel on [tab] ('stats', 'gear', 'dice' or 'spells').
Future<void> openTowerTab(WidgetTester tester, String tab) async {
  await openTowerPanel(tester);
  if (find.byKey(Key('tower_bookmark_panel_$tab')).evaluate().isNotEmpty) {
    return;
  }
  await tester.tap(find.byKey(Key('tower_ribbon_$tab')).first,
      warnIfMissed: false);
  await _settle(tester);
}
