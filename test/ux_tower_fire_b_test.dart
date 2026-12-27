// Fire B (2.10.521, the less-is-more review the user approved): by the fire
// no title bar and no rail; the back arrow, the floor's number and the weather
// chip at the top (a guardian's storm: its red sign, its floor in white); the
// floor's red tags under it; the four tabs behind a bag by the hero, which
// wears a soft ring until first tapped; the health over the hero only when
// hurt.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';

import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart'
    show inkPaper;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

/// A climb resting on a floor whose sky turns to a guardian's storm.
TowerRun _storm() {
  for (var seed = 1; seed < 60; seed++) {
    for (final f in [3, 4, 8, 9, 13, 14]) {
      final run = climb152(seed).copyWith(floor: f);
      final sp = towerSkiesAhead(run);
      if (sp.isNotEmpty && sp.first.storm != null) return run;
    }
  }
  throw StateError('no storm ahead');
}

/// A climb whose floor has a condition (a red tag by the fire).
TowerRun? _condition() {
  for (var seed = 1; seed < 80; seed++) {
    for (final f in [2, 3, 4, 6, 7, 8]) {
      final run = climb152(seed).copyWith(floor: f);
      final floor = towerFloorOf(run, data152);
      if (!floor.ambush && towerConditionOf(run, floor) != null) return run;
    }
  }
  return null;
}

void main() {
  setUpAll(loadAppFonts);
  // One test for every case (a second test in a file leaks the first's).
  testWidgets('fire B: the top strip, the bag, the health, the storm', (
    tester,
  ) async {
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = false);
    final hurt = climb152(3).copyWith(floor: 3);
    final cases = <String, TowerRun>{
      'hurt': hurt.copyWith(
        health: (towerHeroOf(hurt, data152).maxHealth * .45).round(),
      ),
      'storm': _storm(),
      if (_condition() case final c?) 'condition': c,
    };
    for (final e in cases.entries) {
      rootBundle.clear();
      InkSprites.reset();
      await tester.pumpWidget(const SizedBox());
      final rig = Rig152(tester, '/tmp/ux_fire_b', AppLanguage.fr);
      await rig.boot(runPrefs152(e.value), size: const Size(384, 832));
      await rig.openTower();
      await tester.tapAt(const Offset(5, 500));
      await rig.settle(10);
      final at = e.key;
      if (!rig.has('tower_bonfire')) continue;
      // No title bar, no rail: the top strip instead.
      expect(find.byType(AppBar), findsNothing, reason: at);
      expect(rig.has('tower_leave'), isTrue, reason: '$at: the back arrow');
      expect(
        find.text('${e.value.floor} / 30', findRichText: true),
        findsOneWidget,
        reason: at,
      );
      expect(rig.has('tower_fire_floor'), isTrue, reason: at);
      expect(rig.has('tower_fire_sky'), isTrue, reason: '$at: the weather');
      // The tabs fold behind the bag, which wears its ring until tapped.
      expect(rig.has('tower_bookmark_stats'), isFalse, reason: at);
      final bag = find.byKey(const Key('tower_fire_bag'));
      expect(bag, findsOneWidget, reason: at);
      final r = tester.getRect(bag);
      expect(r.width >= 48 && r.height >= 48, isTrue, reason: '$at: $r');
      switch (at) {
        case 'hurt':
          // The health over the hero, only when hurt.
          expect(rig.has('tower_fire_health'), isTrue, reason: at);
          // Its numbers beside the bar: what decides rest or go.
          final hp = towerHeroOf(e.value, data152).maxHealth;
          expect(
            tester
                .widget<Text>(find.byKey(const Key('tower_fire_health_text')))
                .data,
            '${e.value.health}/$hp',
            reason: 'the numbers by the bar',
          );
          final hero = tester.getRect(find.byKey(const Key('tower_hero_tap')));
          final bar = tester.getRect(
            find.byKey(const Key('tower_fire_health')),
          );
          expect(bar.center.dx, closeTo(hero.center.dx, 2), reason: '$bar');
          expect(bar.bottom, lessThanOrEqualTo(hero.bottom), reason: '$bar');
          // The bag's ring, then the tabs; the ring goes for good.
          expect(
            find.descendant(
              of: bag,
              matching: find.byKey(const Key('tower_hint_ring')),
            ),
            findsOneWidget,
            reason: 'the ring before the first tap',
          );
          // The weather's chip always opens the forecast, a clear sky's
          // too (QA's recount); the floors said with their word.
          await tester.tap(find.byKey(const Key('tower_sky_chip')));
          await rig.settle(8);
          expect(rig.has('tower_forecast'), isTrue, reason: 'the forecast');
          await tester.tapAt(const Offset(192, 70));
          await tester.pump(const Duration(seconds: 1));
          await rig.settle(8);
          expect(rig.has('tower_forecast'), isFalse, reason: 'closed');
          await tester.tap(bag);
          await rig.settle(8);
          expect(rig.has('tower_bookmark_stats'), isTrue, reason: 'opened');
          // The notes keep a slot of the page's own, under the status bar.
          final notes = find.byKey(const Key('tower_fire_notes'));
          expect(notes, findsOneWidget);
          expect(
            tester.getTopLeft(notes).dy,
            greaterThanOrEqualTo(
              MediaQuery.paddingOf(tester.element(notes)).top,
            ),
            reason: 'not in the status bar',
          );
          await tester.tap(find.byKey(const Key('tower_bookmark_stats')));
          await rig.settle(8);
          expect(
            find.descendant(
              of: find.byKey(const Key('tower_fire_bag')),
              matching: find.byKey(const Key('tower_hint_ring')),
            ),
            findsNothing,
            reason: 'no ring once tapped',
          );
        case 'storm':
          final storm = towerSkiesAhead(e.value).first.storm!;
          // The floors with their word on the chip (« ét. 6 »).
          for (final k in ['tower_sky_storm_floor', 'tower_sky_next_floor']) {
            final t = find.byKey(Key(k));
            if (t.evaluate().isNotEmpty) {
              expect(tester.widget<Text>(t).data, startsWith('ét.'), reason: k);
            }
          }
          final n = find.byKey(const Key('tower_sky_storm_floor'));
          expect(tester.widget<Text>(n).data, contains('${storm.floor}'));
          expect(
            tester.widget<Text>(n).style?.color,
            inkPaper,
            reason: 'the storm floor in white',
          );
          expect(rig.has('tower_fire_health'), isFalse, reason: 'whole');
        case 'condition':
          final floor = towerFloorOf(e.value, data152);
          final c = towerConditionOf(e.value, floor)!;
          // 2.10.523: by the fire only the foes striking first is a tag;
          // another condition is told in the flag's details.
          if (c == BattlefieldCondition.ambush) {
            expect(
              find.byKey(Key('tower_condition_${c.name}')),
              findsOneWidget,
              reason: 'the foes strike first, a dark tag by the fire',
            );
          } else {
            expect(
              find.byKey(Key('tower_condition_${c.name}')),
              findsNothing,
              reason: 'no chip over the scene',
            );
            expect(
              find.byKey(const Key('tower_fire_tags')),
              findsNothing,
              reason: 'the scene says nothing more',
            );
            await tester.longPress(find.byKey(const Key('tower_foe_banner')));
            await rig.settle(4);
            expect(
              find.byKey(const Key('tower_foe_banner_traits')),
              findsOneWidget,
              reason: 'the condition, in the flag\'s details',
            );
          }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
    }
  });
}
