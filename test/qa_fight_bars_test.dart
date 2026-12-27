// QA guard (the user's phone, 25 December 2026, docs/feedback/
// tower-fight-hero-hidden.jpg): on a phone with its status and navigation
// bars the fight's page is shorter than the screen. The hero stood behind the
// die's strip and the foes far under their plates, on the page of the Tower
// and the Descent and on the giants', because every test drew on a bare
// screen. Here each page is drawn on four phones, three with bars.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleDieZoneOf, simpleFightPage, simpleFightPlate;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

/// The phones: their screen, and their status and navigation bars.
const _phones = [
  (Size(360, 800), (0.0, 0.0)),
  (Size(360, 640), (24.0, 48.0)),
  (Size(360, 780), (41.0, 48.0)),
  (Size(412, 915), (48.0, 24.0)),
];

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Finder key(String name) => keyed((k) => k == name);

  /// What is wrong on [scene]'s page of a phone of [screen] with [bars].
  Future<List<String>> look(
    WidgetTester tester,
    List<String> foes,
    int floor,
    Size screen,
    (double, double) bars,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'bars',
        (_) async {},
        floor: floor,
        faces: [attack()],
        foes: [for (final id in foes) (id, foe(id, health: 90))],
        session: const {'maxHealth': 90, 'currentHealth': 90},
      ),
      AppLanguage.fr,
      '',
      size: screen,
      bars: bars,
      dpr: 3,
    );
    await scene.roll();
    final wrong = <String>[];
    final giant = key('colossus_hero').evaluate().isNotEmpty;
    Rect at(String name) => tester.getRect(key(name).first);

    final hero = at(giant ? 'colossus_hero' : 'simple_hero');
    final heroPlate = at('party_slot_player');
    final page = Rect.fromLTRB(
      0,
      bars.$1,
      screen.width,
      screen.height - bars.$2,
    );
    // A short giants' page writes the Fury as a line of letters.
    final short = key('compact_fury').evaluate().isNotEmpty;
    final buttons = {
      for (final k in [
        'colossus_reroll',
        'colossus_keep',
        short ? 'compact_fury' : 'fury_meter',
      ])
        k: at(k),
    };
    final figures = {
      if (!giant)
        for (final (i, _) in foes.indexed) '$i': at('simple_foe_enemy_$i'),
    };
    final plates = {
      for (final (i, _) in foes.indexed) '$i': at('enemy_slot_enemy_$i'),
    };

    // The hero is seen, whole: over the strip and its gauge.
    final strip = [for (final b in buttons.values) b.top].reduce(min);
    if (!giant && hero.bottom > strip + 4) {
      wrong.add(
        'the hero ends at ${hero.bottom.round()}, the strip begins '
        'at ${strip.round()}',
      );
    }
    for (final MapEntry(key: k, value: b) in buttons.entries) {
      for (final (what, r) in [('hero', hero), ('hero\'s plate', heroPlate)]) {
        final over = r.intersect(b);
        // (The giants' page lets his feet touch the gauge's band.)
        if (over.width > 1 && over.height > (k == 'fury_meter' ? 10 : 4)) {
          wrong.add('the $what lies under $k (${over.height.round()} high)');
        }
      }
    }
    // Everyone on the page, between the bars.
    for (final (what, r) in [
      ('hero', hero),
      ('hero\'s plate', heroPlate),
      for (final f in figures.entries) ('foe ${f.key}', f.value),
      for (final p in plates.entries) ('plate ${p.key}', p.value),
    ]) {
      if (r.top < page.top - 1 || r.bottom > page.bottom + 1) {
        wrong.add('the $what leaves the page ($r, $page)');
      }
    }
    // A plate stands just over its foe, never far from it nor across it.
    for (final MapEntry(key: i, value: f) in figures.entries) {
      final gap = f.top - plates[i]!.bottom;
      // (Of three, the middle one's plate stands a row higher.)
      if (gap < -4 || gap > (foes.length == 3 && i == '1' ? 130 : 60)) {
        wrong.add('the plate of foe $i is ${gap.round()} from its head');
      }
      final over = f.intersect(heroPlate);
      if (over.width > 1 && over.height > 1) {
        wrong.add('the hero\'s plate lies on foe $i');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    return wrong;
  }

  for (final (name, foes, floor) in [
    ('one foe', ['harbor_rat'], 4),
    ('two foes', ['street_bandit', 'white_soldier'], 4),
    ('three foes', ['street_bandit', 'white_soldier', 'demon_imp'], 4),
    ('a giant', ['claimant_morrow'], 20),
  ]) {
    testWidgets('$name: everyone is seen, whatever the phone\'s bars', (
      tester,
    ) async {
      final wrong = [
        for (final (screen, bars) in _phones)
          for (final w in await look(tester, foes, floor, screen, bars))
            '${screen.width.round()}x${screen.height.round()}, bars '
                '${bars.$1.round()} and ${bars.$2.round()}: $w',
      ];
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  // The short giants' page (under 700 dp) writes the calling's gauge and the
  // mana as two lines of letters, between the hero and the potions' rings.
  testWidgets(
    'a giant on a short phone, five callings: the gauge and the mana are '
    'clear of the hero and of the potions, and say the present count',
    (tester) async {
      final wrong = <String>[];
      Scene? scene;
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final still = Still(
          'short-$calling',
          (_) async {},
          calling: calling,
          floor: 15,
          faces: [attack('None', 3)],
          foes: [
            (
              'tower_lantern_giant',
              foe('tower_lantern_giant', health: 900, move: 'plague_bite'),
            ),
          ],
          session: const {
            'maxHealth': 900,
            'currentHealth': 900,
            'potionCount': 9,
            'antidoteCount': 2,
          },
        );
        const short = Size(360, 640);
        const bars = (24.0, 48.0);
        if (scene == null) {
          scene = await openStill(
            tester,
            still,
            AppLanguage.fr,
            '',
            size: short,
            bars: bars,
            dpr: 3,
          );
        } else {
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .popUntil((r) => r.isFirst);
          await scene.tick(20);
          await pushStill(scene, still);
        }
        final said = <String>{};
        var rings = 0;
        for (var round = 0; round < 4; round++) {
          await scene.roll();
          for (final up in [true, false]) {
            if (!up) {
              await scene.confirm();
              await scene.until(() => scene!.page.canRoll);
              await scene.tick(6);
            }
            final lines = keyed((k) => k.startsWith('compact_'));
            String words() =>
                [for (final e in lines.evaluate()) (e.widget as Text).data]
                    .join(' ');
            final now = words();
            said.add(now);
            for (final screen in [short, const Size(320, 640)]) {
              usePhone(tester, screen * 3, pixelRatio: 3, bars: bars);
              await scene.tick(2);
              // A new size draws the page anew: the words must not change.
              if (words() != now) {
                wrong.add(
                  '$calling, round ${round + 1}: the page said "$now", '
                  'and "${words()}" once drawn anew',
                );
              }
              if (key('colossus_antidote').evaluate().isNotEmpty) rings++;
              for (final e in lines.evaluate()) {
                final k = (e.widget.key! as ValueKey<String>).value;
                final r = tester.getRect(key(k).first);
                for (final other in [
                  'colossus_hero',
                  'party_slot_player',
                  'colossus_potion',
                  'colossus_antidote',
                  'colossus_reroll',
                  'colossus_keep',
                ]) {
                  if (key(other).evaluate().isEmpty) continue;
                  final over = r.intersect(tester.getRect(key(other).first));
                  if (over.width > 4 && over.height > 3) {
                    wrong.add(
                      '$calling on ${screen.width.round()}, round '
                      '${round + 1}: "$now" ($k) on $other '
                      '(${over.width.round()} x ${over.height.round()})',
                    );
                  }
                }
              }
            }
            usePhone(tester, short * 3, pixelRatio: 3, bars: bars);
            await scene.tick(2);
          }
        }
        debugPrint('SHORT $calling: $said, antidote ring $rings');
        expect(said, isNot(contains('')), reason: '$calling: no line was read');
        expect(
          rings,
          greaterThan(0),
          reason: '$calling: no antidote ring seen',
        );
      }
      expect(wrong, isEmpty, reason: '\n${wrong.toSet().join('\n')}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );

  // Every background: where the foes stand low in it, the hero's plate was
  // kept under their feet and sank behind the die's strip (floor 10's round
  // vault at 384 x 832, and the Descent's last floor, a real fight).
  testWidgets('every background: the hero and their plate are over the strip', (
    tester,
  ) async {
    final wrong = <String>[];
    Scene? scene;
    final seen = <String>{};
    for (final (descent, floor) in [
      for (var f = 1; f <= 30; f++) (false, f),
      for (var d = 1; d <= 24; d++) (true, d),
    ]) {
      final plate =
          simpleFightPlate(floor: floor, descent: descent) ??
          (descent
              ? descentPlate(floor)
              : towerFloorPlate(floor) ??
                    towerBackdropAsset(towerPlateBandOf(floor)));
      if (!seen.add(plate)) continue;
      // Two foes; the Gardener waits alone at the Descent's end.
      final foes = descent && floor == 24
          ? ['descent_gardener']
          : ['street_bandit', 'demon_imp'];
      final still = Still(
        'bars',
        (_) async {},
        calling: 'mage',
        floor: floor,
        descent: descent,
        faces: [attack()],
        foes: [for (final id in foes) (id, foe(id, health: 90))],
        session: const {'maxHealth': 90, 'currentHealth': 90},
      );
      if (scene == null) {
        scene = await openStill(tester, still, AppLanguage.fr, '');
      } else {
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await scene.tick(20);
        await pushStill(scene, still);
      }
      for (final (screen, bars) in [
        ..._phones,
        (const Size(384, 832), (41.0, 48.0)),
      ]) {
        usePhone(tester, screen * 3, pixelRatio: 3, bars: bars);
        await scene.tick(6);
        // The page the app gives: between the bars, less its own 12 dp.
        final height = screen.height - bars.$1 - bars.$2 - 12;
        final strip = bars.$1 + height - simpleDieZoneOf(height);
        final where =
            '${plate.split('/').last} (${descent ? 'depth' : 'floor'}'
            ' $floor) on ${screen.width.round()}x${screen.height.round()}';
        for (final (what, k) in [
          ('hero', 'simple_hero'),
          ('hero\'s plate', 'party_slot_player'),
        ]) {
          final low = tester.getRect(key(k).first).bottom - strip;
          if (low > 1) {
            wrong.add('$where: the $what goes ${low.round()} under the strip');
          }
        }
        for (final (j, _) in foes.indexed) {
          final f = tester.getRect(key('simple_foe_enemy_$j').first);
          final own = tester.getRect(key('enemy_slot_enemy_$j').first);
          final hero = tester.getRect(key('party_slot_player').first);
          for (final (what, r) in [('foe', f), ('foe\'s plate', own)]) {
            final over = r.intersect(hero);
            if (over.width > 1 && over.height > 1) {
              wrong.add(
                '$where: the hero\'s plate lies on $what $j '
                '(${over.height.round()} high)',
              );
            }
          }
        }
      }
    }
    expect(seen.length, greaterThan(12));
    expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
