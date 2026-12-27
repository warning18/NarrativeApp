// A skill placed on a face shows on the die's disc (the user's note: "once the
// skill is added it should also show on the die slot too"): the Dice tab draws
// the die in play with the skill's own icon on each skill face that has one
// (hero.diceSkillAssignments), the gold star only on a face with none.
// Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('a skill face shows its skill, a bare one the star', (
    tester,
  ) async {
    Widget disc({String? skill}) => Directionality(
          textDirection: TextDirection.ltr,
          child: TowerFaceDisc(
            face: const {'type': 'Skill', 'value': 0},
            side: 60,
            skillId: skill,
          ),
        );
    await tester.pumpWidget(disc());
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    expect(find.byType(SkillPixelIcon), findsNothing);
    await tester.pumpWidget(disc(skill: 'fireball'));
    expect(find.byType(SkillPixelIcon), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsNothing);
  });

  testWidgets('the Dice tab shows a placed skill on the die in play', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'mage',
      data: data,
      rules: 2,
    );
    final run = start.copyWith(
      floor: 4,
      levelUps: {
        2: const [TowerReward(TowerRewardKind.skill, id: 'fireball')],
      },
    );
    final hero = towerHeroOf(run, data);
    final placed = hero.diceSkillAssignments.values.toSet();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 900));
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: key,
          child: const MaterialApp(home: TowerFloorScreen()),
        ),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 40);
    await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
    await settleRounds(tester, rounds: 10, realMs: 40);
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsOneWidget);
    // Every skill placed on the die in play has its icon on a disc.
    expect(placed, isNotEmpty, reason: 'the hero has a skill on a face');
    expect(
      find.descendant(
        of: find.byKey(const Key('tower_bookmark_panel_dice')),
        matching: find.byType(SkillPixelIcon),
      ),
      findsWidgets,
    );
    if (shots != null) {
      Directory(shots).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/dice-tab-skill.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
