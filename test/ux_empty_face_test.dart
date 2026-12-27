// The empty face of the rules 28 dice (the user's OK of 24 December 2026):
// on with the rules 28 dice (off: nothing changes); on, the face reads "Empty" with its dashed mark,
// and once a skill is set on it it is a skill face again.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';
import 'package:narrative_data_app/widgets/empty_face.dart';

void main() {
  const blank = <String, dynamic>{
    'type': 'Skill',
    'linkedSkillID': 'tower_blank',
    'faceName': 'Empty Face',
    'value': 0,
  };
  const slash = <String, dynamic>{
    'type': 'Attack',
    'faceName': 'Slash',
    'value': 3,
  };
  tearDown(() => towerEmptyFaceLookOn = false);

  test('on with the rules 28 dice (v2.10.483); off, nothing changes', () {
    expect(towerEmptyFaceLookOn, isTrue);
    towerEmptyFaceLookOn = false;
    addTearDown(() => towerEmptyFaceLookOn = true);
    expect(towerFaceShowsEmpty(blank), isFalse);
    expect(towerFaceLine(blank, AppLanguage.en), isNot('Empty'));
  });

  test('on: the empty face says so, until a skill is set on it', () {
    towerEmptyFaceLookOn = true;
    expect(towerFaceShowsEmpty(blank), isTrue);
    expect(towerFaceShowsEmpty(blank, setSkill: 'cleave'), isFalse);
    // Some screens pass the face's own blank skill as the one set on it.
    expect(towerFaceShowsEmpty(blank, setSkill: 'tower_blank'), isTrue);
    expect(towerFaceShowsEmpty(slash), isFalse);
    expect(towerFaceLine(blank, AppLanguage.en), 'Empty');
    expect(towerFaceLine(blank, AppLanguage.fr), 'Vide');
    expect(towerFaceTip(blank, AppLanguage.en), 'Empty');
    expect(
      towerFaceTip(blank, AppLanguage.en, assigned: 'cleave'),
      isNot('Empty'),
    );
    expect(towerFaceLine(slash, AppLanguage.en, ownName: true), 'Slash 3');
  });

  testWidgets('on: the die draws the dashed mark; a set skill draws its own', (
    tester,
  ) async {
    towerEmptyFaceLookOn = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            towerDieGlyph(blank),
            towerDieGlyph(blank, skillId: 'cleave'),
            towerDieGlyph(slash),
          ],
        ),
      ),
    );
    expect(find.byKey(const Key('empty_face_mark')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the mark at a die tile\'s sizes', (tester) async {
    for (final size in [16.0, 24.0, 40.0, 72.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: EmptyFaceMark(size: size)),
        ),
      );
      expect(tester.getSize(find.byType(EmptyFaceMark)), Size(size, size));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('on: the face disc is dim, with a dash and EMPTY', (
    tester,
  ) async {
    towerEmptyFaceLookOn = true;
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: TowerFaceDisc(face: blank, side: 48, skillId: 'tower_blank'),
        ),
      ),
    );
    expect(find.byKey(const Key('tower_face_disc_empty')), findsOneWidget);
    expect(find.text('EMPTY'), findsOneWidget);
  });
}
