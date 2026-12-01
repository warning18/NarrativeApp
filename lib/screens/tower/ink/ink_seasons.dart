// The seasons on a Tower floor (UX-2): a light accent of leaves, petals or
// flakes falling over the floor, from Art's sprites (assets/visuals/
// tower_seasons/) and a few code-drawn flakes. A look only: no rule, no number.
//
// - Behind [towerSeasonsLive] (off until the user confirms the source).
// - ONE source of the season: [seasonNow]. Swap that function to change it.
// - A light accent under the floor's weather: nothing on a storm, ash or snow
//   floor (the floor's own fall is already the picture there).
// - Off under reduce motion. One painter, one 30 fps timer, no widgets per
//   particle.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/climate.dart' show WeatherKind;
import '../tower_sky.dart';

/// The four seasons.
enum TowerSeason { winter, spring, summer, autumn }

/// Whether the seasons show at all.
bool towerSeasonsLive = false;

/// The season shown now. The only place that decides it: the phone's calendar
/// for now (Northern Hemisphere months).
TowerSeason seasonNow([DateTime? now]) =>
    towerSeasonOverride ?? seasonOfMonth((now ?? DateTime.now()).month);

/// Tests and pictures only: the season of every floor.
@visibleForTesting
TowerSeason? towerSeasonOverride;

/// The season of a calendar [month] (1 to 12), Northern Hemisphere.
TowerSeason seasonOfMonth(int month) => switch (month) {
      12 || 1 || 2 => TowerSeason.winter,
      3 || 4 || 5 => TowerSeason.spring,
      6 || 7 || 8 => TowerSeason.summer,
      _ => TowerSeason.autumn,
    };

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
    'a_willow'
  ],
  TowerSeason.spring: [
    'petal',
    'sakura2',
    'sakura3',
    'blossom',
    'petal',
    'sakura2',
    's_fresh',
    's_pair'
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

const int _winterFlakes = 70;

class InkSeasonLayer extends StatefulWidget {
  const InkSeasonLayer({super.key, required this.season, this.startAt = 0});

  final TowerSeason season;

  /// Decodes the sprites of [season] ahead (the first fall is then drawn at
  /// once, and a picture does not depend on timing).
  static Future<void> preload(TowerSeason season) async {
    for (final n in _sprites[season]!.toSet()) {
      await _InkSeasonLayerState._load(n);
    }
  }

  /// Seconds into the fall to start at (pictures).
  final double startAt;

  @override
  State<InkSeasonLayer> createState() => _InkSeasonLayerState();
}

class _InkSeasonLayerState extends State<InkSeasonLayer> {
  final ValueNotifier<double> _time = ValueNotifier(0);
  Timer? _timer;
  Map<String, ui.Image> _images = const {};
  bool? _reduce;
  static final Map<String, Future<ui.Image>> _cache = {};

  static Future<ui.Image> _load(String n) => _cache.putIfAbsent(n, () async {
        final data =
            await rootBundle.load('assets/visuals/tower_seasons/$n.png');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      });

  @override
  void initState() {
    super.initState();
    _time.value = widget.startAt;
    _loadAll();
  }

  Future<void> _loadAll() async {
    final names = _sprites[widget.season]!.toSet();
    final out = <String, ui.Image>{};
    await Future.wait([
      for (final n in names) _load(n).then((i) => out[n] = i),
    ]);
    if (mounted) setState(() => _images = out);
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduce) return;
    _reduce = reduce;
    _timer?.cancel();
    _timer = null;
    if (!reduce) {
      _timer = Timer.periodic(
          const Duration(milliseconds: 33), (_) => _time.value += 0.033);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => (_reduce ?? false)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: Key('tower_season_${widget.season.name}'),
              size: Size.infinite,
              painter: InkSeasonPainter(widget.season, _time, _images),
            ),
          ),
        );
}

/// The painter; public so pictures can drive its time by hand.
class InkSeasonPainter extends CustomPainter {
  InkSeasonPainter(this.season, this.time, this.images) : super(repaint: time);

  final TowerSeason season;
  final ValueNotifier<double> time;
  final Map<String, ui.Image> images;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width, h = size.height;
    final r = math.Random(season.index * 31 + 7);
    if (season == TowerSeason.winter) {
      final p = Paint()..isAntiAlias = false;
      for (var i = 0; i < _winterFlakes; i++) {
        final x0 = r.nextDouble(), phase = r.nextDouble();
        final sp = 18 + r.nextDouble() * 26;
        final y = (t * sp + phase * h) % h;
        final x = x0 * w + math.sin(t * 0.7 + phase * 6.2832) * 10;
        final big = r.nextDouble() < 0.25;
        p.color = Colors.white.withValues(alpha: big ? 0.95 : 0.7);
        final s = big ? 3.0 : 2.0;
        canvas.drawRect(
            Rect.fromLTWH(
                (x / 2).floorToDouble() * 2, (y / 2).floorToDouble() * 2, s, s),
            p);
      }
      return;
    }
    final names = _sprites[season]!;
    if (images.length < names.toSet().length) return;
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final summer = season == TowerSeason.summer;
    final base = switch (season) {
      TowerSeason.autumn => 28.0,
      TowerSeason.spring => 22.0,
      _ => 10.0,
    };
    final span = h + 40;
    for (var i = 0; i < _counts[season]!; i++) {
      final img = images[names[r.nextInt(names.length)]]!;
      final x0 = r.nextDouble();
      final speed = base * (0.7 + r.nextDouble() * 0.7);
      final phase = r.nextDouble();
      final sway = 14 + r.nextDouble() * 22;
      final spin = (r.nextDouble() - 0.5) * 2.2;
      final scale = r.nextDouble() < 0.5 ? 2.0 : 1.5;
      var y = (t * speed + phase * span) % span;
      if (summer) y = span - y; // summer leaves drift up
      y -= 20;
      final x = x0 * w +
          math.sin(t * 0.9 + phase * 6.2832) * sway +
          (summer ? t * 6 : 0);
      canvas.save();
      canvas.translate(x % w, y);
      canvas.rotate(
          summer ? math.sin(t + phase * 6) * 0.6 : t * spin + phase * 6.2832);
      canvas.scale(scale);
      canvas.drawImage(img, Offset(-img.width / 2, -img.height / 2), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(InkSeasonPainter old) =>
      old.season != season || old.images != images;
}
