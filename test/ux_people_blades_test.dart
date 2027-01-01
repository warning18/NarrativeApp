// The troll rogue's night blades among several foes fall at random, so no
// foe's plate shows them: the die's line says them in words ("3 blades at
// random, 4 each"), never a 0 (the manager's check of 2.10.565).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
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
    expect(peopleFightApi!.state.night, isTrue);
    expect(
        find.textContaining(
            '$peopleTwoFacesHits blades at random, $peopleTwoFacesHit each'),
        findsWidgets);
  });

  testWidgets('on one foe the blades are on its plate, not in words',
      (tester) async {
    final scene = await open(tester, 1);
    await scene.roll();
    expect(find.textContaining('blades at random'), findsNothing);
  });
}
