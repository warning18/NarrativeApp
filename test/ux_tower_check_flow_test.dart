// The skill check's d20 in its own pop-in, then straight on (v2.10.180,
// tower_check_roll.dart, the storyboard docs/ux-shots/round-skill-check): Face
// it saves the roll, the pop-in tumbles the die and holds the verdict, then
// goes on by itself with no tap: back to the floor (another step is next:
// never skipped), or, when the landing's next step is the fight, through the
// ambush alert into the fight. Reduce Motion: no flash or slam.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart'
    show towerPouchOverride;
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_check_roll.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final shots = Platform.environment['UX_SHOTS'];
  final shotKey = GlobalKey();
  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchOverride = false;
  });
  tearDown(() => towerPouchOverride = null);

  /// The setback of [seed]'s [floor] with its check waiting.
  TowerRun waiting(int seed, int floor) {
    final run = towerStart(
            seed: seed,
            raceId: 'human',
            professionId: 'warrior',
            events: towerEventsLive,
            rules: 4,
            data: data)
        .copyWith(floor: floor);
    final hp = run.copyWith(health: towerHeroOf(run, data).maxHealth);
    var next = towerAfterFight(hp, data, won: true, healthLeft: hp.health);
    for (var i = 0; i < 6 && next.status == TowerStatus.choosing; i++) {
      if (next.checkPending) break;
      next = next.pendingGear != null
          ? towerDiscard(next, data)
          : towerPick(next, data, next.offer.isEmpty ? null : 0);
    }
    expect(next.checkPending, isTrue);
    return next;
  }

  // Found by scanning the seeds: a failed check whose landing's next step is
  // the fight, and a passed one whose landing holds an event first.
  late TowerRun failFight, passEvent, passFight;
  setUp(() {
    failFight = waiting(1, 12);
    passEvent = waiting(2, 3);
    passFight = waiting(1, 6);
  });

  test('the landing after each check: its next step says if it is an ambush',
      () {
    final failed = towerResolveCheck(failFight, data);
    expect(failed.lastEvent!.passed, isFalse);
    expect(towerCheckAmbushOf(failed, data), isTrue);
    final calm = towerResolveCheck(passFight, data);
    expect(calm.lastEvent!.passed, isTrue);
    expect(towerCheckAmbushOf(calm, data), isTrue);
    final passed = towerResolveCheck(passEvent, data);
    expect(passed.lastEvent!.passed, isTrue);
    expect(towerCheckAmbushOf(passed, data), isFalse);
    // Any other step first (a store here): shown as ever, never skipped.
    final store = failed.copyWith(stallOffer: [
      TowerReward(TowerRewardKind.skill, id: data.skills.keys.first)
    ]);
    expect(towerCheckAmbushOf(store, data), isFalse);
  });

  Future<ProviderContainer> boot(WidgetTester tester, TowerRun run,
      {bool reduce = false, double width = 412, String lang = 'en'}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'app_language': lang,
      'tutorial_enabled': false,
    });
    usePhone(tester, Size(width, 860));
    await tester.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: shotKey,
            child: MediaQuery(
                data: MediaQueryData(
                    size: Size(width, 860), disableAnimations: reduce),
                child: const MaterialApp(
                    debugShowCheckedModeBanner: false,
                    home: TowerFloorScreen())))));
    await settleRounds(tester, rounds: 30, realMs: 40);
    await dismissPopins(tester);
    return ProviderScope.containerOf(
        tester.element(find.byType(TowerFloorScreen)));
  }

  Future<void> face(WidgetTester tester) async {
    expect(find.byKey(const Key('tower_event_face')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_event_face')));
    // The roll is saved in a real future, then the pop-in comes up.
    await settleRounds(tester, rounds: 3, realMs: 40, frameMs: 20);
  }

  Future<void> run(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a passed check goes back to the floor by itself, no tap',
      (tester) async {
    await boot(tester, passEvent);
    await face(tester);
    expect(find.byKey(const Key('tower_check_roll')), findsOneWidget);
    expect(find.byKey(const Key('tower_check_d20')), findsOneWidget);
    await run(tester, 500);
    await shot(tester, 'check-1-rolling');
    await run(tester, 2000);
    await shot(tester, 'check-2-verdict-pass');
    // The die lands, the verdict shows and holds, then the pop-in goes.
    await run(tester, 6000);
    expect(find.byKey(const Key('tower_check_roll')), findsNothing);
    expect(find.byType(FightScreen), findsNothing);
    expect(find.byKey(const Key('tower_check_ambush')), findsNothing);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
  });

  testWidgets('a failed check whose next step is the fight: the alert waits',
      (tester) async {
    await boot(tester, failFight);
    await face(tester);
    expect(find.byKey(const Key('tower_check_roll')), findsOneWidget);
    await run(tester, 6000);
    // The alert plays after the verdict and stays: no timer closes it.
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    expect(find.byKey(const Key('tower_check_ambush')), findsOneWidget);
    expect(find.byKey(const Key('tower_check_tap')), findsOneWidget);
    expect(find.byType(FightScreen), findsNothing);
    await shot(tester, 'check-5-ambush-waits');
    await run(tester, 8000);
    expect(find.byKey(const Key('tower_check_ambush')), findsOneWidget);
    expect(find.byType(FightScreen), findsNothing);
    // A tap goes on to the fight.
    await tester.tap(find.byKey(const Key('tower_check_roll')));
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    expect(find.byType(FightScreen), findsOneWidget);
    // The pop-in stays under the fight: the floor's old screen is never
    // shown between the two (the user, 10 December).
    expect(find.byKey(const Key('tower_check_roll'), skipOffstage: false),
        findsOneWidget);
  });

  testWidgets('a passed check that ends in the fight: a calm fade, no alert',
      (tester) async {
    await boot(tester, passFight);
    await face(tester);
    var alert = false;
    for (var t = 0; t < 6000; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      alert |=
          find.byKey(const Key('tower_check_ambush')).evaluate().isNotEmpty;
    }
    expect(alert, isFalse);
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    expect(find.byType(FightScreen), findsOneWidget);
  });

  testWidgets('the alert shows the word and the red edge before the fight',
      (tester) async {
    await boot(tester, failFight);
    await face(tester);
    // Until the die lands and the verdict has held: the alert is not up.
    expect(find.byKey(const Key('tower_check_ambush')), findsNothing);
    var seen = false;
    for (var t = 0; t < 6000 && !seen; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      seen = find.byKey(const Key('tower_check_ambush')).evaluate().isNotEmpty;
    }
    expect(seen, isTrue);
    await shot(tester, 'check-3-ambush-alert-start');
    await run(tester, 300);
    await shot(tester, 'check-4-ambush-alert');
    expect(find.byKey(const Key('tower_check_verdict')), findsOneWidget);
  });

  testWidgets('Reduce Motion: the die is set down at once, the alert is still',
      (tester) async {
    await boot(tester, failFight, reduce: true);
    await face(tester);
    // No tumble: the verdict is there at once.
    expect(find.byKey(const Key('tower_check_line')), findsOneWidget);
    var seen = false;
    for (var t = 0; t < 3000 && !seen; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      seen = find.byKey(const Key('tower_check_ambush')).evaluate().isNotEmpty;
    }
    expect(seen, isTrue);
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    // Still, and still waiting for a tap.
    expect(find.byKey(const Key('tower_check_ambush')), findsOneWidget);
    expect(find.byType(FightScreen), findsNothing);
    await tester.tap(find.byKey(const Key('tower_check_roll')));
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    expect(find.byType(FightScreen), findsOneWidget);
  });

  testWidgets('the waiting alert in French at 320', (tester) async {
    await boot(tester, failFight, width: 320, lang: 'fr');
    await face(tester);
    await run(tester, 6000);
    await settleRounds(tester, rounds: 10, realMs: 60, frameMs: 100);
    expect(find.text('Touchez pour continuer'), findsOneWidget);
    expect(find.byType(FightScreen), findsNothing);
    await shot(tester, 'check-6-ambush-waits-fr-320');
  });
}
