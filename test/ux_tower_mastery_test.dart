// Calling mastery on screen (v2.10.157): the end screen's card (the points
// earned, a rank-up seal, the title, the epithet and what the rank opens, the
// last two only with the switch on) and the hero choice's rank strip, its
// sidegrade die row (locked, or open) and the weapon accent of rank 4.
// Pictures with UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  Future<void> shot(WidgetTester tester, GlobalKey b, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final r = b.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await r.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  tearDown(() => towerMasteryOverride = null);

  // A lost climb of the human mage, floor 12: 11 floors, a Warden, a boss.
  TowerRun ended({bool on = false}) =>
      towerStart(seed: 3, raceId: 'human', professionId: 'mage', data: data)
          .copyWith(floor: 12, status: TowerStatus.dead, mastery: on);

  Future<GlobalKey> openEnd(
      WidgetTester tester, TowerRun run, int pointsAfter) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(360, 1000));
    final progress = const TowerProgress()
        .copyWith(marks: 31, bestFloor: 12, mastery: {'mage': pointsAfter});
    final b = GlobalKey();
    await tester.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: b,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                home: TowerEndScreen(run: run, progress: progress)))));
    await settleRounds(tester, rounds: 14, realMs: 20);
    // The numbers are folded under Details (the end screen is one screen).
    await tester.tap(find.byKey(const Key('tower_end_details')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    return b;
  }

  testWidgets('the end screen: points, a rank-up seal, the title',
      (tester) async {
    final run = ended();
    final earned = towerMasteryPointsOf(run);
    expect(earned, 18);
    // 60 before, 78 after: rank 1 to rank 2.
    final b = await openEnd(tester, run, 60 + earned);
    expect(find.byKey(const Key('tower_mastery_card')), findsOneWidget);
    expect(find.text('+18 mastery points'), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_earned')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_seal')), findsOneWidget);
    expect(find.textContaining('Voice of Ash'), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_bar')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_title')), findsOneWidget);
    // The switch is off: no epithet, no die line.
    expect(find.byKey(const Key('tower_mastery_epithet')), findsNothing);
    expect(find.byKey(const Key('tower_mastery_opens_die')), findsNothing);
    await shot(tester, b, 'mastery_end_off_360');
  });

  testWidgets('the end screen with the switch on: epithet and the die line',
      (tester) async {
    final run = ended(on: true);
    // Rank 2 reached on this climb: the die opens.
    await openEnd(tester, run, 75 + 3);
    expect(find.byKey(const Key('tower_mastery_opens_die')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_epithet')), findsNothing);
  });

  testWidgets('the end screen with the switch on: rank 3 gives the epithet',
      (tester) async {
    final b = await openEnd(tester, ended(on: true), 140 + 18);
    expect(find.byKey(const Key('tower_mastery_epithet')), findsOneWidget);
    expect(find.text('Who kept a flame'), findsOneWidget);
    await shot(tester, b, 'mastery_end_rank3_360');
  });

  testWidgets('rank 4 reached: the new look is told', (tester) async {
    await openEnd(tester, ended(on: true), 287 + 18);
    expect(find.byKey(const Key('tower_mastery_opens_look')), findsOneWidget);
    expect(
        find.text('A new look is yours: weapon and banner.'), findsOneWidget);
  });

  Future<GlobalKey> openChoice(WidgetTester tester, int points,
      {bool? masteryOn}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    // Calling mastery is a rule of the game since v2.10.197; [masteryOn]
    // false plays it off (towerMasteryOverride).
    if (masteryOn != null) {
      towerMasteryOverride = masteryOn;
      addTearDown(() => towerMasteryOverride = null);
    }
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(360, 1000));
    final b = GlobalKey();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
            key: b,
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                home: TowerNight(
                    child:
                        RaceProfessionScreen(onChosen: (_, __) async {}))))));
    await settleRounds(tester, rounds: 12, realMs: 20);
    // The record: the mage's points.
    container.read(towerProvider.notifier).state = AsyncData(TowerState(
        progress: const TowerProgress().copyWith(mastery: {'mage': points})));
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    // The callings: cleric, mage ...
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('choice_card_mage')), findsOneWidget);
    return b;
  }

  testWidgets('the hero choice: the strip, the die locked, no accent yet',
      (tester) async {
    towerMasteryOverride = true;
    final b = await openChoice(tester, 30);
    expect(find.byKey(const Key('tower_mastery_strip_mage')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_die_locked')), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_accent')), findsNothing);
    // The look's line is folded into its lock: a tap reads it (round 2).
    expect(find.byKey(const Key('rp_doll_accent_label')), findsNothing);
    expect(find.byKey(const Key('rp_doll_accent_sign')), findsOneWidget);
    await shot(tester, b, 'mastery_choice_locked_360');
  });

  testWidgets('the hero choice with nothing earned: no strip, no die row',
      (tester) async {
    // 548, the user's call: "No rank yet" and an empty bar said nothing; the
    // strip comes with the first point (30 above shows it).
    towerMasteryOverride = true;
    await openChoice(tester, 0);
    expect(find.byKey(const Key('tower_mastery_strip_mage')), findsNothing);
    expect(find.byKey(const Key('tower_mastery_die_mage')), findsNothing);
    expect(find.byKey(const Key('choice_card_mage')), findsOneWidget);
  });

  testWidgets('the first point brings the strip and the locked die back',
      (tester) async {
    towerMasteryOverride = true;
    await openChoice(tester, 1);
    expect(find.byKey(const Key('tower_mastery_strip_mage')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_die_mage')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_die_locked')), findsOneWidget);
  });

  testWidgets('the hero choice at rank 4: the die is open, the accent shows',
      (tester) async {
    towerMasteryOverride = true;
    final b = await openChoice(tester, 310);
    // An unlocked die always shows (only "nothing earned" hides the row).
    expect(find.byKey(const Key('tower_mastery_die_mage')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_die_locked')), findsNothing);
    expect(find.text('Inkwell Die'), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_accent')), findsOneWidget);
    await shot(tester, b, 'mastery_choice_rank4_360');
  });

  testWidgets('mastery off: the strip only, no die row', (tester) async {
    await openChoice(tester, 100, masteryOn: false);
    expect(find.byKey(const Key('tower_mastery_strip_mage')), findsOneWidget);
    expect(find.byKey(const Key('tower_mastery_die_mage')), findsNothing);
    expect(find.byKey(const Key('rp_doll_accent_sign')), findsNothing);
  });
}
