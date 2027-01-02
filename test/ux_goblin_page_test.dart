// UX (2.10.567): the goblin's weapon on the real fight page. A climb with no
// machine (rules 39 and older) draws nothing; with one, the bench stands
// beside the hero with its squares, Trigger and risk, and the old version
// badge is gone.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  // The line under the die says the parts the face gives with the machine's
  // kit: two, or three with a Bigger Magazine (the manager, 2 January 2027).
  for (final (kit, n) in [
    (const GoblinKit(), 2),
    (const GoblinKit(biggerMagazine: true), 3),
  ]) {
    testWidgets('the die says +$n parts with this kit', (tester) async {
      await tester.runAsync(loadAppFonts);
      await tester.runAsync(loadPhoneSerif);
      rootBundle.clear();
      InkSprites.reset();
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = false);
      final scene = await openStill(
          tester,
          Still('gobdie', (s) async {}, floor: 12, runRules: 40, session: {
            'raceId': 'dwarf',
            'diceSkillAssignments': {
              'qa_die': {'1': 'warrior_goblin_hammer_hit'}
            }
          }, faces: [
            skillFace('warrior_goblin_hammer_hit')
          ], foes: [
            ('street_bandit', foe('street_bandit', health: 400)),
            ('demon_imp', foe('demon_imp', health: 400))
          ]),
          AppLanguage.en,
          '/tmp',
          size: const Size(384, 832));
      await scene.roll();
      final api = peopleFightApi!;
      api.state.machine =
          GoblinMachine(calling: 'warrior', parts: 1, maxParts: 7, kit: kit);
      (api.changes as ValueNotifier<int>).value++;
      // A page redraw (an aim tap), as the real fight has its machine from
      // the opening.
      await tester.tap(find.byKey(const Key('enemy_slot_enemy_1')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(const Key('enemy_slot_enemy_0')));
      await tester.pump(const Duration(milliseconds: 200));
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)));
        await scene.tick(6);
      }
      expect(find.textContaining('+$n parts'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('the goblin bench stands beside the hero once it has a machine',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadPhoneSerif);
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
    final scene = await openStill(
        tester,
        Still('gobpage', (s) async {}, floor: 12, runRules: 39, session: {
          'raceId': 'dwarf',
          'diceSkillAssignments': {
            'qa_die': {'1': 'warrior_goblin_hammer'}
          }
        }, faces: [
          attack(),
          skillFace('warrior_goblin_hammer')
        ], foes: [
          ('street_bandit', foe('street_bandit', health: 400)),
          ('demon_imp', foe('demon_imp', health: 400))
        ]),
        AppLanguage.en,
        '/tmp',
        size: const Size(384, 832));
    await scene.roll();
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)));
        await scene.tick(6);
      }
    }

    await settle();
    final api = peopleFightApi!;
    // An older climb: the rule gives the hero no machine, nothing is drawn.
    expect(api.state.machine, isNull);
    expect(find.byKey(const Key('goblin_bench')), findsNothing);

    // Rules 40: the machine is there, four parts of seven, and the page
    // draws its bench (a page redraw: the tick and an aim tap).
    api.state.machine =
        GoblinMachine(calling: 'warrior', parts: 4, maxParts: 7);
    (api.changes as ValueNotifier<int>).value++;
    await tester.pump(const Duration(milliseconds: 100));
    await settle();
    expect(find.byKey(const Key('goblin_bench')), findsOneWidget);
    expect(
        find.text(
            'Trigger ${api.state.machine!.shotOf(backfired: false).headline.$2}'),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('goblin_pips')),
            matching: find.byType(Container)),
        findsNWidgets(7));
    expect(find.text('${api.state.machine!.riskNow}%'), findsOneWidget);

    // The parts grow: the squares follow.
    api.state.machine!.add(2);
    (api.changes as ValueNotifier<int>).value++;
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        find.text(
            'Trigger ${api.state.machine!.shotOf(backfired: false).headline.$2}'),
        findsOneWidget);

    // A tap on the machine opens its card.
    await tester.tap(find.byKey(const Key('goblin_machine')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Boom Hammer'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
