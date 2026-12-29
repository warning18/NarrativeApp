// The Tower's practice fight (lib/tutorial/practice_fight.dart): its fixed
// rolls, its steps and their words, the fight it plays, and the offer
// ("A practice fight first?" on a calling's first climb, "Play the tutorial
// again?" after it). Each calling's walk-through: practice_fight_*_test.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/tutorial_provider.dart';
import 'package:narrative_data_app/tutorial/guide_tour.dart'
    show guidePortraitAsset;
import 'package:narrative_data_app/tutorial/practice_fight.dart';

import 'skill_fight_harness.dart' show settle;
import 'support/pump.dart';
import 'support/tower_data.dart';

const _callings = ['mage', 'warrior', 'rogue', 'cleric', 'ranger'];

void main() {
  test('every calling has fixed rolls on its own starting die', () {
    final data = towerDataFromAssets();
    for (final calling in _callings) {
      final faces = practiceFacesByCalling[calling]!;
      expect(faces.length, greaterThanOrEqualTo(9), reason: calling);
      for (final race in ['human', 'elf', 'dwarf']) {
        final run = towerStart(
            seed: 1, raceId: race, professionId: calling, data: data);
        final die = towerHeroOf(run, data).diceFaces;
        for (final f in faces) {
          // Slot 5 is the people's own face: never fixed.
          expect(f, inInclusiveRange(0, 4), reason: '$calling $race');
          expect(f, lessThan(die.length), reason: '$calling $race');
        }
      }
    }
  });

  test('every bubble has its words, in English and French', () {
    final keys = {
      for (final c in _callings) ...practiceTextKeys(c),
      'practice_coach_name',
      'practice_dummy_name',
      'practice_next',
      'practice_end',
      'practice_play',
      'practice_skip',
      'practice_offer_title',
      'practice_offer_body',
      'practice_again_title',
      'practice_again_body',
      'practice_mute',
    };
    for (final key in keys) {
      for (final lang in AppLanguage.values) {
        expect(trFor(lang, key), isNot(key), reason: '$key in $lang');
      }
    }
  });

  test('each calling is taught its own meter, payoff and starters', () {
    for (final calling in _callings) {
      final keys = practiceTextKeys(calling).toList();
      expect(keys.first, 'practice_intro');
      expect(keys.last, 'practice_close');
      expect(keys, contains('practice_${calling}_meter'));
      expect(keys, contains('practice_${calling}_starters'));
      final steps = practiceStepsFor(calling);
      expect(steps.map((s) => s.until),
          containsAll([PracticeUntil.rolled, PracticeUntil.rerolled]));
    }
    expect(practiceStepsFor('mage').map((s) => s.until),
        contains(PracticeUntil.spellCast));
    for (final c in ['warrior', 'rogue', 'ranger']) {
      expect(practiceStepsFor(c).map((s) => s.until),
          contains(PracticeUntil.meterFull));
    }
  });

  test(
      'the fight: the Tower on floor 1, nothing kept, a dummy that cannot '
      'win', () {
    final m = practiceModifiers(const [0, 1]);
    expect(m.tower, isTrue);
    expect(m.towerCarver, isTrue, reason: "today's reworked callings");
    expect(m.towerFloor, 1, reason: 'the starters as floor 1 opens them');
    expect(m.isTest, isTrue, reason: 'no permadeath, no reward kept');
    expect(m.tutorial, isTrue, reason: 'never Elite, no affix');
    expect(m.practice, isTrue);
    expect(m.practiceFaces, [0, 1]);
    expect(EncounterModifiers.none.practice, isFalse);
    final dummy = practiceDummyRecord('Dummy');
    expect(dummy['damage'], 1);
    expect(dummy['skillMoves'], isEmpty);
    expect(dummy['xpReward'], 0);
    expect(dummy['goldReward'], 0);
  });

  testWidgets('a skip saved is kept when the offer is the first to read it',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'tutorial_seen_topics': ['tip:$practiceMuteTip'],
    });
    practiceOfferOverride = true;
    addTearDown(() => practiceOfferOverride = null);
    var done = 0;
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Consumer(
                    builder: (context, ref, _) => TextButton(
                          onPressed: () async {
                            await offerTowerPractice(context, ref,
                                raceId: 'human', calling: 'rogue');
                            done++;
                          },
                          child: const Text('host'),
                        ))))));
    await tester.tap(find.text('host'));
    await settle(tester);
    expect(find.byKey(const Key('practice_offer')), findsNothing);
    expect(done, 1);
  });

  testWidgets(
      '"Don\'t ask again" ticked, then the practice taken: it plays, and is '
      'never asked again', (tester) async {
    SharedPreferences.setMockInitialValues({
      'tower_practice_played': ['rogue'],
    });
    practiceOfferOverride = true;
    addTearDown(() => practiceOfferOverride = null);
    usePhone(tester, const Size(600, 1200));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await settle(tester);
    var calling = 'rogue';
    var done = 0;
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(
            builder: (_) => Scaffold(
                  body: Consumer(
                      builder: (context, ref, _) => Center(
                            child: TextButton(
                              key: const Key('host'),
                              onPressed: () async {
                                await offerTowerPractice(context, ref,
                                    raceId: 'human', calling: calling);
                                done++;
                              },
                              child: const Text('host'),
                            ),
                          )),
                )));
    await settle(tester);
    await tester.tap(find.byKey(const Key('host')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('practice_mute')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('practice_offer_yes')));
    await settle(tester);
    // The Tower's data loads first.
    for (var i = 0; i < 40 && practiceSignals == null; i++) {
      await settle(tester);
    }
    expect(practiceSignals, isNotNull, reason: 'the practice plays');
    expect(done, 0);
    // The dummy falls: the coach's last word, and the way out.
    practiceSignals!.fightWon();
    await settle(tester);
    await tester.tap(find.text(trFor(AppLanguage.en, 'practice_end')).last,
        warnIfMissed: false);
    await settle(tester);
    expect(practiceSignals, isNull);
    expect(done, 1, reason: 'on to the climb');
    // Not asked again, for this calling or another; Vica's tips stay.
    for (final (i, c) in ['rogue', 'mage'].indexed) {
      calling = c;
      await tester.tap(find.byKey(const Key('host')));
      await settle(tester);
      expect(find.byKey(const Key('practice_offer')), findsNothing, reason: c);
      expect(done, 2 + i);
    }
    expect(
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
            .read(towerLessonsProvider),
        isTrue);
  });

  testWidgets(
      'the first climb asks "first?"; a skip is for good, for every '
      'calling', (tester) async {
    SharedPreferences.setMockInitialValues({});
    practiceOfferOverride = true;
    addTearDown(() => practiceOfferOverride = null);
    usePhone(tester, const Size(600, 1200));
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await settle(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    var done = 0;
    var calling = 'rogue';

    nav.push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
              body: Consumer(
                  builder: (context, ref, _) => Center(
                        child: TextButton(
                          key: const Key('host'),
                          onPressed: () async {
                            await offerTowerPractice(context, ref,
                                raceId: 'human', calling: calling);
                            done++;
                          },
                          child: const Text('host'),
                        ),
                      )),
            )));
    await settle(tester);
    await tester.tap(find.byKey(const Key('host')));
    await settle(tester);
    expect(find.text('Practice with Vica first?'), findsOneWidget);
    expect(find.byKey(const Key('practice_mute')), findsNothing,
        reason: 'the first offer is always made');
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(done, 1, reason: 'Skip goes on to the climb');
    expect(find.text('Enter Battle'), findsNothing);
    // The same calling, then another: not asked again, not taught.
    for (final (i, c) in ['rogue', 'mage'].indexed) {
      calling = c;
      await tester.tap(find.byKey(const Key('host')));
      await settle(tester);
      expect(find.byKey(const Key('practice_offer')), findsNothing, reason: c);
      expect(done, 2 + i);
    }
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    expect(container.read(towerLessonsProvider), isFalse);
    // A practice once played to its end: "again?" is asked, and skipping
    // that one stops the offers but not Vica's tips.
    await container.read(tutorialProvider.notifier).reset();
    await container
        .read(tutorialProvider.notifier)
        .markTipSeen(practiceDoneTip);
    calling = 'rogue';
    await tester.tap(find.byKey(const Key('host')));
    await settle(tester);
    expect(find.text('Practice with Vica again?'), findsOneWidget);
    expect(find.byKey(const Key('practice_mute')), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(done, 4);
    await tester.tap(find.byKey(const Key('host')));
    await settle(tester);
    expect(find.byKey(const Key('practice_offer')), findsNothing);
    expect(container.read(towerLessonsProvider), isTrue);
    expect(await practiceOfferedCallings(), {'rogue'});
  });

  test('the guide speaks the practice: her name and her portrait', () {
    for (final calling in _callings) {
      for (final step in practiceStepsFor(calling)) {
        expect(step.speaker, PracticeSpeaker.guide, reason: step.textKey);
      }
    }
    for (final alignment in ['Good', 'Evil', 'Neutral']) {
      expect(File(guidePortraitAsset(alignment)).existsSync(), isTrue,
          reason: alignment);
    }
  });
}
