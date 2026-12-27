// The December review's tick list (#1842), the lines where the screen said
// the wrong thing: the end screen of a climb won with the app closed on it,
// the omen's side, a potion pressed at full health.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle, shows;
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  group('the app closed on the victory screen', () {
    final data = towerDataFromAssets();
    final won = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 30, status: TowerStatus.won);

    Future<TowerEndScreen> reopened(
      WidgetTester tester,
      TowerProgress record,
    ) async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(won.toJson()),
        towerMarksPrefsKey: jsonEncode(record.toJson()),
      });
      usePhone(tester, const Size(412, 915));
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [towerDataProvider.overrideWith((ref) async => data)],
          child: const MaterialApp(home: TowerStartScreen()),
        ),
      );
      await settleRounds(tester, rounds: 20, realMs: 40);
      return tester.widget<TowerEndScreen>(find.byType(TowerEndScreen));
    }

    testWidgets('a first win still shows its bonus', (tester) async {
      final end = await reopened(tester, const TowerProgress());
      expect(end.firstWinBonus, towerFirstWinMarks);
      expect(end.heatBefore, -1);
    });

    testWidgets('a win below the best Heat opens nothing', (tester) async {
      final end = await reopened(
        tester,
        const TowerProgress(wins: 4, heatWon: 3),
      );
      expect(end.firstWinBonus, 0);
      expect(end.heatBefore, 3);
    });
  });

  testWidgets('the omen names no side to a hero who cannot read it', (
    tester,
  ) async {
    for (final perception in [1, 12]) {
      final fight = await enterDecFight(
        tester,
        professionId: 'warrior',
        faces: [guardFace],
        foes: [sturdyFoe()],
        session: {'perception': perception},
        modifiers: EncounterModifiers(
          tower: true,
          calmOpening: true,
          forcedAnomaly: FieldAnomalyPlan(
            anomaly: fieldAnomalyById('sinking_ground')!,
            side: AnomalySide.party,
            onset: 2,
            rounds: 3,
          ),
        ),
      );
      final chip = find.byKey(const Key('fight_anomaly_chip'));
      String tip() => tester.widget<FightStatusTile>(chip).body;
      final reads = perception > 5;
      expect(tip().contains('Your side'), reads, reason: '$perception');
      expect(tip().contains('You cannot tell whom it will favour.'), !reads);
      // Broken, it shows its side to everyone.
      await fight.roll();
      await fight.confirm();
      expect(tip(), contains('Your side'));
      await fight.end();
    }
  });

  testWidgets('a potion at full health stays in the bag, and says so', (
    tester,
  ) async {
    for (final (tower, health) in [(true, 400), (true, 300), (false, 400)]) {
      final fight = await enterDecFight(
        tester,
        professionId: 'warrior',
        faces: [guardFace],
        foes: [sturdyFoe()],
        session: {'potionCount': 2, 'currentHealth': health},
        modifiers: EncounterModifiers(tower: tower, calmOpening: true),
      );
      await tester.tap(find.byIcon(Icons.local_drink).first);
      await tester.pump(const Duration(milliseconds: 100));
      final kept = tower && health == 400;
      expect(
        fight.container.read(playerSessionProvider).potionCount,
        kept ? 2 : 1,
        reason: 'tower $tower, $health',
      );
      expect(
        find.text('You are at full health: the potion stays in the bag.'),
        kept ? findsOneWidget : findsNothing,
      );
      await settle(tester);
      await fight.end();
    }
  });

  testWidgets('the last reroll waits for Confirm, as its line says', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'warrior',
      faces: [guardFace],
      foes: [sturdyFoe()],
    );
    await fight.roll();
    bool lit(String label) => tester
        .widgetList<ButtonStyleButton>(
          find.ancestor(
            of: find.textContaining(label),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        )
        .any((b) => b.enabled);
    // Every reroll of the round, each once the die has landed.
    for (final left in [2, 1]) {
      await pumpUntil(tester, () => lit('Reroll ($left)'));
      await tester.tap(find.text('Reroll ($left)'));
      await settle(tester);
    }
    await pumpUntil(tester, () => lit('Confirm'));
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(fight.round, 1, reason: 'nothing played by itself');
    expect(shows('Last roll: these faces resolve when you confirm.'), isTrue);
    expect(lit('Confirm'), isTrue);
    await fight.confirm();
    expect(fight.round, 2);
    await fight.end();
  });
}
