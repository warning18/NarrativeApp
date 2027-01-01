// Rules 39's lasting powers on the fight page (the manager's ask of
// 1 January 2027): what the foe's plate says the hero's face takes is what
// it takes, the swell's hit, a kept promise's bonus and the debt's blow
// counted in.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _id = 'street_bandit';

Map<String, dynamic> _foe() => foe(_id, health: 400, also: {
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 1,
      'phases': <dynamic>[],
    });

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  // The hero's die holds the people face alone: it always lands.
  Future<Scene> open(WidgetTester tester, String race, String skill,
          {String calling = 'warrior'}) =>
      openStill(
          tester,
          Still('people', (_) async {}, calling: calling, faces: [
            skillFace(skill)
          ], foes: [
            (_id, _foe())
          ], session: {
            'raceId': race,
            'maxHealth': 400,
            'currentHealth': 400,
            'unlockedSkillIds': [skill],
            'diceSkillAssignments': {
              'qa_die': {'0': skill},
            },
          }),
          AppLanguage.en,
          '');

  FightFoePlate plate(WidgetTester tester) =>
      tester.widget<FightFoePlate>(find.byType(FightFoePlate).first);

  /// Rolls, reads the plate, confirms: what the plate said and what the foe
  /// lost.
  Future<(int, int)> strike(WidgetTester tester, Scene scene) async {
    await scene.roll();
    // The foe resists nothing: what lands is the plate's possible figure
    // (an element not tried on it yet, Water or Void, is told as may be
    // resisted: the sure figure below it), or its only one.
    final said = max(plate(tester).preview, plate(tester).previewMax);
    final before = plate(tester).hp;
    await scene.confirm();
    await scene.until(() => scene.page.canRoll || scene.won != null);
    return (said, before - plate(tester).hp);
  }

  testWidgets('the naga: the swell counted in what the plate says',
      (tester) async {
    final scene = await open(tester, 'elf', 'warrior_naga_wave');
    final (said, lost) = await strike(tester, scene);
    // The face's blow and the swell's 4 at the first level.
    expect(lost, said);
    expect(said, greaterThanOrEqualTo(peopleSwellHits.first + 1));
    // Risen as the next turn opened: still what the plate says (the face's
    // own blow moves with the Fury, so the two are not compared).
    final (said2, lost2) = await strike(tester, scene);
    expect(lost2, said2);
    expect(said2, greaterThanOrEqualTo(peopleSwellHits[1] + 1));
    await close(tester);
  });

  testWidgets('the human: a kept promise\'s bonus counted in', (tester) async {
    final scene = await open(tester, 'human', 'warrior_human_vow');
    // The first face makes the promise; the second keeps it (+3).
    final (said, lost) = await strike(tester, scene);
    expect(lost, said);
    final (said2, lost2) = await strike(tester, scene);
    expect(lost2, said2);
    expect(said2, greaterThanOrEqualTo(peopleWordBonus.first + 1));
    await close(tester);
  });

  testWidgets('the voidkin: the debt\'s blow counted in', (tester) async {
    final scene = await open(tester, 'voidkin', 'warrior_voidkin_blow');
    final (said, lost) = await strike(tester, scene);
    // The face's blow and the debt's 7 through guard.
    expect(lost, said);
    expect(said, greaterThanOrEqualTo(peopleDebtBlows.first + 1));
    // 3 owed now: the blow is 9.
    final (said2, lost2) = await strike(tester, scene);
    expect(lost2, said2);
    expect(said2, greaterThanOrEqualTo(peopleDebtBlows[1] + 1));
    await close(tester);
  });

  // The ranger's and the rogue's (the user's yes of 1 January 2027): two
  // strikes each, the plate saying what the foe loses.
  for (final (calling, race, skill, what) in const [
    ('ranger', 'elf', 'ranger_naga_roots', 'the roots'),
    ('ranger', 'human', 'ranger_human_mark', 'the named foe\'s bonus'),
    ('ranger', 'voidkin', 'ranger_voidkin_shot', 'the arrow again'),
    ('rogue', 'elf', 'rogue_naga_quicksand', 'the swell'),
    ('rogue', 'human', 'rogue_human_untouched', 'the kept promise'),
    ('rogue', 'voidkin', 'rogue_voidkin_memory', 'the stolen blow'),
  ]) {
    testWidgets('the $calling $race: $what counted in', (tester) async {
      final scene = await open(tester, race, skill, calling: calling);
      final (said, lost) = await strike(tester, scene);
      expect(lost, said);
      final (said2, lost2) = await strike(tester, scene);
      expect(lost2, said2);
      await close(tester);
    });
  }
}
