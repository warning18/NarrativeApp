// The peoples' signs on the Tower's fight page (2.10.565, the user's yes of
// 31 December 2026): each in a place the page already has (the Roll
// button's icon, a plate's status row, the hero's bar), explained in the
// plate's panel; nothing without Core's view; the giants' page too.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/people_core.dart'
    show PeopleWaveExtra;
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_heritage_view.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

Future<Scene> _open(WidgetTester t, HeritageView? view,
    {int foes = 1, int floor = 6, String? giant, TowerOath? oath}) async {
  await t.runAsync(loadAppFonts);
  rootBundle.clear();
  InkSprites.reset();
  final was = simpleFightPage;
  simpleFightPage = true;
  addTearDown(() => simpleFightPage = was);
  heritageViewForTests = view;
  addTearDown(() => heritageViewForTests = null);
  return openStill(
      t,
      Still('h', (_) async {},
          floor: floor,
          faces: [attack()],
          foes: giant != null
              ? [(giant, foe(giant, health: 90))]
              : [
                  for (var i = 0; i < foes; i++)
                    ('street_bandit', foe('street_bandit', health: 60)),
                ],
          oath: oath == null
              ? null
              : TowerOathTerms.of(oath, 2, parts: TowerOathParts.both),
          session: const {'maxHealth': 30, 'currentHealth': 20}),
      AppLanguage.en,
      '');
}

bool _has(String k) => keyed((key) => key == k).evaluate().isNotEmpty;

void main() {
  testWidgets('no view, no sign', (t) async {
    await _open(t, null);
    for (final k in [
      'heritage_roll_day',
      'heritage_roll_night',
      'heritage_naga_mark',
      'heritage_lent',
    ]) {
      expect(_has(k), isFalse, reason: k);
    }
  });

  testWidgets('troll: the Roll button is the sun by day, the moon by night',
      (t) async {
    await _open(
        t,
        const HeritageView(
            trollNight: false, trollRollsNow: 4, trollRollsNext: 2));
    expect(_has('heritage_roll_day'), isTrue);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Day'), findsOneWidget);
    expect(find.text('4 rolls'), findsOneWidget);
    expect(find.text('Next turn, night: 2 rolls.'), findsOneWidget);
  });

  testWidgets(
      'troll: the sky turns mid-turn, one ring on the button, then rest',
      (t) async {
    await _open(
        t,
        const HeritageView(
            trollNight: false, trollRollsNow: 4, trollSkyBonus: 2));
    expect(_has('heritage_roll_day'), isTrue);
    heritageViewForTests = const HeritageView(
        trollNight: true,
        trollRollsNow: 4,
        trollRollsNext: 2,
        trollSkyBonus: 3,
        trollTurnsLeft: 3);
    unawaited(WidgetsBinding.instance.reassembleApplication());
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(_has('heritage_roll_night'), isTrue);
    expect(find.byKey(const Key('heritage_sky_turn')), findsWidgets);
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('heritage_sky_turn')), findsNothing);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(
        find.textContaining(
            'Your strikes hit 3 harder. From next turn: 2 rolls.'),
        findsOneWidget,
        reason: t
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data)
            .where((d) => d != null && d.contains('harder'))
            .join(' | '));
  });

  testWidgets('troll: the night lies over the scene, the day leaves it be',
      (t) async {
    await _open(
        t,
        const HeritageView(
            trollNight: false, trollRollsNow: 4, trollSkyBonus: 2));
    expect(find.byKey(const Key('heritage_tint_night')), findsNothing);
    heritageViewForTests = const HeritageView(
        trollNight: true, trollRollsNow: 2, trollSkyBonus: 3);
    unawaited(WidgetsBinding.instance.reassembleApplication());
    await t.pump();
    await t.pump(const Duration(milliseconds: 1100));
    expect(find.byKey(const Key('heritage_tint_night')), findsOneWidget);
  });

  testWidgets('naga: the wave on its target only, the rain in its panel',
      (t) async {
    await _open(
        t,
        const HeritageView(
            nagaTargetKey: 'enemy_1',
            nagaNextValue: 9,
            nagaRainHeal: 2,
            nagaExtra: PeopleWaveExtra.rainHeal),
        foes: 3);
    final mark = find.byKey(const Key('heritage_naga_mark'));
    expect(mark, findsOneWidget);
    expect(
        find.descendant(
            of: keyed((k) => k == 'enemy_slot_enemy_1'), matching: mark),
        findsOneWidget);
  });

  testWidgets('naga: the guardians\' storm marks both foes it strikes',
      (t) async {
    await _open(
        t,
        const HeritageView(
            nagaTargetKey: 'enemy_0',
            nagaTargetKeys: ['enemy_0', 'enemy_2'],
            nagaNextValue: 9),
        foes: 3);
    final mark = find.byKey(const Key('heritage_naga_mark'));
    expect(mark, findsNWidgets(2));
    for (final (k, n) in [
      ('enemy_slot_enemy_0', 1),
      ('enemy_slot_enemy_1', 0),
      ('enemy_slot_enemy_2', 1),
    ]) {
      expect(find.descendant(of: keyed((x) => x == k), matching: mark),
          findsNWidgets(n),
          reason: k);
    }
  });

  testWidgets('human: the vow made says what was vowed and its price',
      (t) async {
    await _open(
        t, const HeritageView(vow: HeritageVow.made, vowBonus: 5, vowPrice: 2));
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('"I will strike"'), findsOneWidget);
    expect(find.text('Attack next turn: +5. Broken, you lose 2 health.'),
        findsOneWidget);
  });

  testWidgets('human: the vow made, kept, broken (its price)', (t) async {
    await _open(t,
        const HeritageView(vow: HeritageVow.broken, vowBonus: 5, vowPrice: 2));
    expect(_has('heritage_vow_broken'), isTrue);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('You lose 2 health.'), findsOneWidget);
  });

  testWidgets('voidkin: the lent health on the bar; goblin beside an oath',
      (t) async {
    await _open(
        t,
        const HeritageView(
            voidkinLent: 3, goblinNextVersion: 3, goblinNextValue: 13),
        oath: TowerOath.mire);
    expect(_has('heritage_lent'), isTrue);
    expect(find.byIcon(Icons.local_fire_department), findsWidgets);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(
        find.text(
            'Next time, but 1 chance in 3 it explodes: 3 to everyone, you too.'),
        findsOneWidget);
  });

  testWidgets('a giant\'s page: the roll\'s moon and the lent health',
      (t) async {
    await _open(
        t,
        const HeritageView(
            trollNight: true,
            trollRollsNow: 2,
            trollRollsNext: 4,
            voidkinLent: 3),
        floor: 15,
        giant: 'tower_lantern_giant');
    expect(_has('heritage_roll_night'), isTrue);
    expect(_has('heritage_lent'), isTrue);
  });

  testWidgets('Core\'s troll skill on the die: the sun on Roll, from its state',
      (t) async {
    await t.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    await openStill(
        t,
        Still('core', (_) async {}, floor: 6, faces: [
          attack(),
          skillFace('warrior_troll_rite')
        ], foes: [
          ('street_bandit', foe('street_bandit', health: 60))
        ], session: const {
          'diceSkillAssignments': {
            'd6': {'5': 'warrior_troll_rite'},
          },
        }),
        AppLanguage.en,
        '');
    expect(_has('heritage_roll_day') || _has('heritage_roll_night'), isTrue);
  });
}
