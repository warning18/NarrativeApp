// QA: a Tower fight set up by hand for pictures of its page: who fights whom,
// where, with which die (qa_fight_page_stills_test.dart,
// qa_fight_page_skills_test.dart).
import 'package:narrative_data_app/data/tower/tower_oath_terms.dart'
    show TowerOathTerms;
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart'
    show FightStage, forcedFieldAnomaly;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentStart;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'fight_page_driver.dart';
import 'mocks.dart';
import 'pump.dart';
import 'tower_screens_152.dart' show data152, runPrefs152;

final _env = Platform.environment;

/// QA_STILLS_BARS=24,48: the phone's status and navigation bars (none said:
/// none, a page taller than any real phone's).
final _bars = switch ((_env['QA_STILLS_BARS'] ?? '0,0').split(',')) {
  [final top, final bottom] => (double.parse(top), double.parse(bottom)),
  _ => (0.0, 0.0),
};

Map<String, dynamic> gameData(String name) =>
    jsonDecode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;
final _enemies = gameData('enemies');

Map<String, dynamic> attack([String element = 'None', int value = 2]) => {
      'faceName': element == 'None' ? 'Slash' : element,
      'type': 'Attack',
      'value': value,
      if (element != 'None') 'element': element,
    };
Map<String, dynamic> skillFace(String id) =>
    {'faceName': id, 'type': 'Skill', 'value': 2, 'linkedSkillID': id};
const guard = {'faceName': 'Guard', 'type': 'Defend', 'value': 9};

/// A foe's record: always the same move, [health] of health.
Map<String, dynamic> foe(String id,
        {int health = 60,
        String? move,
        Map<String, dynamic> also = const {}}) =>
    {
      ..._enemies[id] as Map<String, dynamic>,
      if (_env['QA_STILLS_LANG'] == 'fr')
        'enemyName': (_enemies[id] as Map)['enemyName_fr'],
      if (_env['QA_STILLS_LANG'] == 'fr' &&
          (_enemies[id] as Map).containsKey('towerName_fr'))
        'towerName': (_enemies[id] as Map)['towerName_fr'],
      'maxHealth': health,
      'reaction': '',
      'skillMoves': [
        if (move != null)
          {
            'skillID': move,
            'condition': 'Chance',
            'requiredElement': 'None',
            'chance': 100,
            'healthThreshold': 0,
            'priority': 9,
          },
      ],
      ...also,
    };

/// A fight on screen, and what a scene does with it.
class Scene {
  Scene(this.tester, this.name, this.lang, this.folder, this.boundary);
  final WidgetTester tester;
  final String name, folder;
  final AppLanguage lang;
  final GlobalKey boundary;
  final notes = <String>[];
  final hits = <FightHitEvent>[];
  bool? won;
  int shots = 0;

  FightPageDriver get page => FightPageDriver.of(tester, lang);
  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));
  Map<String, String> get now =>
      container.read(fightSnapshotProvider).read() ?? const {};

  Future<void> tick([int n = 1]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 4)));
    }
  }

  Future<bool> until(bool Function() done, [int steps = 400]) async {
    for (var i = 0; i < steps && !done(); i++) {
      await tick();
    }
    return done();
  }

  Future<void> roll() async {
    await until(() => page.canRoll);
    await tick(10);
    await page.roll();
    await until(() => page.canConfirm);
    await tick(6);
  }

  /// Rolls again until [want] is on the die, or no reroll is left.
  Future<void> rollFor(bool Function(String dice) want) async {
    await roll();
    while (!want(now['dice'] ?? '') && page.canReroll) {
      await page.reroll();
      await tick(6);
      await until(() => page.canConfirm);
      await tick(6);
    }
  }

  Future<void> confirm() async {
    await page.confirm();
    await tick();
  }

  Future<void> round() async {
    if (!page.canConfirm) await roll();
    await confirm();
    await until(() => won != null || page.canRoll);
    await tick(10);
  }

  Future<void> shot(String what, {double ratio = 2}) async {
    final bytes = await tester.runAsync(() async {
      final object =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await object.toImage(pixelRatio: ratio);
      return image.toByteData(format: ui.ImageByteFormat.png);
    });
    shots++;
    File('$folder/$name-$shots-$what.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  }
}

/// A scene: who fights whom, where, and what is pictured.
class Still {
  const Still(this.name, this.play,
      {this.calling = 'warrior',
      required this.faces,
      required this.foes,
      this.floor = 3,
      this.descent = false,
      this.affixes = const [],
      this.elite = false,
      this.session = const {},
      this.armourMeter = false,
      this.sky,
      this.skyPairs = false,
      this.anomaly,
      this.runRules,
      this.ambush = false,
      this.dark = false,
      this.onFirstRoll,
      this.dieSheet,
      this.onFirstFrame,
      this.read = 20,
      this.winLoot,
      this.descentRun = false,
      this.coreSleeps = false,
      this.oath,
      this.seed = 7});
  final String name, calling;
  final Future<void> Function(Scene s) play;
  final List<Map<String, dynamic>> faces;
  final List<(String, Map<String, dynamic>)> foes;
  final int floor, seed;

  /// The Perception the foes' dice are read with.
  final int read;
  final bool descent, elite;

  /// The save holds a Descent run on this floor (depth): the pages that read
  /// the run (a guardian's plate) see a Descent.
  final bool descentRun;

  /// The Tower's floor win: the packet and the coins shown where the foe stood.
  final ({List<String> packets, int coins})? winLoot;

  /// The calling's core asleep (the Green Descent's gated floors).
  final bool coreSleeps;

  /// The Tower oath the hero fights under (rules 38), if any.
  final TowerOathTerms? oath;

  /// The Tower's armour, a meter the blows drain.
  final bool armourMeter;
  final List<EnemyAffix> affixes;

  /// The weather the fight is fought under.
  final WeatherKind? sky;

  /// The sky plays the Tower's pairs (rules 29), not the element factors.
  final bool skyPairs;

  /// A ground anomaly forced on the fight (its id), to picture its sign.
  final String? anomaly;

  /// A saved climb of these rules (seed 0), so the page reads the Tower's
  /// sky of its floor as in a climb (no run: the sky of the rules unset).
  final int? runRules;

  /// The foes strike first, before the first roll.
  final bool ambush;

  /// A Dark floor (BattlefieldCondition.dark).
  final bool dark;

  /// The direct path's commit (FightScreen.onFirstRoll), when set.
  final VoidCallback? onFirstRoll;

  /// The direct path's die sheet (FightScreen.dieSheet), when set.
  final Widget Function(BuildContext, double, VoidCallback)? dieSheet;

  /// Told on the first frame the fight's page is drawn (before any wait).
  final void Function()? onFirstFrame;
  final Map<String, dynamic> session;
}

/// Opens [still]'s fight, up to the first Roll.
Future<Scene> openStill(
    WidgetTester tester, Still still, AppLanguage lang, String folder,
    {Size? size,
    (double, double)? bars,
    double dpr = 1,
    Map<String, Object> prefs = const {}}) async {
  final asked = (_env['QA_STILLS_SIZE'] ?? '360x800').split('x');
  final page = size ?? Size(double.parse(asked[0]), double.parse(asked[1]));
  mockTts();
  SharedPreferences.setMockInitialValues({
    'tutorial_enabled': false,
    'combat_dice_speed': 'normal',
    ...prefs,
    'gamedb_dice': jsonEncode({
      ...gameData('dice'),
      'qa_die': {
        'diceName': 'qa_die',
        'numberOfFaces': still.faces.length,
        'faces': still.faces,
      },
    }),
    if (still.descentRun)
      ...runPrefs152(descentStart(
              seed: 0,
              raceId: 'human',
              professionId: still.calling,
              data: data152)
          .copyWith(floor: still.floor))
    else if (still.runRules != null)
      ...runPrefs152(towerStart(
          seed: 0,
          raceId: 'human',
          professionId: still.calling,
          rules: still.runRules!,
          data: data152)),
  });
  usePhone(tester, page * dpr, pixelRatio: dpr, bars: bars ?? _bars);
  final boundary = GlobalKey();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        fightRandomProvider.overrideWithValue(() => Random(still.seed)),
      ],
      child: RepaintBoundary(key: boundary, child: const MyApp())));
  final scene = Scene(tester, still.name, lang, folder, boundary);
  await settleRounds(tester, rounds: 14, realMs: 60);
  await pushStill(scene, still);
  return scene;
}

/// Opens [still]'s fight in the app [scene] already runs, as a player goes
/// from one fight to the next (what the app keeps is kept); [onFrame] is told
/// of every frame drawn from the entrance to the first Roll.
Future<void> pushStill(Scene scene, Still still,
    {void Function()? onFrame}) async {
  final tester = scene.tester;
  final lang = scene.lang;
  final c = scene.container;
  await tester
      .runAsync(() => c.read(appLanguageProvider.notifier).setLanguage(lang));
  await tester.runAsync(() => c
      .read(playerSessionProvider.notifier)
      .loadSession(PlayerSession.fromJson({
        'raceId': 'human',
        'professionId': still.calling,
        'ownedDiceIds': ['qa_die'],
        'equippedDiceId': 'qa_die',
        'maxHealth': 90,
        'currentHealth': 90,
        'potionCount': 2,
        'antidoteCount': 1,
        ...still.session,
      })));
  final events = c.read(fightEventsProvider);
  final a = events.hits.listen(scene.hits.add);
  final b = events.ended.listen((e) => scene.won = e.won);
  addTearDown(a.cancel);
  addTearDown(b.cancel);
  final (id, record) = still.foes.first;
  tester.state<NavigatorState>(find.byType(Navigator).first).push(
      MaterialPageRoute<bool>(
          builder: (_) => TowerNight(
              floor: still.floor,
              frames: false,
              sky: true,
              snow: !simpleFightPage,
              skyOverlay: !simpleFightPage,
              drift: false,
              child: FightPlateOverride(
                  asset: still.descent
                      ? simpleFightPlate(floor: still.floor, descent: true) ??
                          descentPlate(still.floor)
                      : simpleFightPlate(floor: still.floor, descent: false) ??
                          towerFloorPlate(still.floor) ??
                          towerBackdropAsset(towerPlateBandOf(still.floor)),
                  boardStage: FightStage.hall,
                  floor: still.floor,
                  child: FightScreen(
                    towerWinLoot:
                        still.winLoot == null ? null : () => still.winLoot,
                    enemyId: id,
                    enemy: record,
                    onFirstRoll: still.onFirstRoll,
                    dieSheet: still.dieSheet,
                    additionalEnemyIds: [
                      for (final f in still.foes.skip(1)) f.$1,
                    ],
                    additionalEnemies: {
                      for (final f in still.foes.skip(1)) f.$1: f.$2,
                    },
                    modifiers: EncounterModifiers(
                      tower: true,
                      towerCoreSleeps: still.coreSleeps,
                      armourMeter: still.armourMeter,
                      calmOpening: !still.elite && !still.ambush,
                      noAmbush: !still.ambush,
                      forcedCondition: still.ambush
                          ? BattlefieldCondition.ambush
                          : still.dark
                              ? BattlefieldCondition.dark
                              : null,
                      forcedGoal: FightGoal.slay,
                      towerFloor: still.floor,
                      forceElite: still.elite,
                      sky: still.sky,
                      towerSkyPairs: still.skyPairs,
                      forcedAnomaly: forcedFieldAnomaly(still.anomaly),
                      forcedAffixes: still.affixes,
                      foeDice: true,
                      foeDiceRead: still.read,
                      towerMageMana: still.calling == 'mage' ? 4 : 0,
                      towerOath: still.oath,
                    ),
                  )))));
  if (still.onFirstFrame != null) {
    // The first frame the fight's scene is drawn (its data loaded, the
    // fight started): the hero's place is on the page.
    final hero = find.byKey(const Key('simple_hero'));
    for (var i = 0; i < 200 && hero.evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump();
    }
    still.onFirstFrame!();
  }
  await settleRounds(tester, rounds: 8, realMs: 60);
  final enter = trFor(lang, 'enter_battle_button');
  for (var i = 0; i < 40 && find.text(enter).evaluate().isEmpty; i++) {
    await scene.tick();
  }
  // A giant's entrance may swallow the first press.
  for (var i = 0; i < 6 && find.text(enter).evaluate().isNotEmpty; i++) {
    await scene.page.enter();
    for (var j = 0; j < 10; j++) {
      await scene.tick();
      onFrame?.call();
    }
  }
  await scene.until(() => scene.page.canRoll);
  // The pictures' own time to load.
  await settleRounds(tester, rounds: 6, realMs: 60);
}

/// The fight of [run], opened as a player does; [again]: left after the first
/// roll (the app closed), and taken up.
Future<Scene> openStillRun(WidgetTester tester, String name, TowerRun run,
    AppLanguage lang, String folder) async {
  final size = (_env['QA_STILLS_SIZE'] ?? '360x800').split('x');
  final boundary = GlobalKey();
  mockTts();
  SharedPreferences.setMockInitialValues({
    'tutorial_enabled': false,
    'combat_dice_speed': 'normal',
    'tower_auto_first_roll': false,
    ...runPrefs152(run),
  });
  usePhone(tester, Size(double.parse(size[0]), double.parse(size[1])),
      bars: _bars);
  await tester.pumpWidget(const SizedBox());
  final scene = Scene(tester, name, lang, folder, boundary);
  await reopenStill(scene);
  return scene;
}

Future<void> reopenStill(Scene scene) async {
  final tester = scene.tester;
  await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      child: RepaintBoundary(key: scene.boundary, child: const MyApp())));
  await settleRounds(tester, rounds: 14, realMs: 60);
  await tester.runAsync(() => scene.container
      .read(appLanguageProvider.notifier)
      .setLanguage(scene.lang));
  Future<void> tap(Finder f) async {
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await scene.tick(2);
    }
    if (f.evaluate().isEmpty) return;
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first, warnIfMissed: false);
    await settleRounds(tester, rounds: 12, realMs: 50);
  }

  await tap(find.byKey(const Key('menu_tower')));
  // The line of a resumed fight goes by itself.
  await scene.tick(20);
  if (find
      .text(trFor(scene.lang, 'tower_fight_resumed'))
      .evaluate()
      .isNotEmpty) {
    await scene.shot('told');
    await scene.tick(130);
  }
  await tap(find.byKey(const Key('tower_continue')));
  if (!await scene.page.enter()) {
    await tap(
        keyed((k) => k.startsWith('tower_fight') && !k.contains('faces')));
    final enter = trFor(scene.lang, 'enter_battle_button');
    await scene.page.enter();
    // A giant's entrance may swallow the first press.
    for (var i = 0; i < 6 && find.text(enter).evaluate().isNotEmpty; i++) {
      await scene.tick(10);
      await scene.page.enter();
    }
  }
  await scene.until(() => scene.page.canRoll);
  await settleRounds(tester, rounds: 6, realMs: 60);
}
