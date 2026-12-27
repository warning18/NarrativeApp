// QA guard for the user's feedback of 5 December 2026: on the Tower's
// screens the fog's squares are drawn OVER the buttons ("too bad"). Fixed by
// UX (v2.10.201): the pieces wear no veil in fog, the fog is a mist behind
// the content and a light wisp over the whole screen. The wisp is wanted
// (the user: "Should be on the full screen for the effect not just panels").
//
// The rule, for every sky on every main screen of the Tower:
//
// 1. No veil or block of one piece over a control. A weather painter that
//    belongs to one piece (its box is a button's, a panel's or a tab's, not
//    the screen's: the InkSkyPainter of InkWeatherPiece) lays no ink on the
//    body of a button, a card or a pill. A cap of snow, dust or ash resting
//    on a top edge is no fault (a rim of 3 px is not judged). Before the fix
//    every ink piece stacked its own painter after its body
//    (ink_weather.dart, InkWeatherPiece._weatherBody), in fog a grey square
//    the size of the piece: the squares of the feedback.
// 2. A layer over the whole screen (its box spans the screen: the fog's
//    wisp, the rain, the snow, a storm, the fight's own `fight_weather`) may
//    fall over the controls, but must not wash them: the caps of
//    test/qa_tower_fight_weather_test.dart, by its own measure
//    (support/weather_wash.dart): at most 30% of the screen and 5% of the
//    controls changed by more than 24 of 255, no slab taller than 20 rows.
//
// How it is judged (test/support/weather_layers.dart), on the real app opened
// from a saved, seeded run on a 360 x 780 phone with the app's fonts:
//
// - the render tree is walked in paint order (through the Overlay's
//   theatre), and the weather's painters are found by their class (the words
//   Sky, Storm, Drift, Snow, Mist, Fog...) or, for the fight's layer, by its
//   key;
// - rule 1: a piece's painters that paint after any painted piece of a
//   control are drawn alone, by their own paint(), where they stand, at full
//   strength; what a control paints after them (its plate, its label) wipes
//   what it covers; the pixels of weather left on the control's own body are
//   counted, and four is painted over;
// - rule 2: the layers over the whole screen that paint after a control (a
//   mist behind the content is behind, not over) are drawn alone, at the
//   strength they have, over the same screen's picture under a clear sky
//   (over black, the most a light particle can change a pixel, where the sky
//   cannot be taken off: the door's and the Marks shop's own snow), and the
//   two pictures are compared as the fight guard compares its own. In the
//   fight the action bar is that guard's (from Roll, or Reroll and Confirm,
//   to the screen's end); on the other screens the controls' faces stand
//   for it. That guard draws a fight built by hand under fog, dust and ash
//   and compares whole pictures; this one adds rule 1, the Tower's own
//   layers on every screen and under every sky, and a fight opened from a
//   run.
//
// The controls: every enabled button, every `tower_` widget that takes a tap
// (the Fight button, the pouches, the cards, Take, the doors, the goods, the
// tabs), every small `tower_` widget that takes none (the pills: the coin
// chip, the floor's label, the weather tag) and the cards named by each
// case; in the fight, its panels (`fight_block_`), the odds pills, the dice
// (`die_`, `foe_die_`) and Roll, Reroll and Confirm.
//
// The skies are read from Core's table (towerSkyFor over 200 seeds and the
// thirty floors: rain, a rain storm, fog, dust, a sandstorm, ash, snow,
// clear) and from the WeatherKind enum for a kind the table does not deal
// (cloud), so a new sky gets its cases by itself. Each is put on the screen
// with towerSkyOverride; the landing's last case is a floor whose own sky is
// fog, with no override. A case must not pass for nothing: the screen and its
// controls must be there, and in every test every sky that draws must have a
// weather painter that lays ink on one of the test's screens at least (over
// the screen or behind it), or the test fails with NOTHING DRAWN.
//
// The state a case starts from (support/weather_clock.dart): the pieces 24 s
// under their sky, set again at every change of sky and after every step
// back to a screen, so a case's numbers are the same when its test runs
// alone, with the file or in another order. Before, the clock began at 24 s
// less the real seconds the app took to open (InkWeatherStore.restore) and
// ran on from sky to sky: the snow, whose field is drawn by that clock, gave
// 1239 px alone and 1187 with the file on the door fork. In a fight the
// clock is set once, as the fight opens. Two lines still move from one
// process to the next, whatever the order: the Marks shop's snow and the
// wash of the fight's snow before the roll, because an InkPanel with no
// key, title or seedText is seeded from `padding.hashCode` (ink_kit.dart),
// which Dart does not keep from run to run; its stains and its drift's id
// change with it. UX's to pin (a seedText); no verdict hangs on it.
//
// QA_WEATHER_TRACE=1 prints every case, =2 its controls too; each line ends
// with the pieces' clock.
//
// Not judged here: the season's leaves and the Heat's embers (not weather;
// the leaves already fall behind the panels), and the tint a wet piece takes
// in the rain (its own colour filter, not a painter over it).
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

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorsOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_guard_runs.dart';
import 'support/weather_clock.dart';
import 'support/weather_layers.dart';
import 'support/weather_wash.dart';

const _phone = Size(360, 780);

/// The seconds the pieces have been under their sky when a case begins (caps
/// built, the rain's wet through).
const double _underSky = 24;

final _controlsToo = Platform.environment['QA_WEATHER_TRACE'] == '2';
final _trace = _controlsToo || Platform.environment['QA_WEATHER_TRACE'] == '1';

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
  // The clear sky first (its picture is what the other skies' layers are
  // laid over), then by name.
  int rank(String key) => key == 'clear' ? 0 : 1;
  return Map.fromEntries(
    out.entries.toList()
      ..sort(
        (a, b) => rank(a.key) != rank(b.key)
            ? rank(a.key) - rank(b.key)
            : a.key.compareTo(b.key),
      ),
  );
}();

/// Whether [sky] draws anything at all (a clear or cloudy floor wears none).
bool _draws(TowerSky sky) =>
    sky.kind != WeatherKind.clear && sky.kind != WeatherKind.cloud;

// ---------------------------------------------------------------------------
// The rig.

/// What the weather did on one screen under one sky.
class _Case {
  _Case(this.screen, this.sky);

  final String screen, sky;
  final Set<String> painters = {};
  final Set<String> controls = {};
  int screenInk = 0;

  /// Rule 1. The controls a piece's own painter is painted over: the most
  /// ink seen, its share of the face, the painters.
  final Map<String, (int, double, Set<String>)> over = {};

  /// Rule 2. The wash of the layers over the whole screen (the worst look),
  /// what it was measured against, and the caps it breaks.
  WeatherWash? wash;
  String against = '';
  Set<String> wide = {};
  List<String> washFaults = [];

  bool get drawn => painters.isNotEmpty && screenInk > 0;
  bool get clean => over.isEmpty && washFaults.isEmpty;

  void add(
    WeatherLook look,
    Uint8List? picture, {
    bool wash = true,
    double? barTop,
  }) {
    painters.addAll(look.layers.map((l) => l.name));
    controls.addAll(look.targets.map((t) => t.label));
    if (look.screenInk > screenInk) screenInk = look.screenInk;
    for (final f in look.findings) {
      if (!f.paintedOver) continue;
      final had = over[f.target.label];
      if (had == null || f.ink > had.$1) {
        over[f.target.label] = (
          f.ink,
          f.share,
          {for (final l in f.above) l.name},
        );
      }
    }
    final layers = {
      for (final l in look.layers)
        if (l.over) l.name,
    };
    if (layers.isEmpty || !wash) return;
    wide.addAll(layers);
    // The layers alone over the screen's clear picture (or over black, the
    // most a light particle can change a pixel, where no clear picture can
    // be had), against that picture: the fight guard's measure.
    final w = look.width, h = look.height;
    final under = picture ?? _black(w, h);
    // The action bar: the fight's own (from the top of Roll to the screen's
    // end, as the fight guard takes it); elsewhere, the controls' faces.
    final mask = Uint8List(w * h);
    if (barTop != null) {
      mask.fillRange(max(0, barTop.floor()) * w, w * h, 1);
    } else {
      for (final t in look.targets) {
        final f = t.face;
        for (var y = max(0, f.top.floor()); y < min(h, f.bottom.ceil()); y++) {
          mask.fillRange(
            y * w + max(0, f.left.floor()),
            y * w + min(w, f.right.ceil()),
            1,
          );
        }
      }
    }
    final e = weatherWash(
      under,
      weatherOver(under, look.wash),
      w,
      h,
      (x, y) => mask[y * w + x] == 1,
    );
    final faults = weatherWashFaults(sky, e);
    final had = this.wash;
    if (had == null || faults.length > washFaults.length || e.bar > had.bar) {
      this.wash = e;
      washFaults = faults;
    }
  }

  String get overLine {
    final worst = over.entries.toList()
      ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final shown = worst.take(4).map(
          (e) =>
              '${e.key} ${e.value.$1} px (${(e.value.$2 * 100).toStringAsFixed(0)}%)'
              ' by ${e.value.$3.join('+')}',
        );
    return '$screen / $sky: ${over.length} of ${controls.length} controls '
        'under a piece\'s own weather'
        '${over.isEmpty ? '' : ': ${shown.join('; ')}'}'
        '${over.length > 4 ? '; and ${over.length - 4} more' : ''}';
  }

  String get washLine => wash == null
      ? 'no layer over the whole screen'
      : '${wide.join('+')} over $against: $wash';
}

Uint8List _black(int w, int h) {
  final out = Uint8List(w * h * 4);
  for (var i = 3; i < out.length; i += 4) {
    out[i] = 255;
  }
  return out;
}

/// A screen to judge: the keys that say it is there, its cards, the key
/// prefixes of its controls, and the keys of weather layers that are not
/// named for the weather.
class _Screen {
  const _Screen(
    this.name,
    this.mustShow, {
    this.cards = const {},
    this.prefixes = const ['tower_'],
    this.layerKeys = const {},
    this.barTop,
  });

  final String name;
  final List<String> mustShow;
  final Set<String> cards;
  final List<String> prefixes;
  final Set<String> layerKeys;

  /// The top of the screen's action bar, where it has one (the fight).
  final double Function(WidgetTester tester)? barTop;
}

Finder _fightButton<T extends ButtonStyleButton>(IconData icon) =>
    find.ancestor(
      of: find.byIcon(icon),
      matching: find.byWidgetPredicate((w) => w is T),
    );

final Finder _roll = _fightButton<ElevatedButton>(Icons.casino);
final Finder _confirm = _fightButton<ElevatedButton>(Icons.check);
final Finder _reroll = _fightButton<OutlinedButton>(Icons.refresh);

/// The top of the fight's action bar, as the fight guard takes it: 8 px
/// above its first button (Roll; or Reroll and Confirm).
double _fightBarTop(WidgetTester tester) =>
    [
      for (final f in [_roll, _confirm, _reroll])
        for (final e in f.evaluate())
          tester.getRect(find.byWidget(e.widget)).top,
    ].fold<double>(double.infinity, min) -
    8;

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final GlobalKey boundary = GlobalKey();
  final List<_Case> cases = [];

  /// The clear picture of each screen (its sky clear).
  final Map<String, Uint8List> clear = {};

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
  Future<void> boot(
    TowerRun run, {
    bool arrival = false,
    Map<String, Object> prefs = const {},
    int? fightSeed,
  }) async {
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(run.toJson()),
      if (!arrival) 'tower_arrival_seen': '${run.seed}:${run.floor}',
      ...prefs,
    });
    InkWeatherStore.reset();
    InkWeatherStore.save('tower', _underSky);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          key: UniqueKey(),
          overrides: [
            if (fightSeed != null)
              fightRandomProvider.overrideWithValue(() => Random(fightSeed)),
          ],
          child: const MyApp(),
        ),
      ),
    );
    await settle(12);
    await tap('menu_tower', rounds: 6);
  }

  /// The picture of the screen now, RGBA.
  Future<Uint8List> picture() async => (await tester.runAsync(() async {
        final box = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await box.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;

  Future<WeatherLook> _look(_Screen s) => lookAtWeather(
        tester,
        pills: true,
        cards: s.cards,
        prefixes: s.prefixes,
        layerKeys: s.layerKeys,
      );

  /// Two looks 400 ms apart (the fall moves), and one more at the end of the
  /// screen's list when it scrolls.
  Future<void> looks(_Case c, _Screen s) async {
    c.add(await _look(s), clear[s.name], barTop: s.barTop?.call(tester));
    await tester.pump(const Duration(milliseconds: 400));
    c.add(await _look(s), clear[s.name], barTop: s.barTop?.call(tester));
    ScrollPosition? list;
    for (final e in find.byType(Scrollable).evaluate()) {
      final state = (e as StatefulElement).state as ScrollableState;
      if (state.axisDirection != AxisDirection.down) continue;
      if (!state.position.hasContentDimensions) continue;
      if (state.position.maxScrollExtent <= 20) continue;
      if (list == null ||
          state.position.viewportDimension > list.viewportDimension) {
        list = state.position;
      }
    }
    if (list == null) return;
    final from = list.pixels;
    list.jumpTo(list.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 200));
    // The clear picture is the list's top: the scrolled look is judged by
    // rule 1 only.
    c.add(await _look(s), null, wash: false);
    list.jumpTo(from);
    await tester.pump(const Duration(milliseconds: 200));
  }

  /// Puts [sky] on the Tower's screens (null: each floor's own) and lets the
  /// sky before it ease out (1.5 s); a storm is let build up (5 s).
  ///
  /// The pieces' clock starts again with it, at [_underSky]: every case
  /// begins with the pieces that long under their sky, whatever ran before
  /// (support/weather_clock.dart). Not in a fight: the frame of reduce
  /// motion that starts the clock again moves the fight on (its dice are
  /// thrown without it). There the clock is set once, as the fight opens
  /// (the store written at that instant), and runs on from sky to sky, the
  /// same way every time.
  Future<void> wear(TowerSky? sky) async {
    void change() {
      towerSkyOverride = sky;
      for (final type in const [TowerNight, FightScreen]) {
        for (final e in find.byType(type).evaluate()) {
          e.markNeedsBuild();
        }
      }
    }

    // The new sky is built on this frame (the clock's second); the old one
    // is gone 1.5 s later.
    if (find.byType(FightScreen).evaluate().isEmpty) {
      await restartWeatherClock(tester, _underSky, change: change);
    } else {
      change();
      await tester.pump();
    }
    for (var i = 0; i < ((sky?.storm ?? false) ? 14 : 4); i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// The screen [s] under every sky of [skies]. [reach] brings the screen
  /// back when a change of sky rebuilt it from its first step (the snow's
  /// layer is another tree).
  Future<void> underEverySky(
    _Screen s, {
    Future<void> Function()? reach,
    Map<String, TowerSky>? skies,
  }) async {
    for (final sky in (skies ?? _skies).entries) {
      await wear(sky.value);
      if (reach != null && !s.mustShow.every(has)) {
        await reach();
        // The steps back took real time: the clock again, as after wear.
        await restartWeatherClock(tester, _underSky);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }
      await judge(s, sky.key);
    }
    towerSkyOverride = null;
  }

  /// One case: the screen [s] as it is now, under the sky named [sky]
  /// ([as]: the name the case is told by).
  Future<void> judge(
    _Screen s,
    String sky, {
    bool once = false,
    String? as,
  }) async {
    final c = _Case(as ?? s.name, sky);
    final missing = s.mustShow.where((k) => !has(k)).toList();
    if (missing.isNotEmpty) {
      blind.add('${c.screen} / $sky: the screen is not there (no $missing)');
      return;
    }
    // The clear sky comes first: its picture is what the layers of the
    // other skies are laid over.
    if (sky == 'clear') clear[s.name] = await picture();
    c.against = clear.containsKey(s.name) ? 'the clear picture' : 'black';
    if (once) {
      c.add(await _look(s), clear[s.name], barTop: s.barTop?.call(tester));
    } else {
      await looks(c, s);
    }
    if (c.controls.isEmpty) {
      blind.add('${c.screen} / $sky: no control was found on the screen');
    }
    cases.add(c);
    if (_trace) {
      // ignore: avoid_print
      print(
        '${c.clean ? 'clean' : 'FAULT'} ${c.overLine} | ${c.washLine} '
        '[painters ${c.painters.isEmpty ? 'none' : c.painters.join('+')}, '
        'ink ${c.screenInk} px, the pieces\' clock at '
        '${weatherClockSeconds()?.toStringAsFixed(1) ?? 'none'} s]',
      );
      if (_controlsToo) {
        // ignore: avoid_print
        print('      controls: ${c.controls.join(', ')}');
      }
    }
  }

  /// Fails with every control under a piece's own weather (rule 1), every
  /// layer over the whole screen that breaks a cap (rule 2), and every case
  /// that passed for nothing: a screen that never showed, or a sky that
  /// draws ([skies], by default all that do) and drew nothing on any of this
  /// rig's screens.
  void verdict({Iterable<String>? skies}) {
    final nothing = <String>[...blind];
    final wanted = skies ??
        [
          for (final s in _skies.entries)
            if (_draws(s.value)) s.key,
        ];
    for (final sky in wanted) {
      final of = cases.where((c) => c.sky == sky).toList();
      if (of.isEmpty) {
        nothing.add('$sky: no case was run');
      } else if (!of.any((c) => c.drawn)) {
        nothing.add(
          '$sky: NOTHING DRAWN. No weather painter laid any ink on '
          '${of.map((c) => c.screen).toSet().join(', ')} (painters seen: '
          '${of.expand((c) => c.painters).toSet()}). If the weather is '
          'drawn another way now, teach test/support/weather_layers.dart '
          'to find it (isWeatherPainter, or a layer key).',
        );
      }
    }
    final over = [
      for (final c in cases)
        if (c.over.isNotEmpty) c.overLine,
    ];
    final washed = [
      for (final c in cases)
        for (final f in c.washFaults)
          '${c.screen} / ${c.wide.join('+')} over ${c.against}: $f',
    ];
    if (nothing.isEmpty && over.isEmpty && washed.isEmpty) return;
    fail(
      [
        if (over.isNotEmpty)
          'A piece\'s own weather is painted over the Tower\'s controls (the '
              'user\'s feedback of 5 December 2026: the fog\'s squares over '
              'the buttons). No veil or block of one button, panel or tab may '
              'lie on a button, a card or a pill:\n${over.join('\n')}',
        if (washed.isNotEmpty)
          'A weather layer over the whole screen washes it (the caps of '
              'support/weather_wash.dart: '
              '${(weatherWashScreenCap * 100).round()}% of the screen, '
              '${(weatherWashBarCap * 100).round()}% of the controls, a slab '
              'of $weatherWashSlabRows rows):\n${washed.join('\n')}',
        if (nothing.isNotEmpty)
          'The guard could not judge these cases:\n${nothing.join('\n')}',
      ].join('\n\n'),
    );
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
      expect(
        _skies.values.any((s) => s.kind == kind),
        isTrue,
        reason: 'WeatherKind.${kind.name} has no case in this guard',
      );
    }
    // A wider look at the table than the one the cases are read from.
    final dealt = _dealtSkies(seeds: 1500).keys.toSet();
    expect(
      dealt.difference(_skies.keys.toSet()),
      isEmpty,
      reason: 'the table deals a sky this guard has no case for',
    );
    // The skies that draw are there to be judged, the fog first of all.
    final drawing = [
      for (final s in _skies.entries)
        if (_draws(s.value)) s.key,
    ];
    expect(drawing, contains('fog'));
    expect(
      drawing.length,
      greaterThanOrEqualTo(5),
      reason: 'the Tower should deal rain, fog, dust, ash and snow at '
          'least: $drawing',
    );
    // The clear sky is judged first: its picture is under the others.
    expect(_skies.keys.first, 'clear');
  });

  testWidgets(
    'the landing: no veil on the Fight button, the tabs and the pills, '
    'no wash',
    (tester) async {
      final r = await _rig(tester);
      final run = guardFogLanding();
      await r.boot(run);
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      const landing = _Screen('landing', ['tower_fight']);
      await r.underEverySky(landing);
      // The floor's own sky last: fog, by Core's table, nothing forced.
      expect(towerSkyOf(run.seed, run.floor).kind, WeatherKind.fog);
      await r.wear(null);
      await r.judge(
        landing,
        'fog',
        as: 'landing (its own sky, seed ${run.seed})',
      );
      r.verdict();
    },
  );

  testWidgets(
    'the door and the Marks shop: no veil on their buttons and tabs, no '
    'wash',
    (tester) async {
      final r = await _rig(tester);
      await r.boot(guardFogLanding());
      // No floor here: the Tower's own snow, whatever the run's sky.
      const snow = 'snow';
      await restartWeatherClock(tester, _underSky);
      await tester.pump(const Duration(milliseconds: 1600));
      await r.judge(const _Screen('door', ['tower_continue']), snow);
      expect(await r.tap('tower_marks_button', rounds: 10), isTrue);
      await restartWeatherClock(tester, _underSky);
      await tester.pump(const Duration(milliseconds: 800));
      await r.judge(const _Screen('marks shop', ['tower_marks_tab_0']), snow);
      r.verdict(skies: const [snow]);
    },
  );

  testWidgets(
    'the pouches, the reward cards and Take: no veil on them, no wash',
    (tester) async {
      final r = await _rig(tester);
      await r.boot(guardWon(guardClimb(3), 4));
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      if (r.has('loot_sheet_take')) await r.tap('loot_sheet_take', rounds: 10);

      Future<void> toPouches() async {
        if (r.has('loot_sheet_take'))
          await r.tap('loot_sheet_take', rounds: 10);
      }

      Future<void> toCards() async {
        await toPouches();
        if (!r.has('tower_card_0')) await r.tap('tower_pouch_0');
        if (r.has('tower_pantheon_open')) await r.tap('tower_pantheon_open');
      }

      Future<void> toPicked() async {
        await toCards();
        if (!r.has('tower_card_detail')) await r.tap('tower_card_0');
      }

      await r.underEverySky(
        const _Screen('pouches', ['tower_pouch_0', 'tower_pouch_1']),
        reach: toPouches,
      );
      await toCards();
      await r.underEverySky(
        const _Screen('reward cards', [
          'tower_card_0',
          'tower_card_1',
          'tower_take',
        ]),
        reach: toCards,
      );
      await toPicked();
      await r.underEverySky(
        const _Screen('reward card picked', [
          'tower_card_0',
          'tower_card_detail',
          'tower_take',
        ]),
        reach: toPicked,
      );
      r.verdict();
    },
  );

  testWidgets(
    'a door fork, the store and an event card: no veil on the doors, the '
    'goods and the card, no wash',
    (tester) async {
      towerDoorsOverride = true;
      addTearDown(() => towerDoorsOverride = null);
      final r = await _rig(tester);
      await r.boot(guardFork(0, const ['shrine', 'cache', 'parley']));
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      await r.underEverySky(
        const _Screen('door fork', [
          'tower_door_0',
          'tower_door_1',
          'tower_door_2',
        ]),
      );

      // The store, behind the merchant's door.
      await r.boot(
        guardFork(
          2,
          const ['merchant', 'cache', 'shrine'],
          taken: const ['rest', 'parley'],
        ),
      );
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      expect(await r.tap('tower_door_0', rounds: 4), isTrue);
      expect(await r.tap('tower_door_take', rounds: 12), isTrue);
      await r.underEverySky(
        const _Screen(
          'store',
          ['tower_store_menu', 'tower_merchant_leave'],
          cards: {'tower_merchant'},
        ),
      );

      // A setback's card (a test of strength) on its floor.
      final run = guardTestLanding();
      expect(run, isNotNull, reason: 'no floor with a test waiting was found');
      await r.boot(run!);
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      // The setback's sudden-event card comes first; a tap opens the check.
      expect(await r.tap('tower_event_intro', rounds: 12), isTrue);
      // A snow sky rebuilds the floor, and the card comes back first.
      await r.underEverySky(
        const _Screen(
          'event card',
          ['tower_event_test'],
          cards: {'tower_event_test'},
        ),
        reach: () => r.tap('tower_event_intro', rounds: 12),
      );
      r.verdict();
    },
  );

  testWidgets('the floor-arrival pop-in: no veil on it, no wash', (
    tester,
  ) async {
    final r = await _rig(tester);
    const panel = ['tower_arrival_panel', 'tower_arrival_banner'];
    // The pop-in stays 1.5 s: each sky is on from the app's start, and the
    // look is taken as the pop-in stands.
    for (final sky in _skies.entries) {
      towerSkyOverride = sky.value;
      await r.boot(guardClimb(5).copyWith(floor: 5), arrival: true);
      await r.tap('tower_continue', rounds: 2);
      for (var i = 0; i < 25 && !panel.any(r.has); i++) {
        await r.settle(1);
      }
      // It fades in over 120 ms, from the frame after it is built.
      await restartWeatherClock(tester, _underSky);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 250));
      await r.judge(
        _Screen(
            'arrival pop-in',
            [
              panel.firstWhere(r.has, orElse: () => panel.first),
            ],
            cards: panel.toSet()),
        sky.key,
        once: true,
      );
    }
    r.verdict();
  });

  testWidgets(
    'a Tower fight: no veil on its panels, pills, buttons and dice, no '
    'wash from the Tower\'s layers or the fight\'s own',
    (tester) async {
      final r = await _rig(tester);
      // The fight's own weather layer is not named for the weather: its key.
      const prefixes = ['tower_', 'die_', 'fight_block_', 'foe_die_'];
      const board = _Screen(
        'fight, before the roll',
        ['die_tile_player'],
        prefixes: prefixes,
        layerKeys: {'fight_weather'},
        barTop: _fightBarTop,
      );
      const thrown = _Screen(
        'fight, dice thrown',
        ['die_tile_player'],
        prefixes: prefixes,
        layerKeys: {'fight_weather'},
        barTop: _fightBarTop,
      );
      final roll = _roll, confirm = _confirm;

      // A sky to or from snow rebuilds the fight from its first step, so the
      // snow has a fight of its own; the same seeds, so the clear pictures of
      // the first fight are under it too.
      final snow = {
        for (final s in _skies.entries)
          if (s.value.kind == WeatherKind.snow) s.key: s.value,
      };
      final others = {
        for (final s in _skies.entries)
          if (s.value.kind != WeatherKind.snow) s.key: s.value,
      };
      for (final skies in [others, snow]) {
        towerSkyOverride = skies.values.first;
        await r.boot(
          guardClimb(11, events: 0).copyWith(floor: 2),
          fightSeed: 7,
          prefs: const {
            'tower_auto_first_roll': false,
            'combat_dice_speed': 'quad',
          },
        );
        expect(await r.tap('tower_continue', rounds: 12), isTrue);
        // The fight's scope reads the store as it mounts, less the real
        // seconds since it was written: written here, none has gone by.
        InkWeatherStore.save('tower', _underSky);
        expect(await r.tap('tower_fight', rounds: 12), isTrue);
        InkWeatherStore.save('tower', _underSky);
        await r.settle(20);
        // The foes' dice land and the board is the player's.
        for (var i = 0; i < 60 && roll.evaluate().isEmpty; i++) {
          await r.settle(1);
        }
        expect(roll, findsWidgets, reason: 'the Roll button never came');
        await r.underEverySky(board, skies: skies);
        await tester.tap(roll.first, warnIfMissed: false);
        for (var i = 0; i < 60 && confirm.evaluate().isEmpty; i++) {
          await r.settle(1);
        }
        expect(
          confirm,
          findsWidgets,
          reason: 'Confirm never came after a roll',
        );
        await r.underEverySky(thrown, skies: skies);
      }
      r.verdict();
    },
  );
}
