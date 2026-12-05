// QA guard for the user's feedback of 5 December 2026: on the Tower's
// screens the fog's squares are drawn OVER the buttons ("too bad"). Fixed by
// UX, who move the weather behind the interactive layer. With fog, and with
// every other sky, no weather particle may paint over a button, a card or a
// pill of the Tower's main screens.
//
// Before the fix the weather sat on top in three places: TowerNight stacks
// the sky's overlay after the screen (tower_look.dart: the storm, the
// drizzle, ash and dust that fall over everything), the weather scope stacks
// the snow's painter after the screen (ink_weather.dart, WeatherScope.build),
// and every ink piece (a button, a panel, a tab) stacks its own weather
// painter after its body (InkWeatherPiece._weatherBody): in fog that painter
// is a grey square the size of the piece, the squares of the feedback.
//
// How it is judged (test/support/weather_layers.dart), on the real app opened
// from a saved, seeded run on a 360 x 780 phone with the app's fonts:
//
// - by paint order: the render tree is walked in paint order, the weather's
//   painters are found by their class (the words Sky, Storm, Drift, Snow,
//   Fog...), and a painter is above a control when it paints after any
//   painted piece of it (an Overlay entry above the route counts, the walk
//   goes through the theatre);
// - by pixels: the painters above a control are drawn alone, by their own
//   paint(), where they stand, at full strength; what the control paints
//   after them (its plate, its label) wipes what it covers; and the pixels
//   of weather left on the control's own body are counted. Four is painted
//   over. So weather behind a button's plate is behind, a veil stacked above
//   the screen that leaves the controls clear is no fault, and a cap of snow,
//   dust or ash resting on a top edge is none either (a rim of 3 px is not
//   judged). The whole screen with the weather on and off is not compared: a
//   wet or fogged piece is tinted by its own filter, which is not a particle
//   over it, and would differ all the same.
//
// The controls: every enabled button, every `tower_` widget that takes a tap
// (the Fight button, the pouches, the cards, Take, the doors, the goods, the
// tabs), every small `tower_` widget that takes none (the pills: the coin
// chip, the floor's label, the weather tag) and the cards named by each case.
//
// The skies are read from Core's table (towerSkyFor over 200 seeds and the
// thirty floors: rain, a rain storm, fog, dust, a sandstorm, ash, snow,
// clear) and from the WeatherKind enum for a kind the table does not deal
// (cloud), so a new sky gets its cases by itself. Each is put on the screen
// with towerSkyOverride; the landing's first case is a floor whose own sky is
// fog, with no override. A case must not pass for nothing: the screen and its
// controls must be there, and in every test every sky that draws must have,
// on one of the test's screens at least, a painter that lays ink within
// reach of a control (over it or behind it; fog draws nothing on the pouches
// and in the store, where no ink piece stands).
//
// QA_WEATHER_TRACE=1 prints every case.
//
// Not judged here: the Tower's fight (the story fight's own weather layer,
// fight_ground.dart, laid over the whole board with holes for the dice: a
// shared screen, it wants a guard of its own), the season's leaves and the
// Heat's embers (not weather; the leaves already fall behind the panels).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/weather_layers.dart';

const _phone = Size(360, 780);

final _trace = Platform.environment['QA_WEATHER_TRACE'] == '1';

final TowerData _data = towerDataFromAssets();

// ---------------------------------------------------------------------------
// The skies.

/// The skies Core's table deals over [seeds] seeds and the thirty floors, by
/// their key (towerSkyKeyOf: 'storm', 'sandstorm', or the kind's name), each
/// at the hardest fall it is dealt with.
Map<String, TowerSky> _dealtSkies({int seeds = 200}) {
  final out = <String, TowerSky>{};
  for (var seed = 1; seed <= seeds; seed++) {
    for (var floor = 1; floor <= 30; floor++) {
      final sky = towerSkyFor(seed, floor);
      final key = towerSkyKeyOf(sky);
      final had = out[key];
      if (had == null || sky.fall > had.fall) out[key] = sky;
    }
  }
  return out;
}

/// Every sky a case is run for: those the table deals, and every kind of the
/// enum it does not (a look the Tower could be given tomorrow).
final Map<String, TowerSky> _skies = () {
  final out = _dealtSkies();
  for (final kind in WeatherKind.values) {
    out.putIfAbsent(kind.name, () => TowerSky(kind));
  }
  return Map.fromEntries(
      out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}();

/// Whether [sky] draws anything at all (a clear or cloudy floor wears none).
bool _draws(TowerSky sky) =>
    sky.kind != WeatherKind.clear && sky.kind != WeatherKind.cloud;

// ---------------------------------------------------------------------------
// The runs.

TowerRun _climb(int seed, {int events = towerEventsLive}) => towerStart(
    seed: seed,
    raceId: 'human',
    professionId: 'warrior',
    events: events,
    data: _data);

/// [base] having just won [floor], its hand still to be picked.
TowerRun _won(TowerRun base, int floor) {
  final at = base.copyWith(floor: floor);
  final run = at.copyWith(health: towerHeroOf(at, _data).maxHealth);
  return towerAfterFight(run, _data, won: true, healthLeft: run.health);
}

/// A plain landing (one Fight button) whose own sky is fog: found with the
/// engine, no override.
TowerRun _fogLanding() {
  for (var seed = 1; seed < 400; seed++) {
    final sky = towerSkyFor(seed, 2);
    if (sky.kind == WeatherKind.fog && !sky.storm) {
      return _climb(seed, events: 0).copyWith(floor: 2);
    }
  }
  throw StateError('no seed deals fog on floor 2');
}

/// The landing of fork [k] with [doors] dealt.
TowerRun _fork(int k, List<String> doors, {List<String> taken = const []}) =>
    towerDealDoors(
        _climb(5).copyWith(
            floor: towerForkFloors[k] + 1,
            crest: towerForkFloors[k],
            doors: taken,
            doorOffer: doors,
            health: 15,
            coins: 60),
        data: _data);

/// A floor won and its choices made as the engine plays them (the first
/// pouch opened, its first card taken, the gear put on), or null when the
/// floor asks for more than that.
TowerRun? _played(TowerRun run) {
  for (var i = 0; i < 8; i++) {
    if (run.status != TowerStatus.choosing || run.checkPending) return run;
    if (run.pendingGear != null) {
      run = towerEquip(run, _data);
    } else if (run.atPouchStep) {
      run = towerOpenPouch(run, _data, 0);
    } else if (run.offer.isEmpty) {
      return null;
    } else {
      run = towerPick(run, _data, 0);
    }
  }
  return null;
}

/// The first landing where a setback's test waits, its card on the floor.
TowerRun? _testLanding() {
  for (var seed = 1; seed < 150; seed++) {
    for (var floor = 1; floor < 10; floor++) {
      final run = _played(_won(_climb(seed), floor));
      if (run != null && run.checkPending) return run;
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// The rig.

/// What the weather did on one screen under one sky.
class _Case {
  _Case(this.screen, this.sky);

  final String screen, sky;
  final Set<String> painters = {};
  final Set<String> controls = {};
  int screenInk = 0, near = 0;

  /// The controls painted over: the most ink seen, its share of the face,
  /// the painters.
  final Map<String, (int, double, Set<String>)> over = {};

  bool get drawn => painters.isNotEmpty && screenInk > 0 && near > 0;

  void add(WeatherLook look) {
    painters.addAll(look.layers.map((l) => l.name));
    controls.addAll(look.targets.map((t) => t.label));
    if (look.screenInk > screenInk) screenInk = look.screenInk;
    if (look.near > near) near = look.near;
    for (final f in look.findings) {
      if (!f.paintedOver) continue;
      final had = over[f.target.label];
      if (had == null || f.ink > had.$1) {
        over[f.target.label] =
            (f.ink, f.share, {for (final l in f.above) l.name});
      }
    }
  }

  String get line {
    final worst = over.entries.toList()
      ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final shown = worst.take(4).map((e) =>
        '${e.key} ${e.value.$1} px (${(e.value.$2 * 100).toStringAsFixed(0)}%)'
        ' by ${e.value.$3.join('+')}');
    return '$screen / $sky: ${over.length} of ${controls.length} controls '
        'painted over${over.isEmpty ? '' : ': ${shown.join('; ')}'}'
        '${over.length > 4 ? '; and ${over.length - 4} more' : ''}';
  }
}

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final List<_Case> cases = [];

  /// The cases that could not be judged (a screen that never showed).
  final List<String> blind = [];

  bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  Future<void> settle([int rounds = 8]) => settleRounds(tester, rounds: rounds);

  Future<bool> tap(String key, {int rounds = 8}) async {
    final f = find.byKey(Key(key));
    for (var i = 0; i < 6 && f.evaluate().isEmpty; i++) {
      await settle(2);
    }
    if (f.evaluate().isEmpty) return false;
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first, warnIfMissed: false);
    await settle(rounds);
    return true;
  }

  /// The real app with [run] saved, at the Tower's door. The pieces' weather
  /// starts as after 24 s on screen (caps built, the rain's wet through), as
  /// a player who has been climbing sees it.
  Future<void> boot(TowerRun run, {bool arrival = false}) async {
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(run.toJson()),
      if (!arrival) 'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    InkWeatherStore.reset();
    InkWeatherStore.save('tower', 24);
    await tester.pumpWidget(const SizedBox());
    await tester
        .pumpWidget(ProviderScope(key: UniqueKey(), child: const MyApp()));
    await settle(12);
    await tap('menu_tower', rounds: 6);
  }

  /// One look at the screen as it is, added to [c].
  Future<void> look(_Case c, Set<String> cards) async =>
      c.add(await lookAtWeather(tester, pills: true, cards: cards));

  /// Two looks 400 ms apart (the fall moves), and one more at the end of the
  /// screen's list when it scrolls.
  Future<void> looks(_Case c, Set<String> cards) async {
    await look(c, cards);
    await tester.pump(const Duration(milliseconds: 400));
    await look(c, cards);
    ScrollPosition? list;
    for (final e in find.byType(Scrollable).evaluate()) {
      final s = (e as StatefulElement).state as ScrollableState;
      if (s.axisDirection != AxisDirection.down) continue;
      if (!s.position.hasContentDimensions) continue;
      if (s.position.maxScrollExtent <= 20) continue;
      if (list == null ||
          s.position.viewportDimension > list.viewportDimension) {
        list = s.position;
      }
    }
    if (list == null) return;
    final from = list.pixels;
    list.jumpTo(list.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 200));
    await look(c, cards);
    list.jumpTo(from);
    await tester.pump(const Duration(milliseconds: 200));
  }

  /// Puts [sky] on the Tower's screens (null: each floor's own) and lets the
  /// sky before it ease out (1.5 s).
  Future<void> wear(TowerSky? sky) async {
    towerSkyOverride = sky;
    for (final e in find.byType(TowerNight).evaluate()) {
      e.markNeedsBuild();
    }
    // The new sky is built on this frame; the old one is gone 1.5 s later.
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// The screen [screen] under every sky. [reach] brings the screen back
  /// when a change of sky rebuilt it from its first step (the snow's layer
  /// is another tree); [mustShow] are the keys that say it is there.
  Future<void> underEverySky(
    String screen, {
    required List<String> mustShow,
    Set<String> cards = const {},
    Future<void> Function()? reach,
    Map<String, TowerSky>? skies,
  }) async {
    for (final sky in (skies ?? _skies).entries) {
      await wear(sky.value);
      if (reach != null && !mustShow.every(has)) {
        await reach();
        await tester.pump(const Duration(milliseconds: 400));
      }
      await judge(screen, sky.key, mustShow: mustShow, cards: cards);
    }
    towerSkyOverride = null;
  }

  /// One case: [screen] as it is now, under the sky named [sky].
  Future<void> judge(String screen, String sky,
      {required List<String> mustShow,
      Set<String> cards = const {},
      bool once = false}) async {
    final c = _Case(screen, sky);
    final missing = mustShow.where((k) => !has(k)).toList();
    if (missing.isNotEmpty) {
      blind.add('$screen / $sky: the screen is not there (no $missing)');
      return;
    }
    if (once) {
      await look(c, cards);
    } else {
      await looks(c, cards);
    }
    if (c.controls.isEmpty) {
      blind.add('$screen / $sky: no control was found on the screen');
    }
    cases.add(c);
    if (_trace) {
      // ignore: avoid_print
      print('${c.over.isEmpty ? 'clear' : 'OVER '} ${c.line} '
          '[painters ${c.painters.isEmpty ? 'none' : c.painters.join('+')}, '
          'ink ${c.screenInk} px, near ${c.near} controls]');
    }
  }

  /// Fails with every control the weather was painted over, and with every
  /// case that passed for nothing: a screen that never showed, or a sky that
  /// draws ([skies], by default all that do) and had no painter laying ink
  /// near a control on any of this rig's screens.
  void verdict({Iterable<String>? skies}) {
    final nothing = <String>[...blind];
    final wanted = skies ??
        [
          for (final s in _skies.entries)
            if (_draws(s.value)) s.key
        ];
    for (final sky in wanted) {
      final of = cases.where((c) => c.sky == sky).toList();
      if (of.isEmpty) {
        nothing.add('$sky: no case was run');
      } else if (!of.any((c) => c.drawn)) {
        nothing.add('$sky: no weather painter laid ink near a control on '
            '${of.map((c) => c.screen).toSet().join(', ')} (painters seen: '
            '${of.expand((c) => c.painters).toSet()}). If the weather is '
            'drawn another way now, teach test/support/weather_layers.dart '
            'to find it (isWeatherPainter).');
      }
    }
    final over = [
      for (final c in cases)
        if (c.over.isNotEmpty) c.line
    ];
    if (nothing.isEmpty && over.isEmpty) return;
    fail([
      if (over.isNotEmpty)
        'The weather is painted over the Tower\'s controls (the user\'s '
            'feedback of 5 December 2026: the fog\'s squares over the '
            'buttons). It must stay behind the buttons, the cards and the '
            'pills:\n${over.join('\n')}',
      if (nothing.isNotEmpty)
        'The guard could not judge these cases:\n${nothing.join('\n')}',
    ].join('\n\n'));
  }
}

Future<_Rig> _rig(WidgetTester tester) async {
  await tester.runAsync(loadAppFonts);
  mockTts();
  usePhone(tester, _phone);
  addTearDown(() => towerSkyOverride = null);
  addTearDown(InkWeatherStore.reset);
  return _Rig(tester);
}

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  test('every weather kind and every sky the table deals has its cases', () {
    for (final kind in WeatherKind.values) {
      expect(_skies.values.any((s) => s.kind == kind), isTrue,
          reason: 'WeatherKind.${kind.name} has no case in this guard');
    }
    // A wider look at the table than the one the cases are read from.
    final dealt = _dealtSkies(seeds: 1500).keys.toSet();
    expect(dealt.difference(_skies.keys.toSet()), isEmpty,
        reason: 'the table deals a sky this guard has no case for');
    // The skies that draw are there to be judged, the fog first of all.
    final drawing = [
      for (final s in _skies.entries)
        if (_draws(s.value)) s.key
    ];
    expect(drawing, contains('fog'));
    expect(drawing.length, greaterThanOrEqualTo(5),
        reason: 'the Tower should deal rain, fog, dust, ash and snow at '
            'least: $drawing');
  });

  testWidgets(
      'the landing: no weather over the Fight button, the tabs and the '
      'pills', (tester) async {
    final r = await _rig(tester);
    final run = _fogLanding();
    await r.boot(run);
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    // The floor's own sky first: fog, by Core's table, nothing forced.
    expect(towerSkyOf(run.seed, run.floor).kind, WeatherKind.fog);
    await tester.pump(const Duration(milliseconds: 1600));
    await r.judge('landing (its own sky, seed ${run.seed})', 'fog',
        mustShow: const ['tower_fight']);
    await r.underEverySky('landing', mustShow: const ['tower_fight']);
    r.verdict();
  });

  testWidgets(
      'the door and the Marks shop: no snow over their buttons and tabs',
      (tester) async {
    final r = await _rig(tester);
    await r.boot(_fogLanding());
    // No floor here: the Tower's own snow, whatever the run's sky.
    const snow = 'snow';
    await tester.pump(const Duration(milliseconds: 1600));
    await r.judge('door', snow, mustShow: const ['tower_continue']);
    expect(await r.tap('tower_marks_button', rounds: 10), isTrue);
    await tester.pump(const Duration(milliseconds: 800));
    await r.judge('marks shop', snow, mustShow: const ['tower_marks_tab_0']);
    r.verdict(skies: const [snow]);
  });

  testWidgets('the pouches, the reward cards and Take: no weather over them',
      (tester) async {
    final r = await _rig(tester);
    await r.boot(_won(_climb(3), 4));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    if (r.has('loot_sheet_take')) await r.tap('loot_sheet_take', rounds: 10);

    Future<void> toPouches() async {
      if (r.has('loot_sheet_take')) await r.tap('loot_sheet_take', rounds: 10);
    }

    Future<void> toCards() async {
      await toPouches();
      if (!r.has('tower_card_0')) await r.tap('tower_pouch_0');
    }

    Future<void> toPicked() async {
      await toCards();
      if (!r.has('tower_card_detail')) await r.tap('tower_card_0');
    }

    await r.underEverySky('pouches',
        mustShow: const ['tower_pouch_0', 'tower_pouch_1'], reach: toPouches);
    await toCards();
    await r.underEverySky('reward cards',
        mustShow: const ['tower_card_0', 'tower_card_1', 'tower_take'],
        reach: toCards);
    await toPicked();
    await r.underEverySky('reward card picked',
        mustShow: const ['tower_card_0', 'tower_card_detail', 'tower_take'],
        reach: toPicked);
    r.verdict();
  });

  testWidgets(
      'a door fork, the store and an event card: no weather over the doors, '
      'the goods and the card', (tester) async {
    towerDoorsOverride = true;
    addTearDown(() => towerDoorsOverride = null);
    final r = await _rig(tester);
    await r.boot(_fork(0, const ['shrine', 'cache', 'parley']));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    await r.underEverySky('door fork',
        mustShow: const ['tower_door_0', 'tower_door_1', 'tower_door_2']);

    // The store, behind the merchant's door.
    await r.boot(_fork(2, const ['merchant', 'cache', 'shrine'],
        taken: const ['rest', 'parley']));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    expect(await r.tap('tower_door_0', rounds: 4), isTrue);
    expect(await r.tap('tower_door_take', rounds: 12), isTrue);
    await r.underEverySky('store',
        mustShow: const ['tower_store_menu', 'tower_merchant_leave'],
        cards: const {'tower_merchant'});

    // A setback's card (a test of strength) on its floor.
    final run = _testLanding();
    expect(run, isNotNull, reason: 'no floor with a test waiting was found');
    await r.boot(run!);
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    await r.underEverySky('event card',
        mustShow: const ['tower_event_test'],
        cards: const {'tower_event_test'});
    r.verdict();
  });

  testWidgets('the floor-arrival pop-in: no weather over it', (tester) async {
    final r = await _rig(tester);
    const panel = ['tower_arrival_panel', 'tower_arrival_banner'];
    // The pop-in stays 1.5 s: each sky is on from the app's start, and the
    // look is taken as the pop-in stands.
    for (final sky in _skies.entries) {
      towerSkyOverride = sky.value;
      await r.boot(_climb(5).copyWith(floor: 5), arrival: true);
      await r.tap('tower_continue', rounds: 2);
      for (var i = 0; i < 25 && !panel.any(r.has); i++) {
        await r.settle(1);
      }
      // It fades in over 120 ms, from the frame after it is built.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 250));
      await r.judge('arrival pop-in', sky.key,
          mustShow: [panel.firstWhere(r.has, orElse: () => panel.first)],
          cards: panel.toSet(),
          once: true);
    }
    r.verdict();
  });
}
