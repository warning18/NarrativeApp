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
  const PaintedStroke(
    this.from,
    this.to,
    this.a,
    this.b,
    this.width, {
    this.core = Palette.strokeCore,
    this.edge = Palette.goldDark,
    this.tail = 0,
    this.hold = false,
  });
  final int from;
  final int to;
  final Offset a;
  final Offset b;
  final double width;
  final Color core;
  final Color edge;

  /// Ms the stroke lingers dimmed after [to] (the earlier cuts of a chain).
  final int tail;

  /// Keeps its full colour through [tail] (a merged skill's mark, which must
  /// read over its burst), fading only at the very end.
  final bool hold;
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
  'guard_break': PaintedFx('stroke_impact', 'None'),
  'improvised_strike': PaintedFx('stroke_impact', 'None'),
  'warrior_quarry_break': PaintedFx('stroke_impact', 'Earth', hits: 2),
  'warrior_bastion_slam': PaintedFx('stroke_impact', 'Earth'),
  'warrior_whirlwind': PaintedFx('stroke_whirl', 'None', hits: 3),
  'warrior_reaping_whirl': PaintedFx('stroke_whirl', 'None', hits: 3),
  // The elemental sword strikes (v2.10.295): the same straight cuts in the
  // element's ramp with its own mark.
  'orc_berserk_rage': PaintedFx('stroke_heavy', 'Fire', hits: 3),
  'cleric_dawn_lance': PaintedFx('stroke_lance', 'Light', hits: 2),
  'ranger_camouflage': PaintedFx('stroke_lance', 'Earth'),
  // The rain of swords of light (v2.10.296): five bursts, four swords and a
  // big last one, each with its own small number.
  'wrath_of_dawn': PaintedFx(
    'stroke_rain',
    'Light',
    split: 5,
    gap: 80,
    mendAfterMs: 1050,
  ),
  // The convergence: a pillar of lightning on the foe, three in turn, then the
  // great one that joins them; the blizzard of the Winter Hush.
  'arcane_convergence': PaintedFx(
    'stroke_pillar',
    'Electricity',
    split: 4,
    gap: 190,
  ),
  'cleric_winter_hush': PaintedFx('stroke_blizzard', 'Ice'),
  // The rogue: small, thin and fast, one burst and one small number a hit.
  'rogue_gale_cut': PaintedFx('stroke_flick', 'Wind', split: 3),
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
  return PaintedStroke(
    at,
    at + _cutMs,
    a,
    b,
    w,
    edge: last ? Palette.strokeOrange : Palette.goldDark,
    tail: last ? 0 : 90,
  );
}

/// The plan of the stroke effect [effect] (`stroke_` and its kind) with [hits] cuts.
PaintedPlan strokePlanOf(
  String effect,
  int hits, [
  int step = 0,
  String element = 'None',
  int of = 1,
  String? mix,
]) {
  final kind = effect.substring('stroke_'.length);
  final n = hits.clamp(1, 3);
  final strokes = <PaintedStroke>[];
  var hard = false;
  var crack = false;
  var down = false;
  switch (kind) {
    case 'cut':
      for (var i = 0; i < n; i++) {
        strokes.add(
          _diag(
            _windUpMs + i * _chainGapMs,
            0.13 + 0.02 * i,
            back: i.isOdd,
            last: i == n - 1 && n > 1,
          ),
        );
      }
    case 'heavy':
      for (var i = 0; i < n; i++) {
        final last = i == n - 1;
        strokes.add(
          last
              ? PaintedStroke(
                  _windUpMs + i * _chainGapMs,
                  _windUpMs + i * _chainGapMs + _cutMs + 30,
                  const Offset(0, -1.15),
                  const Offset(0, 0.55),
                  0.3,
                  edge: n >= 2 ? Palette.pixelEmber : Palette.strokeOrange,
                )
              : _diag(_windUpMs + i * _chainGapMs, 0.13, back: i.isOdd),
        );
      }
      hard = true;
      crack = true;
      down = true;
    case 'blade':
      for (var i = 0; i < n; i++) {
        final last = i == n - 1;
        strokes.add(
          last
              ? PaintedStroke(
                  _windUpMs + i * _chainGapMs,
                  _windUpMs + i * _chainGapMs + _cutMs + 30,
                  const Offset(0, -0.7),
                  const Offset(0, 0.7),
                  0.28,
                  edge: Palette.pixelEmber,
                )
              : _diag(_windUpMs + i * _chainGapMs, 0.13, back: i.isOdd),
        );
      }
      hard = true;
    case 'impact':
      for (var i = 0; i < n; i++) {
        final at = _windUpMs + i * _chainGapMs;
        strokes.add(
          PaintedStroke(
            at,
            at + _cutMs,
            const Offset(-0.75, 0.05),
            const Offset(0.55, 0.05),
            i == n - 1 ? 0.26 : 0.19,
            edge: Palette.strokeOrange,
            tail: i == n - 1 ? 0 : 90,
          ),
        );
      }
      hard = true;
      crack = true;
    case 'lance':
      // A long straight thrust from the hero's side, chained at x1.4 and up.
      for (var i = 0; i < n; i++) {
        final at = _windUpMs + i * _chainGapMs;
        final y = const [0.0, -0.1, 0.08][i];
        strokes.add(
          PaintedStroke(
            at,
            at + _cutMs,
            Offset(-1.0, y),
            Offset(0.45, y),
            i == n - 1 ? 0.16 : 0.11,
            edge: i == n - 1 ? Palette.strokeOrange : Palette.goldDark,
            tail: i == n - 1 ? 0 : 90,
          ),
        );
      }
    case 'whirl':
      const lines = [
        (Offset(-0.7, 0.0), Offset(0.7, 0.0)),
        (Offset(-0.5, -0.6), Offset(0.5, 0.6)),
        (Offset(0.5, -0.6), Offset(-0.5, 0.6)),
      ];
      for (var i = 0; i < 3; i++) {
        final at = _windUpMs + i * 150;
        strokes.add(
          PaintedStroke(
            at,
            at + _cutMs,
            lines[i].$1,
            lines[i].$2,
            i == 2 ? 0.18 : 0.13,
            edge: i == 2 ? Palette.strokeOrange : Palette.goldDark,
            tail: i == 2 ? 0 : 110,
          ),
        );
      }
      hard = true;
  }
  if (kind == 'flick' || kind == 'stab') return _rogueHit(kind, step, element);
  if (kind == 'rain') return _rainSword(step, of, element, mix);
  if (kind == 'pillar') return _pillar(step, of, element, mix);
  if (kind == 'blizzard') return _blizzard(element);
  final end = strokes.last.to + (element == 'None' ? 160 : 460);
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
          i == strokes.length - 1 ? 0.8 : 0.4,
        ),
    ],
    hard: hard,
    strokes: _recolor(strokes, element),
    element: element,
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
  Canvas canvas,
  PaintedPlan plan,
  Offset center,
  double s,
  double ms, {
  double fade = 1,
}) {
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
    final dim = ms <= st.to
        ? 1.0
        : st.hold
            ? (1 - ((ms - st.to) / st.tail - 0.75) * 4).clamp(0.0, 1.0)
            : 1 - (ms - st.to) / st.tail * 0.7;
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

    if (plan.element == 'Water') {
      // Water keeps its curl: a splash arc bulging upward, not a straight cut.
      final ctrl = Offset.lerp(a, b, 0.5)! + Offset(0, -len * 0.5);
      final arc = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
      Paint line(Color c, double wd) => fill(c, dim)
        ..style = PaintingStyle.stroke
        ..strokeWidth = wd
        ..strokeCap = StrokeCap.butt;
      canvas.drawPath(arc, line(st.edge, w + px * 2));
      canvas.drawPath(arc, line(st.core, max(px, w * 0.5)));
    } else {
      canvas.drawPath(blade(w + px * 2), fill(st.edge, dim));
      canvas.drawPath(blade(w), fill(st.core, dim));
    }
  }
  _paintSignature(canvas, plan, center, s, ms, px, snap, fill);
  if (plan.crack || plan.element == 'Earth') {
    // The ground cracks under the last blow: three short pixel lines.
    final at = plan.impactMs.toDouble();
    final k = (ms - at) / 400;
    if (k >= 0 && k <= 1) {
      final y = snap(center.dy + s * 0.55);
      const c = Palette.strokeCore;
      for (final (dx, w) in [(-0.45, 0.3), (-0.1, 0.25), (0.25, 0.3)]) {
        canvas.drawRect(
          Rect.fromLTWH(
            snap(center.dx + dx * s),
            y + (dx > 0 ? px : 0),
            w * s * (0.4 + 0.6 * k.clamp(0, 1)),
            px,
          ),
          fill(c, 1 - k),
        );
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
            fill(Palette.pixelCream, (1 - k) * 0.8),
          );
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
        snap(center.dx + cos(ang) * r),
        snap(center.dy + sin(ang) * r * 0.8),
      );
      canvas.drawRect(
        Rect.fromLTWH(o.dx, o.dy, px, px),
        fill(Palette.strokeCore, 1 - k),
      );
    }
  }
}

/// The rogue's own way: small, thin and fast, one short stroke per hit (the
/// fight plays one burst, with its own small number, for each hit of the
/// skill, see [PaintedFx.split]); [step] is the hit's place in the chain, and
/// moves its line a little so the hits do not stack.
PaintedPlan _rogueHit(String kind, int step, String element) {
  const lift = [-0.12, 0.1, -0.04, 0.14, -0.1];
  final y = lift[step % lift.length];
  final PaintedStroke st;
  if (kind == 'flick') {
    final back = step.isOdd;
    st = PaintedStroke(
      40,
      40 + 110,
      Offset(back ? 0.22 : -0.22, y - 0.25),
      Offset(back ? -0.22 : 0.22, y + 0.25),
      0.06,
    );
  } else {
    // A stab comes in from the hero's side, straight.
    st = PaintedStroke(
      40,
      40 + 110,
      Offset(-0.62, y),
      Offset(0.1, y),
      0.05,
      edge: Palette.strokeOrange,
    );
  }
  return PaintedPlan(
    element == 'None' ? 260 : 560,
    80,
    const [],
    flashes: const [(80, 120, 0.15)],
    strokes: _recolor([st], element),
    element: element,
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
    for (var i = 0; i < n; i++) i == n - 1 ? total - part * (n - 1) : part,
  ];
}

/// The strokes in [element]'s ramp (core and edge); the hot edges of a
/// finisher take the ramp's darker mid. None keeps the Apollo golds.
List<PaintedStroke> _recolor(List<PaintedStroke> strokes, String element) {
  final ramp = _ramps[element];
  if (ramp == null) return strokes;
  Color c(int rgb) => Color(0xFF000000 | rgb);
  return [
    for (final st in strokes)
      PaintedStroke(
        st.from,
        st.to,
        st.a,
        st.b,
        st.width,
        core: c(ramp[0]),
        edge: st.edge == Palette.pixelEmber || st.edge == Palette.strokeOrange
            ? c(ramp[2])
            : c(ramp[1]),
        tail: st.tail,
      ),
  ];
}

/// An element's own mark on the cut: Fire's trail and falling embers, Ice's
/// shards, Electricity's jagged line and its jump to the ground, Earth's
/// flying chips, Wind's after-image and gust, Water's drops, Light's cross
/// flare, Void's ripple pulling inward. All squares and lines, no strip.
void _paintSignature(
  Canvas canvas,
  PaintedPlan plan,
  Offset center,
  double s,
  double ms,
  double px,
  double Function(double) snap,
  Paint Function(Color, double) fill,
) {
  final ramp = _ramps[plan.element];
  if (ramp == null) return;
  Color c(int i) => Color(0xFF000000 | ramp[i]);
  final t = ms - plan.impactMs; // after the last contact
  final ground = snap(center.dy + s * 0.55);
  void dot(double x, double y, Color col, double a, [double size = 1]) {
    canvas.drawRect(
      Rect.fromLTWH(snap(x), snap(y), px * size, px * size),
      fill(col, a.clamp(0.0, 1.0)),
    );
  }

  // Along each stroke while it is drawn.
  for (final st in plan.strokes) {
    if (ms < st.from || ms > st.to + 120) continue;
    final grow = ((ms - st.from) / (_cutMs / 3)).clamp(0.0, 1.0);
    final a = center + st.a * s;
    final b = center + Offset.lerp(st.a, st.b, grow)! * s;
    final seed = (ms / 40).floor();
    switch (plan.element) {
      case 'Fire':
        for (var i = 0; i < 6; i++) {
          final k = i / 5;
          final p = Offset.lerp(a, b, k)!;
          dot(
            p.dx + (i.isOdd ? px : -px) * 2,
            p.dy + px * (i % 3),
            i.isEven ? c(2) : c(1),
            0.9,
            2,
          );
        }
      case 'Electricity':
        final pts = <Offset>[a];
        for (var i = 1; i < 6; i++) {
          final p = Offset.lerp(a, b, i / 5)!;
          final j = ((seed * 7 + i * 13) % 7 - 3) * px * 1.8;
          pts.add(Offset(p.dx + j, p.dy - j));
        }
        pts.add(b);
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (final p in pts.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          path,
          fill(c(1), 1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = px,
        );
      case 'Wind':
        final off = Offset(-s * 0.08, s * 0.05);
        canvas.drawLine(
          a + off,
          b + off,
          fill(c(2), 0.7)
            ..strokeWidth = px
            ..style = PaintingStyle.stroke,
        );
    }
  }
  if (t < 0) return;
  final contact = center;
  switch (plan.element) {
    case 'Fire':
      // Embers fall from the contact.
      for (var i = 0; i < 6; i++) {
        final k = t / 520;
        if (k > 1) break;
        final x = contact.dx + (i - 2.5) * s * 0.07;
        final y = contact.dy - s * 0.1 + k * s * (0.3 + 0.05 * i);
        dot(x, y, i.isEven ? c(1) : c(2), 1 - k, 2);
      }
    case 'Ice':
      final k = t / 380;
      if (k <= 1) {
        for (var i = 0; i < 5; i++) {
          final ang = (i / 5) * 2 * pi + 0.4;
          final r = s * (0.08 + 0.32 * k);
          final o = contact + Offset(cos(ang) * r, sin(ang) * r);
          final tip = o + Offset(cos(ang) * px * 3, sin(ang) * px * 3);
          final side = Offset(-sin(ang), cos(ang)) * px;
          final shard = Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(o.dx + side.dx, o.dy + side.dy)
            ..lineTo(o.dx - side.dx, o.dy - side.dy)
            ..close();
          canvas.drawPath(shard, fill(i.isEven ? c(1) : c(0), 1 - k * 0.6));
        }
      }
    case 'Electricity':
      final k = t / 200;
      if (k <= 1) {
        final seed = (ms / 40).floor();
        var p = contact;
        final path = Path()..moveTo(p.dx, p.dy);
        for (var i = 1; i <= 5; i++) {
          final j = ((seed * 5 + i * 11) % 7 - 3) * px;
          p = Offset(
            contact.dx + j * 1.5,
            contact.dy + (ground - contact.dy) * i / 5,
          );
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          path,
          fill(c(0), 1 - k * 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = px,
        );
      }
    case 'Earth':
      final k = t / 500;
      if (k <= 1) {
        for (var i = 0; i < 6; i++) {
          final vx = (i - 2.5) * s * 0.28;
          final vy = -s * (0.35 + 0.07 * (i % 3));
          final x = contact.dx + vx * k;
          final y = contact.dy + vy * k + s * 0.9 * k * k;
          dot(x, min(y, ground), i.isEven ? c(1) : c(2), 1 - k * 0.5, 3);
        }
      }
    case 'Wind':
      final k = t / 500;
      if (k <= 1) {
        for (var i = 0; i < 6; i++) {
          dot(
            contact.dx - s * 0.2 + k * s * (0.5 + 0.12 * i),
            ground - px * (i % 3),
            c(1),
            1 - k,
            2,
          );
        }
      }
    case 'Water':
      final k = t / 420;
      if (k <= 1) {
        for (var i = 0; i < 6; i++) {
          final vx = (i - 2.5) * s * 0.22;
          final x = contact.dx + vx * k;
          final y = contact.dy - s * 0.3 * k + s * 0.8 * k * k;
          dot(x, min(y, ground), i.isEven ? c(0) : c(1), 1 - k * 0.5, 2);
        }
        if (k > 0.35) {
          canvas.drawRect(
            Rect.fromLTWH(snap(contact.dx - s * 0.3), ground, s * 0.6, px),
            fill(c(2), 1 - k),
          );
        }
      }
    case 'Light':
      final k = t / 220;
      if (k <= 1) {
        final r = s * 0.34 * (1 - k * 0.3);
        canvas.drawRect(
          Rect.fromLTWH(
            snap(contact.dx - r),
            snap(contact.dy - px),
            r * 2,
            px * 2,
          ),
          fill(c(0), 1 - k * 0.5),
        );
        canvas.drawRect(
          Rect.fromLTWH(
            snap(contact.dx - px),
            snap(contact.dy - r),
            px * 2,
            r * 2,
          ),
          fill(c(0), 1 - k * 0.5),
        );
        canvas.drawRect(
          Rect.fromLTWH(
            snap(contact.dx - r * 0.5),
            snap(contact.dy - px * 2),
            r,
            px * 4,
          ),
          fill(c(1), 1 - k),
        );
        canvas.drawRect(
          Rect.fromLTWH(
            snap(contact.dx - px * 2),
            snap(contact.dy - r * 0.5),
            px * 4,
            r,
          ),
          fill(c(1), 1 - k),
        );
      }
    case 'Void':
      final k = t / 420;
      if (k <= 1) {
        for (var i = 0; i < 3; i++) {
          final r = s * (0.7 - 0.55 * k + i * 0.09);
          canvas.drawCircle(
            contact,
            max(px, r),
            fill([c(1), c(0), c(2)][i], 1 - k * 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = px,
          );
        }
      }
  }
}

/// The sword offsets of the rain, in units of the target's size: they land at
/// and beside the foe; the last one of the chain is the big one, dead centre.
const List<double> _rainX = [-0.5, 0.48, -0.2, 0.24];
const int _swordHoverMs = 120;
const int _swordFallMs = 140;

PaintedPlan _rainSword(int step, int of, String element, String? mix) {
  final big = of > 1 && step == of - 1;
  final dx = big ? 0.0 : _rainX[step % _rainX.length];
  final land = big ? 340 : _swordHoverMs + _swordFallMs;
  final plan = PaintedPlan(
    big ? 1250 : 1150,
    land,
    const [],
    flashes: [(land, land + (big ? 110 : 60), big ? 0.9 : 0.35)],
    hard: big,
    crack: big,
    nudgeDown: big,
    element: element,
    sword: (dx, big),
    dim: step == 0,
  );
  // On a foe the blizzard froze, the first burst draws the ice block that the
  // big sword shatters (see paintShow 'shatter').
  return mix == 'frozen' && step == 0 ? plan.withScript('shatter') : plan;
}

/// Draws a falling sword of the rain: it hangs point-down with a glint, falls
/// straight, stabs the ground with a flash, a cross flare and a crack, stays
/// planted, then rises as motes.
void paintSword(
  Canvas canvas,
  PaintedPlan plan,
  Offset center,
  double s,
  double ms, {
  double fade = 1,
}) {
  final sw = plan.sword;
  if (sw == null) return;
  final (dx, big) = sw;
  final ramp = _ramps['Light']!;
  Color c(int i) => Color(0xFF000000 | ramp[i]);
  final px = max(2.0, (s / 24).roundToDouble());
  double snap(double v) => (v / px).round() * px;
  Paint fill(Color col, double a) => Paint()
    ..isAntiAlias = false
    ..color = col.withValues(alpha: (a * fade).clamp(0.0, 1.0));
  final x = snap(center.dx + dx * s);
  final ground = snap(center.dy + s * 0.55);
  final len = s * (big ? 1.45 : 0.9);
  final wd = max(px * 2, s * (big ? 0.2 : 0.1));
  final hover = (big ? 160 : _swordHoverMs).toDouble();
  final land = plan.impactMs.toDouble();
  final planted = land + 520;
  final hoverTip = ground - len - s * (big ? 0.7 : 0.5);
  void sword(double tip, double a) {
    final top = tip - len;
    Path blade(double w) => Path()
      ..moveTo(x, tip)
      ..lineTo(x - w / 2, top + len * 0.14)
      ..lineTo(x + w / 2, top + len * 0.14)
      ..close();
    canvas.drawPath(blade(wd + px * 2), fill(c(2), a));
    canvas.drawPath(blade(wd), fill(c(0), a));
    canvas.drawRect(
      Rect.fromLTRB(
        x - wd * 1.1,
        top + len * 0.1,
        x + wd * 1.1,
        top + len * 0.1 + px * 2,
      ),
      fill(c(1), a),
    );
    canvas.drawRect(
      Rect.fromLTRB(x - px, top - px * 2, x + px, top + len * 0.1),
      fill(c(2), a),
    );
    canvas.drawLine(
      Offset(x, top + len * 0.18),
      Offset(x, tip - px * 3),
      fill(c(1), a)..strokeWidth = px,
    );
  }

  if (ms < hover) {
    final a = (ms / 70).clamp(0.0, 1.0);
    sword(hoverTip, a);
    // The glint on the tip.
    final g = 1 - ((ms - 40).abs() / 60).clamp(0.0, 1.0);
    if (g > 0) {
      canvas.drawRect(
        Rect.fromLTWH(x - px * 3, hoverTip - px, px * 6, px * 2),
        fill(c(0), g),
      );
      canvas.drawRect(
        Rect.fromLTWH(x - px, hoverTip - px * 3, px * 2, px * 6),
        fill(c(0), g),
      );
    }
  } else if (ms < land) {
    final k = ((ms - hover) / (land - hover)).clamp(0.0, 1.0);
    sword(ui.lerpDouble(hoverTip, ground, k * k)!, 1);
  } else if (ms < planted) {
    sword(ground + px, 1);
    final k = (ms - land) / 200;
    if (k >= 0 && k <= 1) {
      // The cross flare where it strikes, and a crack either side.
      final r = s * (big ? 0.45 : 0.22) * (1 - k * 0.3);
      final cy = ground - px * 2;
      canvas.drawRect(
        Rect.fromLTWH(x - r, cy - px, r * 2, px * 2),
        fill(c(0), 1 - k),
      );
      canvas.drawRect(
        Rect.fromLTWH(x - px, cy - r, px * 2, r * 2),
        fill(c(0), 1 - k),
      );
    }
    for (final side in [-1, 1]) {
      canvas.drawRect(
        Rect.fromLTWH(
          side < 0 ? x - s * 0.22 : x + px,
          ground + px,
          s * 0.2,
          px,
        ),
        fill(c(3), 0.9),
      );
    }
  } else {
    // Faded up as motes.
    final k = ((ms - planted) / 380).clamp(0.0, 1.0);
    if (k < 1) {
      for (var i = 0; i < 6; i++) {
        final y = ground - len * (i / 6) - k * s * 0.5;
        final off = ((i % 3) - 1) * px * 2;
        canvas.drawRect(
          Rect.fromLTWH(snap(x + off), snap(y), px * 2, px * 2),
          fill(i.isEven ? c(1) : c(0), 1 - k),
        );
      }
    }
  }
}

const List<double> _pillarX = [-0.42, 0.42, 0.0];

PaintedPlan _pillar(int step, int of, String element, String? mix) {
  final big = of > 1 && step == of - 1;
  final dx = big ? 0.0 : _pillarX[step % _pillarX.length];
  const strike = 60;
  // The great pillar of a hero who knows the Meteor pulls one down it.
  final meteor = big && mix == 'meteor';
  return PaintedPlan(
    meteor ? 1300 : (big ? 900 : 620),
    meteor ? 650 : strike,
    meteor ? const [PaintedLayer('fx_meteor', 150, 1050)] : const [],
    flashes: [
      (
        meteor ? 650 : strike,
        (meteor ? 650 : strike) + (big ? 140 : 70),
        big ? 0.9 : 0.4,
      ),
    ],
    hard: big,
    element: element,
    pillar: (dx, big),
    dim: step == 0,
  );
}

PaintedPlan _blizzard(String element) => PaintedPlan(
      1600,
      760,
      const [],
      flashes: const [(760, 860, 0.3)],
      element: element,
      blizzard: true,
      dim: true,
    );

/// A pillar of lightning: a jagged column from far above to the ground, with
/// a crackle that jumps along the floor; the great last one is wider and the
/// arcs of the others join into it overhead.
void paintPillar(
  Canvas canvas,
  PaintedPlan plan,
  Offset center,
  double s,
  double ms, {
  double fade = 1,
}) {
  final pl = plan.pillar;
  if (pl == null) return;
  final (dx, big) = pl;
  final ramp = _ramps['Electricity']!;
  Color c(int i) => Color(0xFF000000 | ramp[i]);
  final px = max(2.0, (s / 24).roundToDouble());
  double snap(double v) => (v / px).round() * px;
  Paint fill(Color col, double a) => Paint()
    ..isAntiAlias = false
    ..color = col.withValues(alpha: (a * fade).clamp(0.0, 1.0));
  final x = center.dx + dx * s;
  final ground = snap(center.dy + s * 0.55);
  final top = center.dy - s * 3.0;
  final strike = plan.impactMs.toDouble();
  final k = ms - strike;
  if (k < -80) return;
  if (k < 0) {
    // A spark gathers high above.
    final a = (1 + k / 80).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(snap(x), snap(center.dy - s * 1.4), px * 3, px * 3),
      fill(c(0), a),
    );
    return;
  }
  final life = big ? 560.0 : 360.0;
  if (k > life) return;
  final a = k < life * 0.5 ? 1.0 : 1 - (k - life * 0.5) / (life * 0.5);
  final seed = (ms / 45).floor();
  final w = (big ? 0.14 : 0.07) * s;
  Path column(double jitter) {
    final path = Path()..moveTo(x, top);
    const n = 9;
    for (var i = 1; i < n; i++) {
      final y = top + (ground - top) * i / n;
      final j = (((seed * 7 + i * 11 + (big ? 3 : 0)) % 9) - 4) * px * jitter;
      path.lineTo(snap(x + j), snap(y));
    }
    path.lineTo(x, ground);
    return path;
  }

  Paint line(Color col, double wd, double al) => fill(col, al)
    ..style = PaintingStyle.stroke
    ..strokeWidth = wd;
  canvas.drawPath(column(1.0), line(c(2), w + px * 4, a * 0.45));
  canvas.drawPath(column(1.0), line(c(1), w + px * 2, a * 0.8));
  canvas.drawPath(column(1.0), line(c(0), max(px, w * 0.5), a));
  // The crackle along the floor.
  final cr = (k / 220).clamp(0.0, 1.0);
  if (cr < 1) {
    for (final side in [-1, 1]) {
      final pts = <Offset>[Offset(x, ground)];
      for (var i = 1; i <= 4; i++) {
        final j = (((seed * 5 + i * 13) % 5) - 2) * px;
        pts.add(Offset(x + side * s * (0.12 + 0.22 * cr) * i, ground + j));
      }
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, line(c(1), px, 1 - cr));
    }
  }
  if (big) {
    // The arcs of the three meet overhead on the great pillar.
    final y = snap(center.dy - s * 1.6);
    for (final sx in _pillarX.take(2)) {
      final path = Path()..moveTo(center.dx + sx * s, y);
      for (var i = 1; i <= 5; i++) {
        final t = i / 5;
        final j = (((seed * 3 + i * 7) % 5) - 2) * px;
        path.lineTo(snap(center.dx + sx * s * (1 - t)), snap(y + j + t * px));
      }
      canvas.drawPath(path, line(c(0), px * 1.5, a));
    }
  }
}

/// The blizzard on a target: snow streaks in on the wind, the cold takes the
/// target (a frost haze and glints), and ice closes round it in a block.
void paintBlizzard(
  Canvas canvas,
  PaintedPlan plan,
  Offset center,
  double s,
  double ms, {
  double fade = 1,
}) {
  if (!plan.blizzard) return;
  final ramp = _ramps['Ice']!;
  Color c(int i) => Color(0xFF000000 | ramp[i]);
  final px = max(2.0, (s / 24).roundToDouble());
  double snap(double v) => (v / px).round() * px;
  Paint fill(Color col, double a) => Paint()
    ..isAntiAlias = false
    ..color = col.withValues(alpha: (a * fade).clamp(0.0, 1.0));
  final ground = snap(center.dy + s * 0.55);
  // 1. Snow streaks across the target's patch of stage, from the left.
  final snowIn = (ms / 400).clamp(0.0, 1.0);
  final snowOut = ms < 1250 ? 1.0 : (1 - (ms - 1250) / 350).clamp(0.0, 1.0);
  if (snowIn > 0 && snowOut > 0) {
    for (var i = 0; i < 26; i++) {
      final fx = ((i * 37) % 100) / 100;
      final fy = ((i * 53 + 11) % 100) / 100;
      final drift = ((ms / 700) + (i % 5) / 5) % 1.0;
      final x = center.dx - s * 0.9 + (fx + drift * 0.5) % 1.0 * s * 1.8;
      final y = center.dy - s * 0.8 + (fy + drift * 0.6) % 1.0 * s * 1.5;
      canvas.drawLine(
        Offset(snap(x), snap(y)),
        Offset(snap(x - px * 3), snap(y + px * 3)),
        fill(i.isEven ? c(0) : c(1), 0.9 * snowIn * snowOut)..strokeWidth = px,
      );
    }
  }
  // 2. The cold takes the target: a frost haze over it.
  final haze = ((ms - 250) / 500).clamp(0.0, 1.0) * snowOut;
  if (haze > 0) {
    final r = Rect.fromCenter(center: center, width: s * 0.8, height: s * 1.1);
    canvas.drawRect(r, fill(c(1), 0.38 * haze));
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          snap(r.left + (i * 0.23 % 1.0) * r.width),
          snap(r.top + (i * 0.37 % 1.0) * r.height),
          px * 2,
          px * 2,
        ),
        fill(c(0), haze),
      );
    }
  }
  // 3. Ice closes round it in a block.
  final ice = ((ms - 760) / 260).clamp(0.0, 1.0) * snowOut;
  if (ice > 0) {
    final r = Rect.fromCenter(
      center: center + Offset(0, s * 0.05),
      width: s * 0.78,
      height: s * 1.12,
    );
    canvas.drawRect(r, fill(c(1), 0.32 * ice));
    canvas.drawRect(
      r,
      fill(c(0), 0.9 * ice)
        ..style = PaintingStyle.stroke
        ..strokeWidth = px,
    );
    canvas.drawLine(
      r.topLeft + Offset(px * 2, px * 2),
      r.topLeft + Offset(px * 8, px * 8),
      fill(c(0), ice)..strokeWidth = px,
    );
    canvas.drawLine(
      r.topRight + Offset(-px * 2, px * 2),
      r.topRight + Offset(-px * 8, px * 8),
      fill(c(0), ice)..strokeWidth = px,
    );
    canvas.drawRect(
      Rect.fromLTWH(r.left, ground, r.width, px),
      fill(c(2), 0.8 * ice),
    );
  }
}
