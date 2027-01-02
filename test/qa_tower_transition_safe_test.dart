// QA: the way between the Tower's fights and fires (2.10.567) keeps to its
// page and leaves nothing behind it.
// - The walk on after a win stays inside the page: nothing of its plate under
//   the phone's bars or at the foot, where the dark would not cover it.
// - Back pressed while the dark comes down leaves the climb as Back always
//   did: no fight left open in the save, the app not told a fight is on, no
//   fight's dice kept for the next one, no dark left over the page.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/combat_active_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/widgets/fight_plates.dart';
import 'package:narrative_data_app/widgets/tower_brutal_plates.dart';
import 'package:narrative_data_app/widgets/tower_transition.dart';

import 'support/fight_page_driver.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

const _bare = Color(0xFF00FF00);

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerTransitionsOff = false;
  });
  tearDown(() => towerTransitionsOff = true);

  for (final (what, plate) in [
    ('a new plate', '$towerBrutalDir/roots_crushing.png'),
    ('an old plate', 'assets/visuals/tower_plates/gen_t1.png'),
  ]) {
    testWidgets('the walk on stays inside the page, $what', (tester) async {
      usePhone(tester, const Size(360, 640));
      final boundary = GlobalKey();
      const room = EdgeInsets.fromLTRB(20, 40, 20, 30);
      await tester.pumpWidget(RepaintBoundary(
          key: boundary,
          // The app's own frame: the page inside the bars' and foot's room.
          child: MaterialApp(
              builder: (context, child) => ColoredBox(
                  color: _bare, child: Padding(padding: room, child: child)),
              home: const Scaffold(body: Text('floor')))));
      await tester.runAsync(() => FightPlateImages.ready(plate));
      FightPlateImages.floorYs[plate] = 300;
      final route = TowerFightRoute<bool>(
          plate: plate,
          walkOn: () => true,
          builder: (context) => Scaffold(
              body: TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('fight'))));
      Navigator.of(tester.element(find.text('floor'))).push(route);
      await tester.pumpAndSettle();
      await tester.tap(find.text('fight'));
      await tester.pump();
      for (var ms = 0; ms < towerWalkOnMs + towerDarkMs - 50; ms += 100) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('tower_walk_on')), findsOneWidget);
        final at = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final (data, width) = (await tester.runAsync(() async {
          final image = await at.toImage();
          final bytes =
              await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          return (bytes!, image.width);
        }))!;
        for (final (side, x, y) in const [
          ('over the page', 180, 20),
          ('under it', 180, 625),
          ('left of it', 10, 300),
          ('right of it', 350, 300),
        ]) {
          final i = (y * width + x) * 4;
          expect((
            data.getUint8(i),
            data.getUint8(i + 1),
            data.getUint8(i + 2)
          ), (
            0,
            255,
            0
          ), reason: '$side, ${ms + 100} ms in');
        }
      }
      await tester.pumpAndSettle();
    });
  }

  testWidgets('Back while the dark comes down leaves nothing behind',
      (tester) async {
    final rig = Rig152(tester, '', AppLanguage.en);
    await rig.boot(runPrefs152(climb152(3, events: 0)),
        size: const Size(384, 832), fightSeed: 5);
    await rig.openTower();
    await rig.settle(10);
    final fight = keyed((k) =>
        k == 'tower_fight' ||
        (k.startsWith('tower_fight_') && !k.contains('faces')));
    await tester.ensureVisible(fight.first);
    await tester.tap(fight.first, warnIfMissed: false);
    // (The start page's own button has the same key: the dark is a stack.)
    final dark = find.byWidgetPredicate(
        (w) => w is Stack && w.key == const Key('tower_climb_dark'),
        skipOffstage: false);
    for (var i = 0; i < 100 && dark.evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 3)));
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(dark, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await rig.settle(20);
    await tester.pump(const Duration(seconds: 2));
    await rig.settle(6);
    // Back may leave the floor, or be held until the fight's page is up and
    // leave that: either way no fight is on.
    if (find.byType(FightScreen).evaluate().isNotEmpty) {
      await tester.binding.handlePopRoute();
      await rig.settle(20);
    }
    expect(find.byType(FightScreen), findsNothing);
    expect(rig.container.read(combatActiveProvider), isFalse,
        reason: 'the app still thinks a fight is on');
    expect(rig.container.read(fightSeedProvider), isNull,
        reason: 'the next fight would roll this one\'s dice');
    expect(rig.container.read(towerProvider).value?.run?.fightOpen, isFalse,
        reason: 'the save holds an open fight');
    expect(dark, findsNothing, reason: 'the dark is still in the page');
  });
}
