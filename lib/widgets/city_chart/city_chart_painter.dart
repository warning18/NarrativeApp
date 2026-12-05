// The city chart drawn (see city_chart.dart): the ground and the sea, the
// blocks and their lots, the avenues, squares and water, the buildings the
// story stands at, the fog over what the party has not found, and -- when
// zoomed in -- the names and the pins of the ways. All in the Map look's
// chart colours.
import 'dart:math' as math;
import 'dart:ui' as ui;
import '../../data/map_art_proto.dart';

import 'package:flutter/foundation.dart'
    show ValueListenable, mapEquals, setEquals;
import 'package:flutter/material.dart';

import '../../data/map_charts.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../journey_banner_pin.dart' show PinBanner, paintBannerPin;
import '../../data/journey_rules.dart' show DayPhase;
import 'city_chart.dart';
import '../../theme/palette.dart';

/// How far in (the view's scale over the fitted one) the lots grow roofs,
/// the buildings their names and the ways their pins.
const double cityChartDetailZoom = 2.0;

/// The parts of the plan a painter draws (see [CityChartPainter.layer]).
enum CityChartLayer { all, base, party }

class CityChartPainter extends CustomPainter {
  CityChartPainter({
    required this.chart,
    required this.palette,
    required this.scale,
    required this.offset,
    required this.fitted,
    this.explored,
    this.hereDistrict,
    this.hereWayId,
    this.partyAt,
    this.goalWayId,
    this.selectedWayId,
    this.services = const [],
    this.selectedServiceId,
    this.rulers = const {},
    this.locked = const {},
    this.holds = const {},
    this.focusDistrict,
    this.numbers = const {},
    this.banners = const {},
    this.bannersDark = true,
    this.pulse = 0,
    this.beat,
    this.layer = CityChartLayer.all,
    this.phase = DayPhase.day,
    this.buildingNames = true,
  }) : super(repaint: beat);

  final CityChart chart;
  final ChartPalette palette;

  /// Canvas = [offset] + plan point * [scale].
  final double scale;
  final Offset offset;

  /// The scale that fits the whole city in the view: [scale] over it is the
  /// zoom the detail rules read.
  final double fitted;

  /// The ids of the districts the party has found; null for all of them.
  final Set<String>? explored;
  final String? hereDistrict;
  final String? hereWayId;

  /// Where the party's mark is while it walks to a way (the host's walk):
  /// over every other rule.
  final Offset? partyAt;
  final String? goalWayId;
  final String? selectedWayId;

  /// The town's service pins (a notice board, the market...), and the one
  /// picked.
  final List<CityChartService> services;
  final String? selectedServiceId;

  /// The ruling clan's colours by district id (see [CityChartRuler]): the
  /// wash and the outline of a ruled district take them.
  final Map<String, CityChartRuler> rulers;

  /// The districts shut by a side quest, and who holds the others.
  final Set<String> locked;
  final Map<String, CityChartHold> holds;

  /// The district being looked at: the others quieten.
  final String? focusDistrict;

  /// A number on a way's pin, by way id (the host's list rows carry it).
  final Map<String, int> numbers;

  /// The ways that hang as a banner (by way id) instead of a round pin: the
  /// Journey's categories (see journey_banner_pin.dart).
  final Map<String, PinBanner> banners;
  final bool bannersDark;

  /// 0 to 1, repeating: the party's mark breathing.
  final double pulse;

  /// The breath itself, when the painter follows it on its own: it is
  /// redrawn on each beat without its widget being rebuilt (a rebuild under
  /// the view's LayoutBuilder lays the view out again and repaints all that
  /// shares its layer). Read in place of [pulse].
  final ValueListenable<double>? beat;
  double get _pulse => beat?.value ?? pulse;

  /// What this painter draws: the whole plan, the plan without the party's
  /// mark (drawn once and kept), or the mark alone (redrawn as it breathes).
  final CityChartLayer layer;

  /// How solid the fog over an unexplored district is: its streets and
  /// blocks show through, its names and pins do not.
  static const double fogAlpha = 0.55;

  /// The part of the day (the world clock): dawn and dusk wash the town in
  /// warm light, night in deep blue with its windows and lanterns lit.
  final DayPhase phase;

  /// Whether the names of the story's buildings are written on the plan (the
  /// district view as places takes them off: a pin's card names its place).
  final bool buildingNames;

  double get zoom => scale / fitted;
  bool get detailed => zoom >= cityChartDetailZoom;

  bool _known(String id) => explored == null || explored!.contains(id);

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  /// The view's size on the screen, as the last paint saw it.
  Size _view = Size.zero;

  @override
  void paint(Canvas canvas, Size size) {
    _view = size;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
    if (layer == CityChartLayer.party) {
      if (MapArtProto.layer != 1) _partyMark(canvas);
      canvas.restore();
      return;
    }
    if (MapArtProto.style != 0) {
      _paintStyled(canvas, size);
      if (MapArtProto.layer == 0) _labels(canvas);
      if (MapArtProto.layer != 1) {
        _services(canvas);
        _pins(canvas);
      }
      canvas.restore();
      return;
    }
    final p = palette;
    final dark = p.land.computeLuminance() < 0.4;
    final ground = _mix(p.land, p.coast, dark ? 0.16 : 0.10);
    final street = dark ? _mix(p.land, p.coast, 0.34) : const Color(0xFFF8F0DB);
    final edge = _mix(p.roofs, p.coast, 0.7);
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    // Hairlines stay a hairline however far out the view is.
    final hair = math.max(0.4, 0.8 / scale);

    // The land and the sea.
    canvas.drawRect(chart.bounds.inflate(4000), fill..color = p.land);
    final rng = math.Random(chart.name.hashCode);
    {
      // Fields and trees outside the wall, quiet.
      final field = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = _mix(p.land, p.coast, 0.35);
      for (var i = 0; i < 70; i++) {
        final x = 560 + rng.nextDouble() * (chart.width - 560);
        final y = rng.nextDouble() * chart.height;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate((rng.nextDouble() - 0.5) * 0.9);
        canvas.drawRect(
            Rect.fromLTWH(
                0, 0, 26 + rng.nextDouble() * 34, 10 + rng.nextDouble() * 12),
            field);
        canvas.restore();
      }
    }
    canvas.drawRect(
        const Rect.fromLTWH(-4000, -4000, 4000, 9000), fill..color = p.sea);
    canvas.drawPath(chart.sea, fill..color = p.sea);
    final wave = stroke
      ..strokeWidth = 1.1
      ..color = p.seaLine;
    for (var k = 0; k < 26; k++) {
      final y = k * 40.0 + 6;
      final x = 5 + rng.nextDouble() * 35;
      canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..relativeQuadraticBezierTo(10, -6, 20, 0)
            ..relativeQuadraticBezierTo(10, 6, 20, 0)
            ..relativeQuadraticBezierTo(10, -6, 20, 0),
          wave);
    }
    canvas.drawPath(chart.ground, fill..color = ground);

    // The blocks' wash, a district each.
    for (final d in chart.districts) {
      final dim = focusDistrict != null && focusDistrict != d.id ? 0.4 : 1.0;
      final ruler = locked.contains(d.id) ? null : rulers[d.id];
      canvas.drawPath(
          d.blocks,
          fill
            ..color = (ruler?.fill ?? d.colour).withValues(
                alpha:
                    ((dark ? 0.13 : 0.16) + (ruler == null ? 0 : 0.07)) * dim +
                        0.02));
      // The ruling clan's outline: a stronger border than the wash alone, so
      // two clans of near colours (Vigil and Giants, Compact and Oni) read
      // apart by their edges and by the name the card gives.
      if (ruler != null && _known(d.id)) {
        canvas.drawPath(
            d.blocks,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = math.max(1.4, 2.4 / scale)
              ..color = ruler.accent.withValues(alpha: 0.85 * dim));
      }
    }

    // A district a side quest keeps shut: shuttered (wave 18): a diagonal
    // hatch over its blocks, a dashed outline, its colour drained.
    for (final d in chart.districts) {
      if (!locked.contains(d.id)) continue;
      final dim = focusDistrict != null && focusDistrict != d.id ? 0.4 : 1.0;
      canvas.drawPath(
          d.blocks, Paint()..color = palette.fog.withValues(alpha: 0.55 * dim));
      canvas.save();
      canvas.clipPath(d.blocks);
      final b = d.blocks.getBounds();
      final hatch = Paint()
        ..strokeWidth = math.max(0.8, 1.4 / scale)
        ..color = palette.label.withValues(alpha: 0.42 * dim);
      final gap = 7 / scale;
      for (var x = b.left - b.height; x < b.right; x += gap) {
        canvas.drawLine(
            Offset(x, b.bottom), Offset(x + b.height, b.top), hatch);
      }
      canvas.restore();
      _dashed(
          canvas,
          d.blocks,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.2, 2 / scale)
            ..color = palette.label.withValues(alpha: 0.75 * dim));
    }

    // Avenues and squares, then the water and its bridges.
    stroke
      ..strokeWidth = hair
      ..color = edge;
    canvas.drawPath(chart.avenues, fill..color = street);
    canvas.drawPath(chart.avenues, stroke);
    canvas.drawPath(chart.squares, fill..color = street);
    canvas.drawPath(chart.squares, stroke);
    // Streets and avenues as lines: an edge, then the road on it.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final r in chart.roads) {
      canvas.drawPath(
          r.path,
          line
            ..strokeWidth = r.width + 1.6
            ..color = edge);
    }
    for (final r in chart.roads) {
      canvas.drawPath(
          r.path,
          line
            ..strokeWidth = r.width
            ..color = street);
    }
    // Rivers and canals.
    for (final r in chart.waterways) {
      canvas.drawPath(
          r.path,
          line
            ..strokeWidth = r.width + 2.4
            ..color = p.coast);
    }
    for (final r in chart.waterways) {
      canvas.drawPath(
          r.path,
          line
            ..strokeWidth = r.width
            ..color = p.river);
    }
    final isles = chart.islands;
    if (isles != null) {
      canvas.drawPath(isles, fill..color = ground);
      canvas.drawPath(
          isles,
          stroke
            ..strokeWidth = 1.2
            ..color = p.coast);
    }
    canvas.drawPath(chart.water, fill..color = p.river);
    canvas.drawPath(
        chart.water,
        stroke
          ..strokeWidth = 1.2
          ..color = p.coast);
    canvas.drawPath(chart.bridges, fill..color = p.coast);

    // The lots: every house.
    for (final d in chart.districts) {
      final dim = focusDistrict != null && focusDistrict != d.id ? 0.55 : 1.0;
      canvas.drawPath(
          d.lots, fill..color = _mix(p.roofs, d.colour, 0.10 * dim + 0.01));
      if (zoom >= 0.9) {
        canvas.drawPath(
            d.lots,
            stroke
              ..strokeWidth = zoom >= 1.6 ? 0.5 : 0.4
              ..color = edge);
      }
      if (zoom >= 1.5) {
        canvas.drawPath(
            d.ridges,
            stroke
              ..strokeWidth = 0.5
              ..color = edge.withValues(alpha: 0.8));
      }
    }

    // The arena.
    canvas.drawPath(chart.arena, fill..color = _mix(p.roofs, p.coast, 0.3));
    canvas.drawPath(
        chart.arena,
        stroke
          ..strokeWidth = 1.2
          ..color = p.coast);
    canvas.drawPath(chart.arenaInner, fill..color = _mix(p.land, p.coast, 0.5));
    canvas.drawPath(
        chart.arenaInner,
        stroke
          ..strokeWidth = 0.8
          ..color = p.coast);

    // The buildings the story stands at.
    for (final b in chart.buildings) {
      if (b.quiet || !b.story) continue;
      final d = chart.districts[b.district];
      canvas.drawPath(b.shape, fill..color = _mix(p.roofs, d.colour, 0.55));
      canvas.drawPath(
          b.shape,
          stroke
            ..strokeWidth = 1.0
            ..color = d.colour);
      if (!b.round && zoom >= 1.5) {
        canvas.drawLine(
            b.ridge.$1,
            b.ridge.$2,
            stroke
              ..strokeWidth = 0.7
              ..color = d.colour.withValues(alpha: 0.8));
      }
    }

    _marks(canvas, fill, stroke, dark);

    // What the party has not found: fog, a dashed outline.
    for (final d in chart.districts) {
      if (_known(d.id)) continue;
      canvas.drawPath(
          d.blocks, fill..color = p.fog.withValues(alpha: fogAlpha));
      // Its buildings stand a little beyond its blocks: fogged too.
      for (final b in chart.buildings) {
        if (chart.districts[b.district].id != d.id) continue;
        canvas.drawPath(
            b.shape, fill..color = p.fog.withValues(alpha: fogAlpha));
        canvas.drawPath(
            b.shape,
            stroke
              ..strokeWidth = 7
              ..color = p.fog.withValues(alpha: fogAlpha));
      }
      _dashed(
          canvas,
          d.blocks,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = d.colour);
    }

    // The wall.
    canvas.drawPath(
        chart.wall,
        stroke
          ..strokeWidth = 4
          ..color = p.coast);
    fill.color = p.coast;
    for (final t in chart.towers) {
      canvas.drawRect(Rect.fromCenter(center: t, width: 10, height: 10), fill);
    }

    // The hour: a wash over the town, and its lights at dusk and night.
    _hour(canvas);

    // Names and pins sit on the plan but are drawn at the screen's size.
    if (MapArtProto.layer == 0) _labels(canvas);
    if (MapArtProto.layer != 1) {
      _services(canvas);
      _pins(canvas);
    }
    canvas.restore();
  }

  /// The town at the hour: nothing by day; a warm thin wash at dawn, a
  /// violet one at dusk, a deep blue one at night. Dusk and night light some
  /// of the windows (most at night) and the lanterns.
  void _hour(Canvas canvas) {
    if (phase == DayPhase.day) return;
    final wash = switch (phase) {
      DayPhase.dawn => Palette.orange68.withValues(alpha: 0.10),
      DayPhase.dusk => Palette.stone39.withValues(alpha: 0.20),
      _ => Palette.blue12.withValues(alpha: 0.42),
    };
    canvas.drawRect(chart.bounds.inflate(4000), Paint()..color = wash);
    if (phase == DayPhase.dawn) return;
    final night = phase == DayPhase.night;
    const warm = Palette.orange74;
    final glow = Paint()..color = warm.withValues(alpha: night ? 0.28 : 0.16);
    final lit = Paint()..color = warm.withValues(alpha: 0.95);
    for (final l in chart.lanterns) {
      canvas.drawCircle(l, night ? 11 : 8, glow);
      canvas.drawCircle(l, 1.8, lit);
    }
    var i = 0;
    for (final b in chart.buildings) {
      if (b.quiet) continue;
      i++;
      // Dusk: one house in three has a light; night: two in three.
      if (!(night ? i % 3 != 0 : i % 3 == 0)) continue;
      if (!_known(chart.districts[b.district].id)) continue;
      canvas.drawRect(
          Rect.fromCenter(
              center: b.at.translate(0, 1), width: 3.6, height: 4.4),
          lit);
    }
  }

  void _marks(Canvas canvas, Paint fill, Paint stroke, bool dark) {
    final p = palette;
    fill.color = chart.districts.isEmpty
        ? p.road
        : chart.districts
            .firstWhere((d) => d.id == 'alleys',
                orElse: () => chart.districts.first)
            .colour
            .withValues(alpha: 0.18);
    for (final l in chart.lanterns) {
      canvas.drawCircle(l, 6, fill);
    }
    fill.color = p.road;
    for (final l in chart.lanterns) {
      canvas.drawCircle(l, 1.5, fill);
    }
    fill.color = _mix(p.roofs, Palette.amber61, 0.7);
    for (final s in chart.stalls) {
      canvas.drawRect(Rect.fromLTWH(s.dx, s.dy, 6, 4), fill);
    }
    fill.color = p.place.withValues(alpha: 0.7);
    for (final (at, angle) in chart.boats) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(angle * math.pi / 180);
      canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 12, height: 3.6), fill);
      canvas.restore();
    }
    for (final t in chart.trees) {
      canvas.drawCircle(t, 5, fill..color = _mix(p.land, p.river, 0.5));
      canvas.drawCircle(
          t,
          5,
          stroke
            ..strokeWidth = 0.6
            ..color = p.coast);
    }
    fill.color = p.coast;
    for (final r in chart.piers) {
      canvas.drawRect(r, fill);
    }
  }

  // ---- The maps' art study (scratch, never merged) ----
  static const Color _ink = Color(0xFF0A0807);
  static final Map<String, ui.Image> _gridCache = {};
  static int gridRenders = 0;

  /// The town in flat colours of the shared palette, every shape closed by
  /// one ink line of [ink] plan units; [aa] off draws it on the pixel grid.
  void _paintFlat(Canvas canvas,
      {required bool aa, required double ink, required double? lotInk}) {
    bool shown(String id) => _known(id) || locked.contains(id);
    Paint f(Color c) => Paint()
      ..color = c
      ..isAntiAlias = aa;
    Paint s(Color c, double w) => Paint()
      ..color = c
      ..isAntiAlias = aa
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.miter;
    Paint l(Color c, double w) => s(c, w)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // The look's flat tones, all from the shared palette.
    final light = palette.land.computeLuminance() > 0.4;
    final shroud = palette.mark == const Color(0xFFB98CF0);
    final Color land,
        sea,
        ground,
        block,
        roof,
        street,
        water,
        wood,
        stone,
        pale;
    if (light) {
      land = const Color(0xFFE8E0C8);
      sea = const Color(0xFFB79C6E);
      ground = const Color(0xFFFAF2DA);
      block = const Color(0xFFCFC4AE);
      roof = const Color(0xFFD6B480);
      street = const Color(0xFFFAF2DA);
      water = const Color(0xFF6896C7);
      wood = const Color(0xFF887051);
      stone = const Color(0xFFA8A194);
      pale = const Color(0xFF7B705A);
    } else if (shroud) {
      land = const Color(0xFF18121C);
      sea = const Color(0xFF000000);
      ground = const Color(0xFF3B3743);
      block = const Color(0xFF28282E);
      roof = const Color(0xFF4E4B47);
      street = const Color(0xFF62687C);
      water = const Color(0xFF464C5A);
      wood = const Color(0xFF7B705A);
      stone = const Color(0xFF8A92A0);
      pale = const Color(0xFF8A92A0);
    } else {
      land = const Color(0xFF28282E);
      sea = const Color(0xFF2C2044);
      ground = const Color(0xFF4E4B47);
      block = const Color(0xFF3B3743);
      roof = const Color(0xFF483634);
      street = const Color(0xFF62687C);
      water = const Color(0xFF2D528A);
      wood = const Color(0xFF887051);
      stone = const Color(0xFF7B705A);
      pale = const Color(0xFF8A92A0);
    }
    canvas.drawRect(chart.bounds.inflate(4000), f(land));
    canvas.drawRect(const Rect.fromLTWH(-4000, -4000, 4000, 9000), f(sea));
    canvas.drawPath(chart.sea, f(sea));
    canvas.save();
    canvas.clipRect(chart.bounds.deflate(1.5 * ink), doAntiAlias: aa);
    canvas.drawPath(chart.sea, s(_ink, ink));
    canvas.restore();
    canvas.drawPath(chart.ground, f(ground));
    canvas.drawPath(chart.ground, s(_ink, ink));
    for (final d in chart.districts) {
      if (!shown(d.id)) continue;
      final shut = locked.contains(d.id);
      final ruler = shut ? null : rulers[d.id];
      final tone = shut
          ? block
          : _mix(block, ruler?.fill ?? d.colour, ruler == null ? 0.22 : 0.40);
      canvas.drawPath(d.blocks, f(tone));
    }
    canvas.drawPath(chart.avenues, f(street));
    canvas.drawPath(chart.squares, f(street));
    for (final r in chart.roads) {
      canvas.drawPath(r.path, l(street, r.width));
    }
    for (final r in chart.waterways) {
      canvas.drawPath(r.path, l(_ink, r.width + 2 * ink));
    }
    for (final r in chart.waterways) {
      canvas.drawPath(r.path, l(water, r.width));
    }
    final isles = chart.islands;
    if (isles != null) {
      canvas.drawPath(isles, f(ground));
      canvas.drawPath(isles, s(_ink, ink));
    }
    canvas.drawPath(chart.water, f(water));
    canvas.drawPath(chart.water, s(_ink, ink));
    canvas.drawPath(chart.bridges, f(wood));
    canvas.drawPath(chart.bridges, s(_ink, ink));
    for (final d in chart.districts) {
      if (!shown(d.id)) continue;
      canvas.drawPath(d.lots, f(roof));
      if (lotInk != null) canvas.drawPath(d.lots, s(_ink, lotInk));
    }
    canvas.drawPath(chart.arena, f(stone));
    canvas.drawPath(chart.arena, s(_ink, ink));
    canvas.drawPath(chart.arenaInner, f(ground));
    canvas.drawPath(chart.arenaInner, s(_ink, ink));
    for (final b in chart.buildings) {
      if (b.quiet || !b.story) continue;
      final d = chart.districts[b.district];
      if (!shown(d.id)) continue;
      canvas.drawPath(b.shape, f(MapArtProto.snap(d.colour)));
      canvas.drawPath(b.shape, s(_ink, ink));
    }
    for (final d in chart.districts) {
      if (shown(d.id)) {
        if (!locked.contains(d.id)) continue;
        canvas.save();
        canvas.clipPath(d.blocks, doAntiAlias: aa);
        final b = d.blocks.getBounds();
        for (var x = b.left - b.height; x < b.right; x += 9 * ink) {
          canvas.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top),
              s(pale.withValues(alpha: 0.45), ink * 0.7));
        }
        canvas.restore();
        _dashed(canvas, d.blocks, s(pale, ink));
        continue;
      }
      canvas.drawPath(d.blocks, f(land));
      _dashed(canvas, d.blocks, s(pale, ink));
    }
    canvas.drawPath(chart.wall, s(_ink, 3 * ink));
    canvas.drawPath(chart.wall, s(stone, ink));
    for (final t in chart.towers) {
      final r = Rect.fromCenter(center: t, width: 5 * ink, height: 5 * ink);
      canvas.drawRect(r, f(stone));
      canvas.drawRect(r, s(_ink, ink));
    }
  }

  void _paintStyled(Canvas canvas, Size size) {
    final fine = zoom >= 1.5;
    if (MapArtProto.style == 2) {
      _paintFlat(canvas,
          aa: true, ink: 1.3 / scale, lotInk: (fine ? 1.0 : 0.6) / scale);
      return;
    }
    const cell = 2.0;
    final w = (size.width / cell).ceil(), h = (size.height / cell).ceil();
    final key = '${chart.name} $w $h ${scale.toStringAsFixed(4)} '
        '${offset.dx.toStringAsFixed(1)} ${offset.dy.toStringAsFixed(1)} '
        '${explored?.length} ${locked.length}';
    var img = _gridCache[key];
    if (img == null) {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.scale(1 / cell);
      c.translate(offset.dx, offset.dy);
      c.scale(scale);
      _paintFlat(c,
          aa: false, ink: cell / scale, lotInk: fine ? cell / scale : null);
      img = rec.endRecording().toImageSync(w, h);
      gridRenders++;
      _gridCache
        ..clear()
        ..[key] = img;
    }
    canvas.save();
    canvas.scale(1 / scale);
    canvas.translate(-offset.dx, -offset.dy);
    canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        Rect.fromLTWH(0, 0, w * cell, h * cell),
        Paint()..filterQuality = FilterQuality.none);
    canvas.restore();
  }

  /// A 16 px pixel mark drawn at 24 px, centred on the canvas's origin.
  void _pixelMark(Canvas canvas, List<String> rows, Map<String, Color> cols) {
    const px = 1.5;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final c = cols[rows[y][x]];
        if (c == null) continue;
        canvas.drawRect(Rect.fromLTWH((x - 8) * px, (y - 8) * px, px, px),
            paint..color = c);
      }
    }
  }

  /// The padlock of a shut district, on a small round plate.
  void _lockGlyph(Canvas canvas, Offset c) {
    if (MapArtProto.style != 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      _pixelMark(canvas, MapArtProto.lock, const {
        '1': _ink,
        '2': Color(0xFFCFC4AE),
        '3': Color(0xFFC4A34A),
      });
      canvas.restore();
      return;
    }
    final p = palette;
    canvas.drawCircle(c, 11, Paint()..color = p.fog.withValues(alpha: 0.9));
    canvas.drawCircle(
        c,
        11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = p.label.withValues(alpha: 0.8));
    canvas.drawArc(
        Rect.fromCenter(center: c + const Offset(0, -2), width: 7, height: 9),
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = p.label);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: c + const Offset(0, 2.5), width: 10, height: 7.5),
            const Radius.circular(1.5)),
        Paint()..color = p.label);
  }

  /// The holder's crest (wave 18): its flag in a ring; the ring is filled
  /// by how firm the hold is, an inner ring by the strongest rival, with a
  /// tick where the rival would take the district.
  void _crest(Canvas canvas, Offset c, CityChartHold h) {
    final p = palette;
    canvas.drawCircle(c, 13, Paint()..color = p.fog.withValues(alpha: 0.9));
    final hold = h.hold;
    if (hold != null) {
      final track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = h.accent.withValues(alpha: 0.28);
      canvas.drawCircle(c, 11, track);
      canvas.drawArc(
          Rect.fromCircle(center: c, radius: 11),
          -math.pi / 2,
          2 * math.pi * hold.clamp(0.0, 1.0),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.butt
            ..color = h.fill);
      if (h.rival > 0 && h.rivalFill != null) {
        canvas.drawArc(
            Rect.fromCircle(center: c, radius: 7.2),
            -math.pi / 2,
            2 * math.pi * h.rival.clamp(0.0, 1.0),
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = h.rivalFill!);
      }
      if (h.flipAt > 0 && h.flipAt < 1) {
        final a = -math.pi / 2 + 2 * math.pi * h.flipAt;
        canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * 5.2,
            c + Offset(math.cos(a), math.sin(a)) * 9.4,
            Paint()
              ..strokeWidth = 1.4
              ..color = p.label);
      }
    } else {
      canvas.drawCircle(
          c,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = h.accent.withValues(alpha: 0.8));
    }
    // The flag: a pole and a pennant in the holder's colours.
    canvas.drawLine(
        c + const Offset(-2.5, -5),
        c + const Offset(-2.5, 5.5),
        Paint()
          ..strokeWidth = 1.4
          ..color = h.accent);
    canvas.drawPath(
        Path()
          ..moveTo(c.dx - 2.5, c.dy - 5)
          ..lineTo(c.dx + 5, c.dy - 2)
          ..lineTo(c.dx - 2.5, c.dy + 1)
          ..close(),
        Paint()..color = h.fill);
    if (h.flipped) {
      // A district that changed hands: a small gold star at the ring.
      final st = c + const Offset(10, -10);
      final star = Path();
      for (var i = 0; i < 10; i++) {
        final a = -math.pi / 2 + i * math.pi / 5;
        final r = i.isEven ? 4.2 : 1.8;
        final q = st + Offset(math.cos(a) * r, math.sin(a) * r);
        i == 0 ? star.moveTo(q.dx, q.dy) : star.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(star..close(), Paint()..color = Palette.goldDark);
    }
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
        d += 9;
      }
    }
  }

  TextPainter _text(String s, double px, Color c,
      {FontWeight w = FontWeight.w600, String family = InkFonts.prose}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              fontFamily: family,
              fontSize: px,
              color: c,
              fontWeight: w,
              letterSpacing: 0.2)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return tp;
  }

  void _labels(Canvas canvas) {
    final p = palette;
    final inv = 1 / scale;
    // The names of the districts on the whole city, kept clear of each other
    // (a small city's districts sit close): each slides down or up by its own
    // height until it finds room (v1.425).
    final placed = <Rect>[];
    for (final d in chart.districts) {
      // A locked district shows its name (a rumour), shuttered.
      final known = _known(d.id) || locked.contains(d.id);
      if (detailed && focusDistrict != d.id) continue;
      var shift = 0.0;
      if (known && focusDistrict == null) {
        final tp = _text(d.name, 12.5, p.place, family: InkFonts.display);
        final w = (tp.width + 14) * inv, h = (tp.height + 8) * inv;
        Rect at(double dy) => Rect.fromCenter(
            center: d.centre + Offset(0, dy * inv), width: w, height: h);
        final step = tp.height + 10;
        for (final dy in [
          0.0,
          step,
          -step,
          2 * step,
          -2 * step,
          3 * step,
          -3 * step,
        ]) {
          if (!placed.any((r) => r.overlaps(at(dy)))) {
            shift = dy;
            break;
          }
        }
        placed.add(at(shift));
      }
      canvas.save();
      canvas.translate(d.centre.dx, d.centre.dy + shift * inv);
      canvas.scale(inv);
      if (!known && MapArtProto.style != 0) {
        _pixelMark(canvas, MapArtProto.unknown,
            {'1': _ink, '2': MapArtProto.snap(d.colour)});
        canvas.restore();
        continue;
      }
      if (!known) {
        final q = _text('?', 26, d.colour,
            w: FontWeight.w800, family: InkFonts.display);
        q.paint(canvas, Offset(-q.width / 2, -q.height / 2));
        canvas.restore();
        continue;
      }
      if (focusDistrict == null) {
        final tp = _text(d.name, 12.5, p.place, family: InkFonts.display);
        final r = RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero,
                width: tp.width + 14,
                height: tp.height + 8),
            const Radius.circular(8));
        canvas.drawRRect(r, Paint()..color = p.fog.withValues(alpha: 0.78));
        canvas.drawRRect(
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2
              ..color = d.colour);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        // Over its name: the padlock of a shut district, or the holder's
        // crest (wave 18).
        final above = Offset(0, -(tp.height / 2 + 15));
        if (locked.contains(d.id)) {
          _lockGlyph(canvas, above);
        } else if (holds[d.id] case final h?) {
          _crest(canvas, above, h);
        }
      }
      canvas.restore();
    }
    if (!detailed) return;
    // Building names, in the district being looked at, kept clear of each
    // other and of the banners (see [nameSpots]).
    for (final spot in nameSpots()) {
      canvas.save();
      canvas.translate(spot.building.at.dx, spot.building.at.dy);
      canvas.scale(inv);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(spot.at.dx - 3, spot.at.dy - 1, spot.text.width + 6,
                  spot.text.height + 2),
              const Radius.circular(4)),
          Paint()..color = p.fog.withValues(alpha: 0.7));
      spot.text.paint(canvas, spot.at);
      canvas.restore();
    }
  }

  /// Where the building names go: each in the first spot clear of the
  /// names placed before it, the banners, the service pins and the view's
  /// edge (under its building, then right, left, a row lower); the way
  /// picked is placed first and keeps its name even where nothing is clear.
  /// A name with no clear spot is left off: the list under the chart names
  /// every way. [size] is the view's size on the screen (the last paint's
  /// when null).
  List<ChartNameSpot> nameSpots({Size? size}) {
    final p = palette;
    final inv = 1 / scale;
    final view = size ?? _view;
    final out = <ChartNameSpot>[];
    if (!detailed) return out;
    final named = <Rect>[
      for (final w in chart.ways)
        if (focusDistrict == null ||
            chart.districts[w.district].id == focusDistrict)
          if (_known(chart.districts[w.district].id))
            () {
              final at = pinAt(w);
              return Rect.fromLTWH(
                  at.dx - 13 * inv, at.dy - 35 * inv, 26 * inv, 38 * inv);
            }(),
    ];
    for (final sv in services) {
      if (serviceShown(sv)) {
        named.add(
            Rect.fromCenter(center: sv.at, width: 24 * inv, height: 24 * inv));
      }
    }
    // The picked way's building goes first.
    String? pickedKey;
    for (final w in chart.ways) {
      if (w.id == selectedWayId) pickedKey = w.building;
    }
    final buildings = [
      ...chart.buildings.where((b) => b.key == pickedKey),
      ...chart.buildings.where((b) => b.key != pickedKey),
    ];
    // What the view shows, in the chart's own units.
    final shown = Rect.fromLTWH(-offset.dx / scale, -offset.dy / scale,
            view.width / scale, view.height / scale)
        .deflate(4 * inv);
    for (final b in buildings) {
      if (!buildingNames || b.quiet || !b.story || b.name.isEmpty) continue;
      final d = chart.districts[b.district];
      if (focusDistrict != null && d.id != focusDistrict) continue;
      if (!_known(d.id)) continue;
      final tp = TextPainter(
        text: TextSpan(
            text: b.name,
            style: TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 11,
                color: p.place,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: 124);
      final w = tp.width + 6, h = tp.height + 2;
      Rect box(Offset c) => Rect.fromLTWH(b.at.dx + (c.dx - 3) * inv,
          b.at.dy + (c.dy - 1) * inv, w * inv, h * inv);
      final picked = b.key == pickedKey;
      Offset? spot;
      Offset? inView;
      for (final c in [
        Offset(-tp.width / 2, 12),
        Offset(15, -h / 2),
        Offset(-15 - tp.width, -h / 2),
        Offset(-tp.width / 2, 12 + h + 2),
        Offset(15, h / 2),
        Offset(-15 - tp.width, h / 2),
      ]) {
        final r = box(c);
        if (!shown.contains(r.topLeft) || !shown.contains(r.bottomRight)) {
          continue;
        }
        inView ??= c;
        if (named.any((o) => o.overlaps(r))) continue;
        spot = c;
        break;
      }
      // The way picked keeps its name: the first spot in view, over a
      // banner if it must.
      if (spot == null && picked) spot = inView;
      if (spot == null) continue;
      named.add(box(spot));
      out.add(ChartNameSpot(b, tp, spot, box(spot)));
    }
    return out;
  }

  /// The icon of a service pin.
  static IconData serviceIcon(String kind) => switch (kind) {
        'notice_board' => Icons.assignment_outlined,
        'market' => Icons.storefront_outlined,
        'tavern' => Icons.local_bar_outlined,
        'temple' => Icons.temple_buddhist_outlined,
        'forge' => Icons.hardware_outlined,
        'harbour' => Icons.anchor,
        _ => Icons.place_outlined,
      };

  /// The pins' half-size on the screen.
  static const double serviceRadius = 11;

  /// Whether the service [s] is on show: in the district looked at, and found.
  bool serviceShown(CityChartService s) {
    if (!detailed) return false;
    if (focusDistrict != null && s.district != focusDistrict) return false;
    return _known(s.district);
  }

  /// The services' pins: a small rounded sign on its square or lot, quieter
  /// than a way's pin, dimmer when nothing opens there yet.
  void _services(Canvas canvas) {
    final p = palette;
    final inv = 1 / scale;
    for (final s in services) {
      if (!serviceShown(s)) continue;
      final picked = s.id == selectedServiceId;
      canvas.save();
      canvas.translate(s.at.dx, s.at.dy);
      canvas.scale(inv);
      final box = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero,
              width: serviceRadius * 2,
              height: serviceRadius * 2),
          const Radius.circular(5));
      // An open service glows at dusk and night.
      if (s.opens && (phase == DayPhase.dusk || phase == DayPhase.night)) {
        canvas.drawCircle(
            Offset.zero,
            serviceRadius + 9,
            Paint()
              ..color = Palette.orange74
                  .withValues(alpha: phase == DayPhase.night ? 0.38 : 0.22));
      }
      canvas.drawRRect(
          box.shift(const Offset(0, 1.5)), Paint()..color = Colors.black26);
      canvas.drawRRect(box,
          Paint()..color = s.opens ? p.fog : p.fog.withValues(alpha: 0.75));
      canvas.drawRRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = picked ? 2.4 : 1.4
            ..color = picked
                ? p.mark
                : s.opens
                    ? p.label
                    : p.label.withValues(alpha: 0.45));
      if (s.kind == 'notice_board') {
        _noticeBoardGlyph(canvas, s.opens);
      } else {
        _serviceIcon(canvas, s, p);
      }
      if (s.badge > 0) _serviceBadge(canvas, s, p);
      canvas.restore();
    }
  }

  /// A small board with notes pinned on it: the notice board's pin.
  void _noticeBoardGlyph(Canvas canvas, bool opens) {
    final a = opens ? 1.0 : 0.5;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 17, height: 14),
            const Radius.circular(1.5)),
        Paint()..color = Palette.orange35a.withValues(alpha: a));
    final note = Paint()..color = Palette.amber84a.withValues(alpha: a);
    canvas.drawRect(const Rect.fromLTWH(-7, -5.5, 6, 5), note);
    canvas.drawRect(const Rect.fromLTWH(0, -5, 6, 4), note);
    canvas.drawRect(const Rect.fromLTWH(-5.5, 0.5, 7, 5), note);
    canvas.drawRect(const Rect.fromLTWH(3, 1, 3, 4), note);
  }

  /// The count on a pin: round, red when something can be claimed.
  void _serviceBadge(Canvas canvas, CityChartService s, ChartPalette p) {
    const centre = Offset(serviceRadius - 1, -serviceRadius + 1);
    canvas.drawCircle(centre, 7.5, Paint()..color = Colors.black45);
    canvas.drawCircle(
        centre, 6.5, Paint()..color = s.urgent ? Palette.red46 : p.label);
    final tp = TextPainter(
      text: TextSpan(
          text: s.badge > 9 ? '9+' : '${s.badge}',
          style: TextStyle(
              fontFamily: 'PixelifySans',
              fontSize: 9,
              height: 1,
              fontWeight: FontWeight.w700,
              color: s.urgent ? Colors.white : p.fog)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
  }

  /// A service pin's icon (the ones that are not drawn).
  void _serviceIcon(Canvas canvas, CityChartService s, ChartPalette p) {
    final icon = serviceIcon(s.kind);
    final tp = TextPainter(
      text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: 15,
              height: 1,
              color: s.opens ? p.label : p.label.withValues(alpha: 0.5))),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }

  /// Where a way's pin sits: on its building.
  Offset pinAt(CityChartWay w) =>
      w.at ?? chart.buildingOf(w)?.at ?? chart.districts[w.district].centre;

  /// The pins' radius on the screen.
  static const double pinRadius = 12;

  /// Where the party's mark stands on the plan: the building of the way it
  /// is at, a building's doorstep, or its district; null when unknown.
  Offset? get partyPoint {
    Offset? here;
    for (final w in chart.ways) {
      if (w.id == hereWayId) here = pinAt(w);
    }
    // At a building's doorstep (v1.542), the party stands at its door.
    here ??= chart.here;
    if (here == null && hereDistrict != null) {
      final d = chart.districtById(hereDistrict!);
      if (d != null && _known(d.id)) here = d.centre.translate(0, 22 / scale);
    }
    // Walking to a way (the host's walk), the mark is where the walk is.
    return partyAt ?? here;
  }

  /// The party's mark: a breathing ring.
  void _partyMark(Canvas canvas) {
    final here = partyPoint;
    if (here == null) return;
    MapArtProto.marks.add(
        'here ${offset.dx + here.dx * scale} ${offset.dy + here.dy * scale}');
    canvas.save();
    canvas.translate(here.dx, here.dy);
    canvas.scale(1 / scale);
    final pulse = _pulse;
    if (MapArtProto.style != 0) {
      final r = Rect.fromCircle(center: Offset.zero, radius: 15 + 3 * pulse);
      canvas.drawRect(
          r,
          Paint()
            ..isAntiAlias = false
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(0xFFF2C14E));
      _pixelMark(canvas, MapArtProto.here, const {
        '1': _ink,
        '4': Color(0xFFF2C14E),
        '5': Color(0xFFFAF2DA),
      });
      canvas.restore();
      return;
    }
    final r = 14 + 4 * pulse;
    canvas.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = palette.mark.withValues(alpha: 1 - 0.5 * pulse));
    canvas.drawCircle(Offset.zero, 4, Paint()..color = palette.mark);
    canvas.restore();
  }

  void _pins(Canvas canvas) {
    final p = palette;
    final inv = 1 / scale;
    if (layer == CityChartLayer.all) _partyMark(canvas);
    if (!detailed) return;
    for (final w in chart.ways) {
      final d = chart.districts[w.district];
      if (focusDistrict != null && d.id != focusDistrict) continue;
      if (!_known(d.id)) continue;
      final at = pinAt(w);
      final selected = w.id == selectedWayId;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.scale(inv);
      // The pin sits just above its building.
      canvas.translate(0, -16);
      final banner = banners[w.id];
      if (banner != null) {
        // A banner hangs with its hem on the building, its middle where the
        // round pin's centre would be (so the tap lands as it did).
        canvas.save();
        canvas.translate(-13, -19);
        paintBannerPin(canvas, banner, dark: bannersDark, lit: selected);
        canvas.restore();
        if (w.id == goalWayId) _paintGoalFlag(canvas, p, const Offset(3, -6));
        canvas.restore();
        continue;
      }
      paintWayPin(canvas, w.kind, d.colour, p,
          selected: selected, goal: w.id == goalWayId);
      final n = numbers[w.id];
      if (n != null) {
        canvas.drawCircle(const Offset(9, -9), 6.5, Paint()..color = p.mark);
        final tp = TextPainter(
          text: TextSpan(
              text: '$n',
              style: TextStyle(
                  fontFamily: InkFonts.system,
                  fontSize: 9,
                  height: 1,
                  color: p.fog)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(9 - tp.width / 2, -9 - tp.height / 2));
      }
      canvas.restore();
    }
  }

  /// A pin: a disc in the district's colour with the sign of what the way
  /// is, a small flag on it when it is the goal the player set.
  static void paintWayPin(
      Canvas canvas, CityWayKind kind, Color colour, ChartPalette p,
      {bool selected = false, bool goal = false}) {
    canvas.drawCircle(
        const Offset(0, 1.5), pinRadius, Paint()..color = Colors.black26);
    canvas.drawCircle(Offset.zero, pinRadius, Paint()..color = p.fog);
    canvas.drawCircle(
        Offset.zero,
        pinRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 3 : 1.8
          ..color = selected ? p.mark : colour);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = p.place;
    switch (kind) {
      case CityWayKind.quest:
        // A diamond with a dot: a thing to be done.
        canvas.drawPath(
            Path()
              ..moveTo(0, -5.5)
              ..lineTo(4.5, 0)
              ..lineTo(0, 5.5)
              ..lineTo(-4.5, 0)
              ..close(),
            ink);
      case CityWayKind.fight:
        canvas.drawLine(const Offset(-4.5, -4.5), const Offset(4.5, 4.5), ink);
        canvas.drawLine(const Offset(4.5, -4.5), const Offset(-4.5, 4.5), ink);
      case CityWayKind.check:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: 9, height: 9),
                const Radius.circular(2)),
            ink);
        canvas.drawCircle(Offset.zero, 0.9, Paint()..color = p.place);
      case CityWayKind.shop:
        canvas.drawCircle(Offset.zero, 4.5, ink);
        canvas.drawLine(const Offset(0, -2), const Offset(0, 2), ink);
      case CityWayKind.road:
        canvas.drawPath(
            Path()
              ..moveTo(-3, -4.5)
              ..lineTo(3, 0)
              ..lineTo(-3, 4.5),
            ink);
    }
    if (goal) _paintGoalFlag(canvas, p, Offset.zero);
  }

  /// The small flag of the goal the player set, drawn over a round pin's
  /// centre moved by [shift].
  static void _paintGoalFlag(Canvas canvas, ChartPalette p, Offset shift) {
    canvas.save();
    canvas.translate(shift.dx, shift.dy);
    canvas.drawLine(
        const Offset(5, -8),
        const Offset(5, -19),
        Paint()
          ..color = p.mark
          ..strokeWidth = 1.6);
    canvas.drawPath(
        Path()
          ..moveTo(5, -19)
          ..lineTo(13, -16)
          ..lineTo(5, -13)
          ..close(),
        Paint()..color = p.mark);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CityChartPainter old) =>
      old.scale != scale ||
      old.offset != offset ||
      old.fitted != fitted ||
      old.palette != palette ||
      old.explored != explored ||
      old.hereDistrict != hereDistrict ||
      old.hereWayId != hereWayId ||
      old.partyAt != partyAt ||
      old.goalWayId != goalWayId ||
      old.selectedWayId != selectedWayId ||
      old.selectedServiceId != selectedServiceId ||
      !identical(old.services, services) ||
      !mapEquals(old.rulers, rulers) ||
      !setEquals(old.locked, locked) ||
      !mapEquals(old.holds, holds) ||
      old.focusDistrict != focusDistrict ||
      old.numbers != numbers ||
      !mapEquals(old.banners, banners) ||
      old.bannersDark != bannersDark ||
      old.pulse != pulse ||
      old.layer != layer ||
      old.phase != phase ||
      old.buildingNames != buildingNames;
}

/// A building's name placed on the chart: its [building], the [text], its
/// top left [at] from the building on the screen (in pixels), and its
/// [box] in the chart's own units.
class ChartNameSpot {
  const ChartNameSpot(this.building, this.text, this.at, this.box);

  final CityChartBuilding building;
  final TextPainter text;
  final Offset at;
  final Rect box;
}
