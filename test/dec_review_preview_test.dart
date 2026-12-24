// #1848: the damage a strike shows before Confirm is the damage it deals:
// the foe's weakness, a known resistance, a raised guard, a pack's guard and
// the splash on the other foes are counted in.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/squad.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';

import 'dec_fight_harness.dart';
import 'support/todays_fight_page.dart';

/// Light leaves nothing behind it (a Burn's tick would blur the count).
const _light = {
  'faceName': 'Gleam',
  'type': 'Attack',
  'value': 1,
  'element': 'Light',
};
const _armed = {
  'strength': 20,
  'baseDamage': 14,
  'ownedItemIds': ['sword_t10'],
  'equippedItemIds': ['sword_t10'],
};

/// What each foe's bar says it would lose, by its full health.
Map<int, int> _shown(WidgetTester tester) => {
      for (final bar in tester.widgetList<InkHpBar>(find.byType(InkHpBar)))
        bar.max: bar.pending,
    };

/// Each foe's health now, by its full health.
Map<int, int> _left(WidgetTester tester) => {
      for (final bar in tester.widgetList<InkHpBar>(find.byType(InkHpBar)))
        bar.max: bar.current,
    };

/// Plays a round and returns what was shown and what was dealt, foe by foe,
/// the one aimed at first (the hero's own bar left out).
Future<({List<int> shown, List<int> dealt})> _round(
    WidgetTester tester, DecFight fight) async {
  await fight.roll();
  final shown = _shown(tester), before = _left(tester);
  final healths = shown.keys.where((h) => h != 400).toList();
  // The die says what the bar of the foe it aims at says.
  final aimed = shown[healths.first]!;
  expect(
      find.byWidgetPredicate(
          (w) => w is Text && RegExp('^$aimed(\$| )').hasMatch(w.data ?? '')),
      findsWidgets,
      reason: 'the die says $aimed');
  await fight.confirm();
  final after = _left(tester);
  return (
    shown: [for (final h in healths) shown[h]!],
    dealt: [for (final h in healths) before[h]! - after[h]!],
  );
}

void main() {
  pinTodaysFightPage();
  testWidgets('a weakness is counted, a resistance once it is known',
      (tester) async {
    for (final (key, factor) in [
      (null, 1.0),
      ('weakTo', 3.0),
      ('resists', 0.5)
    ]) {
      final fight = await enterDecFight(tester,
          professionId: 'warrior',
          faces: [_light],
          foes: [
            sturdyFoe({
              'weakTo': <String>[],
              'resists': <String>[],
              if (key != null) key: ['Light'],
              'damage': 1,
            })
          ],
          session: _armed);
      final first = await _round(tester, fight);
      final second = await _round(tester, fight);
      if (factor == 0.5) {
        expect(first.shown.single, greaterThan(first.dealt.single),
            reason: 'a resistance nobody knows yet is not given away');
      } else {
        expect(first.shown, first.dealt, reason: '$key');
      }
      expect(second.shown, second.dealt, reason: '$key, second round');
      await fight.end();
    }
  });

  testWidgets('a raised guard is counted', (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [slashFace],
        foes: [
          sturdyFoe({
            'damage': 4,
            'skillMoves': [always('brace')],
          })
        ],
        session: _armed);
    final open = await _round(tester, fight);
    expect(open.shown, open.dealt);
    final guarded = await _round(tester, fight);
    expect(guarded.dealt.single, lessThan(open.dealt.single),
        reason: 'the guard took a part');
    expect(guarded.shown, guarded.dealt);
    await fight.end();
  });

  testWidgets('a pack: its guard\'s cover and a Cleave on the others',
      (tester) async {
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [
          {
            ..._light,
            'keywords': ['Cleave']
          }
        ],
        foes: [
          sturdyFoe({'damage': 1, 'maxHealth': 900, 'weakTo': <String>[]}),
          sturdyFoe({
            'damage': 1,
            'maxHealth': 800,
            'weakTo': ['Light'],
          }),
          sturdyFoe({'damage': 1, 'maxHealth': 700, 'weakTo': <String>[]}),
        ],
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 20,
            forcedSquad: [null, null, SquadRole.guard]),
        session: _armed);
    final played = await _round(tester, fight);
    expect(played.dealt, hasLength(3));
    expect(played.dealt, everyElement(greaterThan(0)),
        reason: 'the Cleave reached every foe');
    expect(played.shown, played.dealt);
    await fight.end();
  });

  group('KO is promised only on a foe that will fall', () {
    bool ko(WidgetTester tester) => find
        .byWidgetPredicate(
            (w) => w is Text && RegExp(r'^\d+ KO$').hasMatch(w.data ?? ''))
        .evaluate()
        .isNotEmpty;

    Future<DecFight> against(WidgetTester tester, Map<String, dynamic> face,
            Map<String, dynamic> foe) =>
        enterDecFight(tester,
            professionId: 'warrior',
            faces: [face],
            foes: [
              sturdyFoe({
                'weakTo': <String>[],
                'resists': <String>[],
                'damage': 1,
                ...foe,
              })
            ],
            session: _armed);

    // The one foe's health and what the blow says it takes. (The floor
    // scales the health a foe is given: read from its bar.)
    (int, int) foe(WidgetTester tester) => (
          _left(tester).entries.firstWhere((e) => e.key != 400).value,
          _shown(tester).entries.firstWhere((e) => e.key != 400).value,
        );

    testWidgets('an element not tried on it yet may be resisted',
        (tester) async {
      // The one resists, the other does not: the same screen for both.
      for (final resists in [true, false]) {
        final fight = await against(tester, _light, {
          'maxHealth': 14,
          'resists': [if (resists) 'Light'],
        });
        await fight.roll();
        final (health, blow) = foe(tester);
        expect(blow, greaterThanOrEqualTo(health));
        expect(blow / 2, lessThan(health));
        expect(ko(tester), isFalse, reason: 'resists $resists');
        await fight.confirm();
        expect(fight.won, resists ? isNull : isTrue);
        if (resists) {
          // Known now: the half blow fells what is left, and says so.
          await fight.roll();
          final (left, half) = foe(tester);
          expect(half, greaterThanOrEqualTo(left));
          expect(ko(tester), isTrue);
          await fight.confirm();
          expect(fight.won, isTrue);
        }
        await fight.end();
      }

      // Enough even halved: promised, and kept.
      var fight = await against(tester, _light, {
        'maxHealth': 7,
        'resists': ['Light'],
      });
      await fight.roll();
      expect(foe(tester).$2 / 2, greaterThanOrEqualTo(foe(tester).$1));
      expect(ko(tester), isTrue);
      await fight.confirm();
      expect(fight.won, isTrue);
      await fight.end();

      // Tried once and not resisted: no doubt left.
      fight = await against(tester, _light, {'maxHealth': 28});
      await _round(tester, fight);
      await fight.roll();
      final (health, blow) = foe(tester);
      expect(blow, greaterThanOrEqualTo(health));
      expect(blow / 2, lessThan(health));
      expect(ko(tester), isTrue);
      await fight.confirm();
      expect(fight.won, isTrue);
      await fight.end();
    });

    testWidgets('left under a tenth of its health, it falls', (tester) async {
      final fight =
          await against(tester, slashFace, {'kind': 'undead', 'maxHealth': 17});
      await fight.roll();
      final (health, blow) = foe(tester);
      expect(blow, lessThan(health));
      expect(health - blow, lessThan(health * .10));
      expect(ko(tester), isTrue);
      await fight.confirm();
      expect(fight.won, isTrue);
      await fight.end();
    });

    testWidgets('its raised guard may save it', (tester) async {
      final fight = await against(tester, slashFace, {
        // A guard that leaves it far from the shares of its health under
        // which a foe flees, yields or falls to any blow.
        'damage': 12,
        'maxHealth': 32,
        'skillMoves': [always('brace')],
      });
      await fight.roll();
      final bare = foe(tester).$2;
      await fight.confirm();
      await fight.roll();
      final (health, blow) = foe(tester);
      expect(bare, greaterThanOrEqualTo(health), reason: 'KO but for it');
      expect(health - blow, greaterThan((bare + health) / 3));
      expect(ko(tester), isFalse);
      await fight.confirm();
      expect(fight.won, isNull);
      await fight.end();
    });
  });
}
