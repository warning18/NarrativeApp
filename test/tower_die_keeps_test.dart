// #1795: a new skill takes the face the player chose and no other. The other
// skills stay on the die, a rank-up pushes none off it and brings none back,
// and the skill replaced, the calling's or the people's too, stays off. A
// climb begun before plays as it did (TowerRun.dieKeeps).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/combat/dice_faces.dart'
    show skillDisplayName;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  // The assets read anew by each screen (their futures die with a test).
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => towerDieKeepsOverride = null);

  const card = 'bastion_of_stone';

  /// A climb on floor 3 with [card] taken, its face not chosen yet.
  TowerRun waiting(String race, String calling) =>
      towerStart(
        seed: 5,
        raceId: race,
        professionId: calling,
        data: data,
      ).copyWith(
        floor: 3,
        taken: {1: const TowerReward(TowerRewardKind.skill, id: card)},
      );

  Map<String, String> dieOf(TowerRun run) =>
      towerHeroOf(run, data).diceSkillAssignments;

  /// Every face [card] may go on, for five peoples and five callings.
  Iterable<(TowerRun, TowerSkillFace, String)> choices() sync* {
    for (final race in ['human', 'voidkin', 'dwarf', 'elf', 'orc']) {
      for (final calling in ['warrior', 'rogue', 'ranger', 'mage', 'cleric']) {
        final run = waiting(race, calling);
        if (towerPendingSkillOf(run, data) != card) continue;
        for (final f in towerSkillFacesOf(run, data)) {
          if (!f.locked) yield (run, f, '$race $calling, face ${f.index + 1}');
        }
      }
    }
  }

  test(
    'a placed skill takes the chosen face only; a rank-up moves none off',
    () {
      var placings = 0, replaced = 0;
      for (final (run, face, label) in choices()) {
        final before = dieOf(run);
        final placed = towerPlaceSkill(run, data, face.index);
        final after = dieOf(placed);
        expect(after, {...before, '${face.index}': card}, reason: label);
        expect(towerPushedOffBy(run, data, face.index), isEmpty, reason: label);
        placings++;
        if (before['${face.index}'] != null) replaced++;
        for (final id in after.values.toSet()) {
          final ranked = dieOf(
            placed.copyWith(
              floor: 4,
              taken: {
                ...placed.taken,
                2: TowerReward(TowerRewardKind.rankUp, id: id),
              },
            ),
          );
          expect(
            ranked.values.toSet(),
            after.values.toSet(),
            reason: '$label, $id ranked up',
          );
        }
      }
      expect(placings, greaterThan(100));
      expect(replaced, greaterThan(20));
    },
  );

  test('the choice and the rule are saved with the climb', () {
    final run = waiting('human', 'mage');
    final at = towerSkillFacesOf(
      run,
      data,
    ).firstWhere((f) => f.skillId == 'mage_channel');
    final placed = towerPlaceSkill(run, data, at.index);
    expect(towerAsideSkillsOf(placed), {'mage_channel'});
    // Off the die, not unlearned.
    expect(
      towerHeroOf(placed, data).unlockedSkillIds,
      contains('mage_channel'),
    );
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(placed.toJson())) as Map<String, dynamic>,
    );
    expect(back.dieKeeps, isTrue);
    expect(dieOf(back), dieOf(placed));
  });

  test('a climb begun before plays as it did, its second loss told', () {
    towerDieKeepsOverride = false;
    var told = 0;
    for (final (run, face, label) in choices()) {
      expect(run.toJson().containsKey('dieKeeps'), isFalse);
      final before = dieOf(run);
      final after = dieOf(towerPlaceSkill(run, data, face.index));
      final gone = {
        for (final id in before.values)
          if (id != before['${face.index}'] && !after.containsValue(id)) id,
      };
      expect(
        towerPushedOffBy(run, data, face.index).toSet(),
        gone,
        reason: label,
      );
      if (gone.isNotEmpty) told++;
    }
    expect(told, greaterThan(0));
  });

  for (final keeps in [true, false]) {
    testWidgets(
      keeps
          ? 'the step tells the one skill lost'
          : 'on a climb begun before, the step tells the second loss too',
      (tester) async {
        towerDieKeepsOverride = keeps;
        final run = waiting('voidkin', 'mage');
        final at = towerSkillFacesOf(
          run,
          data,
        ).firstWhere((f) => f.skillId == 'mage_channel');
        final pushed = towerPushedOffBy(run, data, at.index);
        expect(pushed, keeps ? isEmpty : ['voidkin_umbral_veil']);
        mockTts();
        SharedPreferences.setMockInitialValues({
          towerRunPrefsKey: jsonEncode(run.toJson()),
          'app_language': 'en',
          'tutorial_enabled': false,
          'tower_arrival_seen': '${run.seed}:${run.floor}',
        });
        usePhone(tester, const Size(360, 860));
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
        );
        await settleRounds(tester, rounds: 30, realMs: 40);
        await tester.tap(find.byKey(Key('tower_place_face_${at.index}')));
        await tester.pump();
        String name(String id) =>
            skillDisplayName(id, language: AppLanguage.en);
        final line = tester
            .widget<Text>(find.byKey(const Key('tower_place_line')))
            .data!;
        expect(line, contains('${name('mage_channel')} is lost'));
        expect(
          line.contains('Also off the die: ${name('voidkin_umbral_veil')}.'),
          !keeps,
          reason: line,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
