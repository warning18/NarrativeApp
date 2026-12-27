// A swipe up on the clan offer's fan takes the card the way tap + Take does:
// the gift is taken, the offer closes and the climb goes on (v2.10.22).
import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  testWidgets(
    'a swipe up on the clan fan takes the gift and closes the offer',
    (t) async {
      final data = towerDataFromAssets();
      final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        events: 0,
        rules: 2,
      );
      final run = start.copyWith(
        status: TowerStatus.choosing,
        table: TowerTableKind.levelUp,
        offer: const [
          TowerReward(TowerRewardKind.skill, id: 'second_wind', clan: 'mire'),
          TowerReward(
            TowerRewardKind.skill,
            id: 'shadow_step',
            clan: 'dominion',
          ),
          TowerReward(
            TowerRewardKind.skill,
            id: 'void_blast',
            clan: 'penitents',
          ),
        ],
      );
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(t, const Size(412, 900));
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            key: UniqueKey(),
            theme: buildAppTheme(
              c.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: const TowerFloorScreen(),
          ),
        ),
      );
      Future<void> settle([int n = 8]) =>
          settleRounds(t, rounds: n, realMs: 80);

      await settle(30);
      for (var i = 0; i < 8; i++) {
        final level = find.byType(LevelUpScreen);
        if (level.evaluate().isNotEmpty) Navigator.of(t.element(level)).pop();
        final take = find.byKey(const Key('loot_sheet_take'));
        if (take.evaluate().isNotEmpty) await t.tap(take);
        await settle(5);
        if (find.byKey(const Key('tower_card_1')).evaluate().isNotEmpty) break;
      }
      // None in hand at first: the hint, Take off.
      expect(find.byKey(const Key('tower_card_hint')), findsOneWidget);
      expect(
        t.widget<FilledButton>(find.byKey(const Key('tower_take'))).onPressed,
        isNull,
      );
      expect(c.read(towerProvider).value?.run?.status, TowerStatus.choosing);

      // Swipe the middle card up: it flies off and the gift is taken.
      final g = await t.startGesture(
        t.getCenter(find.byKey(const Key('tower_card_1'))),
      );
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(0, -20));
        await t.pump(const Duration(milliseconds: 30));
      }
      await g.up();
      await t.pump(const Duration(milliseconds: 400));
      await settle(10);
      // A Level Up: the swipe takes the gift, no second confirmation (the
      // user, 26 Dec).
      expect(find.byKey(const Key('tower_pick_confirm')), findsNothing);
      final after = c.read(towerProvider).value?.run;
      // On rules 2 a clan's gift is a Level Up card (TowerRun.levelUps).
      expect(after?.levelUps[1]?.map((r) => r?.id), contains('shadow_step'));
      expect(
        after?.status,
        isNot(TowerStatus.choosing),
        reason: 'the offer is closed: the climb goes on',
      );
      expect(find.byKey(const Key('tower_take')), findsNothing);
    },
  );
}
