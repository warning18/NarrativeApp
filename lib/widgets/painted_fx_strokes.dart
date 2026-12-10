// The strike skills' straight strokes (v2.10.294, the user: "for warrior and
// strike skills can they be more like straight lines and heavy, more simple
// blow and maybe some combos"; the user's OK of the storyboard, 10 December):
// one thick straight cut, a hit-stop and a hard flash on contact (the layer's
// own, for a plan that lands [hard]), then gone. Drawn by code in the Apollo
// palette, no strip. The bigger blows (damage x1.4 and up, the whirl, the
// execute) play as a chain of two or three cuts, the last one the biggest.
part of 'painted_fx.dart';

/// One straight stroke: from [from] to [to] ms, between two points in units of
/// the target's size from its centre, [width] thick (also in those units).
class PaintedStroke {
  const PaintedStroke(this.from, this.to, this.a, this.b, this.width,
      {this.core = Palette.strokeCore,
      this.edge = Palette.goldDark,
      this.tail = 0});
  final int from;
  final int to;
  final Offset a;
  final Offset b;
  final double width;
  final Color core;
  final Color edge;

  /// Ms the stroke lingers dimmed after [to] (the earlier cuts of a chain).
  final int tail;
}

/// The kinds of strike and which skills play them, with the cuts in the chain.
/// A skill's hits follow its damage multiplier (skills.json): x1.4 to x1.49 two
/// cuts, x1.5 and up three; the whirl and the execute always three.
const Map<String, PaintedFx> strokeFxMap = {
  'basic_strike': PaintedFx('stroke_cut', 'None'),
  'lucky_strike': PaintedFx('stroke_cut', 'None', hits: 2),
  'power_strike': PaintedFx('stroke_heavy', 'None'),
  'heavy_attack': PaintedFx('stroke_heavy', 'None', hits: 2),
  'final_stand': PaintedFx('stroke_heavy', 'None', hits: 3),
  'orc_savage_cleave': PaintedFx('stroke_heavy', 'None'),
  'warrior_execute': PaintedFx('stroke_blade', 'None', hits: 3),
  'warrior_matriarch_reckoning': PaintedFx('stroke_blade', 'None', hits: 3),
  'warrior_shield_bash': PaintedFx('stroke_impact', 'None'),
  'guard_break': PaintedFx('stroke_impact', 'None'),
  'improvised_strike': PaintedFx('stroke_impact', 'None'),
  'warrior_quarry_break': PaintedFx('stroke_impact', 'None', hits: 2),
  'warrior_bastion_slam': PaintedFx('stroke_impact', 'None'),
  'warrior_whirlwind': PaintedFx('stroke_whirl', 'None', hits: 3),
  'warrior_reaping_whirl': PaintedFx('stroke_whirl', 'None', hits: 3),
  // The rogue: small, thin and fast, one burst and one small number a hit.
  'rogue_gale_cut': PaintedFx('stroke_flick', 'None', split: 3),
  'ruthless_edge': PaintedFx('stroke_flick', 'None', split: 3),
  'battle_trance': PaintedFx('stroke_flick', 'None', split: 3),
  'precision_thrust': PaintedFx('stroke_stab', 'None', split: 4),
  'rogue_backstab': PaintedFx('stroke_stab', 'None', split: 4),
  'rogue_marked_deck': PaintedFx('stroke_stab', 'None', split: 4),
  'rogue_deadeye_thrust': PaintedFx('stroke_stab', 'None', split: 5),
};

/// Ms a cut takes to draw and then holds, and the gap between two of a chain.
const int _cutMs = 150;
const int _chainGapMs = 190;
const int _windUpMs = 70;

const Offset _down = Offset(0.5, 0.55); // from the top left to the bottom right
const Offset _up = Offset(-0.5, -0.55);

PaintedStroke _diag(int at, double w, {bool back = false, bool last = false}) {
  final a = back ? const Offset(0.5, -0.55) : _up;
  final b = back ? const Offset(-0.5, 0.55) : _down;
  return PaintedStroke(at, at + _cutMs, a, b, w,
      edge: last ? Palette.strokeOrange : Palette.goldDark,
      tail: last ? 0 : 90);
}

/// The plan of the stroke effect [effect] (`stroke_` and its kind) with [hits] cuts.
PaintedPlan strokePlanOf(String effect, int hits, [int step = 0]) {
  final kind = effect.substring('stroke_'.length);
  final n = hits.clamp(1, 3);
  final strokes = <PaintedStroke>[];
  var hard = false;
  var crack = false;
  var down = false;
  switch (kind) {
    case 'cut':
      for (var i = 0; i < n; i++) {
        strokes.add(_diag(_windUpMs + i * _chainGapMs, 0.13 + 0.02 * i,
            back: i.isOdd, last: i == n - 1 && n > 1));
      }
    case 'heavy':
      for (var i = 0; i < n; i++) {
        final last = i == n - 1;
        strokes.add(last
            ? PaintedStroke(
                _windUpMs + i * _chainGapMs,
                _windUpMs + i * _chainGapMs + _cutMs + 30,
                const Offset(0, -1.15),
                const Offset(0, 0.55),
                0.3,
                edge: n >= 2 ? Palette.pixelEmber : Palette.strokeOrange)
            : _diag(_windUpMs + i * _chainGapMs, 0.13, back: i.isOdd));
      }
      hard = true;
      crack = true;
      down = true;
    case 'blade':
      for (var i = 0; i < n; i++) {
        final last = i == n - 1;
        strokes.add(last
            ? PaintedStroke(
                _windUpMs + i * _chainGapMs,
                _windUpMs + i * _chainGapMs + _cutMs + 30,
                const Offset(0, -0.7),
                const Offset(0, 0.7),
                0.28,
                edge: Palette.pixelEmber)
            : _diag(_windUpMs + i * _chainGapMs, 0.13, back: i.isOdd));
      }
      hard = true;
    case 'impact':
      for (var i = 0; i < n; i++) {
        final at = _windUpMs + i * _chainGapMs;
        strokes.add(PaintedStroke(at, at + _cutMs, const Offset(-0.75, 0.05),
            const Offset(0.55, 0.05), i == n - 1 ? 0.26 : 0.19,
            edge: Palette.strokeOrange, tail: i == n - 1 ? 0 : 90));
      }
      hard = true;
      crack = true;
    case 'whirl':
      const lines = [
        (Offset(-0.7, 0.0), Offset(0.7, 0.0)),
        (Offset(-0.5, -0.6), Offset(0.5, 0.6)),
        (Offset(0.5, -0.6), Offset(-0.5, 0.6)),
      ];
      for (var i = 0; i < 3; i++) {
        final at = _windUpMs + i * 150;
        strokes.add(PaintedStroke(
            at, at + _cutMs, lines[i].$1, lines[i].$2, i == 2 ? 0.18 : 0.13,
            edge: i == 2 ? Palette.strokeOrange : Palette.goldDark,
            tail: i == 2 ? 0 : 110));
      }
      hard = true;
  }
  if (kind == 'flick' || kind == 'stab') return _rogueHit(kind, step);
  final end = strokes.last.to + 160;
  final contact = strokes.last.from + (_cutMs ~/ 3);
  return PaintedPlan(
    end,
    contact,
    const [],
    flashes: [
      for (var i = 0; i < strokes.length; i++)
        (
          strokes[i].from + _cutMs ~/ 3,
          strokes[i].from + _cutMs ~/ 3 + 70,
          i == strokes.length - 1 ? 0.8 : 0.4
        ),
    ],
    hard: hard,
    strokes: strokes,
    sparks: [
      for (var i = 0; i < strokes.length; i++)
        (strokes[i].from + _cutMs ~/ 3, i == strokes.length - 1 ? 4 : 2, 0.6),
    ],
    crack: crack,
    nudgeDown: down,
  );
}

/// Draws [plan]'s strokes at [center] for a target of size [s], at [ms] into
/// the effect. [fade] dims the lot (Reduce Motion's still).
void paintStrokes(
    Canvas canvas, PaintedPlan plan, Offset center, double s, double ms,
    {double fade = 1}) {
  if (plan.strokes.isEmpty) return;
  final px = max(2.0, (s / 24).roundToDouble()); // one art pixel on screen
  double snap(double v) => (v / px).round() * px;
  Offset pt(Offset o) =>
      Offset(snap(center.dx + o.dx * s), snap(center.dy + o.dy * s));
  Paint fill(Color c, double a) => Paint()
    ..isAntiAlias = false
    ..color = c.withValues(alpha: (a * fade).clamp(0.0, 1.0));
  for (final st in plan.strokes) {
    if (ms < st.from || ms > st.to + st.tail) continue;
    // Drawn on over the first third, held, dimmed in its tail.
    final grow = ((ms - st.from) / (_cutMs / 3)).clamp(0.0, 1.0);
    final dim = ms <= st.to ? 1.0 : 1 - (ms - st.to) / st.tail * 0.7;
    final a = pt(st.a);
    final b = pt(Offset.lerp(st.a, st.b, grow)!);
    final d = b - a;
    final len = d.distance;
    if (len < 1) continue;
    final n = Offset(-d.dy, d.dx) / len;
    final w = max(px * 1.5, st.width * s);
    Path blade(double wd) {
      // A cut: pointed ends, a blunt heavy middle.
      Offset at(double k, double side) =>
          Offset.lerp(a, b, k)! + n * (wd / 2 * side);
      return Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(at(0.2, 0.55).dx, at(0.2, 0.55).dy)
        ..lineTo(at(0.5, 1).dx, at(0.5, 1).dy)
        ..lineTo(at(0.8, 0.55).dx, at(0.8, 0.55).dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(at(0.8, -0.55).dx, at(0.8, -0.55).dy)
        ..lineTo(at(0.5, -1).dx, at(0.5, -1).dy)
        ..lineTo(at(0.2, -0.55).dx, at(0.2, -0.55).dy)
        ..close();
    }

    canvas.drawPath(blade(w + px * 2), fill(st.edge, dim));
    canvas.drawPath(blade(w), fill(st.core, dim));
  }
  if (plan.crack) {
    // The ground cracks under the last blow: three short pixel lines.
    final at = plan.impactMs.toDouble();
    final k = (ms - at) / 400;
    if (k >= 0 && k <= 1) {
      final y = snap(center.dy + s * 0.55);
      const c = Palette.strokeCore;
      for (final (dx, w) in [(-0.45, 0.3), (-0.1, 0.25), (0.25, 0.3)]) {
        canvas.drawRect(
            Rect.fromLTWH(snap(center.dx + dx * s), y + (dx > 0 ? px : 0),
                w * s * (0.4 + 0.6 * k.clamp(0, 1)), px),
            fill(c, 1 - k));
      }
    }
  }
  if (plan.nudgeDown) {
    // Dust spreads both ways along the ground from the point of impact.
    final k = (ms - plan.impactMs) / 420;
    if (k >= 0 && k <= 1) {
      final y = snap(center.dy + s * 0.55);
      for (final side in [-1, 1]) {
        for (var i = 0; i < 3; i++) {
          final x = center.dx + side * s * (0.12 + 0.5 * k) * (1 + i * 0.35);
          canvas.drawRect(
              Rect.fromLTWH(snap(x), y - px * (1 + i + 3 * k), px * 2, px * 2),
              fill(Palette.pixelCream, (1 - k) * 0.8));
        }
      }
    }
  }
  for (final (at, count, spread) in plan.sparks) {
    final k = (ms - at) / 160;
    if (k < 0 || k > 1) continue;
    for (var i = 0; i < count; i++) {
      final ang = (i + 0.5) / count * 2 * pi + at * 0.01;
      final r = s * spread * (0.3 + 0.7 * k);
      final o = Offset(
          snap(center.dx + cos(ang) * r), snap(center.dy + sin(ang) * r * 0.8));
      canvas.drawRect(
          Rect.fromLTWH(o.dx, o.dy, px, px), fill(Palette.strokeCore, 1 - k));
    }
  }
}

/// The rogue's own way: small, thin and fast, one short stroke per hit (the
/// fight plays one burst, with its own small number, for each hit of the
/// skill, see [PaintedFx.split]); [step] is the hit's place in the chain, and
/// moves its line a little so the hits do not stack.
PaintedPlan _rogueHit(String kind, int step) {
  const lift = [-0.12, 0.1, -0.04, 0.14, -0.1];
  final y = lift[step % lift.length];
  final PaintedStroke st;
  if (kind == 'flick') {
    final back = step.isOdd;
    st = PaintedStroke(40, 40 + 110, Offset(back ? 0.22 : -0.22, y - 0.25),
        Offset(back ? -0.22 : 0.22, y + 0.25), 0.06);
  } else {
    // A stab comes in from the hero's side, straight.
    st = PaintedStroke(40, 40 + 110, Offset(-0.62, y), Offset(0.1, y), 0.05,
        edge: Palette.strokeOrange);
  }
  return PaintedPlan(
    260,
    80,
    const [],
    flashes: const [(80, 120, 0.15)],
    strokes: [st],
    sparks: const [(80, 2, 0.35)],
  );
}

/// [total] damage split over [hits] small hits for the rogue's numbers: the
/// same share each and the last takes the remainder, so they add up exactly.
/// Never more hits than points of damage (each number is at least 1).
List<int> splitDamage(int total, int hits) {
  final n = total < 1 ? 1 : (hits < total ? hits : total).clamp(1, 99);
  final part = total ~/ n;
  return [
    for (var i = 0; i < n; i++) i == n - 1 ? total - part * (n - 1) : part
  ];
}
