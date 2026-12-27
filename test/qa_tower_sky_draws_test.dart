// QA guard for the user's feedback of 6 December 2026: the sandstorm did not
// show on the Tower's floor screen (floor 11, sky "dust", fall 0.75, summer,
// run seed 583524740).
//
// What was found on main (v2.10.209): the layer IS drawn, too faint to be
// seen. It is built and painted over the content at 55 to 100% opacity;
// nothing hides it, nothing clips it, no threshold on the fall drops it,
// and summer does not take it off (its leaves fall with it). But floor 11
// is plain dust, not a sandstorm: Core's table (tower_weather.dart,
// towerSkyFor) makes a sandstorm of floors 15 and 20 only, and a dust floor
// with no storm wears InkDriftLayer's motes (tower_sky_overlay.dart,
// _layerOf; ink_storm.dart, _DriftPainter's default case): forty squares of
// 2 px, in grey at 25 to 45%, on grey stone. On the floor screen that drift
// changes 0.05% of the picture outside the controls (127 to 144 px), where
// the ash changes 0.12%, the drizzle 0.19%, the rain storm 0.92%, the
// sandstorm 1.37% and the snow 1.58%. The rest of the dust is the sand
// lying on the panels' top edges, which builds up over 40 s. And the
// floor's tag reads "Dust storm" (weather_dust). UX makes the drift clearly
// visible (v2.10.219).
//
// Two rules, in the real app opened from a saved, seeded run on a 360 x 780
// phone with the app's fonts.
//
// A. THE DUST'S DRIFT IS VISIBLE (fails on main: too faint). On the floor
//    screen, for the user's case (the engine's own sky, nothing forced) and
//    for dust at every fall the table deals it with, in every season, the
//    drift changes at least [_dustDriftFloor] of the screen outside the
//    controls, at each of three instants; and it stays within the weather
//    guard's caps (support/weather_wash.dart: 30% of the screen, 5% of the
//    controls, no slab of 20 rows). The caps leave room: 2,400 motes of
//    sand colour change 4.3% of the screen for 4.9% of the controls on the
//    floor screen (4.3% for 4.4% on a door fork, 4.3% for 4.3% on the
//    reward cards).
//
// B. EVERY SKY HAS ITS LAYER (passes on main: the state today, pinned). For
//    every sky the Tower can deal (Core's table over 1,500 seeds and the
//    thirty floors: rain, a rain storm, fog, dust, a sandstorm, ash, snow,
//    clear) at every fall it is dealt with, and for every WeatherKind the
//    table does not deal (cloud), on the floor screen (the landing), a door
//    fork and the reward cards:
//
// 1. Structure. A sky that draws has a weather painter over the whole
//    screen (its air: the drizzle, the motes, the flakes, the storm, the
//    wisp), found by the paint-order walk of support/weather_layers.dart:
//    painted (not offstage, not under a zero opacity, not on a route the
//    theatre skips), of a size, at an opacity above [_leastAlpha].
// 2. The air is seen. Where that painter lays its ink (drawn alone, by its
//    own paint, at the strength it has), outside the controls, the screen's
//    own picture differs from the same screen's picture under a clear sky
//    (same run, same season, same instant of the fall: RepaintBoundary.
//    toImage) by more than 24 of 255, the weather guard's "changed", on at
//    least [_airFloors] pixels: never zero, at each of three instants. A
//    layer painted behind an opaque picture, clipped away or faded to
//    nothing lays ink that changes no pixel, and fails here. (Rule A's
//    share is these pixels over those outside the controls.)
// 3. The sky is seen. The share of the pixels outside the controls that the
//    sky changes (its air and what it lays on the pieces: caps of snow,
//    sand and ash, the rain's drips) is at least [_seenFloor]: half of the
//    least that the skies nobody doubts give on main at their weakest fall
//    (v2.10.245; the landing: rain 0.5 2.65%, snow 1.0 1.38%, a rain storm
//    3.38%; a door fork 0.17, 0.28 and 0.80%; the reward cards 0.22, 0.61
//    and 0.95%).
// 4. A clear sky paints nothing: no weather painter, not one pixel changed
//    (which is also the measure's own noise: zero). An overcast one (cloud)
//    is not a sky of the Tower: the table never deals it, no design under
//    docs/ gives it a look, and the pieces' clock holds it inactive
//    (InkWeatherClock.active). It paints nothing either, and the day the
//    table deals it this guard asks for its look.
//
// The state every case starts from, whatever ran before it (the numbers of
// a case are the same, to the pixel, when its test runs alone, with the
// whole file, or with the tests in another order; each test judges its
// first case again at its end and asks for the same line):
//
// - The screen mounted anew. A frame under a sky of the other tree (snow's
//   scope wraps its child in a Stack: to or from snow, everything under
//   WeatherScope is mounted again) starts the screen, its pieces, the sky's
//   overlay and every moving layer from nothing. Without it the overlay's
//   own clock (tower_sky_overlay.dart, _now: seconds since it was mounted)
//   ran on from case to case, and the drift's strength (towerFallDrift,
//   55 to 100%) was the order's.
// - The pieces 120 s under the case's own sky ([_underSky]: every cap full,
//   the rain's wet through), then 6 s on screen (a storm builds up in 5).
//   The scope's clock is started again from InkWeatherStore, set to 120 s,
//   by a frame of reduce motion; a change of sky alone carries the clock on
//   (ink_weather.dart, WeatherScope._start, keepSeconds), so each case had
//   6 s more than the one before, and the snow's field as many.
// - The clear picture taken the same way (mounted anew, 120 s, 6 s), with
//   the season's leaves when the sky keeps them and without when it takes
//   them off (a storm, ash, snow: towerSeasonFits), so what is counted is
//   the sky's own and not the leaves that went.
// - The seasons' sprites decoded before the app starts, in real time.
//   InkSeasonSprites (ink_seasons.dart, _cache) keeps each load's future
//   for good; one begun inside a test's own clock is never done once that
//   test ends, so a later test in the same file drew no leaves at all, and
//   a test run alone drew them: the same case gave 0.11% with the file and
//   1.20% alone.
//
// QA_SKY_TRACE=1 prints every case; QA_SKY_SHOTS=<dir> saves the pictures of
// the user's case and of every sky on the landing.
import 'dart:async';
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
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/weather_layers.dart';
import 'support/weather_pieces.dart';
import 'support/weather_wash.dart';

const _phone = Size(360, 780);

final _trace = Platform.environment['QA_SKY_TRACE'] == '1';
final _shots = Platform.environment['QA_SKY_SHOTS'];

final TowerData _data = towerDataFromAssets();

/// The user's case.
const int _userSeed = 583524740;
const int _userFloor = 11;

/// A pixel is changed when a channel moves by more than this (of 255): the
/// weather guard's own (support/weather_wash.dart).
const int _changed = 24;

/// The seconds the pieces have been under the sky when a case begins.
const double _underSky = 120;

/// The least opacity of a layer that counts as painted.
const double _leastAlpha = 0.05;

/// Rule A. The least share of the screen outside the controls that the
/// dust's drift must change, on the floor screen, at any instant.
///
/// Set with UX's fix (200 sand motes, `_dustCount` in ink_storm.dart): it
/// gives 0.737 to 0.795% on the floor screen in every season; the floor is
/// two thirds of its least, well above the drizzle (rain at 0.5: 0.194%).
/// Before the fix (v2.10.209) the dust gave 0.042 to 0.055%: too faint, the
/// user's report. The caps leave room up to 4.3%.
const double _dustDriftFloor = 0.005;

/// Rule B3. The least share of the pixels outside the controls a sky that
/// draws must change: half of the least any drawing sky gives on main
/// (v2.10.245) on that screen, from the state the header tells.
const Map<String, double> _seenFloor = {
  'landing': 0.0066, // ash 1.33%; snow gives 1.38%, rain 2.65%
  'door fork': 0.0005, // ash 0.10%; rain gives 0.17%, snow 0.28%
  'reward cards': 0.0011, // rain 0.22%; ash gives 0.32%, snow 0.61%
};

/// Rule B2. The least pixels of its own ink, outside the controls, on which
/// a sky's air must change the picture, at any instant, so no sky gets
/// fainter: half of what it gives on main on the screen where it gives
/// least (the door fork, for every sky). Beside each, the least it gives on
/// main (v2.10.245) on the landing, the door fork and the reward cards.
const Map<String, int> _airFloors = {
  'rain': 103, // 503, 206, 359
  'storm': 474, // 2464, 948, 1733
  'fog': 8378, // 42430, 16756, 41227
  'dust': 451, // 2051, 902, 1539 (UX's 200 motes, v2.10.219)
  'sandstorm': 772, // 3604, 1545, 2180
  'ash': 60, // 325, 121, 188
  'snow': 163, // 3619, 327, 1158
};

// ---------------------------------------------------------------------------
// The skies.

String _name(TowerSky sky) =>
    '${towerSkyKeyOf(sky)} ${sky.fall.toStringAsFixed(2)}';

/// Every sky Core's table deals over [seeds] seeds and the thirty floors, at
/// every fall it deals it with, by name ('dust 0.75', 'sandstorm 1.00').
Map<String, TowerSky> _dealt({int seeds = 1500}) {
  final out = <String, TowerSky>{};
  for (var seed = 1; seed <= seeds; seed++) {
    for (var floor = 1; floor <= 30; floor++) {
      final sky = towerSkyFor(seed, floor);
      out.putIfAbsent(_name(sky), () => sky);
    }
  }
  return Map.fromEntries(
      out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}

final Map<String, TowerSky> _dealtSkies = _dealt();

/// What a kind must do on the screen: draw, or paint nothing. A kind with no
/// line here fails the first test.
const Map<WeatherKind, bool> _mustDraw = {
  WeatherKind.clear: false,
  WeatherKind.cloud: false,
  WeatherKind.rain: true,
  WeatherKind.fog: true,
  WeatherKind.dust: true,
  WeatherKind.ash: true,
  WeatherKind.snow: true,
};

/// The skies of the cases: those the table deals, and a sky of every kind it
/// does not (cloud).
final Map<String, TowerSky> _skies = {
  ..._dealtSkies,
  for (final kind in WeatherKind.values)
    if (!_dealtSkies.values.any((s) => s.kind == kind))
      _name(TowerSky(kind)): TowerSky(kind),
};

bool _draws(TowerSky sky) => _mustDraw[sky.kind] ?? true;

/// The picture every sky is compared with.
const TowerSky _clear = TowerSky(WeatherKind.clear);

// ---------------------------------------------------------------------------
// The runs.

// On rules 17, the user's climb's (the floor-by-floor sky: rules 18 deals
// the sky in spells, and the user's floor 11 is clear there).
TowerRun _climb(int seed, {int events = towerEventsLive}) => towerStart(
    seed: seed,
    raceId: 'human',
    professionId: 'warrior',
    events: events,
    rules: 17,
    data: _data);

/// [base] having just won [floor], its hand still to be picked.
TowerRun _won(TowerRun base, int floor) {
  final at = base.copyWith(floor: floor);
  final run = at.copyWith(health: towerHeroOf(at, _data).maxHealth);
  return towerAfterFight(run, _data, won: true, healthLeft: run.health);
}

/// The landing of fork [k] with [doors] dealt.
TowerRun _fork(int k, List<String> doors) => towerDealDoors(
    _climb(5).copyWith(
        floor: towerForkFloors[k] + 1,
        crest: towerForkFloors[k],
        doorOffer: doors,
        health: 15,
        coins: 60),
    data: _data);

// ---------------------------------------------------------------------------
// The measure.

/// What a sky did to a screen at one instant.
class _Seen {
  _Seen(this.seen, this.air, this.ink, this.open, this.free, this.seenFree,
      this.wide, this.pieces, this.wash);

  /// What the layers over the whole screen do to the clear picture, by the
  /// weather guard's measure and caps (support/weather_wash.dart).
  final WeatherWash wash;

  /// The share of the screen left to the sky the air changes: outside the
  /// controls and the pieces with their own ground ([free]).
  double get airShare => free == 0 ? 0 : air / free;

  /// The pixels outside the controls the sky changed, and how many there are.
  final int seen, open;

  /// Of those, the pixels on no piece with its own ground, and the changed
  /// ones among them.
  final int free, seenFree;

  /// The pixels outside the controls the sky's air lays ink on, and those of
  /// them where the picture changed.
  final int ink, air;

  /// The painters over the whole screen (with their opacity), and the
  /// pieces' own.
  final List<String> wide;
  final Set<String> pieces;

  /// Of the whole outside the controls (rain: mostly what it lays on the
  /// pieces), or of the part left to the sky (snow: its flakes, which keep
  /// off the pieces), the larger.
  double get share => free == 0 ? 0 : max(seen / open, seenFree / free);
}

/// One sky on one screen.
class _Case {
  _Case(this.screen, this.sky, this.name, this.season);

  final String screen, name;
  final TowerSky sky;
  final TowerSeason? season;
  final List<_Seen> looks = [];

  double get least => looks.map((l) => l.share).reduce(min);
  int get leastAir => looks.map((l) => l.air).reduce(min);
  double get leastAirShare => looks.map((l) => l.airShare).reduce(min);

  /// The weather guard's caps the sky breaks, at any instant.
  Set<String> get washFaults =>
      {for (final l in looks) ...weatherWashFaults(name, l.wash)};

  String get line {
    String pct(double v) => '${(v * 100).toStringAsFixed(2)}%';
    return '$screen / $name${season == null ? '' : ' / ${season!.name}'}: '
        'seen ${looks.map((l) => pct(l.share)).join(' ')} of the screen '
        'outside the controls; air ${looks.map((l) => '${l.air}').join(' ')} '
        'px changed of ${looks.map((l) => '${l.ink}').join(' ')} px of ink, '
        '${looks.map((l) => (l.airShare * 100).toStringAsFixed(3)).join(' ')}'
        '% of the screen outside the controls; wash: ${looks.last.wash}; '
        'over the screen: '
        '${looks.last.wide.isEmpty ? 'no painter' : looks.last.wide.join(' + ')}'
        '${looks.last.pieces.isEmpty ? '' : '; on the pieces: ${looks.last.pieces.join(' + ')}'}';
  }
}

class _Rig {
  _Rig(this.tester);

  final WidgetTester tester;
  final GlobalKey boundary = GlobalKey();
  final List<_Case> cases = [];
  final List<String> blind = [];

  /// The clear pictures of each screen and season, at the three instants.
  final Map<String, List<Uint8List>> clear = {};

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

  /// The real app with [run] saved, at the Tower's door ([wear] sets what
  /// the pieces have been through, case by case).
  Future<void> boot(TowerRun run) async {
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    InkWeatherStore.reset();
    InkWeatherStore.save('tower', _underSky);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(RepaintBoundary(
        key: boundary,
        child: ProviderScope(key: UniqueKey(), child: const MyApp())));
    await settle(12);
    await tap('menu_tower', rounds: 6);
  }

  Future<Uint8List> picture() async => (await tester.runAsync(() async {
        final box = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await box.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;

  /// The ink of [layers] alone, at the strength they have: premultiplied
  /// RGBA, the screen's size.
  Future<Uint8List> inkOf(List<WeatherLayer> layers) async {
    final w = _phone.width.toInt(), h = _phone.height.toInt();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..clipRect(Offset.zero & _phone);
    for (final l in layers) {
      l.paintOn(canvas, real: true);
    }
    final drawn = recorder.endRecording();
    final bytes = (await tester.runAsync(() async {
      final image = await drawn.toImage(w, h);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
    drawn.dispose();
    return bytes;
  }

  void _rebuild() {
    for (final e in find.byType(TowerNight).evaluate()) {
      e.markNeedsBuild();
    }
  }

  /// Puts [sky] (null: the floor's own) and [season] (null: the floor's own;
  /// [leaves] false: no season at all) on the Tower's screens, from the same
  /// state every time, whatever was worn before (see the header):
  ///
  /// - one frame under another sky, of the other tree (snow's scope wraps
  ///   its child in a Stack, WeatherScope.build: to or from snow everything
  ///   under the scope is mounted anew), so the screen, its pieces, the sky's
  ///   overlay and every layer that moves start again from nothing;
  /// - that frame under reduce motion, and the store set to [_underSky]: the
  ///   scope's clock, which a change of sky alone carries on
  ///   (WeatherScope._start, keepSeconds), starts again from the store when
  ///   reduce motion goes;
  /// - [reach] brings the screen back from its first step;
  /// - then 6 s, in which a storm builds up (5 s).
  Future<void> wear(TowerSky? sky,
      {TowerSeason? season,
      bool leaves = true,
      Future<void> Function()? reach}) async {
    final snow = (sky ?? towerSkyFor(_userSeed, _userFloor, rules: 17)).kind ==
        WeatherKind.snow;
    towerSeasonOverride = season;
    towerSeasonsLive = leaves;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    towerSkyOverride =
        TowerSky(snow ? WeatherKind.cloud : WeatherKind.snow, fall: 0.123);
    _rebuild();
    await tester.pump();
    InkWeatherStore.reset();
    InkWeatherStore.save('tower', _underSky);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    towerSkyOverride = sky;
    _rebuild();
    await tester.pump();
    if (reach != null) await reach();
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// Three looks at the screen, 700 ms apart: its picture, what the walk
  /// finds, and the ink of the painters over the whole screen, all at that
  /// instant.
  Future<List<(Uint8List, WeatherLook, List<WeatherLayer>, Uint8List?)>>
      _instants() async {
    final out = <(Uint8List, WeatherLook, List<WeatherLayer>, Uint8List?)>[];
    for (var i = 0; i < 3; i++) {
      if (i > 0) await tester.pump(const Duration(milliseconds: 700));
      final pic = await picture();
      final look = await lookAtWeather(tester, pills: true);
      final wide = [
        for (final l in look.layers)
          if (l.wide && l.alpha >= _leastAlpha) l
      ];
      out.add((pic, look, wide, wide.isEmpty ? null : await inkOf(wide)));
    }
    return out;
  }

  /// The case of [sky] (null: the floor's own, told as [name]) on [screen],
  /// which [mustShow] says is there; [reach] brings the screen back when a
  /// change of sky rebuilt it from its first step (the snow's layer is
  /// another tree).
  Future<_Case?> judge(String screen, List<String> mustShow, TowerSky? sky,
      {String? name,
      TowerSeason? season,
      Future<void> Function()? reach,
      String? shot,
      bool record = true}) async {
    final worn = sky ?? towerSkyFor(_userSeed, _userFloor, rules: 17);
    // A storm, ash and snow take the season's leaves off (towerSeasonFits):
    // their clear picture has none either, so what is counted is the sky's
    // own, not the leaves that went.
    final leaves = towerSeasonFits(worn);
    final key = '$screen/${season?.name}/${leaves ? 'leaves' : 'bare'}';
    Future<bool> put(TowerSky? s) async {
      await wear(s, season: season, leaves: leaves, reach: reach);
      return mustShow.every(has);
    }

    if (record) {
      first ??= () => judge(screen, mustShow, sky,
          name: name, season: season, reach: reach, record: false);
    }

    if (!clear.containsKey(key)) {
      if (!await put(_clear)) {
        blind.add('$key: the screen is not there under a clear sky '
            '(no ${mustShow.where((k) => !has(k)).toList()})');
        return null;
      }
      final first = await _instants();
      clear[key] = [for (final (p, _, _, _) in first) p];
      if (shot != null) await save('${shot}_clear', first.first.$1);
    }
    final c = _Case(screen, worn, name ?? _name(worn), season);
    if (!await put(sky)) {
      blind.add('${c.screen} / ${c.name}: the screen is not there '
          '(no ${mustShow.where((k) => !has(k)).toList()})');
      return null;
    }
    final w = _phone.width.toInt(), h = _phone.height.toInt();
    final instants = await _instants();
    for (var i = 0; i < instants.length; i++) {
      final (pic, look, wide, ink) = instants[i];
      final base = clear[key]![i];
      // The controls' faces: the weather guard's own targets.
      final mask = Uint8List(w * h);
      for (final t in look.targets) {
        final f = t.face;
        for (var y = max(0, f.top.floor()); y < min(h, f.bottom.ceil()); y++) {
          mask.fillRange(y * w + max(0, f.left.floor()),
              y * w + min(w, f.right.ceil()), 1);
        }
      }
      // And the pieces with their own ground: no weather falls on them any
      // more (the user's rule, #1842 b: words and buttons above it), so the
      // air's share is of the screen left to the sky; the least share stays.
      // What the sky lays on the pieces (rule B3) still counts them.
      final own = Uint8List.fromList(mask);
      final walk = PaintWalk(tester.binding.renderViews.first);
      for (final r in seenPieces(tester, walk)) {
        for (var y = max(0, r.top.floor()); y < min(h, r.bottom.ceil()); y++) {
          own.fillRange(y * w + max(0, r.left.floor()),
              y * w + min(w, r.right.ceil()), 1);
        }
      }
      var seen = 0, open = 0, free = 0, seenFree = 0, inked = 0, air = 0;
      for (var p = 0, b = 0; p < w * h; p++, b += 4) {
        if (mask[p] == 1) continue;
        open++;
        if (own[p] == 0) free++;
        final d = max(
            (pic[b] - base[b]).abs(),
            max((pic[b + 1] - base[b + 1]).abs(),
                (pic[b + 2] - base[b + 2]).abs()));
        if (d > _changed) {
          seen++;
          if (own[p] == 0) seenFree++;
        }
        if (own[p] == 0 && ink != null && ink[b + 3] >= weatherInkAlpha) {
          inked++;
          if (d > _changed) air++;
        }
      }
      c.looks.add(_Seen(
          seen,
          air,
          inked,
          open,
          free,
          seenFree,
          [for (final l in wide) '${l.name} at ${(l.alpha * 100).round()}%'],
          {
            for (final l in look.layers)
              if (!l.wide) l.name
          },
          // The weather guard's own: the layers over the screen, alone, over
          // the clear picture; the controls' faces are its action bar.
          weatherWash(base, weatherOver(base, look.wash), w, h,
              (x, y) => mask[y * w + x] == 1)));
      if (shot != null && i == 0) await save('${shot}_${c.name}', pic);
    }
    if (!record) return c;
    _firstCase ??= c;
    cases.add(c);
    // ignore: avoid_print
    if (_trace) print(c.line);
    return c;
  }

  /// The first case of this rig, to be judged again ([sameAgain]).
  Future<_Case?> Function()? first;
  _Case? _firstCase;

  /// The guard's own check: the first case, judged again after all the
  /// others, gives the same numbers to the pixel (no case leaves anything
  /// to the next).
  Future<void> sameAgain() async {
    final again = await first!();
    final was = _firstCase!;
    first = null;
    _firstCase = null;
    expect(again?.line, was.line,
        reason: 'the first case, judged again at the end of the test, does '
            'not give the same numbers: a case leaves something to the next '
            '(see the header: the state every case starts from)');
  }

  Future<void> save(String name, Uint8List rgba) async {
    final dir = _shots;
    if (dir == null) return;
    await tester.runAsync(() async {
      final done = Completer<ui.Image>();
      ui.decodeImageFromPixels(rgba, _phone.width.toInt(),
          _phone.height.toInt(), ui.PixelFormat.rgba8888, done.complete);
      final image = await done.future;
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      Directory(dir).createSync(recursive: true);
      File('$dir/${name.replaceAll(RegExp('[^A-Za-z0-9_.]+'), '_')}.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  /// Rule A. Fails with every dust sky whose drift is too faint on the
  /// screen, or over the weather guard's caps.
  void dustVerdict() {
    final faults = <String>[...blind];
    for (final c in cases) {
      if (c.sky.kind != WeatherKind.dust) continue;
      final why = <String>[
        if (c.leastAirShare < _dustDriftFloor)
          'TOO FAINT: its drift changes '
              '${(c.leastAirShare * 100).toStringAsFixed(3)}% of the screen '
              'outside the controls, under the floor of '
              '${(_dustDriftFloor * 100).toStringAsFixed(2)}%',
        for (final f in c.washFaults) 'OVER A CAP: $f',
      ];
      if (why.isNotEmpty) faults.add('${why.join('; ')}\n    ${c.line}');
    }
    if (faults.isEmpty) return;
    fail('The dust does not show enough on the Tower\'s floor screen (the '
        'user\'s feedback of 6 December 2026: the sandstorm did not show; '
        'floor 11, dust, fall 0.75, summer, seed $_userSeed). Its drift must '
        'change at least ${(_dustDriftFloor * 100).toStringAsFixed(2)}% of '
        'the screen outside the controls (_dustDriftFloor), within the '
        'weather guard\'s caps (${(weatherWashScreenCap * 100).round()}% of '
        'the screen, ${(weatherWashBarCap * 100).round()}% of the controls, '
        'no slab of $weatherWashSlabRows rows):\n${faults.join('\n')}');
  }

  /// Rule B. Fails with every sky that does not show, and every case that
  /// could not be judged.
  void verdict() {
    final faults = <String>[...blind];
    for (final c in cases) {
      final why = <String>[];
      if (!_draws(c.sky)) {
        if (c.looks.any((l) => l.seen > 0)) {
          why.add('paints something (it must paint nothing)');
        }
        if (c.looks.any((l) => l.wide.isNotEmpty || l.pieces.isNotEmpty)) {
          why.add('has a weather painter');
        }
      } else {
        final key = towerSkyKeyOf(c.sky);
        final floor = _seenFloor[c.screen]!;
        final airFloor = _airFloors[key];
        if (c.looks.any((l) => l.wide.isEmpty)) {
          why.add('NO LAYER: no weather painter over the whole screen is '
              'painted (offstage, zero opacity, no size, or not built)');
        }
        if (c.leastAir == 0) {
          why.add('NOT SEEN: where its layer lays ink the picture is the '
              'clear sky\'s (behind something opaque, clipped away or too '
              'faint to change a pixel by more than $_changed of 255)');
        } else if (airFloor == null) {
          why.add('no floor for the air of "$key" in _airFloors');
        } else if (c.leastAir < airFloor) {
          why.add('TOO FAINT: its air changes ${c.leastAir} px, under the '
              'floor of $airFloor px');
        }
        if (c.least < floor) {
          why.add('TOO LITTLE: it changes '
              '${(c.least * 100).toStringAsFixed(2)}% of the screen outside '
              'the controls, under the floor of '
              '${(floor * 100).toStringAsFixed(2)}%');
        }
      }
      if (why.isNotEmpty) faults.add('${why.join('; ')}\n    ${c.line}');
    }
    if (faults.isEmpty) return;
    fail('A sky of the Tower does not show on the screen (the user\'s '
        'feedback of 6 December 2026: the sandstorm did not show on the '
        'floor screen; floor 11, dust, fall 0.75, summer, seed $_userSeed). '
        'Every sky paints its layer, over the whole screen, where it can be '
        'seen:\n${faults.join('\n')}');
  }
}

Future<_Rig> _rig(WidgetTester tester) async {
  await tester.runAsync(loadAppFonts);
  mockTts();
  usePhone(tester, _phone);
  addTearDown(() => towerSkyOverride = null);
  addTearDown(() => towerSeasonOverride = null);
  addTearDown(() => towerSeasonsLive = true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  addTearDown(InkWeatherStore.reset);
  // The seasons' sprites, decoded here in real time: InkSeasonSprites keeps
  // each load's future for good, and a load begun inside a test's own clock
  // that the test ends before is never done, in that test or the next.
  await tester.runAsync(() async {
    for (final season in TowerSeason.values) {
      await InkSeasonLayer.preload(season);
    }
  });
  return _Rig(tester);
}

void main() {
  // The leaves are off in the game since v2.10.391; this file judges them,
  // so it turns them back on.
  towerSeasonLeavesOn = true;
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  test('every sky the Tower can deal, at every fall, has its case', () {
    for (final kind in WeatherKind.values) {
      expect(_mustDraw.containsKey(kind), isTrue,
          reason: 'WeatherKind.${kind.name} has no case in this guard: say in '
              '_mustDraw whether it draws, and give it its floors');
      expect(_skies.values.any((s) => s.kind == kind), isTrue);
    }
    for (final sky in _skies.values) {
      if (!_draws(sky)) continue;
      expect(_airFloors.containsKey(towerSkyKeyOf(sky)), isTrue,
          reason: 'the sky "${towerSkyKeyOf(sky)}" has no floor in '
              '_airFloors');
    }
    // What the table deals today; a new sky or a new fall gets its case by
    // itself, and is told here.
    expect(
        _dealtSkies.keys.toSet(),
        {
          'ash 0.75',
          'ash 1.00',
          'clear 0.50',
          // v2.10.266 (rules 18, the weather in spells): the Middle Halls
          // have clear floors too; clear draws nothing.
          'clear 0.75',
          'clear 1.00',
          'dust 0.75',
          'fog 0.50',
          'fog 0.75',
          'rain 0.50',
          'sandstorm 1.00',
          'snow 1.00',
          'storm 1.00',
        },
        reason: 'Core\'s table deals other skies or falls than this guard '
            'was written for: check their floors');
    // An overcast sky has no look: the table must not deal it.
    expect(_dealtSkies.values.any((s) => s.kind == WeatherKind.cloud), isFalse,
        reason: 'the table deals an overcast sky, which paints nothing: it '
            'needs a look (UX), then a floor here');
    // The user's floor: plain dust at 0.75, in summer; a sandstorm is floors
    // 15 and 20's.
    final sky = towerSkyFor(_userSeed, _userFloor, rules: 17);
    expect(_name(sky), 'dust 0.75');
    expect(seasonOfFloor(_userFloor), TowerSeason.summer);
    expect(towerSeasonFits(sky), isTrue);
  });

  testWidgets(
      'rule A, the user\'s case: seed 583524740, floor 11, its own sky (dust '
      '0.75) in summer; the dust\'s drift is visible on the floor screen',
      (tester) async {
    final r = await _rig(tester);
    final run = _climb(_userSeed).copyWith(floor: _userFloor);
    await r.boot(run);
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    // Nothing forced: the engine's sky, the floor's season.
    expect(towerSkyOverride, isNull);
    expect(towerSeasonOverride, isNull);
    final c = await r.judge('landing', const ['tower_fight'], null,
        name: 'its own sky '
            '(${_name(towerSkyOf(run.seed, run.floor, rules: run.rules))})',
        shot: 'user_case');
    expect(c, isNotNull);
    expect(towerSkyOverride, isNull);
    expect(find.byKey(const Key('tower_season_summer')), findsOneWidget,
        reason: 'the summer\'s leaves are not on the floor screen');
    // The layer is there and seen (rule B), then: is it enough (rule A).
    await r.sameAgain();
    r.verdict();
    r.dustVerdict();
  });

  testWidgets(
      'rule A: dust at every fall the table deals, in every season; its '
      'drift is visible on the floor screen, within the weather guard\'s caps',
      (tester) async {
    final r = await _rig(tester);
    await r.boot(_climb(_userSeed).copyWith(floor: _userFloor));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    // Plain dust at each fall, and the sandstorm (dust with a storm).
    final sands = [
      for (final s in _skies.values)
        if (s.kind == WeatherKind.dust) s
    ];
    expect(sands.map(towerSkyKeyOf).toSet(), {'dust', 'sandstorm'});
    for (final season in TowerSeason.values) {
      for (final sky in sands) {
        await r.judge('landing', const ['tower_fight'], sky, season: season);
      }
    }
    expect(r.cases.length, TowerSeason.values.length * sands.length);
    await r.sameAgain();
    r.verdict();
    r.dustVerdict();
  });

  testWidgets('rule B, the floor screen: every sky at every fall has its layer',
      (tester) async {
    final r = await _rig(tester);
    await r.boot(_climb(_userSeed).copyWith(floor: _userFloor));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    for (final sky in _skies.values) {
      await r.judge('landing', const ['tower_fight'], sky, shot: 'landing');
    }
    await r.sameAgain();
    r.verdict();
    expect(r.cases.length, _skies.length);
  });

  testWidgets(
      'rule B, a door fork and the reward cards: every sky at every fall has '
      'its layer', (tester) async {
    towerDoorsOverride = true;
    addTearDown(() => towerDoorsOverride = null);
    final r = await _rig(tester);
    await r.boot(_fork(0, const ['shrine', 'cache', 'parley']));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    for (final sky in _skies.values) {
      await r.judge('door fork',
          const ['tower_door_0', 'tower_door_1', 'tower_door_2'], sky);
    }
    await r.sameAgain();

    await r.boot(_won(_climb(3), 4));
    expect(await r.tap('tower_continue', rounds: 12), isTrue);
    Future<void> toCards() async {
      if (r.has('loot_sheet_take')) await r.tap('loot_sheet_take', rounds: 10);
      if (!r.has('tower_card_0')) await r.tap('tower_pouch_0');
      if (r.has('tower_pantheon_open')) await r.tap('tower_pantheon_open');
    }

    await toCards();
    for (final sky in _skies.values) {
      await r.judge('reward cards',
          const ['tower_card_0', 'tower_card_1', 'tower_take'], sky,
          reach: toCards);
    }
    await r.sameAgain();
    r.verdict();
    expect(r.cases.length, 2 * _skies.length);
  });
}
