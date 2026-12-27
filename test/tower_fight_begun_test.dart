// A Tower fight begun and never finished (the app closed mid-fight): since
// v2.10.436 (#1742) it starts again as it began (towerResumeFight, the same
// health and dice); with towerResumeFightOn off it counts as lost, as before: the run saves a marker at the fight's first round
// (TowerRun.fightBegun), towerAfterFight clears it, and a run loaded with it
// set ends on that floor as a defeat, its end screen shown once with a line
// saying why. English at 412 px, French at 360 px; pictures with
// UX_SHOTS=<folder> (docs/simulation/tower-fight-begun/).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/fight_recap.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentStart;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  );
  // Floor 4, hurt, a store open on the landing: what a defeat clears.
  final climbing = start.copyWith(floor: 4, health: 9, store: 4);

  Future<TowerController> opened() async {
    final controller = TowerController();
    for (var i = 0; i < 50 && controller.state.value == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return controller;
  }

  test('the marker survives JSON; an old save reads as not begun', () {
    final begun = towerBeginFight(climbing);
    expect(begun.fightBegun, isTrue);
    expect(begun.toJson()['fighting'], isTrue);
    expect(
      TowerRun.fromJson(jsonDecode(jsonEncode(begun.toJson()))).fightBegun,
      isTrue,
    );
    // A save without the field (every save before it) is not begun, and a
    // run not begun writes nothing new.
    expect(climbing.toJson().containsKey('fighting'), isFalse);
    expect(TowerRun.fromJson(climbing.toJson()).fightBegun, isFalse);
    // Only a climbing run begins a fight.
    final choosing = climbing.copyWith(status: TowerStatus.choosing);
    expect(identical(towerBeginFight(choosing), choosing), isTrue);
  });

  test('a fight finished normally clears the marker', () {
    final begun = towerBeginFight(climbing);
    final won = towerAfterFight(begun, data, won: true, healthLeft: 5);
    expect(won.fightBegun, isFalse);
    expect(won.toJson().containsKey('fighting'), isFalse);
    expect(
      towerAfterFight(begun, data, won: false, healthLeft: 0).fightBegun,
      isFalse,
    );
    // The same win as one never marked.
    expect(
      won.toJson(),
      towerAfterFight(climbing, data, won: true, healthLeft: 5).toJson(),
    );
  });

  test('a fight left is the same state as a normal defeat', () {
    final defeat = towerAfterFight(climbing, data, won: false, healthLeft: 3);
    final left = towerFightLost(towerBeginFight(climbing));
    expect(left.toJson(), defeat.toJson());
    expect(left.status, TowerStatus.dead);
    expect(left.health, 0);
    expect(left.store, isNull);
    expect(left.floor, 4);
  });

  test('the controller resumes a begun run before the same fight', () async {
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(climbing.toJson()),
    });
    final first = await opened();
    await first.beginFight();
    final prefs = await SharedPreferences.getInstance();
    expect(
      (jsonDecode(prefs.getString(towerRunPrefsKey)!) as Map)['fighting'],
      isTrue,
    );

    // The app closed mid-fight: the next launch sets it back before it.
    final relaunch = await opened();
    final state = relaunch.state.value!;
    expect(state.fightLeft, isNull);
    expect(state.fightResumed, isTrue);
    final resumed = state.run!;
    expect(resumed.fightBegun, isFalse);
    expect(resumed.fightOpen, isTrue);
    // As the fight began: the same floor, health, potions, coins and status.
    expect(resumed.fightRestarts, 1);
    expect(
      resumed.copyWith(fightOpen: false, fightRestarts: 0).toJson(),
      climbing.toJson(),
    );
    // The same dice: the seed is the run's and the floor's.
    expect(towerFightSeedOf(resumed), towerFightSeedOf(climbing));
    // Saved so, and the line shown once.
    expect(
      (jsonDecode(prefs.getString(towerRunPrefsKey)!) as Map)['fighting'],
      isNull,
    );
    relaunch.fightResumedSeen();
    expect(relaunch.state.value!.fightResumed, isFalse);
    expect(relaunch.state.value!.run!.toJson(), resumed.toJson());
    first.dispose();
    relaunch.dispose();
  });

  test(
    'two restarts at most: the second warns, a third close is a loss',
    () async {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(climbing.toJson()),
      });
      final prefs = await SharedPreferences.getInstance();
      final opens = <TowerController>[];
      Future<TowerState> closeMidFightAndRelaunch() async {
        final c = await opened();
        opens.add(c);
        await c.beginFight();
        final next = await opened();
        opens.add(next);
        return next.state.value!;
      }

      final once = await closeMidFightAndRelaunch();
      expect(once.fightResumed, isTrue);
      expect(once.run!.fightRestarts, 1);
      expect(towerFightLastRestart(once.run!), isFalse);
      final twice = await closeMidFightAndRelaunch();
      expect(twice.fightResumed, isTrue);
      expect(twice.run!.fightRestarts, towerFightRestartsMax);
      // The second restart is the last: the floor screen warns
      // ('tower_fight_resumed_last').
      expect(towerFightLastRestart(twice.run!), isTrue);
      // A third close counts as the fight lost, as before v2.10.436.
      final third = await closeMidFightAndRelaunch();
      expect(third.fightResumed, isFalse);
      expect(third.fightLeft, isNotNull);
      expect(third.run, isNull);
      expect(prefs.getString(towerRunPrefsKey), isNull);
      for (final c in opens) {
        c.dispose();
      }
    },
  );

  test(
    'a Green Descent: the same two restarts, a third close a loss',
    () async {
      // The Descent shares the Tower's controller and save (v2.10.436).
      final descent = descentStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      ).copyWith(health: 9);
      expect(descent.isDescent, isTrue);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(descent.toJson()),
      });
      final opens = <TowerController>[];
      Future<TowerState> closeMidFightAndRelaunch() async {
        final c = await opened();
        opens.add(c);
        await c.beginFight();
        final next = await opened();
        opens.add(next);
        return next.state.value!;
      }

      final once = await closeMidFightAndRelaunch();
      expect(once.fightResumed, isTrue);
      expect(once.run!.isDescent, isTrue);
      expect(once.run!.health, 9);
      final twice = await closeMidFightAndRelaunch();
      expect(twice.fightResumed, isTrue);
      expect(towerFightLastRestart(twice.run!), isTrue);
      final third = await closeMidFightAndRelaunch();
      expect(third.fightResumed, isFalse);
      expect(third.fightLeft, isNotNull);
      expect(third.run, isNull);
      for (final c in opens) {
        c.dispose();
      }
    },
  );

  test('a fight that ends clears its restarts; the next fight has two', () {
    final restarted = towerResumeFight(towerBeginFight(climbing));
    expect(restarted.fightRestarts, 1);
    expect(restarted.toJson()['fightRestarts'], 1);
    expect(
      TowerRun.fromJson(jsonDecode(jsonEncode(restarted.toJson())))
          .fightRestarts,
      1,
    );
    final won = towerAfterFight(
      towerBeginFight(restarted),
      data,
      won: true,
      healthLeft: 5,
    );
    expect(won.fightRestarts, 0);
    expect(won.toJson().containsKey('fightRestarts'), isFalse);
    // An old save (no field) reads as none.
    expect(TowerRun.fromJson(climbing.toJson()).fightRestarts, 0);
  });

  test(
    'the controller saves the marker and a begun run loads as lost',
    () async {
      // The switch off: the rule before v2.10.436.
      towerResumeFightOverride = false;
      addTearDown(() => towerResumeFightOverride = null);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(climbing.toJson()),
      });
      final first = await opened();
      expect(first.state.value!.run!.fightBegun, isFalse);
      await first.beginFight();
      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(prefs.getString(towerRunPrefsKey)!) as Map;
      expect(saved['fighting'], isTrue);

      // The app closed mid-fight: the next launch finds the marker.
      final relaunch = await opened();
      final state = relaunch.state.value!;
      expect(state.run, isNull);
      final defeat = towerAfterFight(climbing, data, won: false, healthLeft: 0);
      expect(state.fightLeft!.toJson(), defeat.toJson());
      expect(state.leftMidway, isTrue);
      // Its marks banked as a defeat's, the run's key cleared.
      expect(
        state.progress.toJson(),
        const TowerProgress().afterRun(defeat).toJson(),
      );
      expect(prefs.getString(towerRunPrefsKey), isNull);
      relaunch.fightLeftSeen();
      expect(relaunch.state.value!.fightLeft, isNull);
      expect(relaunch.state.value!.progress.toJson(), state.progress.toJson());

      // A run not begun loads as it was.
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(climbing.toJson()),
      });
      final plain = await opened();
      expect(plain.state.value!.run!.toJson(), climbing.toJson());
      expect(plain.state.value!.fightLeft, isNull);
      first.dispose();
      relaunch.dispose();
      plain.dispose();
    },
  );

  test(
    'a fight over, its result saved, then the app closed: the win kept',
    () async {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(climbing.toJson()),
      });
      final first = await opened();
      await first.beginFight();
      // The fight is won; its result is saved as the victory screen opens
      // (FightScreen.onFinished), and the app closes before it pops.
      final won = towerAfterFight(climbing, data, won: true, healthLeft: 7);
      await first.fightOver(won);
      final relaunch = await opened();
      final state = relaunch.state.value!;
      expect(state.fightLeft, isNull);
      expect(state.run!.toJson(), won.toJson());
      expect(state.run!.status, TowerStatus.choosing);
      expect(state.run!.fightBegun, isFalse);
      expect(state.run!.floor, 4);
      first.dispose();
      relaunch.dispose();
    },
  );

  test(
    'a defeat saved as the fight ended keeps its killer on relaunch',
    () async {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(climbing.toJson()),
      });
      final first = await opened();
      await first.beginFight();
      final recorder = FightRecapRecorder()
        ..foesRolled(elite: false, affixes: const [[]])
        ..round(1)
        ..hit(foe: 0, skill: '', damage: 9, round: 1);
      final defeat = towerAfterFight(
        climbing,
        data,
        won: false,
        healthLeft: 0,
        recap: recorder.build(),
      );
      expect(defeat.killer, isNotNull);
      await first.fightOver(defeat);
      final relaunch = await opened();
      final state = relaunch.state.value!;
      expect(state.run, isNull);
      expect(state.fightLeft!.toJson(), defeat.toJson());
      expect(state.fightLeft!.killer, isNotNull);
      // Ended by its fight, not left mid-way: no "fight left" line.
      expect(state.leftMidway, isFalse);
      // Its marks banked once, the run's key cleared.
      expect(
        state.progress.toJson(),
        const TowerProgress().afterRun(defeat).toJson(),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(towerRunPrefsKey), isNull);
      first.dispose();
      relaunch.dispose();
    },
  );

  testWidgets('relaunched after a fight left: the end screen, as a loss', (
    tester,
  ) async {
    // The switch off: the rule before v2.10.436.
    towerResumeFightOverride = false;
    addTearDown(() => towerResumeFightOverride = null);
    await tester.runAsync(loadAppFonts);
    mockTts();
    final shots = Platform.environment['UX_SHOTS'];
    for (final (lang, width) in [
      (AppLanguage.en, 412.0),
      (AppLanguage.fr, 360.0),
    ]) {
      SharedPreferences.setMockInitialValues({
        'app_language': lang.name,
        towerRunPrefsKey: jsonEncode(towerBeginFight(climbing).toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, Size(width, 900));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      final key = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              key: UniqueKey(),
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              home: const TowerStartScreen(),
            ),
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      final error = tester.takeException();
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/tower-fight-left-${lang.name}-${width.toInt()}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      expect(error, isNull, reason: lang.name);
      expect(find.byType(TowerEndScreen), findsOneWidget, reason: lang.name);
      expect(find.byType(TowerStartScreen), findsNothing, reason: lang.name);
      expect(find.text(trFor(lang, 'tower_fight_left')), findsOneWidget);
      expect(
        find.text(trFor(lang, 'tower_death').replaceAll('{n}', '4')),
        findsOneWidget,
      );
      expect(container.read(towerProvider).value!.fightLeft, isNull);
      expect(container.read(towerProvider).value!.run, isNull);
    }
  });

  testWidgets(
    'relaunched after a kill on the victory screen: no "fight left" end, '
    'the climb goes on',
    (tester) async {
      mockTts();
      // B1: the win was saved as the fight ended (fightOver), then the app
      // closed during the victory screen's auto-leave.
      final won = towerAfterFight(
        towerBeginFight(climbing),
        data,
        won: true,
        healthLeft: 7,
      );
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(won.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 900));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: TowerStartScreen()),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.byType(TowerEndScreen), findsNothing);
      expect(find.byKey(const Key('tower_end_fight_left')), findsNothing);
      expect(find.byType(TowerStartScreen), findsOneWidget);
      expect(find.byKey(const Key('tower_continue')), findsOneWidget);
      final state = container.read(towerProvider).value!;
      expect(state.fightLeft, isNull);
      expect(state.run!.toJson(), won.toJson());
    },
  );
}
