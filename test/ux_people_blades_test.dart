// The troll rogue's night blades among several foes fall at random, so no
// foe's plate shows them: the die's line says them in words ("3 blades at
// random: 7, 4, 4", the night's bonus on the first), never a 0, and they add
// up to what lands (the manager's and QA's checks of 2.10.565).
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

void main() {
  setUpAll(loadAppFonts);

  Future<Scene> open(WidgetTester tester, int foes) {
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final record = foe(_id, health: 400, also: {
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 40,
      'phases': <dynamic>[],
    });
    const skill = 'rogue_troll_faces';
    return openStill(
        tester,
        Still('blades', (_) async {}, calling: 'rogue', seed: 11, faces: [
          skillFace(skill)
        ], foes: [
          for (var i = 0; i < foes; i++) (_id, record)
        ], session: {
          'raceId': 'orc',
          'maxHealth': 900,
          'currentHealth': 900,
          'unlockedSkillIds': [skill],
          'diceSkillAssignments': {
            'qa_die': {'0': skill},
          },
        }),
        AppLanguage.en,
        '');
  }

  testWidgets('by night among two foes the die says its blades in words',
      (tester) async {
    final scene = await open(tester, 2);
    await scene.roll();
    final p = peopleFightApi!.state;
    expect(p.night, isTrue);
    // The night's bonus rides the first blade: "3 blades at random: 7, 4, 4".
    final blades = [
      peopleTwoFacesHit + p.nightStrikeNow,
      for (var h = 1; h < peopleTwoFacesHits; h++) peopleTwoFacesHit,
    ];
    expect(p.nightStrikeNow, greaterThan(0));
    final said = find.textContaining(
        '$peopleTwoFacesHits blades at random: ${blades.join(', ')}');
    expect(said, findsWidgets);
    // What lands on the two foes together is what the line adds up to.
    int hp() => tester
        .widgetList<FightFoePlate>(find.byType(FightFoePlate))
        .fold(0, (a, f) => a + f.hp);
    final before = hp();
    await scene.confirm();
    await scene.until(() => scene.page.canRoll || scene.won != null);
    expect(before - hp(), blades.fold<int>(0, (a, b) => a + b));
  });

  testWidgets('on one foe the blades are on its plate, not in words',
      (tester) async {
    final scene = await open(tester, 1);
    await scene.roll();
    expect(find.textContaining('blades at random'), findsNothing);
  });
}
