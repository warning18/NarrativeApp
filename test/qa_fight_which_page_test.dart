// QA guard (the new fight page's release, December 2026): with no switch
// touched, a fight of the Tower and of the Green Descent opens the new page; a
// story fight keeps today's. The practice fight opens the new page too (the
// user's yes, 2.10.512).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import 'carver_harness.dart';
import 'skill_fight_harness.dart' show pumpUntil, settle;
import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart' show data152;

/// The hero seen from behind: the new page's own.
bool get _newPage => keyed((k) => k == 'simple_hero').evaluate().isNotEmpty;

/// The first plain fight of a climb, or of a descent.
TowerRun _run({required bool descent}) {
  for (var seed = 1; seed < 200; seed++) {
    var run = descent
        ? descentStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            data: data152,
          )
        : towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            data: data152,
            events: 0,
          );
    if (descentNeedsRoute(run)) {
      run = descentStep(run, towerBotWayOf(run, data152).id);
    }
    if (descentStopPending(run)) continue;
    final floor = towerFloorOf(run, data152);
    if (floor.kind == TowerFloorKind.fight && !floor.ambush) {
      return run.copyWith(health: towerHeroOf(run, data152).maxHealth);
    }
  }
  throw StateError('no plain first fight');
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final descent in [false, true]) {
    testWidgets(
      '${descent ? 'the Green Descent' : 'the Tower'}: the new page',
      (tester) async {
        await openStillRun(
          tester,
          'which',
          _run(descent: descent),
          AppLanguage.en,
          '',
        );
        expect(find.byType(FightScreen), findsOneWidget);
        expect(_newPage, isTrue);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      },
    );
  }

  testWidgets('a story fight: today\'s page', (tester) async {
    await enterCarverFight(
      tester,
      modifiers: const EncounterModifiers(forcedGoal: FightGoal.slay),
    );
    expect(find.byType(FightScreen), findsOneWidget);
    expect(find.text('Roll Dice'), findsOneWidget);
    expect(_newPage, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the practice fight: the new page', (tester) async {
    SharedPreferences.setMockInitialValues({'combat_dice_speed': 'quad'});
    practiceOfferOverride = true;
    addTearDown(() => practiceOfferOverride = null);
    usePhone(tester, const Size(600, 1600));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await settle(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => Consumer(
              builder: (context, ref, _) => TextButton(
                key: const Key('host'),
                onPressed: () => offerTowerPractice(
                  context,
                  ref,
                  raceId: 'human',
                  calling: 'warrior',
                ),
                child: const Text('host'),
              ),
            ),
          ),
        );
    await settle(tester);
    await tester.tap(find.byKey(const Key('host')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('practice_offer_yes')));
    await settle(tester);
    bool bubble() =>
        keyed((k) => k.startsWith('practice_step_')).evaluate().isNotEmpty;
    await pumpUntil(tester, bubble);
    expect(bubble(), isTrue, reason: 'the practice fight is on');
    expect(find.byType(FightScreen), findsOneWidget);
    expect(_newPage, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
