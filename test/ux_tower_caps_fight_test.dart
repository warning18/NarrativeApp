// Caps ride their pieces in the Tower's fight too (user, 2 Dec 2026): on the
// pre-fight screen and on the fight board, in snow, at 360 x 780 and 412 x 860,
// at rest and after scrolling, every snow cap that can be seen sits on its
// element's top edge (the sweep of ux_tower_caps_screens_test).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/snow_sweep.dart';

Map<String, dynamic> _enemy(String id) {
  final all = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return {...(all[id] as Map<String, dynamic>), 'enemyId': id};
}

void main() {
  testWidgets('snow caps sit on their pieces on the pre-fight and the board', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadFrameMargins);
    mockTts();
    towerSkyOverride = const TowerSky(WeatherKind.snow);
    addTearDown(() => towerSkyOverride = null);
    final problems = <String>[];
    var seen = 0;
    var fields = 0;

    for (final (size, lang) in const [
      (Size(360, 780), AppLanguage.en),
      (Size(412, 860), AppLanguage.en),
      (Size(360, 780), AppLanguage.fr),
    ]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} ${lang.name}';
      SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
      usePhone(tester, size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: const MyApp(),
        ),
      );
      await settleApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await tester.runAsync(
        () => container.read(appLanguageProvider.notifier).setLanguage(lang),
      );
      await tester.runAsync(
        () => container
            .read(playerSessionProvider.notifier)
            .loadSession(
              PlayerSession.fromJson({
                'raceId': 'human',
                'professionId': 'warrior',
                'ownedDiceIds': ['starter_die'],
                'equippedDiceId': 'starter_die',
                'maxHealth': 900,
                'currentHealth': 900,
              }),
            ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<bool>(
              // As the Tower's fight launcher wears it.
              builder: (_) => TowerNight(
                floor: 5,
                frames: false,
                sky: true,
                drift: false,
                child: FightPlateOverride(
                  asset: 'assets/visuals/tower_ink/tower_ward5.png',
                  boardStage: FightStage.hall,
                  floor: 5,
                  child: FightScreen(
                    enemyId: 'slum_thug',
                    enemy: _enemy('slum_thug'),
                    modifiers: const EncounterModifiers(
                      tower: true,
                      forcedGoal: FightGoal.slay,
                      forcedCondition: BattlefieldCondition.highGround,
                    ),
                  ),
                ),
              ),
            ),
          );
      await settleApp(tester);

      void sweep(String where) {
        final pieces = find.byType(InkWeatherPiece).evaluate();
        if (pieces.isEmpty) return;
        final field = inkSnowFieldOf(pieces.first);
        if (field == null) return;
        fields++;
        problems.addAll(sweepSnow(field, '$tag $where', () => seen++));
      }

      Future<void> scrollAll(String where) async {
        sweep('$where, at rest');
        final list = find.byType(Scrollable);
        if (list.evaluate().isEmpty) return;
        for (final dy in [-200.0, -400.0, 300.0]) {
          await tester.drag(list.first, Offset(0, dy));
          await tester.pump(const Duration(milliseconds: 300));
          sweep('$where, scrolled by $dy');
        }
      }

      await scrollAll('the pre-fight');
      final enter = find.text(lang == AppLanguage.en ? 'Enter Battle' : '');
      final go = lang == AppLanguage.en
          ? enter
          : find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  (w.data ?? '').toLowerCase().contains('combat') &&
                  (w.data ?? '').toLowerCase().contains('entrer'),
            );
      if (go.evaluate().isNotEmpty) {
        await tester.tap(go.first);
        await settleApp(tester);
        await scrollAll('the fight board');
      }
      await tester.pumpWidget(const SizedBox());
    }
    expect(fields, greaterThan(0), reason: 'the fight has a snow field');
    expect(problems, isEmpty, reason: '\n${problems.take(12).join('\n')}');
    // The sweep sees pieces of the pre-fight and the board.
    expect(seen, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
