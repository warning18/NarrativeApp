// The Green Descent's entry (UX-2): a card under the climb's on the Tower's
// door when the Descent is on (the setting "Try the Green Descent", or the
// game's own switch); the run's screen between two nodes (Maps' depth view,
// one card a way down) and on a node (the header says the depth, the heat is
// the Fever, the rail is the map's strip). Pictures with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart'
    show towerBotOpenPouch;
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/screens/tower/tower_descent_stop.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerSkillFaceOverride;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart'
    show towerDiscoveryOn;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final shots = Platform.environment['UX_SHOTS'];

  TowerRun take(TowerRun run) => run.atPouchStep
      ? towerBotOpenPouch(run, data)
      : towerBotGear(
          towerPick(
            run,
            data,
            run.offer.isEmpty ? null : 0,
            hero: towerHeroOf(run, data),
          ),
          data,
        );

  /// A descent walked down to the route step of [depth] (its table taken).
  TowerRun atDepth(int depth, {int heat = 0}) {
    var run = descentStart(
      seed: 11,
      raceId: 'human',
      professionId: 'warrior',
      rules: 2,
      heat: heat,
      data: data,
    );
    for (var guard = 0; guard < 400; guard++) {
      if (descentNeedsRoute(run) && run.floor == depth) return run;
      if (descentNeedsRoute(run)) {
        run = descentStep(run, descentWaysOf(run).first.id);
      } else if (run.status == TowerStatus.climbing) {
        run = towerAfterFight(run, data, won: true, healthLeft: run.health);
      } else if (run.status == TowerStatus.choosing) {
        run = take(run);
      }
    }
    fail('no route step at depth $depth');
  }

  Future<GlobalKey> boot(
    WidgetTester tester,
    Widget home,
    AppLanguage lang,
    double width,
    Map<String, Object> prefs,
  ) async {
    SharedPreferences.setMockInitialValues({
      'app_language': lang.name,
      'tutorial_enabled': false,
      ...prefs,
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
            home: home,
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 25, realMs: 20);
    return key;
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    if (shots == null) return;
    Directory(shots).createSync(recursive: true);
    await tester.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  setUp(() {
    // Not about the skill's face (its own step, ux_tower_skill_face tests).
    towerSkillFaceOverride = false;
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => descentOverride = null);

  testWidgets(
    'the door shows the Descent beside the climb only when it is on',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      // Live since v2.10.256, behind the discovery's first win: a fresh
      // record shows the climb alone.
      descentOverride = null;
      towerDiscoveryOn = true;
      try {
        await boot(tester, const TowerStartScreen(), AppLanguage.en, 412, {});
        expect(find.byKey(const Key('tower_climb')), findsOneWidget);
        expect(find.byKey(const Key('tower_descent_card')), findsNothing);
      } finally {
        towerDiscoveryOn = false;
      }

      descentOverride = true;
      for (final (lang, w) in [
        (AppLanguage.en, 412.0),
        (AppLanguage.fr, 360.0),
      ]) {
        final key = await boot(tester, const TowerStartScreen(), lang, w, {});
        expect(find.byKey(const Key('tower_descent_card')), findsOneWidget);
        expect(find.byKey(const Key('tower_descent')), findsOneWidget);
        expect(find.byKey(const Key('tower_climb')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: lang.name);
        await shot(tester, key, 'door-${lang.name}-${w.toInt()}');
      }
    },
  );

  testWidgets('a descent between two nodes shows its ways; going down saves', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    final run = atDepth(5);
    expect(descentNeedsRoute(run), isTrue);
    for (final (lang, w) in [
      (AppLanguage.en, 412.0),
      (AppLanguage.fr, 360.0),
    ]) {
      final key = await boot(tester, const TowerFloorScreen(), lang, w, {
        'tower_run_v1': jsonEncode(run.toJson()),
      });
      for (
        var i = 0;
        i < 10 && find.byType(LevelUpScreen).evaluate().isNotEmpty;
        i++
      ) {
        Navigator.of(tester.element(find.byType(LevelUpScreen))).pop();
        await settleRounds(tester, rounds: 5, realMs: 20);
      }
      expect(
        find.byKey(const Key('tower_descent_route')),
        findsOneWidget,
        reason: lang.name,
      );
      expect(tester.takeException(), isNull, reason: lang.name);
      await shot(tester, key, 'route-${lang.name}-${w.toInt()}');
    }
  });

  testWidgets('on a node the header says the depth and the rail is the strip', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    // The first depth (from 5) with a way that is a fight: a stop has its own
    // screen.
    late TowerRun stepped;
    for (var d = 5; d < 20; d++) {
      final deep = atDepth(d, heat: 2);
      final fight = descentWaysOf(deep)
          .where((n) => descentStopKindOf(n) == null)
          .firstOrNull;
      if (fight != null) {
        stepped = descentStep(deep, fight.id);
        break;
      }
    }
    final depthText = '${stepped.floor}';
    for (final (lang, w) in [
      (AppLanguage.en, 412.0),
      (AppLanguage.fr, 360.0),
    ]) {
      final key = await boot(tester, const TowerFloorScreen(), lang, w, {
        'tower_run_v1': jsonEncode(stepped.toJson()),
      });
      expect(find.byKey(const Key('tower_descent_route')), findsNothing);
      expect(
        find.byKey(const Key('descent_minimap')),
        findsOneWidget,
        reason: lang.name,
      );
      // The title bar and the labels are the Descent's, not the Tower's.
      expect(
        find.text(
          lang == AppLanguage.en ? 'The Green Descent' : 'La Descente verte',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          lang == AppLanguage.en ? 'The Ashen Tower' : 'La Tour de Cendre',
        ),
        findsNothing,
      );
      expect(find.text('THE LOWER STAIRS'), findsNothing);
      // The Heat reads Fever on a descent.
      expect(
        find.descendant(
          of: find.byKey(const Key('tower_heat_chip')),
          matching: find.textContaining(
            lang == AppLanguage.en ? 'Fever' : 'Fièvre',
          ),
        ),
        findsOneWidget,
      );
      final label = tester.widget<Text>(
        find.byKey(const Key('tower_floor_label')),
      );
      expect(
        label.data,
        contains(
          lang == AppLanguage.en
              ? 'Depth $depthText of 24'
              : 'Profondeur $depthText sur 24',
        ),
      );
      expect(tester.takeException(), isNull, reason: lang.name);
      await shot(tester, key, 'node-${lang.name}-${w.toInt()}');
    }
  });

  testWidgets('the end screen of a descent says the depth', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    final over = atDepth(5).copyWith(status: TowerStatus.dead);
    for (final (lang, w, text) in [
      (AppLanguage.en, 412.0, 'Depth 5 of 24'),
      (AppLanguage.fr, 360.0, 'Profondeur 5 sur 24'),
    ]) {
      await boot(
        tester,
        TowerEndScreen(run: over, progress: const TowerProgress()),
        lang,
        w,
        {},
      );
      final title = tester.widget<Text>(
        find.byKey(const Key('tower_end_floor')),
      );
      expect(title.data, contains(text), reason: lang.name);
      expect(tester.takeException(), isNull, reason: lang.name);
    }
  });

  testWidgets('a stop shows its scene, its choices and what the choice gave', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    // The first stop met walking the first way down, and its kind.
    var run = atDepth(2);
    for (var guard = 0; guard < 400 && descentStopOf(run) == null; guard++) {
      if (descentNeedsRoute(run)) {
        run = descentStep(run, descentWaysOf(run).first.id);
      } else if (run.status == TowerStatus.climbing) {
        run = towerAfterFight(run, data, won: true, healthLeft: run.health);
      } else if (run.status == TowerStatus.choosing) {
        run = take(run);
      }
    }
    final view = descentStopOf(run)!;
    final stem = descentStopStem(view);
    for (final (lang, w) in [
      (AppLanguage.en, 412.0),
      (AppLanguage.fr, 360.0),
    ]) {
      final key = await boot(tester, const TowerFloorScreen(), lang, w, {
        'tower_run_v1': jsonEncode(run.toJson()),
      });
      for (
        var i = 0;
        i < 10 && find.byType(LevelUpScreen).evaluate().isNotEmpty;
        i++
      ) {
        Navigator.of(tester.element(find.byType(LevelUpScreen))).pop();
        await settleRounds(tester, rounds: 5, realMs: 20);
      }
      expect(
        find.byKey(const Key('tower_descent_stop')),
        findsOneWidget,
        reason: '${lang.name} $stem',
      );
      expect(find.byKey(const Key('tower_descent_stop_title')), findsOneWidget);
      for (var i = 0; i < view.options; i++) {
        expect(
          find.byKey(Key('tower_descent_stop_choice_$i')),
          findsOneWidget,
          reason: '$stem choice $i',
        );
      }
      expect(tester.takeException(), isNull, reason: lang.name);
      await shot(tester, key, 'stop-$stem-${lang.name}-${w.toInt()}');
      // The choice: its result (when the stop says one) and the way on.
      await tester.tap(find.byKey(const Key('tower_descent_stop_choice_0')));
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(
        find.byKey(const Key('tower_descent_stop_choice_0')),
        findsNothing,
      );
      if (find
          .byKey(const Key('tower_descent_stop_result'))
          .evaluate()
          .isNotEmpty) {
        await shot(tester, key, 'stop-$stem-result-${lang.name}-${w.toInt()}');
        await tester.tap(find.byKey(const Key('tower_descent_stop_continue')));
        await settleRounds(tester, rounds: 8, realMs: 20);
        expect(
          find.byKey(const Key('tower_descent_stop_result')),
          findsNothing,
        );
      }
      expect(tester.takeException(), isNull, reason: lang.name);
    }
  });

  testWidgets('a shop stop opens the trader on the landing below', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    final base = atDepth(2);
    final map = descentMapOfRun(base);
    // A shop node with a fight below it.
    final shop = map.nodes.values.firstWhere(
      (n) =>
          descentStopKindOf(n) == DescentStopKind.shop &&
          map.nextOf(n.id).any((w) => descentStopKindOf(w) == null),
    );
    // A real way down to that node.
    List<String>? pathTo(String from, List<String> sofar) {
      if (from == shop.id) return [...sofar, from];
      for (final n in map.nextOf(from)) {
        final found = pathTo(n.id, [...sofar, from]);
        if (found != null) return found;
      }
      return null;
    }

    final on = base.copyWith(
      floor: shop.depth,
      path: pathTo(map.entry.id, []),
      status: TowerStatus.climbing,
    );
    expect(descentStopOf(on)?.kind, DescentStopKind.shop);
    final gone = descentChooseStop(on, data, 0);
    expect(gone.store, shop.depth, reason: 'the store waits below');
    // Down the way that is a fight: the landing shows the trader.
    final way = descentWaysOf(gone)
        .firstWhere((n) => descentStopKindOf(n) == null);
    final below = descentStep(gone, way.id);
    final key0 = await boot(
      tester,
      const TowerFloorScreen(),
      AppLanguage.en,
      412,
      {'tower_run_v1': jsonEncode(below.toJson())},
    );
    await shot(tester, key0, 'shop-landing');
    expect(find.byKey(const Key('tower_descent_route')), findsNothing);
    expect(find.byKey(const Key('tower_merchant')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
