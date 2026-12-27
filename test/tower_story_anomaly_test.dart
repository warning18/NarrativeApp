// A Tower floor meets no anomaly of the story's (manager's bug, v2.10.92):
// the fight screen rolled its field anomaly (rollFieldAnomaly, ~30% of
// fights) from wherever the story stood -- its stage, the day's sky, the
// place's danger and tags -- in a Tower fight too, while the headless Tower
// fight (towerBotFight) never rolls one. The Tower is its own place: it
// rolls none (rollsStoryAnomaly); a forced one is still met, and a story
// fight still rolls its own.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/context_rules.dart' show ContextRule;
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/fight_ground_rule.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/geography.dart' show geoMaxDanger;
import 'package:narrative_data_app/data/place_traits.dart'
    show dangerAnomalyFactor;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  // The test font is far wider: a health of three figures leaves its line.
  setUpAll(loadAppFonts);
  test('a story fight still reads its place and plays its rule', () {
    const story = EncounterModifiers.none;
    expect(readsStoryPlace(story), isTrue);
    expect(
      fightContextRuleFor(
        story,
        placeRulesOpen: true,
        placeRule: () => ContextRule.townGuards,
      ),
      ContextRule.townGuards,
    );
    // On the feature ladder the place's rule waits: the Tide meanwhile.
    expect(
      fightContextRuleFor(
        story,
        placeRulesOpen: false,
        placeRule: () => ContextRule.townGuards,
      ),
      ContextRule.tide,
    );
  });

  final data = towerDataFromAssets();

  test('no Tower floor rolls a story anomaly; a story fight still may', () {
    // Every floor of a few climbs, plain and at Heat 3.
    var floors = 0;
    for (final heat in [0, 3]) {
      for (var seed = 1; seed <= 5; seed++) {
        final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          heat: heat,
          data: data,
        );
        for (var floor = 1; floor <= 30; floor++) {
          final run = start.copyWith(floor: floor);
          final modifiers = towerFloorOf(
            run,
            data,
          ).modifiersFor(run.professionId, raceId: run.raceId);
          expect(modifiers.tower, isTrue);
          expect(
            rollsStoryAnomaly(modifiers),
            isFalse,
            reason: 'seed $seed heat $heat floor $floor',
          );
          // Nothing of the story's place reaches it: its ground, light,
          // holder (reinforcements) and rule are the Tower's, the Tide as
          // the bot plays it, even where a place's rule would be open.
          expect(readsStoryPlace(modifiers), isFalse);
          expect(
            fightContextRuleFor(
              modifiers,
              placeRulesOpen: true,
              placeRule: () => ContextRule.townGuards,
            ),
            ContextRule.tide,
          );
          floors++;
        }
      }
    }
    expect(floors, 300);
    // A Tower floor that is not an ambush (no forced condition) is the case
    // the bug was about: it still rolls none.
    expect(rollsStoryAnomaly(const EncounterModifiers(tower: true)), isFalse);
    // The story's fights roll theirs, as before; a test fight and a forced
    // condition none.
    expect(rollsStoryAnomaly(EncounterModifiers.none), isTrue);
    expect(rollsStoryAnomaly(const EncounterModifiers(chapter: 3)), isTrue);
    expect(rollsStoryAnomaly(const EncounterModifiers(isTest: true)), isFalse);
    expect(
      rollsStoryAnomaly(
        const EncounterModifiers(forcedCondition: BattlefieldCondition.ambush),
      ),
      isFalse,
    );
    // Whatever the story's state (its stage, sky and danger), what a story
    // fight there would roll: some anomaly over the seeds.
    var rolled = 0;
    for (final stage in FightStage.values) {
      for (final sky in [null, ...WeatherKind.values.skip(1)]) {
        for (var danger = 0; danger <= geoMaxDanger; danger++) {
          for (var seed = 0; seed < 20; seed++) {
            if (rollFieldAnomaly(
                  stage: stage,
                  sky: sky,
                  random: Random(seed),
                  chanceFactor: dangerAnomalyFactor(danger),
                ) !=
                null) {
              rolled++;
            }
          }
        }
      }
    }
    expect(rolled, greaterThan(0));
  });

  testWidgets(
    'a Tower fight shows no anomaly over the seeds; the same seeds give a '
    'story fight some',
    (tester) async {
      mockTts();
      SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
      usePhone(tester, const Size(412, 1200));
      var seed = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fightRandomProvider.overrideWithValue(() => Random(seed)),
          ],
          child: const MyApp(),
        ),
      );
      await settleRounds(tester, rounds: 8, realMs: 50);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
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
                'maxHealth': 400,
                'currentHealth': 400,
              }),
            ),
      );
      final enemies = jsonDecode(
        File('assets/gamedata/enemies.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      // A Tower floor that is no ambush: its fight could roll an anomaly.
      // Rules 12, no weather: on rules 13 the floor's sky forces its own
      // (tower_weather.dart), not the story's roll this test watches.
      final start = towerStart(
        seed: 1,
        raceId: 'human',
        professionId: 'warrior',
        rules: 12,
        data: data,
      );
      final run = [for (var f = 2; f <= 12; f++) start.copyWith(floor: f)]
          .firstWhere(
            (r) =>
                towerFloorOf(r, data).modifiersFor('warrior').forcedCondition ==
                null,
          );
      final floor = towerFloorOf(run, data);
      final records = {
        for (final id in floor.enemyIds)
          id: {...enemies[id] as Map<String, dynamic>, 'maxHealth': 900},
      };
      final thug = {
        ...enemies['slum_thug'] as Map<String, dynamic>,
        'maxHealth': 900,
      };

      /// Whether the fight [build] makes, entered, carries an anomaly.
      Future<bool> anomalyIn(Widget Function() build) async {
        final navigator = tester.state<NavigatorState>(
          find.byType(Navigator).first,
        );
        navigator.push(MaterialPageRoute<bool>(builder: (_) => build()));
        await settleRounds(tester, rounds: 4, realMs: 20);
        final enter = find.text('Enter Battle');
        if (enter.evaluate().isNotEmpty) {
          await tester.ensureVisible(enter);
          await tester.tap(enter, warnIfMissed: false);
        }
        await settleRounds(tester, rounds: 4, realMs: 20);
        final shown =
            find.byKey(const Key('fight_board_event')).evaluate().isNotEmpty ||
            find.byKey(const Key('fight_anomaly_chip')).evaluate().isNotEmpty;
        navigator.pop();
        await settleRounds(tester, rounds: 3, realMs: 20);
        return shown;
      }

      var story = 0;
      for (seed = 1; seed <= 8; seed++) {
        expect(
          await anomalyIn(() => towerFightScreen(run, floor, records)),
          isFalse,
          reason: 'seed $seed: a Tower fight rolled the story an anomaly',
        );
        if (await anomalyIn(
          () => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: const EncounterModifiers(forcedGoal: FightGoal.slay),
          ),
        )) {
          story++;
        }
      }
      expect(
        story,
        greaterThan(0),
        reason: 'no story fight rolled an anomaly over the seeds',
      );
      // A forced anomaly is still met in the Tower (the Tower's own, later).
      seed = 1;
      expect(
        await anomalyIn(
          () => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: EncounterModifiers(
              tower: true,
              forcedGoal: FightGoal.slay,
              forcedAnomaly: FieldAnomalyPlan(
                anomaly: fieldAnomalies.first,
                side: AnomalySide.both,
                onset: 1,
                rounds: 3,
              ),
            ),
          ),
        ),
        isTrue,
      );
    },
  );
}
