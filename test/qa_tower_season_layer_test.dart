// QA guard for what a UX picture showed on 5 December 2026: the season's
// leaves and petals, falling and settled, drawn over the Tower's cards,
// buttons and their text (a leaf hides a card's title, another covers the
// Take button). The same rule as the weather's
// (test/qa_tower_weather_layer_test.dart), for the season accents.
//
// The accents (all looks, no rule):
//
// - the season's fall: InkSeasonLayer / InkSeasonPainter
//   (lib/screens/tower/ink/ink_seasons.dart), one layer over the whole
//   screen, stacked after the screen by TowerNight (tower_look.dart): petals
//   and blossom in spring, fresh leaves rising in summer, leaves in autumn,
//   nothing in winter. A leaf whose centre is inside a panel that stands in
//   front of the fall (InkSeasonBehind, a wide ink piece) is not drawn; one
//   whose centre is just outside still laps over the panel's edge. The petals
//   over a rare card (test/ux_tower_petals_test.dart) are this same layer: a
//   rare card is not put in front of it.
// - what settles on a piece: InkSeasonSettle / _SettlePainter
//   (ink_season_settle.dart), stacked after the piece's body by
//   InkWeatherPiece (ink_weather.dart): up to three leaves in autumn and two
//   petals in spring on the top edge of every ink piece 96 px wide or more,
//   frost at its four corners in winter (up to 19 px in). Nothing in summer.
// - the Heat's embers: InkEmberLayer / _EmberPainter (ink_storm.dart), sparks
//   rising over the whole screen, stacked last by TowerNight: 6, 14 or 26 by
//   the run's Heat (towerEmberCount). None settles.
//
// The season is the floor's (seasonOfFloor; towerSeasonOverride here), worn
// only on a floor's screens under a sky that takes one (not a storm, ash or
// snow): the door and the Marks shop wear none, the fight wears the embers
// only. Nothing here reads today's date.
//
// The rule:
//
// 1. Nothing settles on a control or covers its text. An accent that belongs
//    to one piece (its box is a button's, a panel's or a tab's: the settled
//    leaves and petals, the frost) lays no ink on the body of a button, a
//    card or a pill, wherever it reaches (a leaf resting on a button stands
//    above the button's box, over what is above it), and none on any text of
//    a control or a card: two pixels of a text's box are a fault. A rim of
//    3 px of the control's own box is not judged, as for the snow's caps:
//    the settled leaves and petals are meant as a cap ("always above or at
//    the border, never over the label", ink_season_settle.dart) and dip a
//    pixel or two under the edge they rest on. The frost is not a cap: it
//    reaches 19 px into the piece, and is judged.
// 2. What falls over the whole screen (the leaves, the petals, the embers)
//    may pass over a control's body within the weather's caps
//    (support/weather_wash.dart: 30% of the screen, 5% of the controls or of
//    the fight's action bar, no slab over 20 rows; leaves and embers
//    together), measured the same way: the layers alone, over the screen's
//    bare picture (no season, a clear sky, no Heat). A leaf, a petal or a
//    blossom crosses no text of a control or a card either (the title a leaf
//    hid, "?ake" for Take): two pixels of a text's box are a fault, as for
//    what settles. An ember may: a spark of 4 to 6 px that passes (the
//    Manager's decision of 6 December 2026). What the embers cross is
//    counted and told all the same.
//
// Every season of the enum under a clear sky and under fog at the Heat with
// the most embers, and every other Heat that draws embers, on the landing,
// the pouches, the reward cards, a card picked and a hand with a rare card
// (the fall's own, test/ux_tower_petals_test.dart), a door fork, the store,
// an event card, the arrival pop-in, the door, the Marks shop and a Tower
// fight before and after the roll. The accents move: each case is looked at
// at several instants (0, 1, 3 and 6 s, after 45 s on the screen for what
// settles; the pop-in, which stays 1.5 s, at 0, 0.4 and 0.8 s) and the worst
// is kept. Nothing is random: every painter is seeded by its season, its
// count or its piece.
//
// A case must not pass for nothing: on a floor's screens every season must
// draw something and every ember count must draw its sparks on one screen of
// the test at least, or the test fails with NOTHING DRAWN.
//
// QA_SEASON_TRACE=1 prints every case; QA_SEASON_SHOTS=<folder> saves the
// picture of every case with a fault.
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
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind, towerHeatMax;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_guard_runs.dart';
import 'support/weather_layers.dart';
import 'support/weather_wash.dart';

const _phone = Size(360, 780);

/// Whether the season's fall (leaves, petals, blossom) may cross a control's
/// text, and whether the Heat's embers may (sparks of 4 to 6 px that pass:
/// the Manager's decision of 6 December 2026). Both are counted and told
/// either way; the caps hold for both together.
const bool _fallMayCrossText = false;
const bool _embersMayCrossText = true;

/// Whether the painter named [name] is the embers'.
bool _isEmber(String name) =>
    RegExp('ember|spark', caseSensitive: false).hasMatch(name);

final _trace = Platform.environment['QA_SEASON_TRACE'] == '1';
final String? _shots = Platform.environment['QA_SEASON_SHOTS'];

// ---------------------------------------------------------------------------
// What a screen wears.

/// The Heats that draw embers, one for each count of sparks (the lowest Heat
/// that gives it), by count.
final Map<int, int> _emberHeats = () {
  final out = <int, int>{};
  for (var heat = 1; heat <= towerHeatMax; heat++) {
    final count = towerEmberCount(heat);
    if (count > 0) out.putIfAbsent(count, () => heat);
  }
  return out;
}();

/// The Heat with the most embers.
final int _hot = _emberHeats[_emberHeats.keys.reduce(max)]!;

/// A season (null: none), a sky and a Heat.
class _Wear {
  const _Wear(this.season, this.fog, this.heat);

  final TowerSeason? season;
  final bool fog;
  final int heat;

  TowerSky get sky => TowerSky(fog ? WeatherKind.fog : WeatherKind.clear);

  String get name => '${season?.name ?? 'no season'}, '
      '${fog ? 'fog' : 'clear'}, Heat $heat';

  @override
  String toString() => name;
}

/// The bare screen: what the accents are laid over.
const _bare = _Wear(null, false, 0);

/// What a floor's screen is judged under: every season under a clear sky and
/// under fog, at the Heat with the most embers, then every other Heat that
/// draws embers, alone.
final List<_Wear> _floorWears = [
  for (final season in TowerSeason.values)
    for (final fog in [false, true]) _Wear(season, fog, _hot),
  for (final heat in _emberHeats.values) _Wear(null, false, heat),
];

/// The same, less: the pop-in is opened anew for each (every season under a
/// clear sky, one under fog, every other Heat).
final List<_Wear> _arrivalWears = [
  for (final season in TowerSeason.values) _Wear(season, false, _hot),
  _Wear(TowerSeason.values.first, true, _hot),
  for (final heat in _emberHeats.values) _Wear(null, false, heat),
];

/// The fight wears the embers only: every Heat that draws them, one under
/// fog, and a season to see that it stays off.
final List<_Wear> _fightWears = [
  for (final heat in _emberHeats.values) _Wear(null, false, heat),
  _Wear(null, true, _hot),
  _Wear(TowerSeason.autumn, false, _hot),
];

// ---------------------------------------------------------------------------
// The rig.

/// A fault's worst: the pixels, their share, the painters, the instant.
typedef _Worst = (int ink, double share, Set<String> painters, double at);

/// What the accents did on one screen under one wear.
class _Case {
  _Case(this.screen, this.wear);

  final String screen;
  final _Wear wear;
  final Set<String> controls = {};

  /// The most ink each painter class laid on the screen.
  final Map<String, int> inkBy = {};

  /// Rule 1. The controls under a piece's accent, and the texts under one.
  final Map<String, _Worst> body = {};
  final Map<String, _Worst> text = {};

  /// The texts what falls crossed.
  final Map<String, _Worst> crossed = {};

  /// Rule 2. The wash of the layers over the whole screen (the worst look).
  WeatherWash? wash;
  double washAt = 0;
  Set<String> wide = {};
  List<String> washFaults = [];

  /// The texts crossed that are a fault: by the fall, not by the embers.
  Map<String, _Worst> get crossFaults => {
        for (final e in crossed.entries)
          if (!(e.value.$3.every(_isEmber)
              ? _embersMayCrossText
              : _fallMayCrossText))
            e.key: e.value,
      };

  bool get clean =>
      body.isEmpty && text.isEmpty && washFaults.isEmpty && crossFaults.isEmpty;

  static void _keep(Map<String, _Worst> into, String key, _Worst seen) {
    final had = into[key];
    if (had == null || seen.$1 > had.$1) into[key] = seen;
  }

  void add(WeatherLook look, double at, Uint8List? bare, double? barTop) {
    controls.addAll(look.targets.map((t) => t.label));
    for (final e in look.inkBy.entries) {
      if (e.value > (inkBy[e.key] ?? -1)) inkBy[e.key] = e.value;
    }
    for (final f in look.findings) {
      if (!f.paintedOver) continue;
      _keep(body, f.target.label, (
        f.ink,
        f.share,
        {for (final l in f.above) l.name},
        at,
      ));
    }
    for (final t in look.texts) {
      final key = '${t.target.label} "${t.text.replaceAll('\n', ' ')}"';
      final area = max(1.0, t.rect.width * t.rect.height);
      if (t.pieceInk >= weatherTextPixels) {
        _keep(text, key, (t.pieceInk, t.pieceInk / area, t.piecePainters, at));
      }
      for (final e in t.wideInk.entries) {
        if (e.value < weatherTextPixels) continue;
        _keep(crossed, '$key under ${e.key}', (
          e.value,
          e.value / area,
          {e.key},
          at,
        ));
      }
    }
    final layers = {
      for (final l in look.layers)
        if (l.over) l.name,
    };
    if (layers.isEmpty) return;
    wide.addAll(layers);
    final w = look.width, h = look.height;
    final under = bare ?? _black(w, h);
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
    final faults = weatherWashFaults(wear.name, e);
    final had = wash;
    if (had == null || faults.length > washFaults.length || e.bar > had.bar) {
      wash = e;
      washAt = at;
      washFaults = faults;
    }
  }

  /// The faults told, the worst first: all of them in a trace, six in a
  /// failure.
  static String _told(Map<String, _Worst> faults) {
    final most = _trace ? faults.length : 6;
    final worst = faults.entries.toList()
      ..sort((a, b) => b.value.$1.compareTo(a.value.$1));
    return [
      for (final e in worst.take(most))
        '${e.key} ${e.value.$1} px '
            '(${(e.value.$2 * 100).toStringAsFixed(0)}%) by '
            '${e.value.$3.join('+')} at +${e.value.$4} s',
      if (worst.length > most) 'and ${worst.length - most} more',
    ].join('; ');
  }

  String get line => '$screen / $wear: '
      '${body.length} of ${controls.length} controls under a piece\'s accent'
      '${body.isEmpty ? '' : ' [${_told(body)}]'}; '
      '${text.length} texts under one'
      '${text.isEmpty ? '' : ' [${_told(text)}]'}';

  String get fallLine => wash == null
      ? 'nothing falls'
      : '${wide.join('+')}: $wash at +$washAt s; crosses ${crossed.length} '
          'texts${crossed.isEmpty ? '' : ' [${_told(crossed)}]'}';

  String get crossLine => '$screen / $wear: ${crossFaults.length} texts under '
      'what falls [${_told(crossFaults)}]';
}

Uint8List _black(int w, int h) {
  final out = Uint8List(w * h * 4);
  for (var i = 3; i < out.length; i += 4) {
    out[i] = 255;
  }
  return out;
}

/// A screen to judge.
class _Screen {
  const _Screen(
    this.name,
    this.mustShow, {
    this.cards = const {},
    this.prefixes = const ['tower_'],
    this.barTop,
    this.settle = 45,
    this.instants = const [0, 1, 3, 6],
  });

  final String name;
  final List<String> mustShow;
  final Set<String> cards;
  final List<String> prefixes;

  /// The top of the screen's action bar, where it has one (the fight).
  final double Function(WidgetTester tester)? barTop;

  /// The seconds let go by before the looks (what settles takes 40 s to be
  /// all there), and the instants of the looks after that.
  final int settle;
  final List<double> instants;
}

Finder _fightButton<T extends ButtonStyleButton>(IconData icon) =>
    find.ancestor(
      of: find.byIcon(icon),
      matching: find.byWidgetPredicate((w) => w is T),
    );

final Finder _roll = _fightButton<ElevatedButton>(Icons.casino);
final Finder _confirm = _fightButton<ElevatedButton>(Icons.check);
final Finder _reroll = _fightButton<OutlinedButton>(Icons.refresh);

/// The top of the fight's action bar, as the fight guard takes it.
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
  final Map<String, Uint8List> bare = {};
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

  void _set(_Wear wear) {
    towerSkyOverride = wear.sky;
    towerSeasonsLive = wear.season != null;
    towerSeasonOverride = wear.season;
  }

  /// The real app with [run] saved under [wear], at the Tower's door.
  Future<void> boot(
    TowerRun run, {
    _Wear wear = _bare,
    bool arrival = false,
    Map<String, Object> prefs = const {},
    int? fightSeed,
  }) async {
    _set(wear);
    final worn = guardWithHeat(run, wear.heat);
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(worn.toJson()),
      if (!arrival) 'tower_arrival_seen': '${run.seed}:${run.floor}',
      ...prefs,
    });
    InkWeatherStore.reset();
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

  /// Puts [wear] on the screen as it stands: the season and the sky by their
  /// overrides, the Heat on the run itself.
  Future<void> put(_Wear wear) async {
    _set(wear);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final run = container.read(towerProvider).value?.run;
    if (run != null && run.heat != wear.heat) {
      await tester.runAsync(
        () => container
            .read(towerProvider.notifier)
            .setRun(guardWithHeat(run, wear.heat)),
      );
    }
    for (final type in const [TowerNight, FightScreen]) {
      for (final e in find.byType(type).evaluate()) {
        e.markNeedsBuild();
      }
    }
    await tester.pump();
    // The season's pictures are read from the bundle.
    await settleRounds(tester, rounds: 3, realMs: 20);
  }

  /// The picture of the screen now.
  Future<ui.Image> _image() async => (await tester.runAsync(() async {
        final box = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        return box.toImage();
      }))!;

  Future<Uint8List> picture() async {
    final image = await _image();
    final data = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> save(String name) async {
    final image = await _image();
    final data = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.png),
    );
    image.dispose();
    Directory(_shots!).createSync(recursive: true);
    File('$_shots/${name.replaceAll(RegExp('[^a-zA-Z0-9]+'), '-')}.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  }

  /// One case: the screen [s] as it is now, under [wear], at its instants.
  Future<void> judge(_Screen s, _Wear wear) async {
    final c = _Case(s.name, wear);
    final missing = s.mustShow.where((k) => !has(k)).toList();
    if (missing.isNotEmpty) {
      blind.add('${s.name} / $wear: the screen is not there (no $missing)');
      return;
    }
    if (s.settle > 0) await tester.pump(Duration(seconds: s.settle));
    var now = 0.0;
    for (final at in s.instants) {
      if (at > now) {
        await tester.pump(Duration(milliseconds: ((at - now) * 1000).round()));
        now = at;
      }
      c.add(
        await lookAtWeather(
          tester,
          pills: true,
          cards: s.cards,
          prefixes: s.prefixes,
          isLayer: isSeasonPainter,
          pieceReach: true,
          texts: true,
          byPainter: true,
        ),
        at,
        bare[s.name],
        s.barTop?.call(tester),
      );
    }
    if (c.controls.isEmpty) {
      blind.add('${s.name} / $wear: no control was found on the screen');
    }
    cases.add(c);
    if (_trace) {
      // ignore: avoid_print
      print(
        '${c.clean ? 'clean' : 'FAULT'} ${c.line} | ${c.fallLine} '
        '| ink ${c.inkBy}',
      );
    }
    if (_shots != null && !c.clean) await save('${s.name} ${wear.name}');
  }

  /// The screen [s] bare, for its picture, then under each of [wears].
  /// [reach] brings the screen back when a change rebuilt it from its first
  /// step.
  Future<void> underEvery(
    _Screen s,
    List<_Wear> wears, {
    Future<void> Function()? reach,
  }) async {
    for (final wear in [_bare, ...wears]) {
      await put(wear);
      if (reach != null && !s.mustShow.every(has)) {
        await reach();
        await tester.pump(const Duration(milliseconds: 400));
      }
      if (identical(wear, _bare)) {
        if (s.mustShow.every(has)) bare[s.name] = await picture();
      } else {
        await judge(s, wear);
      }
    }
  }

  /// Fails with every fault, and with every case that passed for nothing:
  /// a screen that never showed, a season of [seasons] that drew nothing on
  /// any screen, a Heat of [heats] whose embers drew nothing.
  void verdict({
    required Iterable<TowerSeason> seasons,
    required Iterable<int> heats,
  }) {
    final nothing = <String>[...blind];
    // The embers' painters are those of the cases with no season.
    final ember = {
      for (final c in cases)
        if (c.wear.season == null) ...c.inkBy.keys,
    };
    for (final heat in heats) {
      final of = cases.where(
        (c) => c.wear.season == null && c.wear.heat == heat,
      );
      if (of.isEmpty) {
        nothing.add('Heat $heat: no case was run');
      } else if (!of.any((c) => c.inkBy.values.any((ink) => ink > 0))) {
        nothing.add(
          'Heat $heat: NOTHING DRAWN. No ember painter laid any '
          'ink on ${of.map((c) => c.screen).toSet().join(', ')}. If the '
          'embers are drawn another way now, teach '
          'test/support/weather_layers.dart to find them '
          '(isSeasonPainter).',
        );
      }
    }
    for (final season in seasons) {
      final of = cases.where((c) => c.wear.season == season);
      if (of.isEmpty) {
        nothing.add('${season.name}: no case was run');
      } else if (!of.any(
        (c) =>
            c.inkBy.entries.any((e) => !ember.contains(e.key) && e.value > 0),
      )) {
        nothing.add(
          '${season.name}: NOTHING DRAWN. No season painter laid '
          'any ink on ${of.map((c) => c.screen).toSet().join(', ')} '
          '(painters seen: ${of.expand((c) => c.inkBy.keys).toSet()}). If '
          'the season is drawn another way now, teach '
          'test/support/weather_layers.dart to find it (isSeasonPainter).',
        );
      }
    }
    final settled = [
      for (final c in cases)
        if (c.body.isNotEmpty || c.text.isNotEmpty) c.line,
    ];
    final washed = [
      for (final c in cases)
        for (final f in c.washFaults)
          '${c.screen} / ${c.wide.join('+')} at +${c.washAt} s: $f',
    ];
    final crossed = [
      for (final c in cases)
        if (c.crossFaults.isNotEmpty) c.crossLine,
    ];
    if ([nothing, settled, washed, crossed].every((l) => l.isEmpty)) return;
    fail(
      [
        if (settled.isNotEmpty)
          'A season accent settles on the Tower\'s controls or covers their '
              'text (the leaf over a card\'s title, the one on the Take '
              'button). What belongs to one piece (a settled leaf or petal, '
              'the frost) may lie on no button, card or pill, and on no text '
              'of one:\n${settled.join('\n')}',
        if (washed.isNotEmpty)
          'What falls over the whole screen washes it (the caps of '
              'support/weather_wash.dart: '
              '${(weatherWashScreenCap * 100).round()}% of the screen, '
              '${(weatherWashBarCap * 100).round()}% of the controls, a slab '
              'of $weatherWashSlabRows rows):\n${washed.join('\n')}',
        if (crossed.isNotEmpty)
          'The season\'s fall crosses the controls\' texts (the leaf over a '
              'card\'s title, "?ake" for Take). A leaf, a petal or a blossom '
              'may pass over a control\'s body, never over its words:\n'
              '${crossed.join('\n')}',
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
  final live = towerSeasonsLive;
  addTearDown(() {
    towerSkyOverride = null;
    towerSeasonOverride = null;
    towerSeasonsLive = live;
    InkWeatherStore.reset();
  });
  return _Rig(tester);
}

void main() {
  // The leaves are off in the game since v2.10.391; this file judges them,
  // so it turns them back on.
  towerSeasonLeavesOn = true;
  // The seasons' pictures are decoded once and kept (InkSeasonSprites): read
  // here, outside any test, or the second test of the file would wait for
  // ever on pictures asked for inside the first one's clock.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final season in TowerSeason.values) {
      await InkSeasonLayer.preload(season);
    }
  });

  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  test('every season and every Heat that draws embers has its cases', () {
    expect(
      towerSeasonsLive,
      isTrue,
      reason: 'the seasons are off: this guard would judge nothing',
    );
    for (final season in TowerSeason.values) {
      expect(
        _floorWears.where((w) => w.season == season && !w.fog),
        isNotEmpty,
        reason: 'TowerSeason.${season.name} has no case under a clear sky',
      );
      expect(
        _floorWears.where((w) => w.season == season && w.fog),
        isNotEmpty,
        reason: 'TowerSeason.${season.name} has no case under fog',
      );
      expect(
        _arrivalWears.where((w) => w.season == season),
        isNotEmpty,
        reason: 'TowerSeason.${season.name} has no arrival case',
      );
    }
    // Every count of sparks the Heat gives, a wider look than the table's.
    final counts = {
      for (var heat = 0; heat <= towerHeatMax + 8; heat++)
        if (towerEmberCount(heat) > 0) towerEmberCount(heat),
    };
    expect(
      _emberHeats.keys.toSet(),
      counts,
      reason: 'a count of embers this guard has no Heat for',
    );
    expect(counts, isNotEmpty, reason: 'no Heat draws an ember');
    for (final wears in [_floorWears, _arrivalWears, _fightWears]) {
      for (final heat in _emberHeats.values) {
        expect(
          wears.where((w) => w.heat == heat),
          isNotEmpty,
          reason: 'Heat $heat has no case',
        );
      }
    }
    // Under both skies the season is worn (the guard forces no other).
    for (final wear in _floorWears) {
      expect(towerSeasonFits(wear.sky), isTrue);
    }
  });

  testWidgets(
    'the landing: no accent settles on the Fight button, the tabs and '
    'the pills, none over a text',
    (tester) async {
      final r = await _rig(tester);
      await r.boot(guardFogLanding());
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      await r.underEvery(
        const _Screen('landing', ['tower_fight']),
        _floorWears,
      );
      r.verdict(seasons: TowerSeason.values, heats: _emberHeats.values);
    },
  );

  testWidgets('the door and the Marks shop wear no season: nothing on them', (
    tester,
  ) async {
    final r = await _rig(tester);
    const wear = _Wear(TowerSeason.autumn, false, 0);
    await r.boot(guardFogLanding(), wear: _Wear(wear.season, false, _hot));
    final worn = _Wear(wear.season, false, _hot);
    const looks = <double>[0, 1, 3];
    await r.judge(
      const _Screen('door', ['tower_continue'], settle: 45, instants: looks),
      worn,
    );
    expect(await r.tap('tower_marks_button', rounds: 10), isTrue);
    await r.judge(
      const _Screen(
        'marks shop',
        ['tower_marks_tab_0'],
        settle: 45,
        instants: looks,
      ),
      worn,
    );
    r.verdict(seasons: const [], heats: const []);
  });

  testWidgets(
    'the pouches, the reward cards and Take: no accent settles on them, '
    'none over a text',
    (tester) async {
      final r = await _rig(tester);
      await r.boot(guardWon(guardClimb(3), 4));
      expect(await r.tap('tower_continue', rounds: 12), isTrue);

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

      await toPouches();
      await r.underEvery(
        const _Screen('pouches', ['tower_pouch_0', 'tower_pouch_1']),
        _floorWears,
        reach: toPouches,
      );
      await toCards();
      await r.underEvery(
        const _Screen('reward cards', [
          'tower_card_0',
          'tower_card_1',
          'tower_take',
        ]),
        _floorWears,
        reach: toCards,
      );
      await toPicked();
      await r.underEvery(
        const _Screen('reward card picked', [
          'tower_card_0',
          'tower_card_detail',
          'tower_take',
        ]),
        _floorWears,
        reach: toPicked,
      );

      // A hand with a rare card: its title and its words under the fall.
      final rare = guardRareHand();
      expect(rare.offer.first.kind, TowerRewardKind.gear);
      await r.boot(rare);
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      await r.underEvery(
        const _Screen('rare hand', ['tower_card_0', 'tower_card_1']),
        [
          for (final wear in _floorWears)
            if (wear.season != null) wear,
        ],
      );
      r.verdict(seasons: TowerSeason.values, heats: _emberHeats.values);
    },
  );

  testWidgets(
    'a door fork, the store and an event card: no accent settles on the '
    'doors, the goods and the card, none over a text',
    (tester) async {
      towerDoorsOverride = true;
      addTearDown(() => towerDoorsOverride = null);
      final r = await _rig(tester);
      await r.boot(guardFork(0, const ['shrine', 'cache', 'parley']));
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      await r.underEvery(
        const _Screen('door fork', [
          'tower_door_0',
          'tower_door_1',
          'tower_door_2',
        ]),
        _floorWears,
      );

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
      await r.underEvery(
        const _Screen(
          'store',
          ['tower_store_menu', 'tower_merchant_leave'],
          cards: {'tower_merchant'},
        ),
        _floorWears,
      );

      final run = guardTestLanding();
      expect(run, isNotNull, reason: 'no floor with a test waiting was found');
      await r.boot(run!);
      expect(await r.tap('tower_continue', rounds: 12), isTrue);
      // The setback's sudden-event card comes first; a tap opens the check.
      expect(await r.tap('tower_event_intro', rounds: 12), isTrue);
      await r.underEvery(
        const _Screen(
          'event card',
          ['tower_event_test'],
          cards: {'tower_event_test'},
        ),
        _floorWears,
      );
      r.verdict(seasons: TowerSeason.values, heats: _emberHeats.values);
    },
  );

  testWidgets(
    'the floor-arrival pop-in: no accent on it, nothing falls too thick '
    'over it',
    (tester) async {
      final r = await _rig(tester);
      const panel = ['tower_arrival_panel', 'tower_arrival_banner'];
      // The pop-in stays 1.5 s: each wear is on from the app's start, and the
      // looks are taken as the pop-in stands (nothing has settled by then).
      for (final wear in [_bare, ..._arrivalWears]) {
        await r.boot(
          guardClimb(5).copyWith(floor: 5),
          wear: wear,
          arrival: true,
        );
        await r.tap('tower_continue', rounds: 2);
        for (var i = 0; i < 25 && !panel.any(r.has); i++) {
          await r.settle(1);
        }
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 250));
        final screen = _Screen(
          'arrival pop-in',
          [panel.firstWhere(r.has, orElse: () => panel.first)],
          cards: panel.toSet(),
          settle: 0,
          instants: const [0, 0.4, 0.8],
        );
        if (identical(wear, _bare)) {
          r.bare[screen.name] = await r.picture();
        } else {
          await r.judge(screen, wear);
        }
      }
      // The fall is seen on the pop-in; what settles and the frost come later
      // (8 s and more), so the winter draws nothing here.
      r.verdict(
        seasons: [
          for (final season in TowerSeason.values)
            if (season != TowerSeason.winter) season,
        ],
        heats: _emberHeats.values,
      );
    },
  );

  testWidgets(
      'a Tower fight wears the embers only: within the caps over its '
      'panels, pills, buttons and dice', (tester) async {
    final r = await _rig(tester);
    const prefixes = ['tower_', 'die_', 'fight_block_', 'foe_die_'];
    const board = _Screen(
      'fight, before the roll',
      ['die_tile_player'],
      prefixes: prefixes,
      barTop: _fightBarTop,
      settle: 0,
    );
    const thrown = _Screen(
      'fight, dice thrown',
      ['die_tile_player'],
      prefixes: prefixes,
      barTop: _fightBarTop,
      settle: 0,
    );
    await r.boot(
      guardClimb(11, events: 0).copyWith(floor: 2),
      fightSeed: 7,
      prefs: const {
        'tower_auto_first_roll': false,
        'combat_dice_speed': 'quad',
      },
    );
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    expect(await r.tap('tower_fight', rounds: 12), isTrue);
    await r.settle(20);
    for (var i = 0; i < 60 && _roll.evaluate().isEmpty; i++) {
      await r.settle(1);
    }
    expect(_roll, findsWidgets, reason: 'the Roll button never came');
    await r.underEvery(board, _fightWears);
    await tester.tap(_roll.first, warnIfMissed: false);
    for (var i = 0; i < 60 && _confirm.evaluate().isEmpty; i++) {
      await r.settle(1);
    }
    expect(_confirm, findsWidgets, reason: 'Confirm never came after a roll');
    await r.underEvery(thrown, _fightWears);
    r.verdict(seasons: const [], heats: _emberHeats.values);
  });
}
