// QA tool: pictures of the Tower's fight page in states a climb seldom shows
// (docs/qa/fight-page-stills/). Not played in CI.
//
//   QA_STILLS=<folder> flutter test test/qa_fight_page_stills_test.dart
//
// QA_STILLS_ONLY=<text>  only the scenes whose name holds it
// QA_STILLS_SIZE=360x640 QA_STILLS_LANG=fr
// QA_STILLS_TODAY=1      today's page, to compare
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart' show data152, runPrefs152;

final _env = Platform.environment;

Map<String, dynamic> _data(String name) =>
    jsonDecode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;
final _enemies = _data('enemies');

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

  Future<void> shot(String what) async {
    final bytes = await tester.runAsync(() async {
      final object =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await object.toImage(pixelRatio: 2);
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
      this.read = 20,
      this.seed = 7});
  final String name, calling;
  final Future<void> Function(Scene s) play;
  final List<Map<String, dynamic>> faces;
  final List<(String, Map<String, dynamic>)> foes;
  final int floor, seed;

  /// The Perception the foes' dice are read with.
  final int read;
  final bool descent, elite;
  final List<EnemyAffix> affixes;
  final Map<String, dynamic> session;
}

Future<Scene> _open(
    WidgetTester tester, Still still, AppLanguage lang, String folder) async {
  final size = (_env['QA_STILLS_SIZE'] ?? '360x800').split('x');
  mockTts();
  SharedPreferences.setMockInitialValues({
    'tutorial_enabled': false,
    'combat_dice_speed': 'normal',
    'gamedb_dice': jsonEncode({
      ..._data('dice'),
      'qa_die': {
        'diceName': 'qa_die',
        'numberOfFaces': still.faces.length,
        'faces': still.faces,
      },
    }),
  });
  usePhone(tester, Size(double.parse(size[0]), double.parse(size[1])));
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
                    enemyId: id,
                    enemy: record,
                    additionalEnemyIds: [
                      for (final f in still.foes.skip(1)) f.$1,
                    ],
                    additionalEnemies: {
                      for (final f in still.foes.skip(1)) f.$1: f.$2,
                    },
                    modifiers: EncounterModifiers(
                      tower: true,
                      calmOpening: true,
                      noAmbush: true,
                      forcedGoal: FightGoal.slay,
                      towerFloor: still.floor,
                      forceElite: still.elite,
                      forcedAffixes: still.affixes,
                      foeDice: true,
                      foeDiceRead: still.read,
                      towerMageMana: still.calling == 'mage' ? 4 : 0,
                    ),
                  )))));
  await settleRounds(tester, rounds: 8, realMs: 60);
  final enter = trFor(lang, 'enter_battle_button');
  for (var i = 0; i < 40 && find.text(enter).evaluate().isEmpty; i++) {
    await scene.tick();
  }
  await scene.page.enter();
  await scene.until(() => scene.page.canRoll);
  // The pictures' own time to load.
  await settleRounds(tester, rounds: 6, realMs: 60);
  return scene;
}

/// The runs whose next fight has each sky the Tower or the Descent can draw,
/// by name; and one to leave and take up again.
Map<String, TowerRun> _skies() {
  final out = <String, TowerRun>{};
  for (final descent in [false, true]) {
    for (var seed = 1; seed < 400; seed++) {
      final start = descent
          ? descentStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data152)
          : towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data152,
              events: 0);
      for (var floor = 1; floor < (descent ? 2 : 24); floor++) {
        var run = descent ? start : start.copyWith(floor: floor);
        if (descentNeedsRoute(run)) {
          run = descentStep(run, towerBotWayOf(run, data152).id);
        }
        if (descentStopPending(run)) continue;
        final plan = towerFloorOf(run, data152);
        if (plan.kind != TowerFloorKind.fight || plan.ambush) {
          continue;
        }
        final at = run;
        final sky = towerSkyOf(seed, floor, rules: run.rules);
        out.putIfAbsent(
            '8-${sky.kind.name}${sky.storm ? '-storm' : ''}'
            '${descent ? '-descent' : '-tower'}',
            () => at);
      }
    }
  }
  return out;
}

/// The fight of [run], opened as a player does; [again]: left after the first
/// roll (the app closed), and taken up.
Future<Scene> _openRun(WidgetTester tester, String name, TowerRun run,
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
  usePhone(tester, Size(double.parse(size[0]), double.parse(size[1])));
  await tester.pumpWidget(const SizedBox());
  final scene = Scene(tester, name, lang, folder, boundary);
  await _reopen(scene);
  return scene;
}

Future<void> _reopen(Scene scene) async {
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
    await scene.page.enter();
  }
  await scene.until(() => scene.page.canRoll);
  await settleRounds(tester, rounds: 6, realMs: 60);
}

/// The names of the statuses on the plates, by their long press.
bool _wears(Scene s, String slot, List<String> statuses) =>
    statuses.every((k) => find
        .descendant(
            of: keyed((key) => key.startsWith(slot)),
            matching: find.byWidgetPredicate((w) =>
                w is Tooltip &&
                (w.message ?? '').toLowerCase().contains(
                    trFor(s.lang, 'status_${k}_label').toLowerCase())))
        .evaluate()
        .isNotEmpty);

Future<void> _castSpell(Scene s, String id, {int target = 0}) async {
  await s.until(() => s.page.canRoll);
  await s.tick(12);
  await s.page.press(s.page.live(keyed((k) => k == 'spells_button')));
  await s.tick(12);
  await s.shot('list');
  await s.page.press(keyed((k) => k == 'spell_row_$id'));
  s.notes.add('$id: ${s.now['mana']}');
  await s.tick(10);
  final sheet = find.textContaining(trFor(s.lang, 'choose_target_title'));
  if (sheet.evaluate().isNotEmpty) {
    await s.shot('target');
    final rows = find.descendant(
        of: find.byType(BottomSheet), matching: find.byType(ListTile));
    if (rows.evaluate().length > target) {
      await s.tester.tap(rows.at(target), warnIfMissed: false);
    }
  }
  for (var k = 0; k < 6; k++) {
    await s.tick(5);
    await s.shot('lands$k');
  }
}

final _thug = foe('slum_thug', health: 200);
final _three = [
  ('street_bandit', foe('street_bandit', health: 80)),
  ('demon_imp', foe('demon_imp', health: 80)),
  ('white_soldier', foe('white_soldier', health: 80)),
];

List<Still> _stills() => [
      // 1. Statuses on a foe and on the hero.
      Still('1-statuses', (s) async {
        for (var i = 0; i < 14 && s.won == null; i++) {
          // Ice puts a Burn out: two at once is the most that is common.
          if (['burn', 'chill', 'poison']
                  .where((k) => _wears(s, 'enemy_slot_', [k]))
                  .length >
              1) {
            break;
          }
          await s.round();
        }
        await s.shot('foe');
        await s.rollFor((d) => d.contains('Guard'));
        await s.shot('guard-rolled');
        await s.confirm();
        await s.tick(20);
        await s.shot('guard-up');
        await s.until(() => s.page.canRoll);
        await s.tick(6);
        s.notes.add('snapshot ${s.now}');
        await s.shot('next-round');
      }, faces: [
        attack('Fire'),
        attack('Ice'),
        skillFace('rogue_poison_blade'),
        guard
      ], foes: [
        ('slum_thug', foe('slum_thug', health: 900, move: 'plague_bite')),
        (
          'street_bandit',
          foe('street_bandit', health: 900, move: 'void_drain')
        ),
      ], session: {
        'maxHealth': 990,
        'currentHealth': 990
      }),
      // 2. A wind-up, then its blow.
      Still('2-windup', (s) async {
        await s.shot('announced');
        await s.round();
        await s.shot('ready');
        await s.roll();
        await s.shot('rolled');
        await s.confirm();
        await s.until(() => s.page.foesTurn);
        await s.until(() => s.hits.any((h) => !h.target.isFoe), 120);
        await s.tick(4);
        await s.shot('lands');
      }, faces: [
        attack()
      ], foes: [
        ('slum_thug', foe('slum_thug', health: 120, move: 'heavy_windup'))
      ]),
      // 3. An Elite and its affixes.
      Still('3-elite', (s) async {
        await s.shot('waiting');
        await s.roll();
        await s.shot('rolled');
      },
          faces: [attack()],
          foes: [('angel_sentinel', foe('angel_sentinel', health: 70))],
          elite: true,
          affixes: [
            EnemyAffix.venomous,
            EnemyAffix.armored,
            EnemyAffix.frenzied
          ]),
      // 4. Spells.
      Still('4-mage', (s) => _castSpell(s, 'spell_arcane_bolt'),
          calling: 'mage',
          faces: [
            attack()
          ],
          foes: [
            ('slum_thug', _thug)
          ],
          session: const {
            'knownSpellIds': [
              'spell_arcane_bolt',
              'spell_frost_bind',
              'spell_mana_ward'
            ]
          }),
      Still('4-mage-all', (s) => _castSpell(s, 'spell_ember_wave'),
          calling: 'mage',
          faces: [attack()],
          foes: _three,
          session: const {
            'intelligence': 8,
            'knownSpellIds': ['spell_ember_wave']
          }),
      Still('4-cleric', (s) async {
        await s.round();
        await _castSpell(s, 'spell_mending_light');
      }, calling: 'cleric', faces: [
        attack()
      ], foes: [
        ('slum_thug', _thug)
      ], session: const {
        'knownSpellIds': ['spell_mending_light', 'spell_smite_the_wicked'],
        'currentHealth': 40
      }),
      // 5. A target chosen among three foes.
      Still('5-target', (s) => _castSpell(s, 'spell_arcane_bolt', target: 2),
          calling: 'mage',
          faces: [attack()],
          foes: _three,
          session: const {
            'knownSpellIds': ['spell_arcane_bolt']
          }),
      Still('5-aim', (s) async {
        await s.roll();
        await s.shot('rolled');
        await s.page.press(keyed((k) => k == 'die_tile_player'));
        await s.tick(8);
        await s.shot('picked');
        await s.tester.tap(keyed((k) => k.startsWith('enemy_slot_')).at(2),
            warnIfMissed: false);
        await s.tick(8);
        await s.shot('aimed-third');
      }, faces: [attack()], foes: _three),
      // 7. A foe that flees, and Back.
      Still('7-flee', (s) async {
        for (var i = 0; i < 6 && s.won == null; i++) {
          await s.roll();
          await s.confirm();
          for (var k = 0; k < 90 && s.won == null && !s.page.canRoll; k++) {
            if (k == 40) await s.shot('round${i + 1}');
            await s.tick();
          }
        }
        await s.tick(6);
        await s.shot('end');
      },
          faces: [attack('None', 4)],
          foes: [('street_bandit', foe('street_bandit', health: 40))],
          affixes: [EnemyAffix.skittish]),
      Still('7-back', (s) async {
        await s.roll();
        await s.tester.binding.handlePopRoute();
        await s.tick(8);
        await s.shot('refused');
      }, faces: [attack()], foes: [('slum_thug', _thug)]),
      // 9. A critical hit, a KO promised, a blow resisted, one that bites.
      Still('9-crit', (s) async {
        for (var i = 0; i < 14; i++) {
          await s.roll();
          final before = s.hits.length;
          await s.confirm();
          await s.until(
              () => s.hits.skip(before).any((h) => h.target.isFoe), 60);
          final crit = s.hits.skip(before).any((h) => h.crit);
          for (var k = 0; crit && k < 4; k++) {
            await s.tick(3);
            await s.shot('hit$k');
          }
          if (crit) return;
          await s.until(() => s.page.canRoll);
        }
        s.notes.add('no critical hit in 14 rounds');
      },
          faces: [attack()],
          foes: [('slum_thug', foe('slum_thug', health: 900))],
          session: {'dexterity': 14, 'maxHealth': 900, 'currentHealth': 900}),
      Still('9-ko', (s) async {
        await s.roll();
        await s.shot('promised');
        await s.confirm();
        for (var k = 0; k < 4; k++) {
          await s.tick(5);
          await s.shot('falls$k');
        }
      },
          faces: [attack('None', 3)],
          foes: [('demon_imp', foe('demon_imp', health: 6))]),
      for (final (name, key) in [('resisted', 'resists'), ('weak', 'weakTo')])
        Still('9-$name', (s) async {
          await s.roll();
          await s.shot('rolled');
          await s.confirm();
          for (var k = 0; k < 4; k++) {
            await s.tick(6);
            await s.shot('lands$k');
          }
        }, faces: [
          attack('Fire', 4)
        ], foes: [
          (
            'slum_thug',
            foe('slum_thug', health: 90, also: {
              'resists': <String>[],
              'weakTo': <String>[],
              key: ['Fire']
            })
          )
        ], read: 0),
      // The feet on the floor, plate by plate (UX-2).
      for (final (floor, descent) in [
        (1, true),
        (9, true),
        (13, true),
        (19, true),
        (23, true),
        (24, true),
        (2, false),
        (5, false),
        (10, false),
        (11, false),
        (15, false),
        (16, false),
        (21, false),
        (25, false)
      ])
        for (final n in [1, 3])
          Still('plate-${descent ? 'descent' : 'tower'}$floor-$n', (s) async {
            await s.roll();
            await s.shot('rolled');
          },
              faces: [attack()],
              floor: floor,
              descent: descent,
              foes: descent
                  ? [
                      (
                        'descent_thorn_liana',
                        foe('descent_thorn_liana', health: 80)
                      ),
                      ('descent_jaguar', foe('descent_jaguar', health: 80)),
                      (
                        'descent_moss_warden',
                        foe('descent_moss_warden', health: 80)
                      ),
                    ].take(n).toList()
                  : _three.take(n).toList()),
    ];

void main() {
  final folder = _env['QA_STILLS'];
  if (folder == null) {
    test('pictures are taken only with QA_STILLS', () {});
    return;
  }
  // One test: the page's pictures are kept from one fight to the next, and
  // never come in another test.
  testWidgets('the stills', (tester) async {
    final lang =
        _env['QA_STILLS_LANG'] == 'fr' ? AppLanguage.fr : AppLanguage.en;
    Directory(folder).createSync(recursive: true);
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = _env['QA_STILLS_TODAY'] != '1';
    final onError = FlutterError.onError;
    var on = '';
    final errors = <String>{};
    FlutterError.onError =
        (d) => errors.add('$on: ${d.exceptionAsString().split('\n').first}');
    final log = StringBuffer();
    for (final still in _stills()) {
      if (!still.name.contains(_env['QA_STILLS_ONLY'] ?? '')) continue;
      on = still.name;
      final scene = await _open(tester, still, lang, folder);
      if (!scene.page.canRoll) scene.notes.add('Roll never came');
      await still.play(scene);
      log.writeln('${still.name}: ${scene.shots} pictures ${scene.notes}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    for (final MapEntry(key: name, value: run) in _skies().entries) {
      if (!name.contains(_env['QA_STILLS_ONLY'] ?? '')) continue;
      on = name;
      final scene = await _openRun(tester, name, run, lang, folder);
      await scene.roll();
      await scene.shot('rolled');
      if (name == '8-clear-tower') {
        // 6. The app closed in the middle of the fight, opened again.
        await scene.shot('before-closing');
        await tester.pumpWidget(const SizedBox());
        await _reopen(scene);
        await scene.shot('resumed');
        await scene.roll();
        await scene.shot('resumed-rolled');
      }
      log.writeln('$name: floor ${run.floor}, ${scene.shots} pictures');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
    FlutterError.onError = onError;
    errors.forEach(log.writeln);
    File('$folder/log.txt').writeAsStringSync('$log');
  }, timeout: const Timeout(Duration(minutes: 30)));
}
