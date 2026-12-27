// A story fight shows before Confirm what the strike deals (the Tower's
// preview since #1848): the foe's weakness, a resistance once known, armour,
// a raised guard, the second targets and a full Fury are counted in. What a
// strike does is unchanged: the same seed plays the same fight.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/squad.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';

import 'dec_fight_harness.dart';

/// Light leaves nothing behind it (a Burn's tick would blur the count).
const _light = {
  'faceName': 'Gleam',
  'type': 'Attack',
  'value': 4,
  'element': 'Light',
};

EncounterModifiers _story({
  List<EnemyAffix> affixes = const [],
  List<SquadRole?>? squad,
}) =>
    EncounterModifiers(
      calmOpening: true,
      forcedAffixes: affixes,
      forcedSquad: squad,
      forcedCondition: BattlefieldCondition.highGround,
      forcedGoal: FightGoal.slay,
    );

Map<String, dynamic> _foe([Map<String, dynamic> changes = const {}]) =>
    sturdyFoe({
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 1,
      ...changes,
    });

List<InkHpBar> _bars(WidgetTester tester) => tester
    .widgetList<InkHpBar>(find.byType(InkHpBar))
    .where((b) => b.max != 400)
    .toList();

/// Plays a round: what each foe's bar said it would lose, what it lost.
Future<({List<int> shown, List<int> dealt})> _round(
  WidgetTester tester,
  DecFight fight,
) async {
  await fight.roll();
  final before = _bars(tester);
  await fight.confirm();
  final after = {for (final b in _bars(tester)) b.max: b.current};
  return (
    shown: [for (final b in before) b.pending],
    dealt: [for (final b in before) b.current - after[b.max]!],
  );
}

void main() {
  Future<DecFight> story(
    WidgetTester tester,
    Map<String, dynamic> face,
    List<Map<String, dynamic>> foes, {
    EncounterModifiers? modifiers,
  }) =>
      enterDecFight(
        tester,
        professionId: 'warrior',
        faces: [face],
        foes: foes,
        modifiers: modifiers ?? _story(),
      );

  testWidgets('a weakness, and a resistance once it is known', (tester) async {
    for (final key in [null, 'weakTo', 'resists']) {
      final fight = await story(tester, _light, [
        _foe({
          if (key != null) key: ['Light'],
        }),
      ]);
      final first = await _round(tester, fight);
      final second = await _round(tester, fight);
      if (key == 'resists') {
        expect(
          first.shown.single,
          greaterThan(first.dealt.single),
          reason: 'a resistance nobody knows yet is not given away',
        );
      } else {
        expect(first.shown, first.dealt, reason: '$key');
      }
      expect(second.dealt.single, greaterThan(0));
      expect(second.shown, second.dealt, reason: '$key, second round');
      await fight.end();
    }
  });

  testWidgets('armour, a raised guard and a full Fury', (tester) async {
    final fight = await story(
      tester,
      {...slashFace, 'value': 6},
      [
        _foe({
          'damage': 4,
          'skillMoves': [always('brace')],
        }),
      ],
      modifiers: _story(affixes: const [EnemyAffix.armored]),
    );
    for (var round = 0; round < 6; round++) {
      final played = await _round(tester, fight);
      expect(played.shown, played.dealt, reason: 'round ${round + 1}');
    }
    await fight.end();
  });

  testWidgets('a pack: its guard\'s cover, a Cleave on the others', (
    tester,
  ) async {
    final fight = await story(
      tester,
      {
        ..._light,
        'keywords': ['Cleave'],
      },
      [
        _foe({'maxHealth': 900}),
        _foe({
          'maxHealth': 800,
          'weakTo': ['Light'],
        }),
        _foe({'maxHealth': 700}),
      ],
      modifiers: _story(squad: const [null, null, SquadRole.guard]),
    );
    final played = await _round(tester, fight);
    expect(played.dealt, everyElement(greaterThan(0)));
    expect(played.shown, played.dealt);
    await fight.end();
  });

  // Each calling's core counts in the story too: a warrior's full Fury, a
  // rogue's Flurry, a ranger's marks.
  for (final calling in ['warrior', 'rogue', 'ranger', 'mage', 'cleric']) {
    testWidgets('eight rounds of a $calling: the bar says what lands', (
      tester,
    ) async {
      final fight = await enterDecFight(
        tester,
        professionId: calling,
        faces: [_light],
        foes: [_foe()],
        modifiers: _story(),
      );
      final shown = <int>[], dealt = <int>[];
      for (var round = 0; round < 8; round++) {
        final r = await _round(tester, fight);
        shown.add(r.shown.single);
        dealt.add(r.dealt.single);
      }
      await fight.end();
      expect(shown, dealt);
      // The warrior's heavy blows were among them.
      if (calling == 'warrior') expect(dealt, contains(15));
    });
  }

  testWidgets('a Corsair\'s Eye: the Verdict is in the number', (tester) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'ranger',
      faces: [_light, _light, _light],
      foes: [_foe()],
      session: const {
        'specIds': ['corsairs_eye'],
      },
      modifiers: _story(),
    );
    final dealt = <int>[];
    for (var round = 0; round < 6; round++) {
      final r = await _round(tester, fight);
      expect(r.shown, r.dealt, reason: 'round $round');
      dealt.add(r.dealt.single);
    }
    await fight.end();
    // One face in three is the deck's last, its blow a good half harder.
    expect(dealt.toSet().length, greaterThan(1), reason: '$dealt');
    expect(dealt.reduce(max), greaterThan(dealt.first * 1.4), reason: '$dealt');
  });

  testWidgets('the same seed plays the same fight as before the preview', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'warrior',
      faces: [
        slashFace,
        guardFace,
        _light,
        {
          ..._light,
          'value': 2,
          'keywords': ['Cleave'],
        },
      ],
      foes: [
        _foe({
          'damage': 9,
          'maxHealth': 900,
          'weakTo': ['Light'],
        }),
        _foe({'damage': 6, 'maxHealth': 800}),
      ],
      modifiers: _story(),
      seed: 11,
    );
    final log = <String>[];
    for (var round = 0; round < 6; round++) {
      await fight.roll();
      await fight.confirm();
      log.add('${fight.health}/${[for (final b in _bars(tester)) b.current]}');
    }
    await fight.end();
    expect(log, _before);
  });
}

/// Read on the code before the change (2.10.459).
const _before = [
  '393/[979, 870]',
  '378/[976, 870]',
  '363/[968, 870]',
  '348/[950, 870]',
  '333/[942, 870]',
  '318/[939, 870]',
];
