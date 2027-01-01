// The peoples' signs on the Tower's fight page (2.10.565, the user's yes of
// 31 December 2026): each in a place the page already has (the Roll
// button's icon, a plate's status row, the hero's bar), explained in the
// plate's panel; nothing without Core's view; the giants' page too.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_heritage_sky.dart';
import 'package:narrative_data_app/screens/fight/fight_heritage_view.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightHeroPlate;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

Future<Scene> _open(WidgetTester t, HeritageView? view,
    {int foes = 1,
    int floor = 6,
    String? giant,
    TowerOath? oath,
    String? calling}) async {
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
          session: {
            'maxHealth': 30,
            'currentHealth': 20,
            if (calling != null) 'professionId': calling,
          }),
      AppLanguage.en,
      '');
}

bool _has(String k) => keyed((key) => key == k).evaluate().isNotEmpty;

void main() {
  test('the six PixelLab signs and their struck twins, in whole device pixels',
      () {
    for (final name in ['sword', 'target', 'shield', 'hand', 'quill', 'wave']) {
      for (final broken in ['', '_broken']) {
        expect(
            File('$heritageSignDir/sign_$name$broken.png').existsSync(), isTrue,
            reason: '$name$broken');
      }
    }
    for (final dpr in [1.0, 2.0, 2.625, 2.75, 3.0, 3.5]) {
      final side = HeritageSign.sideOf(16, dpr);
      final px = side * dpr;
      // 24 picture pixels, each a whole number of device pixels.
      expect(px / 24, closeTo((px / 24).roundToDouble(), 1e-9), reason: '$dpr');
      expect(side, inInclusiveRange(12, 24), reason: '$dpr');
    }
  });

  testWidgets('no view, no sign', (t) async {
    await _open(t, null);
    for (final k in [
      'heritage_roll_day',
      'heritage_roll_night',
      'heritage_swell_1',
      'heritage_promise_0',
      'heritage_debt',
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

  testWidgets('naga: the swell fills the Roll cup, breaks with a ring',
      (t) async {
    await _open(t, const HeritageView(swell: 3, swellHit: 10));
    expect(_has('heritage_swell_3'), isTrue);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Swell'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);
    expect(
        find.text(
            'Rises each turn. Keep this face: it breaks, stronger the higher it rose.'),
        findsOneWidget);
  });

  testWidgets('naga: the cup drops to 1 with one ring (none, reduced motion)',
      (t) async {
    Widget cup(int level, {bool still = false}) => MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: Center(child: HeritageSwellIcon(level: level))));
    await t.pumpWidget(cup(4));
    await t.pumpWidget(cup(1));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('heritage_swell_break')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const Key('heritage_swell_break')), findsNothing);
    await t.pumpWidget(cup(4, still: true));
    await t.pumpWidget(cup(1, still: true));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('heritage_swell_break')), findsNothing);
    expect(find.byKey(const Key('heritage_swell_1')), findsOneWidget);
  });

  testWidgets('human: the sword and the pips; its panel says the promise',
      (t) async {
    await _open(
        t,
        const HeritageView(
            wordStreak: 2, promiseInForce: true, wordBonusNext: 7));
    expect(_has('heritage_promise_2'), isTrue);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('"I will strike"'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Attack next turn to keep it. Kept 2 in a row.'),
        findsOneWidget);
    expect(find.byType(HeritageSwordIcon), findsNWidgets(2));
  });

  testWidgets('human cleric and mage: the hand and the quill, their words',
      (t) async {
    for (final (calling, name, line) in [
      (
        'cleric',
        '"I will protect"',
        'Guard, heal or cast a spell next turn: +5 to it.'
      ),
      ('mage', '"I will speak"', 'Cast a spell within 2 turns: it gets +5.'),
    ]) {
      await _open(
          t,
          const HeritageView(
              wordStreak: 0, promiseInForce: true, wordBonusNext: 5),
          calling: calling);
      expect(_has('heritage_promise_0'), isTrue, reason: calling);
      expect(find.byType(HeritageSwordIcon), findsNothing, reason: calling);
      await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text(name), findsOneWidget, reason: calling);
      expect(find.text(line), findsOneWidget, reason: calling);
      expect(find.byType(HeritagePromiseIcon), findsNWidgets(2),
          reason: calling);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('naga cleric and mage: the swell says its heal and its ink',
      (t) async {
    await _open(t, const HeritageView(swell: 3, swellHit: 9),
        calling: 'cleric');
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(
        find.text('Rises each turn. Keep this face: it breaks and heals 11.'),
        findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await _open(t, const HeritageView(swell: 4, swellHit: 9), calling: 'mage');
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(
            // 0, 1, 2, 3 by the level (the user's call of 1 January 2027).
            'Rises each turn. Keep this face: it breaks and gives 3 ink.'),
        findsOneWidget);
  });

  testWidgets('voidkin cleric: the wound\'s violet mark on the marked enemy',
      (t) async {
    await _open(t, const HeritageView(debt: 3, woundLeft: 9, woundTarget: 1),
        foes: 2, calling: 'cleric');
    final mark = find.byKey(const Key('heritage_wound_mark'));
    expect(mark, findsOneWidget);
    // On the second enemy's plate, with what is left of the cap.
    final plates = keyed((k) => k.startsWith('enemy_slot_'));
    expect(
        t.getRect(mark).center.dx, greaterThan(t.getRect(plates.first).right));
    expect(find.descendant(of: mark, matching: find.text('9')), findsOneWidget);
    // Not the human's hand: one sign, one meaning.
    expect(find.byType(HeritagePromiseIcon), findsNothing);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Shared wound'), findsOneWidget);
  });

  testWidgets(
      'the panel says the moment: none, this turn, next turn; by calling',
      (t) async {
    Future<void> says(HeritageView view, String calling, String line) async {
      await _open(t, view, calling: calling);
      await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.textContaining(line), findsOneWidget,
          reason: '$calling: $line');
      await t.pumpWidget(const SizedBox());
    }

    await says(const HeritageView(wordStreak: 0), 'warrior',
        'No promise yet: play your people’s face to make one.');
    await says(
        const HeritageView(
            wordStreak: 1, promiseInForce: true, promiseArmed: true),
        'warrior',
        'Attack this turn to keep it.');
    await says(
        const HeritageView(
            wordStreak: 0,
            promiseInForce: true,
            promiseArmed: true,
            promiseArmedTurns: 1,
            wordBonusNext: 3),
        'mage',
        'Cast a spell this turn or the next: it gets +3.');
    await says(
        const HeritageView(
            wordStreak: 0,
            promiseInForce: true,
            promiseArmed: true,
            promiseArmedTurns: 2,
            wordBonusNext: 3),
        'mage',
        'Cast a spell this turn: it gets +3.');
    await says(const HeritageView(goblinNextVersion: 3), 'cleric',
        'it explodes: it heals everyone 3, enemies too.');
    await says(const HeritageView(goblinNextVersion: 3), 'mage',
        'and you lose 2 ink.');
    await says(
        const HeritageView(debt: 3), 'mage', 'your next spell costs less.');
    await says(const HeritageView(debt: 3), 'cleric',
        'the enemy you mark shares your wounds.');
  });

  testWidgets('human: a promise broken, said once, with its price', (t) async {
    await _open(t,
        const HeritageView(wordStreak: 0, promiseKept: false, promiseCost: 2));
    expect(_has('heritage_promise_broken'), isTrue);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Promise broken'), findsOneWidget);
    expect(find.text('You lost 2 health.'), findsOneWidget);
  });

  testWidgets(
      'voidkin: the debt in the bar\'s empty part; goblin beside an oath',
      (t) async {
    await _open(
        t,
        const HeritageView(
            debt: 6, debtBlow: 11, goblinNextVersion: 3, goblinNextValue: 13),
        oath: TowerOath.mire);
    expect(_has('heritage_debt'), isTrue);
    // Health 20 of 30: the debt starts where the red ends.
    final bar = t.getRect(keyed((k) => k == 'heritage_debt'));
    final plate = t.getRect(keyed((k) => k.startsWith('party_slot_')).first);
    expect(bar.left, greaterThan(plate.left + plate.width * .4));
    expect(find.byIcon(Icons.local_fire_department), findsWidgets);
    await t.tap(keyed((k) => k.startsWith('party_slot_')).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(
        find.text(
            'You borrowed 6 health: your blow is stronger. Win the fight to get 3 back.'),
        findsOneWidget);
  });

  testWidgets('voidkin: no room past full health, no debt drawn', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Center(
            child: SizedBox(
                width: 200,
                child: FightHeroPlate(hp: 30, maxHp: 30, debt: 9)))));
    expect(find.byKey(const Key('heritage_debt')), findsNothing);
    await t.pumpWidget(const MaterialApp(
        home: Center(
            child: SizedBox(
                width: 200,
                child: FightHeroPlate(hp: 27, maxHp: 30, debt: 9)))));
    // 9 borrowed, 3 of room: it stops at the bar's end.
    final debt = t.getRect(find.byKey(const Key('heritage_debt')));
    expect(debt.width, lessThan(200 * .11));
  });

  testWidgets('a giant\'s page: the roll\'s moon and the debt', (t) async {
    await _open(
        t,
        const HeritageView(
            trollNight: true, trollRollsNow: 2, trollRollsNext: 4, debt: 3),
        floor: 15,
        giant: 'tower_lantern_giant');
    expect(_has('heritage_roll_night'), isTrue);
    expect(_has('heritage_debt'), isTrue);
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
