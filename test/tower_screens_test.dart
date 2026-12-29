// The Tower's screens without the climb (v1.847): the start screen locks what
// is not bought, a run starts and is left from the floor stand-in, the end
// screen banks its marks, and the marks screen buys in order.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_shop.dart'
    show TowerBuyButton;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart'
    show towerCallingsOpenOverride;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/widgets/race_profession_cards.dart'
    show ClanDisc;
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;
import 'support/pump.dart';
import 'support/tower_panel.dart';

Future<void> _settle(WidgetTester tester) =>
    settleRounds(tester, rounds: 12, realMs: 20);

Future<ProviderContainer> _open(WidgetTester tester, Widget screen,
    {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  usePhone(tester, const Size(400, 2800));
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: screen),
  ));
  await _settle(tester);
  return container;
}

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  testWidgets(
      'the main game\'s creation screen picks the hero: the unbought calling '
      'lies padlocked, no clan is told', (tester) async {
    towerDoorWithoutHero();
    // The padlock of a climb with the callings bought (every calling open
    // is a rule since v2.10.238; the suite plays the padlock as before).
    towerCallingsOpenOverride = false;
    addTearDown(() => towerCallingsOpenOverride = null);
    final container = await _open(tester, const TowerStartScreen());
    final story = container.read(playerSessionProvider);
    // The start screen opens the main game's Race & Profession screen.
    final climb = find.byKey(const Key('tower_climb'));
    await tester.ensureVisible(climb);
    await tester.tap(climb);
    await _settle(tester);
    expect(find.byType(RaceProfessionScreen), findsOneWidget);
    // Nothing of the story's clans: no count on the cards.
    expect(find.textContaining('clans'), findsNothing);
    final start = find.byKey(const Key('rp_start'));
    expect(start, findsNothing, reason: 'nothing chosen: Choose, not Climb');
    expect(find.byKey(const Key('rp_doll_choose')), findsOneWidget);

    // The doll shows one people at a time: dwarf, elf, human. Choosing the
    // human moves on to the callings.
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await _settle(tester);
    expect(find.byKey(const Key('choice_card_human')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await _settle(tester);
    // The cleric is bought with marks: padlocked, a tap does nothing.
    expect(find.byKey(const Key('choice_lock_cleric')), findsOneWidget);
    expect(find.text('Bought with marks: 15'), findsOneWidget);
    // The ranger, two arrows on, is the dearer one (the doll shows one
    // calling at a time).
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const Key('rp_doll_next')));
      await _settle(tester);
    }
    expect(find.text('Bought with marks: 25'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const Key('rp_doll_prev')));
      await _settle(tester);
    }
    await tester.tap(find.byKey(const Key('choice_card_cleric')));
    await tester.pump();
    expect(start, findsNothing);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('rp_doll_choose')))
            .onPressed,
        isNull);

    // One arrow back from the first calling is the last: the warrior.
    await tester.tap(find.byKey(const Key('rp_doll_prev')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await tester.pump();
    // Picked: the open card tells no clan that will court the hero.
    expect(find.byKey(const Key('open_choice_warrior')), findsOneWidget);
    // The step chips and the open card name the pick: no box says it twice.
    expect(find.byKey(const Key('rp_summary')), findsNothing);
    expect(tester.widgetList(find.byType(ClanDisc)), isEmpty);
    expect(tester.widget<FilledButton>(start).onPressed, isNotNull);

    await tester.tap(start);
    await _settle(tester);
    expect(find.byKey(const Key('tower_floor_label')), findsOneWidget);
    expect(find.text('Floor 1 of 30'), findsOneWidget);
    final saved = await TowerSave.open();
    expect(saved.loadRun()?.floor, 1);
    expect(saved.loadRun()?.professionId, 'warrior');
    // The story's own save is untouched by a Tower creation.
    final after = container.read(playerSessionProvider);
    expect(after.raceId, story.raceId);
    expect(after.professionId, story.professionId);
    expect(after.characterName, story.characterName);

    // Leaving ends the run and shows the end screen.
    await tester.tap(find.byKey(const Key('tower_leave')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('tower_leave_yes')));
    await _settle(tester);
    expect(find.byKey(const Key('tower_end_floor')), findsOneWidget);
    expect(saved.loadRun(), isNull);
  });

  testWidgets('the end screen reads the run and its marks', (tester) async {
    const run = TowerRun(
      seed: 1,
      raceId: 'human',
      professionId: 'warrior',
      floor: 7,
      health: 0,
      status: TowerStatus.dead,
    );
    await _open(
        tester,
        const TowerEndScreen(
            run: run,
            progress: TowerProgress(marks: 6, bestFloor: 7, runs: 1)));
    expect(find.text('Floor 7 of 30'), findsOneWidget);
    expect(find.textContaining('6'), findsWidgets);
    expect(find.byKey(const Key('tower_end_again')), findsOneWidget);
  });

  testWidgets('the marks screen buys in order, with the marks in hand',
      (tester) async {
    await _open(tester, const TowerMarksScreen(), prefs: {
      towerMarksPrefsKey: '{"marks":20}',
    });
    expect(find.byKey(const Key('tower_marks_balance')), findsOneWidget);
    // The Flame Die, the first unlock, costs 6 (towerFirstUnlockCost):
    // bought; the Tide Die needs it and costs 20.
    final tide = find.byKey(const Key('tower_buy_tide_die'));
    await tester.ensureVisible(tide);
    expect(tester.widget<TowerBuyButton>(tide).can, isFalse);
    final flame = find.byKey(const Key('tower_buy_flame_die'));
    await tester.ensureVisible(flame);
    await tester.tap(flame);
    await _settle(tester);
    expect(find.text('14'), findsWidgets);
    expect(find.byKey(const Key('tower_buy_flame_die')), findsNothing);
    final saved = await TowerSave.open();
    expect(saved.loadProgress().unlocked, contains('flame_die'));
    expect(saved.loadProgress().marks, 14);
  });

  testWidgets('a tap on an unlock says its price is the first one\'s only',
      (tester) async {
    const note =
        'The first unlock is cheaper. After it, every unlock costs full price.';
    await _open(tester, const TowerMarksScreen(), prefs: {
      towerMarksPrefsKey: '{"marks":20}',
    });
    // Nothing on the page itself, and nothing bought by a tap on the row.
    expect(find.text(note), findsNothing);
    final row = find.byKey(const Key('tower_unlock_flame_die'));
    await tester.ensureVisible(row);
    await tester.tapAt(tester.getTopLeft(row) + const Offset(60, 24));
    await _settle(tester);
    expect(find.text(note), findsOneWidget);
    expect((await TowerSave.open()).loadProgress().unlocked, isEmpty);
  });

  testWidgets('one unlock bought: a tap on another says nothing',
      (tester) async {
    await _open(tester, const TowerMarksScreen(), prefs: {
      towerMarksPrefsKey: '{"marks":20,"unlocked":["flame_die"]}',
    });
    final row = find.byKey(const Key('tower_unlock_tide_die'));
    await tester.ensureVisible(row);
    await tester.tapAt(tester.getTopLeft(row) + const Offset(60, 24));
    await _settle(tester);
    expect(find.byType(SnackBar), findsNothing);
  });
}
