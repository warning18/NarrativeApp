// #1848: the damage a strike shows before Confirm is the damage it deals:
// the foe's weakness, a known resistance, a raised guard, a pack's guard and
// the splash on the other foes are counted in.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/squad.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';

import 'dec_fight_harness.dart';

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
}
