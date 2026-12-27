import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_rank_die.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

// The die under a rank-up card (v2.10.204): the faces holding the skill are
// lit, the others dimmed; a skill not on the die lights none. Pictures with
// UX_SHOTS=<folder>.
void main() {
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  );
  final hero = towerHeroOf(start, data);
  final onDie = hero.diceSkillAssignments.values.first;
  final shots = Platform.environment['UX_SHOTS'];

  test('the numbers come from applySkillTier', () {
    final skill = {'damageMod': 6, 'healAmount': 0, 'damageMultiplier': 1.0};
    final rows = towerRankDieNumbers(skill, 0);
    expect(rows.single.key, 'tower_rank_die_damage');
    expect((rows.single.from, rows.single.to), ('6', '8'));
    expect(towerRankDieNumbers({'healAmount': 8}, 1).single.to, '12');
    // 1 x 1.25 rounds to 1: no damage row, the multiplier says it.
    expect(
      towerRankDieNumbers({
        'damageMod': 1,
        'damageMultiplier': 1.0,
      }, 0)
          .single
          .key,
      'tower_rank_die_power',
    );
    expect(
      towerRankDieNumbers({'damageMultiplier': 1.2}, 0).single.key,
      'tower_rank_die_power',
    );
  });

  test('the lit faces are the Skill faces holding the skill', () {
    final faces = [
      {'type': 'Attack', 'value': 3},
      {'type': 'Skill', 'linkedSkillID': 'a'},
      {'type': 'Skill', 'linkedSkillID': ''},
      {'type': 'Skill', 'linkedSkillID': 'a'},
    ];
    expect(towerRankDieLitFaces(faces, const {}, 'a'), [1, 3]);
    expect(towerRankDieLitFaces(faces, const {'2': 'a'}, 'a'), [1, 2, 3]);
    expect(towerRankDieLitFaces(faces, const {'1': 'b'}, 'a'), [3]);
    expect(towerRankDieLitFaces(faces, const {}, 'zz'), isEmpty);
    // A skill set on a numbered face (the die's own pick, often Guard) is on
    // that face (the December review: "not on a face yet" when it was).
    expect(towerRankDieLitFaces(faces, const {'0': 'a'}, 'a'), [0, 1, 3]);
  });

  testWidgets('the die under a rank-up card, EN, FR 320, and a skill not on it',
      (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    for (final (lang, width, skill) in [
      (AppLanguage.en, 412.0, onDie),
      (AppLanguage.fr, 320.0, onDie),
      (AppLanguage.en, 412.0, 'not_on_the_die'),
    ]) {
      mockTts();
      final lit = skill == onDie;
      final run = start.copyWith(
        status: TowerStatus.choosing,
        offer: [
          TowerReward(TowerRewardKind.rankUp, id: skill),
          if (data.dice.containsKey('flame_die'))
            const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        ],
      );
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, Size(width, 780));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerFloorScreen(),
            ),
          ),
        ),
      );
      Future<void> settle([int n = 30]) =>
          settleRounds(tester, rounds: n, realMs: 20);
      for (var i = 0;
          i < 60 && find.byKey(const Key('tower_card_0')).evaluate().isEmpty;
          i++) {
        final level = find.byType(LevelUpScreen);
        if (level.evaluate().isNotEmpty) {
          Navigator.of(tester.element(level)).pop();
        }
        final take = find.byKey(const Key('loot_sheet_take'));
        if (take.evaluate().isNotEmpty) await tester.tap(take);
        await settle(5);
      }
      // Nothing in hand: no die yet.
      expect(find.byKey(const Key('tower_rank_die')), findsNothing);
      await tester.tap(find.byKey(const Key('tower_card_0')));
      await settle();
      expect(find.byKey(const Key('tower_rank_die')), findsOneWidget);
      final faces = hero.diceFaces.length;
      for (var i = 0; i < faces; i++) {
        expect(find.byKey(Key('tower_rank_die_face_$i')), findsOneWidget);
      }
      final opacities = [
        for (var i = 0; i < faces; i++)
          tester
              .widget<AnimatedOpacity>(
                find.byKey(Key('tower_rank_die_face_$i')),
              )
              .opacity,
      ];
      final want = towerRankDieLitFaces(
        hero.diceFaces,
        hero.diceSkillAssignments,
        skill,
      );
      expect(lit, want.isNotEmpty);
      for (var i = 0; i < faces; i++) {
        expect(opacities[i], (want.isEmpty || want.contains(i)) ? 1 : 0.5);
      }
      expect(
        find.text(
          trFor(lang, lit ? 'tower_rank_die_lit' : 'tower_rank_die_none'),
        ),
        findsOneWidget,
      );
      // The title line is the one that carries the key.
      expect(find.byKey(const Key('tower_rank_die_title')), findsOneWidget);
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$shots/rank-die-${lit ? 'lit' : 'none'}-${lang.name}-${width.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      expect(tester.takeException(), isNull);
    }
  });
}
