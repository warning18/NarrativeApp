// 2.10.555, the user's three page changes: the character first, then the
// Tower (the last hero by the door, "Change hero" under their name); one
// panel opened by the hero (a double tap, a long press, a screen reader's
// tap) or, where he does not stand, his portrait; the climb's ladder by the
// fire.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/tower_panel.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    noticesWaitForTap = false;
  });
  tearDown(() => noticesWaitForTap = true);

  testWidgets('a first visit opens the character page before the Tower',
      (t) async {
    final rig = Rig152(t, '', AppLanguage.en);
    await rig.boot({});
    await rig.tapKey('menu_tower');
    await rig.settle(16);
    expect(find.byType(RaceProfessionScreen), findsOneWidget);
    // Back from it: the Tower's door, no hero by it yet.
    await t.pageBack();
    await rig.settle(10);
    expect(find.byType(RaceProfessionScreen), findsNothing);
    expect(rig.has('tower_climb'), isTrue);
    expect(rig.has('tower_door_hero'), isFalse);
  });

  testWidgets(
      'a returning player finds the last hero by the door; Change hero '
      'opens the character page; Enter begins with that hero', (t) async {
    final rig = Rig152(t, '', AppLanguage.en);
    await rig
        .boot({'tower_last_race': 'human', 'tower_last_calling': 'cleric'});
    await rig.tapKey('menu_tower');
    await rig.settle(16);
    expect(find.byType(RaceProfessionScreen), findsNothing);
    expect(rig.has('tower_door_hero'), isTrue);
    final name = t.widget<Text>(find.byKey(const Key('tower_door_hero_name')));
    expect(name.data, contains('\n'), reason: 'people over calling');
    // "Change hero" stands under the name, left of the door's middle: never
    // over the windows' middle (the manager's note).
    final change = t.getRect(find.byKey(const Key('tower_change_hero')));
    expect(change.height, greaterThanOrEqualTo(44));
    expect(change.right,
        lessThan(t.view.physicalSize.width / t.view.devicePixelRatio / 2));
    await rig.tapKey('tower_change_hero', rounds: 16);
    expect(find.byType(RaceProfessionScreen), findsOneWidget);
    await t.pageBack();
    await rig.settle(10);
    // Enter: no character page, the climb begins with the hero by the door.
    await rig.tapKey('tower_climb', rounds: 40);
    expect(find.byType(RaceProfessionScreen), findsNothing);
  });

  testWidgets('a climb under way: its hero by the door, no change, no page',
      (t) async {
    final rig = Rig152(t, '', AppLanguage.en);
    final run = climb152(7, calling: 'cleric').copyWith(floor: 6);
    await rig.boot(runPrefs152(run));
    await rig.tapKey('menu_tower');
    await rig.settle(16);
    expect(find.byType(RaceProfessionScreen), findsNothing);
    expect(rig.has('tower_door_hero'), isTrue);
    expect(rig.has('tower_change_hero'), isFalse);
    expect(rig.has('tower_continue'), isTrue);
  });

  testWidgets(
      'by the fire: the ladder at the left, no bag; the hero opens the panel '
      'by a double tap or a long press, its one row of tabs inside', (t) async {
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = false);
    final rig = Rig152(t, '', AppLanguage.en);
    final at3 = landing152(climb152(7, calling: 'cleric'), 2);
    await rig.boot(runPrefs152(at3));
    await rig.openTower();
    await rig.settle(30);
    expect(rig.has('tower_fire_ladder'), isTrue);
    expect(t.getRect(find.byKey(const Key('tower_fire_ladder'))).left,
        lessThan(20));
    expect(rig.has('tower_fire_bag'), isFalse);
    expect(rig.has('tower_bookmark_stats'), isFalse);
    // The weather's chip keeps its hint ring until it is tapped.
    if (rig.has('tower_fire_sky')) {
      expect(
          find.descendant(
              of: find.byKey(const Key('tower_fire_sky')),
              matching: find.byKey(const Key('tower_hint_ring'))),
          findsWidgets);
    }
    final hero = find.byKey(const Key('tower_hero_tap'));
    // One tap opens nothing.
    await t.tap(hero, warnIfMissed: false);
    await rig.settle(8);
    expect(towerPanelOpen(), isFalse);
    await t.longPress(hero, warnIfMissed: false);
    await rig.settle(12);
    expect(rig.has('tower_bookmark_panel_stats'), isTrue);
    for (final b in const ['stats', 'gear', 'dice', 'spells']) {
      expect(rig.has('tower_ribbon_$b'), isTrue, reason: b);
    }
    // One row: the four ribbons share a line (their middles at one height,
    // within a few pixels).
    final mids = [
      for (final b in const ['stats', 'gear', 'dice', 'spells'])
        t.getRect(find.byKey(Key('tower_ribbon_$b'))).center.dy,
    ];
    expect(
        mids.reduce((a, b) => a > b ? a : b) -
            mids.reduce((a, b) => a < b ? a : b),
        lessThan(12));
    await rig.tapKey('tower_bookmark_close');
    expect(towerPanelOpen(), isFalse);
    await openTowerPanel(t);
    expect(rig.has('tower_bookmark_panel_stats'), isTrue);
  });

  testWidgets('a page without the hero: his portrait opens the panel',
      (t) async {
    final rig = Rig152(t, '', AppLanguage.en);
    final at5 = landing152(climb152(7, calling: 'cleric'), 4);
    await rig.boot(runPrefs152(at5));
    await rig.openTower();
    await rig.settle(30);
    expect(rig.has('tower_hero_portrait'), isTrue);
    final r = t.getRect(find.byKey(const Key('tower_hero_portrait')));
    expect(r.width, greaterThanOrEqualTo(44));
    await rig.tapKey('tower_hero_portrait', rounds: 12);
    expect(rig.has('tower_bookmark_panel_stats'), isTrue);
    await openTowerTab(t, 'dice');
    expect(rig.has('tower_bookmark_panel_dice'), isTrue);
  });
}
