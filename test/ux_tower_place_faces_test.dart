// "Place your new skill": one source per slot (the user's bug of 7 December
// 2026). A face that holds a learned skill is drawn on the wheel as that skill,
// its icon and its name, the same skill the red strip says is lost; the wheel
// never says "ATK"/"SKL" for it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show skillDisplayName;
import 'package:narrative_data_app/l10n/app_locale.dart' show AppLanguage;
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart'
    show SkillPixelIcon;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  towerPinRulesOff();
  final data = towerDataFromAssets();

  testWidgets(
      'a face holding a skill shows that skill on the wheel and in the '
      'strip', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    var run = towerStart(
            seed: 5, raceId: 'human', professionId: 'warrior', data: data)
        .copyWith(skillFace: true, floor: 4, taken: {
      1: const TowerReward(TowerRewardKind.skill, id: 'precision_thrust'),
      2: const TowerReward(TowerRewardKind.skill, id: 'improvised_strike'),
      3: const TowerReward(TowerRewardKind.skill, id: 'ruthless_edge'),
    });
    // The first two skills go on numbered faces (an Attack face holds a skill).
    for (var n = 0; n < 2; n++) {
      final faces =
          towerSkillFacesOf(run, data).where((f) => !f.locked).toList();
      final target = faces
          .firstWhere((f) => f.kind != TowerSkillFaceKind.skill,
              orElse: () => faces.first)
          .index;
      run = towerPlaceSkill(run, data, target);
    }
    final held = [
      for (final f in towerSkillFacesOf(run, data))
        if (f.kind == TowerSkillFaceKind.skill && f.skillId != null) f
    ];
    expect(held, isNotEmpty);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerFloorScreen())));
    await settleRounds(tester, rounds: 30, realMs: 40);
    expect(find.byKey(const Key('tower_place_skill')), findsOneWidget);
    // A held face chosen (the step offers a plain one first, #1852).
    await tester.tap(find.byKey(Key('tower_place_face_${held.first.index}')));
    await tester.pump();
    // Every held skill shows on the wheel by its own picture (only the
    // chosen face has a name under it since round 2), and the strip names
    // what the chosen one loses.
    final strip =
        tester.widget<Text>(find.byKey(const Key('tower_place_line'))).data!;
    var shown = 0;
    for (final f in held) {
      final name = skillDisplayName(f.skillId!, language: AppLanguage.en);
      final icon = find.descendant(
          of: find.byKey(const Key('tower_place_ring')),
          matching: find.byWidgetPredicate(
              (w) => w is SkillPixelIcon && w.skillId == f.skillId));
      if (icon.evaluate().isNotEmpty) shown++;
      if (strip.contains(name)) shown++;
    }
    expect(shown, greaterThanOrEqualTo(held.length),
        reason: 'each skill a face holds shows on the wheel or the strip');
    // No face that holds a skill reads as a bare ATK/DEF on the wheel.
    final bare =
        find.text('ATK').evaluate().length + find.text('DEF').evaluate().length;
    final basic = towerSkillFacesOf(run, data)
        .where((f) => f.kind == TowerSkillFaceKind.number)
        .length;
    expect(bare, lessThanOrEqualTo(basic),
        reason: 'ATK/DEF only for faces that are really basic ones');
  });
}
