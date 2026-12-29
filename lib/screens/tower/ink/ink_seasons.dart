// The seasons on a Tower floor (UX-2): a light accent of leaves, petals or
// flakes falling over the floor, from Art's sprites (assets/visuals/
// tower_seasons/) and a few code-drawn flakes. A look only: no rule, no number.
//
// - Behind [towerSeasonsLive] (on since v2.10.69: a season for each part of the climb).
// - ONE source of the season: [seasonOfFloor]. Swap that function to change it.
// - A light accent under the floor's weather: nothing on a storm, ash or snow
//   floor (the floor's own fall is already the picture there).
// - Off under reduce motion. One painter, one 30 fps timer, no widgets per
//   particle.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/climate.dart' show WeatherKind;
import '../tower_sky.dart';
import 'ink_frame_time.dart';
import 'ink_weather.dart' show inkWeatherClockOf;

/// The seasons' sprites (Art's), decoded once and shared by the falling layer
/// and the pieces that leaves rest on.
class InkSeasonSprites {
  InkSeasonSprites._();
  static final Map<String, Future<ui.Image>> _cache = {};

  static Future<ui.Image> load(String name) =>
      _cache.putIfAbsent(name, () async {
        final data = await rootBundle.load(
          'assets/visuals/tower_seasons/$name.png',
        );
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      });
}

/// The four seasons.
enum TowerSeason { winter, spring, summer, autumn }

/// Whether the seasons show at all.
bool towerSeasonsLive = true;

/// Whether the leaves and petals fall over the floor and rest on its pieces
/// (off since v2.10.391, the user's note of 19 December: no falling leaves).
/// The code stays; a test may turn them back on. Frost and snow are not
/// leaves: they stay.
bool towerSeasonLeavesOn = false;

/// The season of floor [floor] of a climb, in the order of the year: spring
/// over the Lower Stairs (1 to 10), summer then autumn over the Middle Halls
/// (11 to 15, 16 to 20), winter over the Crown (21 to 30). The only place that
/// decides it.
TowerSeason seasonOfFloor(int floor) {
  final f = towerSeasonOverride;
  if (f != null) return f;
  return floor <= 10
      ? TowerSeason.spring
      : floor <= 15
          ? TowerSeason.summer
          : floor <= 20
              ? TowerSeason.autumn
              : TowerSeason.winter;
}

/// Tests and pictures only: the season of every floor.
@visibleForTesting
TowerSeason? towerSeasonOverride;

/// How far in from the left the falling pieces keep (the floor ladder's
/// column, 40 px, and the half of a leaf).
const double _ladderClear = 64;

/// The area of [size] the fall may be drawn in: all of it but the [hidden]
/// boxes, so a leaf passing a panel slides BEHIND it, edge and all, instead
/// of vanishing when its centre goes in.
Path inkSeasonOpenArea(Size size, List<Rect> hidden) {
  final open = Path()..addRect(Offset.zero & size);
  if (hidden.isEmpty) return open;
  var covered = Path();
  for (final r in hidden) {
    covered = Path.combine(PathOperation.union, covered, Path()..addRect(r));
  }
  return Path.combine(PathOperation.difference, open, covered);
}

/// Where a falling piece at [x] (counted from the ladder's edge) is drawn on a
/// screen [width] wide: always right of the ladder's column, wrapping at the
/// right edge.
double inkSeasonFallX(double x, double width) {
  final room = width - _ladderClear;
  return _ladderClear + ((x % room) + room) % room;
}

/// Whether the sky of a floor takes a season on top.
bool towerSeasonFits(TowerSky sky) =>
    !sky.storm && sky.kind != WeatherKind.ash && sky.kind != WeatherKind.snow;

const Map<TowerSeason, List<String>> _sprites = {
  TowerSeason.autumn: [
    'leaf1',
    'leaf2',
    'leaf3',
    'a_ginkgo',
    'a_elm',
    'a_aspen',
    'a_curled',
    'a_willow',
  ],
  TowerSeason.spring: [
    'petal',
    'sakura2',
    'sakura3',
    'blossom',
    'petal',
    'sakura2',
    's_fresh',
    's_pair',
  ],
  TowerSeason.summer: ['s_fresh', 's_pair', 's_samara', 's_fresh'],
  TowerSeason.winter: [],
};

const Map<TowerSeason, int> _counts = {
  TowerSeason.autumn: 26,
  TowerSeason.spring: 30,
  TowerSeason.summer: 15,
  TowerSeason.winter: 0,
};

class InkSeasonLayer extends StatefulWidget {
  const InkSeasonLayer({super.key, required this.season, this.startAt = 0});

  final TowerSeason season;

  /// Decodes the sprites of [season] ahead (the first fall is then drawn at
  /// once, and a picture does not depend on timing).
  static Future<void> preload(TowerSeason season) async {
    for (final n in _sprites[season]!.toSet()) {
      await InkSeasonSprites.load(n);
    }
  }

  /// Seconds into the fall to start at (pictures).
  final double startAt;

  @override
  State<InkSeasonLayer> createState() => _InkSeasonLayerState();
}

class _InkSeasonLayerState extends State<InkSeasonLayer>
    with InkFrameTime<InkSeasonLayer> {
  Map<String, ui.Image> _images = const {};
  final GlobalKey _layerKey = GlobalKey(debugLabel: 'season_layer');

  @override
  double get frameStartAt => widget.startAt;

  @override
  double get frameMinStep => 0.03;

  /// The boxes of the panels the leaves and petals go behind, in the layer's
  /// own coordinates (none without a weather scope).
  List<Rect> _behind() {
    final clock = inkWeatherClockOf(context);
    final layer = _layerKey.currentContext?.findRenderObject();
    if (clock == null || layer is! RenderBox || !layer.hasSize) {
      return const [];
    }
    return [
      for (final o in clock.occluders)
        if (o.occluderRect() case final r?)
          Rect.fromPoints(
            layer.globalToLocal(r.topLeft),
            layer.globalToLocal(r.bottomRight),
          ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final season = widget.season;
    final names = _sprites[season]!.toSet();
    final out = <String, ui.Image>{};
    await Future.wait([
      for (final n in names) InkSeasonSprites.load(n).then((i) => out[n] = i),
    ]);
    // A season changed under the load (a door climb crosses a season's
    // floors) does not take the other season's pictures.
    if (mounted && widget.season == season) setState(() => _images = out);
  }

  @override
  void didUpdateWidget(InkSeasonLayer old) {
    super.didUpdateWidget(old);
    if (old.season != widget.season) {
      _images = const {};
      _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) => (frameReduce ?? false)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: KeyedSubtree(
              key: _layerKey,
              child: CustomPaint(
                key: Key('tower_season_${widget.season.name}'),
                size: Size.infinite,
                painter: InkSeasonPainter(
                  widget.season,
                  time,
                  _images,
                  behind: _behind,
                ),
              ),
            ),
          ),
        );
}

/// The painter; public so pictures can drive its time by hand.
class InkSeasonPainter extends CustomPainter {
  InkSeasonPainter(this.season, this.time, this.images, {this.behind})
      : super(repaint: time);

  /// The boxes (in this painter's coordinates) that what falls goes behind: a
  /// leaf or a petal inside one is not drawn, as if the panel lay over it.
  final List<Rect> Function()? behind;

  final TowerSeason season;
  final ValueNotifier<double> time;
  final Map<String, ui.Image> images;

  /// The pieces' constants, drawn once per season: the sprite's index in the
  /// season's list, then x, speed, phase, sway, spin, scale (seven numbers).
  static final Map<TowerSeason, Float64List> _tables = {};

  static Float64List _table(TowerSeason season) =>
      _tables.putIfAbsent(season, () {
        final r = math.Random(season.index * 31 + 7);
        final names = _sprites[season]!;
        final n = _counts[season]!;
        final base = switch (season) {
          TowerSeason.autumn => 28.0,
          TowerSeason.spring => 22.0,
          _ => 10.0,
        };
        final t = Float64List(n * 7);
        for (var i = 0; i < n; i++) {
          t[i * 7] = names.isEmpty ? 0 : r.nextInt(names.length).toDouble();
          t[i * 7 + 1] = r.nextDouble();
          t[i * 7 + 2] = base * (0.7 + r.nextDouble() * 0.7);
          t[i * 7 + 3] = r.nextDouble();
          t[i * 7 + 4] = 14 + r.nextDouble() * 22;
          t[i * 7 + 5] = (r.nextDouble() - 0.5) * 2.2;
          t[i * 7 + 6] = r.nextDouble() < 0.5 ? 2.0 : 1.5;
        }
        return t;
      });

  static final Paint _sprite = Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width, h = size.height;
    if (season == TowerSeason.winter) return; // frost on the pieces instead
    final names = _sprites[season]!;
    // Not drawn until every sprite of THIS season is loaded (the map may hold
    // another season's, or be empty).
    if (names.any((n) => !images.containsKey(n))) return;
    final tb = _table(season);
    final summer = season == TowerSeason.summer;
    final span = h + 40;
    final hidden = behind?.call() ?? const <Rect>[];
    canvas.save();
    if (hidden.isNotEmpty) canvas.clipPath(inkSeasonOpenArea(size, hidden));
    for (var i = 0; i < _counts[season]!; i++) {
      final img = images[names[tb[i * 7].toInt()]];
      if (img == null) continue;
      final phase = tb[i * 7 + 3];
      var y = (t * tb[i * 7 + 2] + phase * span) % span;
      if (summer) y = span - y; // summer leaves drift up
      y -= 20;
      // Falling leaves keep off the floor ladder's column on the left.
      final x = tb[i * 7 + 1] * (w - _ladderClear) +
          math.sin(t * 0.9 + phase * 6.2832) * tb[i * 7 + 4] +
          (summer ? t * 6 : 0);
      final px = inkSeasonFallX(x, w);
      canvas.save();
      canvas.translate(px, y);
      canvas.rotate(
        summer
            ? math.sin(t + phase * 6) * 0.6
            : t * tb[i * 7 + 5] + phase * 6.2832,
      );
      canvas.scale(tb[i * 7 + 6]);
      canvas.drawImage(img, Offset(-img.width / 2, -img.height / 2), _sprite);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(InkSeasonPainter old) =>
      old.season != season || old.images != images;
}
