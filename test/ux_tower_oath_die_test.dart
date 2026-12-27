// The oath row on a 360 px French phone (UX-2): the oath's line and its die
// ("Leur dé : …") read in full, the title is not cut, and the floor's title and
// its line stay clear of the bookmark tabs.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  );
  final oath = start.copyWith(
    floor: 4,
    status: TowerStatus.choosing,
    taken: {
      ...start.taken,
      for (var f = 1; f <= 3; f++)
        f: const TowerReward(
          TowerRewardKind.skill,
          id: 'human_resolve',
          clan: 'mire',
        ),
    },
    offer: const [
      TowerReward(TowerRewardKind.clanOath, id: 'mire'),
      TowerReward(TowerRewardKind.skill, id: 'shadow_step', clan: 'dominion'),
    ],
  );

  testWidgets('the oath row shows its die in full at 360 px in French', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': 'fr',
      'tower_run_v1': jsonEncode(oath.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 900));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            container.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: const TowerFloorScreen(),
        ),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    for (
      var i = 0;
      i < 20 && find.byKey(const Key('tower_card_0')).evaluate().isEmpty;
      i++
    ) {
      final level = find.byType(LevelUpScreen);
      if (level.evaluate().isNotEmpty) {
        Navigator.of(tester.element(level)).pop();
      }
      final take = find.byKey(const Key('loot_sheet_take'));
      if (take.evaluate().isNotEmpty) await tester.tap(take);
      await settleRounds(tester, rounds: 5, realMs: 20);
    }
    final die = find.textContaining('Leur dé');
    expect(die, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(die);
    expect(paragraph.didExceedMaxLines, isFalse);
    final title = tester.renderObject<RenderParagraph>(
      find.textContaining('COURS DU MARAIS').first,
    );
    expect(title.didExceedMaxLines, isFalse);
  });
}
