// The basic faces as skills, as the screens show them (v2.10.280): the Dice
// tab names each numbered face by its basic skill and lists the four skills
// with their ranks; a face disc wears the skill's badge, gold once ranked;
// a rank-up card for a basic skill says what it adds and lights the faces of
// its kind. The rules are Core's (tower_basic_skills.dart): off, nothing of
// this shows.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_basic_skills.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => basicSkillsOverride = true);
  tearDown(() => basicSkillsOverride = null);

  testWidgets('a face disc wears its skill badge, gold once ranked', (
    tester,
  ) async {
    Widget disc(int rank) => ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: TowerFaceDisc(
                  face: const {'type': 'Attack', 'value': 3},
                  side: 48,
                  basic: (skillId: 'basic_strike', rank: rank),
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(disc(0));
    expect(
      find.byKey(const Key('tower_face_badge_basic_strike')),
      findsOneWidget,
    );
    final plain = tester.widget<Container>(
      find.byKey(const Key('tower_face_badge_basic_strike')),
    );
    await tester.pumpWidget(disc(2));
    final ranked = tester.widget<Container>(
      find.byKey(const Key('tower_face_badge_basic_strike')),
    );
    expect(
      (plain.decoration! as BoxDecoration).border,
      isNot((ranked.decoration! as BoxDecoration).border),
    );
    // A skill face has no badge.
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: TowerFaceDisc(
              face: {'type': 'Skill', 'value': 0},
              side: 48,
              basic: (skillId: 'basic_strike', rank: 1),
            ),
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('tower_face_badge_basic_strike')),
      findsNothing,
    );
  });

  testWidgets(
    'the Dice tab names the faces; a double tap opens the skill info',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      final run = climb152(5).copyWith(
        floor: 4,
        taken: {
          1: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike'),
          2: const TowerReward(TowerRewardKind.rankUp, id: 'basic_strike'),
          3: const TowerReward(TowerRewardKind.rankUp, id: 'basic_guard'),
        },
      );
      expect(run.basicSkills, isTrue);
      final rig = Rig152(tester, '/tmp/ux_basic_marks', AppLanguage.en);
      rig.listen();
      await rig.boot(
        runPrefs152(run),
        size: const Size(412, 892),
        fightSeed: 7,
      );
      await rig.openTower();
      await rig.settle(30);
      await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
      await rig.settle(30);
      expect(find.text('Strike'), findsWidgets);
      // The list of basic skills is gone: only the die's faces show.
      expect(find.byKey(const Key('tower_basic_section')), findsNothing);
      expect(
        find.byKey(const Key('tower_basic_row_basic_strike')),
        findsNothing,
      );
      // A double tap on a numbered face opens its basic skill's info pop-in,
      // with the rank and what it adds.
      final row = find.text('Strike').first;
      await tester.tap(row);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(row);
      await rig.settle(20);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Rank'), findsOneWidget);
      expect(find.text('+2 damage'), findsOneWidget);
      expect(rig.errors, isEmpty);
    },
  );
}
