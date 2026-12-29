// The fight's effect words ("Critical!", "Burning!"...): a hand-lettered word
// that pops at a fighter's head when something notable happens to them.
//
// Brush lettering (the user's choice, v2.10.327): dashed off in quick brush
// strokes, white letters with the word's colour on an offset brush contour and
// a bristle swipe dragged under the word (Apollo palette), in Knewave (SIL OFL,
// assets/fonts/Knewave-OFL.txt).
//
// A word is drawn once into a picture (cached by text and kind) and the
// layer only scales, moves and fades it, so a fight with many words stays
// cheap. The layer anchors a word on the figure's head (FigureAnchors).
//
// Motion: it pops in 0-120 ms (0.45 -> 1.28 -> 1.0), holds to 520 ms, then
// fades and rises 10 px to 700 ms; the brush wipes on left to right over its
// first 110 ms. Reduce Motion: no pop,
// no rise, a 400 ms still, then a 200 ms fade. A word starts 150 ms after the
// fight's numbers and effects have finished (the hit's number floats first, a
// word never covers it) and 100 ms after the word before it. All the fight's
// words play one at a time, each after the one before.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/fight_pace.dart';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/palette.dart';
import 'effect_word_overlays.dart';
import 'figure_anchors.dart';

/// What an effect word announces; each has its own colour and flourish.
enum EffectWordKind {
  crit,
  burn,
  stun,
  dodge,
  parry,
  momentum,
  charged,
  doused,
  poison,
  frozen,
  shatter,
  shocked,
  chain,
  putout,

  /// A boss at full Frost that does not freeze (#1842).
  resists,

  /// A stun or a freeze that falls off the hero (the Tower's stun rule).
  shrugged;

  /// Wider than the figure, over its head, so that it reads on the small
  /// hero: a word that tells a rule, not a hit's flourish.
  bool get wide => this == shrugged;
}

class _Fam {
  const _Fam(this.light, this.base, this.dark, this.ink);
  final Color light, base, dark, ink;
}

// Apollo palette (docs/art/palette-apollo.md).
const _fams = <EffectWordKind, _Fam>{
  EffectWordKind.crit: _Fam(
    Palette.pixelEmber,
    Palette.apolloBlood,
    Color(0xFF752438),
    Color(0xFF241527),
  ),
  EffectWordKind.burn: _Fam(
    Palette.apolloSand,
    Palette.strokeOrange,
    Color(0xFFBE772B),
    Color(0xFF341C27),
  ),
  EffectWordKind.stun: _Fam(
    Color(0xFFFFF6E0),
    Palette.goldDark,
    Palette.strokeOrange,
    Color(0xFF341C27),
  ),
  EffectWordKind.dodge: _Fam(
    Color(0xFFEBEDE9),
    Color(0xFFA4DDDB),
    Color(0xFF4F8FBA),
    Palette.apolloNavy,
  ),
  EffectWordKind.parry: _Fam(
    Color(0xFFC7CFCC),
    Palette.apolloSky,
    Palette.apolloBlueDeep,
    Palette.apolloNavy,
  ),
  EffectWordKind.momentum: _Fam(
    Color(0xFFFFF6E0),
    Palette.apolloSand,
    Color(0xFFBE772B),
    Color(0xFF341C27),
  ),
  EffectWordKind.charged: _Fam(
    Color(0xFFFFF6E0),
    Palette.apolloSky,
    Palette.apolloBlueDeep,
    Palette.apolloNavy,
  ),
  EffectWordKind.doused: _Fam(
    Color(0xFFA4DDDB),
    Color(0xFF4F8FBA),
    Color(0xFF253A5E),
    Palette.apolloNavy,
  ),
  EffectWordKind.poison: _Fam(
    Color(0xFFD0DA91),
    Palette.apolloLeaf,
    Palette.apolloGreen,
    Color(0xFF19332D),
  ),
  EffectWordKind.frozen: _Fam(
    Palette.apolloCream,
    Palette.apolloIce,
    Palette.apolloMid,
    Palette.apolloNavy,
  ),
  EffectWordKind.shatter: _Fam(
    Palette.apolloCream,
    Palette.apolloSky,
    Palette.apolloBlueDeep,
    Palette.apolloNavy,
  ),
  EffectWordKind.shocked: _Fam(
    Color(0xFFFFF6E0),
    Palette.goldDark,
    Palette.strokeOrange,
    Color(0xFF341C27),
  ),
  EffectWordKind.chain: _Fam(
    Color(0xFFFFF6E0),
    Palette.apolloSky,
    Palette.apolloBlueDeep,
    Palette.apolloNavy,
  ),
  EffectWordKind.putout: _Fam(
    Color(0xFFC7CFCC),
    Color(0xFF577277),
    Palette.apolloSlate,
    Palette.apolloOutline,
  ),
  EffectWordKind.shrugged: _Fam(
    Color(0xFFFFF6E0),
    Palette.apolloLeaf,
    Palette.apolloGreen,
    Color(0xFF19332D),
  ),
  EffectWordKind.resists: _Fam(
    Color(0xFFC7CFCC),
    Palette.apolloIce,
    Palette.apolloMid,
    Palette.apolloNavy,
  ),
};

// Apollo reds: the blood, its shade, the bright spatter.
const _bloodColors = <Color>[
  Palette.apolloBlood,
  Color(0xFF752438),
  Palette.pixelEmber,
];

/// One piece of a critical's blood, in fractions of the panel's half width
/// and height from its centre; [px] its size (a multiple of 3), a drip with a
/// [length].
class _BloodDot {
  const _BloodDot(
    this.fx,
    this.fy,
    this.px,
    this.color, {
    this.drip = false,
    this.length = 0,
  });
  final double fx, fy, px;
  final int color;
  final bool drip;
  final double length;
}

/// The same pattern for the same [seed]: a few big splats, droplets thrown
/// outwards and drips off the lower edge.
List<_BloodDot> _bloodFor(int seed) {
  final r = _Rng(seed & 0x7fffffff | 1);
  final out = <_BloodDot>[];
  // Splats: clusters of squares round a few centres.
  for (final c in const [
    Offset.zero,
    Offset(-0.55, -0.05),
    Offset(0.55, 0.05),
    Offset(-0.2, 0.3),
    Offset(0.25, -0.3),
    Offset(-0.62, -0.8),
    Offset(0.5, -0.85),
    Offset(-0.35, 0.85),
    Offset(0.7, 0.8),
  ]) {
    final n = c == Offset.zero ? 90 : 34;
    for (var i = 0; i < n; i++) {
      final a = r.range(0, 6.283);
      final d = r.range(0, c == Offset.zero ? 0.62 : 0.32);
      out.add(
        _BloodDot(
          c.dx + math.cos(a) * d * 1.3,
          c.dy + math.sin(a) * d * 0.9,
          r.range(0, 1) < 0.4 ? 12 : 9,
          r.range(0, 1) < 0.55 ? 1 : 0,
        ),
      );
    }
  }
  // Droplets thrown past the panel's edge.
  for (var i = 0; i < 90; i++) {
    final a = r.range(0, 6.283);
    final d = r.range(0.7, 1.5);
    out.add(
      _BloodDot(
        math.cos(a) * d * 1.2,
        math.sin(a) * d * 0.8,
        r.range(0, 1) < 0.3 ? 6 : 3,
        r.range(0, 1) < 0.2 ? 2 : 0,
      ),
    );
  }
  // Drips off the lower edge.
  for (var i = 0; i < 7; i++) {
    out.add(
      _BloodDot(
        r.range(-0.9, 0.9),
        1,
        3,
        0,
        drip: true,
        length: r.range(12, 34),
      ),
    );
  }
  return out;
}

class _Rng {
  _Rng(this.s);
  int s;
  double next() {
    s = (s * 1103515245 + 12345) & 0x7fffffff;
    return s / 0x7fffffff;
  }

  double range(double a, double b) => a + (b - a) * next();
}

/// One word, drawn once.
class EffectWordArt {
  EffectWordArt._(this.picture, this.size, this.textWidth);
  final ui.Picture picture;

  /// The picture's size at the design size.
  final Size size;

  /// The letters' width at the design size (what a word is scaled by).
  final double textWidth;
}

const double _design = 86;

/// How much of the panel's width a word spans.
const double _panelSpan = 0.9;

/// Pictures only (the user's note 4): the hit words are much bigger and stand
/// in the middle of the screen, over the zone of whoever is hit (the foes' for
/// a foe, just over the hero's head for the hero, never over his numbers).
bool effectWordInZone = true;
final Map<String, EffectWordArt> _artCache = {};

/// The picture of [text] as a [kind] word in the chosen style (cached).
EffectWordArt effectWordArt(String text, EffectWordKind kind) {
  final key = '$text|${kind.name}';
  return _artCache.putIfAbsent(key, () => _record(text, kind));
}

/// Forgets the cached pictures (tests that swap fonts).
void clearEffectWordArt() => _artCache.clear();

EffectWordArt _record(String text, EffectWordKind k) {
  const size = _design;
  const sz = size * 0.92;
  final letters = text.toUpperCase().split('');
  final w = size * letters.length * 0.62 + 160;
  const h = size * 2.8;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec, Rect.fromLTWH(0, 0, w, h));
  final f = _fams[k]!;
  final r = _Rng(text.hashCode & 0xffff | 1);
  TextStyle ts(Paint fg) => TextStyle(
        fontFamily: 'Knewave',
        fontSize: sz,
        height: 1.0,
        foreground: fg,
      );
  final probe = [
    for (final l in letters)
      TextPainter(
        text: TextSpan(text: l, style: ts(Paint())),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];
  final adv = <double>[for (final p in probe) p.width * r.range(0.9, 1.12)];
  final total = adv.fold<double>(0.0, (a, b) => a + b);
  final startX = (w - total) / 2;
  const midY = h / 2;
  final bounds = Rect.fromLTWH(
    startX - 40,
    midY - size * 1.3,
    total + 80,
    size * 2.6,
  );
  // The skew is part of the lettering: each kind leans its own way.
  final lean = switch (k) {
        EffectWordKind.dodge => -0.45,
        EffectWordKind.momentum => -0.3,
        EffectWordKind.parry => -0.1,
        EffectWordKind.crit => -0.2,
        _ => -0.18,
      } *
      0.9;
  canvas.translate(w / 2, h / 2);
  canvas.transform(Matrix4.skewX(lean).storage);
  canvas.translate(-w / 2, -h / 2);

  final place = <_Placed>[];
  var x = startX;
  for (var i = 0; i < letters.length; i++) {
    final double dy, rot, sx, sy;
    dy = r.range(-0.11, 0.11) * size + math.sin(i * 1.3) * size * 0.05;
    rot = r.range(-0.12, 0.12);
    sx = r.range(0.92, 1.3);
    sy = r.range(0.88, 1.16);
    place.add(
      _Placed(letters[i], x, midY - probe[i].height / 2 + dy, rot, sx, sy),
    );
    x += adv[i];
  }

  void drawG(
    Color col, {
    double extra = 0,
    Offset shift = Offset.zero,
    MaskFilter? blur,
    double rotAdd = 0,
    double scAdd = 1,
  }) {
    for (var i = 0; i < place.length; i++) {
      final p = place[i];
      canvas.save();
      canvas.translate(
        p.x + probe[i].width / 2 + shift.dx,
        p.y + probe[i].height / 2 + shift.dy,
      );
      canvas.rotate(p.rot + rotAdd);
      canvas.scale(p.sx * scAdd, p.sy * scAdd);
      canvas.translate(-probe[i].width / 2, -probe[i].height / 2);
      final fill = Paint()
        ..color = col
        ..maskFilter = blur;
      final line = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.012 + extra
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = blur;
      for (final pnt in [fill, line]) {
        TextPainter(
          text: TextSpan(text: p.ch, style: ts(pnt)),
          textDirection: TextDirection.ltr,
        )
          ..layout()
          ..paint(canvas, Offset.zero);
      }
      canvas.restore();
    }
  }

  void blot(Offset c, double rad, Color col) =>
      canvas.drawCircle(c, rad, Paint()..color = col);
  const black = Palette.black;

  // Speed lines go behind the letters.
  if (k == EffectWordKind.momentum || k == EffectWordKind.dodge) {
    final fromLeft = k == EffectWordKind.momentum;
    for (var i = 0; i < (fromLeft ? 6 : 5); i++) {
      final y = midY + r.range(-size * 0.7, size * 0.7);
      final len = r.range(size * 1.0, size * 2.4);
      final x0 = fromLeft
          ? startX - len + r.range(0, 24)
          : startX + total - 8 + r.range(0, 18);
      canvas.drawRect(
        Rect.fromLTWH(x0, y, len, r.range(1.5, 3.5)),
        Paint()
          ..color = f.base.withValues(alpha: 0.75)
          ..isAntiAlias = false,
      );
    }
  }

  // A fast colour swipe dragged under the word: ragged bristle lines.
  for (var i = 0; i < 26; i++) {
    final t = i / 25;
    final yy = midY + size * (0.1 + t * 0.46) + r.range(-1.5, 1.5);
    final a = startX - size * r.range(0.0, 0.3);
    final b = startX +
        total +
        size * r.range(0.0, 0.45) -
        (t > 0.6 ? size * r.range(0, 1.2) : 0);
    canvas.drawLine(
      Offset(a, yy),
      Offset(b, yy - size * 0.1),
      Paint()
        ..strokeWidth = r.range(1.6, 3.2)
        ..color = (i % 3 == 0 ? f.dark : f.base).withValues(
          alpha: r.range(0.55, 0.95),
        )
        ..strokeCap = StrokeCap.round,
    );
  }
  for (var i = 0; i < 14; i++) {
    blot(
      Offset(
        r.range(startX - 14, startX + total + 22),
        midY + r.range(-size * 0.9, size * 0.95),
      ),
      r.range(0.8, 2.6),
      f.base,
    );
  }
  drawG(
    f.dark,
    extra: size * 0.1,
    shift: const Offset(size * 0.1, size * 0.13),
    rotAdd: 0.05,
  );
  drawG(
    f.ink,
    extra: size * 0.2,
    shift: const Offset(size * 0.03, size * 0.04),
  );
  drawG(
    f.base,
    extra: size * 0.15,
    shift: const Offset(size * 0.045, size * 0.05),
    rotAdd: -0.03,
    scAdd: 1.03,
  );

  // The white face.
  canvas.saveLayer(bounds, Paint());
  drawG(Palette.apolloCream);
  // The bolt words keep a clean face: no bristle bite may cross a letter.
  final cleanFace = k == EffectWordKind.shocked || k == EffectWordKind.charged;
  if (!cleanFace) {
    for (final p in place) {
      for (var j = 0; j < 4; j++) {
        final yy = p.y + r.range(0.0, size * 0.95);
        final len = r.range(size * 0.2, size * 0.6);
        final xx =
            j.isEven ? p.x - 2 : p.x + size * 0.3 + r.range(0, size * 0.2);
        canvas.drawLine(
          Offset(xx, yy),
          Offset(xx + len * (j.isEven ? 1 : -1) * 0.8, yy - len * 0.12),
          Paint()
            ..strokeWidth = r.range(0.6, 1.5)
            ..strokeCap = StrokeCap.round
            ..blendMode = BlendMode.dstOut
            ..color = black,
        );
      }
    }
    for (var i = 0; i < 12; i++) {
      final yy = r.range(midY - size * 0.6, midY + size * 0.6);
      final xx = r.range(startX, startX + total);
      canvas.drawLine(
        Offset(xx, yy),
        Offset(xx + r.range(10, 40), yy - 3),
        Paint()
          ..strokeWidth = r.range(0.6, 1.2)
          ..blendMode = BlendMode.dstOut
          ..color = black,
      );
    }
  }

  if (k == EffectWordKind.crit || k == EffectWordKind.shatter) {
    for (var i = 0; i < 3; i++) {
      var px = r.range(startX + 10, startX + total - 10);
      var py = midY - size * 0.7;
      final path = Path()..moveTo(px, py);
      for (var j = 0; j < 6; j++) {
        px += r.range(-7, 7);
        py += size * 0.25;
        path.lineTo(px, py);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = f.base
          ..blendMode = BlendMode.srcATop
          ..isAntiAlias = false,
      );
    }
  }
  if (k == EffectWordKind.parry) {
    canvas.drawLine(
      Offset(startX - 6, midY + size * 0.5),
      Offset(startX + total + 6, midY - size * 0.5),
      Paint()
        ..strokeWidth = 4
        ..color = f.base.withValues(alpha: 0.6)
        ..blendMode = BlendMode.srcATop,
    );
  }
  canvas.restore();

  // Flourishes over and around the word.
  final outline = f.ink;
  void star(Offset c, double rad, Color col) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final rr = i.isEven ? rad : rad * 0.35;
      final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = outline);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(0.72);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawPath(p, Paint()..color = col);
    canvas.restore();
  }

  if (k == EffectWordKind.stun) {
    for (var i = 0; i < 4; i++) {
      star(
        Offset(
          startX + total * (0.1 + i * 0.27) + r.range(-6, 6),
          midY - size * 1.05 + r.range(-4, 6),
        ),
        size * r.range(0.14, 0.22),
        i.isEven ? Palette.apolloCream : f.base,
      );
    }
  }
  if (k == EffectWordKind.burn) {
    for (var i = 0; i < letters.length; i++) {
      final fx = startX + total * (i + 0.5) / letters.length + r.range(-4, 4);
      final fh = size * r.range(0.22, 0.45);
      final base = midY - size * 0.78 + r.range(-3, 3);
      final p = Path()
        ..moveTo(fx - 9, base + 4)
        ..quadraticBezierTo(
          fx - 6,
          base - fh * 0.5,
          fx + r.range(-3, 3),
          base - fh,
        )
        ..quadraticBezierTo(fx + 6, base - fh * 0.4, fx + 9, base + 4)
        ..close();
      canvas.drawPath(p, Paint()..color = outline);
      canvas.save();
      canvas.translate(fx, base + 4);
      canvas.scale(0.7);
      canvas.translate(-fx, -(base + 4));
      canvas.drawPath(p, Paint()..color = i.isEven ? f.base : f.light);
      canvas.restore();
    }
  }
  if (k == EffectWordKind.charged) {
    // Bolts crackle above the word, never across a letter.
    for (var j = 0; j < 4; j++) {
      final path = Path();
      var px = startX + total * (j + 0.4) / 4 + r.range(-6, 6);
      var py = midY - size * 1.1;
      path.moveTo(px, py);
      for (var i = 0; i < 3; i++) {
        px += (i.isEven ? 1 : -1) * r.range(5, 8);
        py += size * 0.12;
        path.lineTo(px, py);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..color = outline
          ..strokeJoin = StrokeJoin.miter,
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = j.isEven ? Palette.apolloCream : Palette.goldDark
          ..strokeJoin = StrokeJoin.miter,
      );
    }
  }
  if (k == EffectWordKind.doused || k == EffectWordKind.poison) {
    for (var i = 0; i < letters.length; i += 2) {
      final dx = startX + total * (i + 0.5) / letters.length + r.range(-3, 3);
      final len = size * r.range(0.2, 0.5);
      const top = midY + size * 0.5;
      final drop = Path()
        ..moveTo(dx - 7, top - 4)
        ..lineTo(dx + 7, top - 4)
        ..lineTo(dx + 5, top + len - 4)
        ..quadraticBezierTo(dx, top + len + 9, dx - 5, top + len - 4)
        ..close();
      canvas.drawPath(drop, Paint()..color = outline);
      canvas.save();
      canvas.translate(dx, top);
      canvas.scale(0.66, 0.97);
      canvas.translate(-dx, -top);
      canvas.drawPath(drop, Paint()..color = f.base);
      canvas.restore();
    }
  }
  // The elements' words (v2.10.325): ice, shards, sparks, a chain, smoke.
  if (k == EffectWordKind.frozen) {
    for (var i = 0; i < letters.length; i++) {
      final ix = startX + total * (i + 0.5) / letters.length + r.range(-3, 3);
      const top = midY + size * 0.5;
      final len = size * r.range(0.22, 0.5);
      final p = Path()
        ..moveTo(ix - 6, top - 3)
        ..lineTo(ix + 6, top - 3)
        ..lineTo(ix + r.range(-1.5, 1.5), top + len)
        ..close();
      canvas.drawPath(
        p,
        Paint()
          ..color = f.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(p, Paint()..color = i.isEven ? f.light : f.base);
    }
    for (var i = 0; i < 4; i++) {
      final c = Offset(
        startX + total * (0.12 + i * 0.25) + r.range(-6, 6),
        midY - size * r.range(0.8, 1.05),
      );
      final q = Path()
        ..moveTo(c.dx, c.dy - 9)
        ..lineTo(c.dx + 2, c.dy - 2)
        ..lineTo(c.dx + 9, c.dy)
        ..lineTo(c.dx + 2, c.dy + 2)
        ..lineTo(c.dx, c.dy + 9)
        ..lineTo(c.dx - 2, c.dy + 2)
        ..lineTo(c.dx - 9, c.dy)
        ..lineTo(c.dx - 2, c.dy - 2)
        ..close();
      canvas.drawPath(
        q,
        Paint()
          ..color = f.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawPath(q, Paint()..color = Palette.apolloCream);
    }
  }
  if (k == EffectWordKind.shatter) {
    // Shards fly out of the word.
    for (var i = 0; i < 14; i++) {
      final ang = r.range(0, math.pi * 2);
      final dist = size * r.range(0.85, 1.6);
      final cx = startX +
          total / 2 +
          math.cos(ang) * (total / 2 + size * 0.15) * (dist / (size * 1.6));
      final cy = midY + math.sin(ang) * size * 0.95 * (dist / (size * 1.6));
      final sz2 = size * r.range(0.08, 0.2);
      final rot = r.range(0, math.pi);
      final p = Path()
        ..moveTo(cx + math.cos(rot) * sz2, cy + math.sin(rot) * sz2)
        ..lineTo(
          cx + math.cos(rot + 2.3) * sz2 * 0.8,
          cy + math.sin(rot + 2.3) * sz2 * 0.8,
        )
        ..lineTo(
          cx + math.cos(rot + 4.1) * sz2 * 1.1,
          cy + math.sin(rot + 4.1) * sz2 * 1.1,
        )
        ..close();
      canvas.drawPath(
        p,
        Paint()
          ..color = f.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(p, Paint()..color = i.isEven ? f.light : f.base);
    }
  }
  if (k == EffectWordKind.shocked) {
    // Bolts and sparks stay above the word: the letters come first.
    for (var j = 0; j < 5; j++) {
      final path = Path();
      var px = startX + total * (j + 0.3) / 5 + r.range(-6, 6);
      var py = midY - size * 1.1;
      path.moveTo(px, py);
      for (var i = 0; i < 3; i++) {
        px += (i.isEven ? 1 : -1) * r.range(5, 9);
        py += size * 0.12;
        path.lineTo(px, py);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = f.ink
          ..strokeJoin = StrokeJoin.miter,
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = j.isEven ? Palette.apolloCream : f.base
          ..strokeJoin = StrokeJoin.miter,
      );
    }
    for (var i = 0; i < 5; i++) {
      final c = Offset(
        startX + r.range(-10, total + 10),
        midY - size * r.range(1.0, 1.22),
      );
      for (final (dx, dy) in [(5.0, 0.0), (0.0, 5.0)]) {
        canvas.drawLine(
          c - Offset(dx, dy),
          c + Offset(dx, dy),
          Paint()
            ..strokeWidth = 2
            ..color = Palette.apolloCream
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }
  if (k == EffectWordKind.chain) {
    // A chain of links under the word, a bolt at each end.
    const y = midY + size * 0.68;
    var x0 = startX - size * 0.1;
    var n = 0;
    while (x0 < startX + total + size * 0.1) {
      final wide = n.isEven;
      final rect = Rect.fromCenter(
        center: Offset(x0 + 9, y),
        width: wide ? 22 : 12,
        height: wide ? 12 : 20,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = f.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = f.base
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4,
      );
      x0 += wide ? 17 : 13;
      n++;
    }
    for (final dir in [-1, 1]) {
      final ax = dir < 0 ? startX - size * 0.32 : startX + total + size * 0.32;
      final path = Path()
        ..moveTo(ax - 4, midY - size * 0.5)
        ..lineTo(ax + 3, midY - size * 0.1)
        ..lineTo(ax - 3, midY - size * 0.05)
        ..lineTo(ax + 4, midY + size * 0.4);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = f.ink
          ..strokeJoin = StrokeJoin.miter,
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = Palette.apolloCream
          ..strokeJoin = StrokeJoin.miter,
      );
    }
  }
  if (k == EffectWordKind.putout) {
    // Smoke puffs rise off the word, and steam wavers.
    for (var i = 0; i < 6; i++) {
      final c = Offset(
        startX + total * (i + 0.5) / 6 + r.range(-8, 8),
        midY - size * (0.75 + i % 3 * 0.18),
      );
      final rad = size * r.range(0.1, 0.2);
      canvas.drawCircle(c, rad + 2, Paint()..color = f.ink);
      canvas.drawCircle(
        c,
        rad,
        Paint()..color = (i.isEven ? f.light : f.base).withValues(alpha: 0.95),
      );
    }
    for (var i = 0; i < 4; i++) {
      final x1 = startX + total * (i + 0.5) / 4;
      final path = Path()..moveTo(x1, midY - size * 0.62);
      for (var j = 1; j <= 3; j++) {
        path.quadraticBezierTo(
          x1 + (j.isOdd ? 7 : -7),
          midY - size * (0.62 + j * 0.16),
          x1,
          midY - size * (0.62 + j * 0.16 + 0.08),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = f.light.withValues(alpha: 0.8)
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  if (k == EffectWordKind.poison) {
    for (var i = 0; i < 5; i++) {
      final bx = r.range(startX, startX + total);
      final by = midY - size * r.range(0.8, 1.15);
      canvas.drawCircle(
        Offset(bx, by),
        r.range(2.2, 4),
        Paint()..color = outline,
      );
      canvas.drawCircle(
        Offset(bx, by),
        r.range(1.2, 2.6),
        Paint()..color = f.light,
      );
    }
  }
  return EffectWordArt._(rec.endRecording(), Size(w, h), total);
}

class _Placed {
  _Placed(this.ch, this.x, this.y, this.rot, this.sx, this.sy);
  final String ch;
  final double x, y, rot, sx, sy;
}

class _Play {
  _Play(
    this.art,
    this.kind,
    this.figure,
    this.delayMs,
    this.prev, {
    this.beside = false,
    this.ally = false,
    this.zone = const [],
  });

  /// The hero's side, and the figures of the side (the zone the word stands in
  /// with effectWordInZone).
  final bool ally;
  final List<GlobalKey> zone;
  final EffectWordArt art;
  final EffectWordKind kind;
  final GlobalKey figure;
  final double delayMs;

  /// A wide word to the figure's right, not over its head (a page whose
  /// plate stands over the figure).
  final bool beside;

  /// The word that plays just before this one: this one starts after it has
  /// finished (one strict line for the whole fight: no word over another).
  final _Play? prev;

  /// When it starts, on the layer's clock; set at its first frame.
  double? startMs;

  /// How long it has waited for the fight's effects to finish.
  double heldMs = 0;

  /// A critical's blood, built once (see [_bloodFor]).
  List<_BloodDot>? blood;
}

/// What the fight asks the layer to play.
class EffectWordsController extends ChangeNotifier {
  final List<_Play> _plays = [];

  /// How many words wait or play (tests).
  int get active => _plays.length;

  /// Words that may wait in the line.
  static const int _maxQueue = 6;

  /// How long after the event a word starts at the soonest (when nothing holds
  /// it: [holdWhile] null, as in tests); otherwise how long after the numbers
  /// and effects have finished.
  static const int leadMs = 150;

  /// The longest a word waits for [holdWhile], so a stuck effect cannot keep
  /// it back for ever.
  static const int holdMaxMs = 2500;

  /// While this says true (the fight's numbers and effects are playing) no
  /// word starts: the word comes as the number fades, never over it. Null:
  /// nothing holds a word back.
  bool Function()? holdWhile;

  /// The pause between two words.
  static const int gapMs = 100;

  /// The last word asked for (the next one follows it).
  _Play? _tail;

  /// Shows [text] as a [kind] word on [figure] (the figure's key, or its
  /// card's when it has no sprite). All the fight's words play in one line,
  /// in the order the fight asked for them, each after the one before.
  void show(
    String text,
    EffectWordKind kind,
    GlobalKey figure, {
    int delayMs = 0,
    bool beside = false,
    bool ally = false,
    List<GlobalKey> zone = const [],
  }) {
    if (_plays.length >= _maxQueue) return;
    final prev = _plays.isEmpty ? null : _tail;
    // Held by the fight's own effects, a word follows them: its own delay
    // (a status effect's) is the effects' business then.
    final delay = holdWhile == null ? delayMs : 0;
    EffectOverlays.preload(kind);
    final play = _Play(
      effectWordArt(text, kind),
      kind,
      figure,
      (delay + leadMs).toDouble(),
      prev,
      beside: beside,
      ally: ally,
      zone: zone,
    );
    _plays.add(play);
    _tail = play;
    notifyListeners();
  }

  void clear() {
    _plays.clear();
    notifyListeners();
  }

  /// Whether a word waits or plays (FightBeatQueue).
  bool get busy => _plays.isNotEmpty;

  void _prune(double now, bool still) {
    final before = _plays.length;
    _plays.removeWhere(
      (p) =>
          p.startMs != null &&
          now - p.startMs! > EffectWordLayer.lengthFor(still),
    );
    if (_plays.length < before) notifyListeners();
  }
}

/// Draws the words over the fight. Ignores touches.
class EffectWordLayer extends StatefulWidget {
  const EffectWordLayer({
    super.key,
    required this.controller,
    this.reducedMotion = false,
  });
  final EffectWordsController controller;
  final bool reducedMotion;

  static const double lengthMs = 700;
  static const double stillLengthMs = 600;
  static double lengthFor(bool still) =>
      (still ? stillLengthMs : lengthMs) * PaceNow.anim;

  /// How wide a word shows, in logical pixels (its letters).
  static const double wordWidth = 96;

  /// How wide a [EffectWordKind.wide] word shows, whatever the figure's.
  static const double wideWordWidth = 150;

  /// The same beside the figure: a giant's page has its plate close by.
  static const double besideWordWidth = 120;

  @override
  State<EffectWordLayer> createState() => _EffectWordLayerState();
}

class _EffectWordLayerState extends State<EffectWordLayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  double _clock = 0;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_wake);
  }

  @override
  void didUpdateWidget(EffectWordLayer old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_wake);
      widget.controller.addListener(_wake);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_wake);
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (widget.controller._plays.isEmpty) return;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    setState(() {});
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1000.0;
    _clock += dt;
    _last = elapsed;
    final c = widget.controller;
    final held = c.holdWhile?.call() ?? false;
    for (final p in c._plays) {
      if (p.startMs != null) continue;
      if (held && p.heldMs < EffectWordsController.holdMaxMs) {
        // The numbers and effects are still playing: wait for them.
        p.heldMs += dt;
        continue;
      }
      var at = _clock + p.delayMs;
      final before = p.prev?.startMs;
      if (before != null) {
        // After the word before it has finished.
        at = math.max(
          at,
          before +
              EffectWordLayer.lengthFor(widget.reducedMotion) +
              EffectWordsController.gapMs,
        );
      } else if (p.prev != null) {
        // The word before it has not been scheduled yet: wait a frame.
        continue;
      }
      p.startMs = at;
    }
    c._prune(_clock, widget.reducedMotion);
    if (c._plays.isEmpty) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final box = context.findRenderObject();
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _WordsPainter(
          plays: List.of(widget.controller._plays),
          now: _clock,
          still: widget.reducedMotion,
          toLocal: box is RenderBox && box.hasSize ? box.globalToLocal : null,
        ),
      ),
    );
  }
}

class _WordsPainter extends CustomPainter {
  _WordsPainter({
    required this.plays,
    required this.now,
    required this.still,
    required this.toLocal,
  });
  final List<_Play> plays;
  final double now;
  final bool still;
  final Offset Function(Offset)? toLocal;

  @override
  void paint(Canvas canvas, Size size) {
    final to = toLocal;
    if (to == null) return;
    for (final p in plays) {
      final start = p.startMs;
      if (start == null) continue;
      // The animation speed (Settings) stretches every phase of the word.
      final t = (now - start) / PaceNow.anim;
      if (t < 0) continue;
      // The word covers the whole panel of whoever it is about (their card),
      // not just the sprite; with no panel it keeps to the head.
      final panelG = FigureAnchors.panelOf(p.figure);
      final Rect? panel = panelG == null
          ? null
          : Rect.fromPoints(to(panelG.topLeft), to(panelG.bottomRight));
      final head = FigureAnchors.pointOf(p.figure, FigureAnchor.head);
      if (panel == null && head == null) continue;
      final wide = p.kind.wide;
      final span = wide
          ? (p.beside
              ? EffectWordLayer.besideWordWidth
              : EffectWordLayer.wideWordWidth)
          : panel != null
              ? panel.width * _panelSpan
              : EffectWordLayer.wordWidth;
      final zoneMode = effectWordInZone && !wide;
      final k = (zoneMode ? size.width * 0.68 : span) / p.art.textWidth;
      var at = wide
          ? (head != null ? to(head) : panel!.topCenter)
          : panel != null
              ? panel.center
              : to(head!);
      final body = p.beside ? FigureAnchors.boxOf(p.figure) : null;
      if (body != null) {
        at = to(body.centerRight) + Offset(span * 0.5 + 12, -8);
      }
      // The hero's plates stand under his head: the spatter stops there.
      double? bloodBottom;
      if (zoneMode) {
        Rect? zoneG;
        for (final key in [p.figure, ...p.zone]) {
          final b = FigureAnchors.boxOf(key);
          if (b != null) zoneG = zoneG == null ? b : zoneG.expandToInclude(b);
        }
        final ally = p.ally;
        final wordH = p.art.size.height * k;
        final zone = zoneG == null
            ? null
            : Rect.fromPoints(to(zoneG.topLeft), to(zoneG.bottomRight));
        // The foes' zone: over their bodies (their plates, with the numbers,
        // stand above). The hero's: just over his head (his bar is under).
        final y = zone == null
            ? at.dy
            : ally
                ? zone.top - wordH * 0.5 + 26
                : zone.center.dy + 8;
        if (ally && zone != null) bloodBottom = zone.top + 2;
        at = Offset(
          size.width / 2,
          y.clamp(
            wordH * 0.6,
            math.max(wordH * 0.6, size.height - wordH * 0.6),
          ),
        );
      }
      // Keep the word on the screen, whatever the figure's place.
      final half = (zoneMode ? size.width * 0.68 : span) * 0.6;
      at = Offset(at.dx.clamp(half, math.max(half, size.width - half)), at.dy);
      var scale = 1.0;
      var alpha = 1.0;
      var lift = 0.0;
      if (still) {
        if (t > 400) alpha = (1 - (t - 400) / 200).clamp(0.0, 1.0);
      } else {
        if (t < 120) {
          scale = 0.45 + (1.28 - 0.45) * (t / 120);
        } else if (t < 200) {
          scale = 1.28 - 0.28 * ((t - 120) / 80);
        }
        if (t > 520) {
          final u = ((t - 520) / 180).clamp(0.0, 1.0);
          alpha = 1 - u;
          lift = -10 * u;
        }
      }
      final h = p.art.size.height * k;
      canvas.save();
      // The word's lower edge sits just over the head, clear of the bars.
      canvas.translate(
        at.dx,
        at.dy +
            lift -
            ((panel != null && !wide) || body != null || zoneMode
                ? 0
                : h * 0.28),
      );
      if (zoneMode && p.kind == EffectWordKind.crit) {
        canvas.save();
        if (bloodBottom != null) {
          canvas.clipRect(
            Rect.fromLTRB(
              -size.width,
              -size.height,
              size.width,
              bloodBottom - (at.dy + lift),
            ),
          );
        }
        _paintBlood(
          canvas,
          p,
          Size(size.width * 0.5, h * 0.8),
          t,
          scale,
          alpha,
          rim: false,
        );
        canvas.restore();
      } else if (panel != null && p.kind == EffectWordKind.crit) {
        _paintBlood(canvas, p, panel.size, t, scale, alpha);
      }
      canvas.scale(scale * k);
      canvas.translate(-p.art.size.width / 2, -p.art.size.height / 2);
      if (!still && t < 110) {
        // The brush wipes on from the left.
        canvas.clipRect(
          Rect.fromLTWH(0, 0, p.art.size.width * (t / 110), p.art.size.height),
        );
      }
      if (alpha < 1) {
        canvas.saveLayer(
          Offset.zero & p.art.size,
          Paint()..color = Colors.white.withValues(alpha: alpha),
        );
        _overlay(canvas, p, t);
        canvas.drawPicture(p.art.picture);
        canvas.restore();
      } else {
        _overlay(canvas, p, t);
        canvas.drawPicture(p.art.picture);
      }
      canvas.restore();
    }
  }

  /// A critical's blood, behind the word, in the panel's own pixels: irregular
  /// splats, droplets thrown out, a red rim and drips off the lower edge, on a
  /// 3 px grid (the pixel style), Apollo reds. [canvas] sits on the panel's
  /// centre.
  void _paintBlood(
    Canvas canvas,
    _Play p,
    Size panel,
    double t,
    double scale,
    double alpha, {
    bool rim = true,
  }) {
    final dots = p.blood ??= _bloodFor(p.art.textWidth.hashCode ^ 0x5bd1e995);
    final grow = still ? 1.0 : (t / 140).clamp(0.0, 1.0);
    final drip = still ? 1.0 : ((t - 120) / 380).clamp(0.0, 1.0);
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()..isAntiAlias = false;
    canvas.saveLayer(
      Rect.fromCenter(
        center: Offset.zero,
        width: panel.width * 1.6,
        height: panel.height * 2.4,
      ),
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );
    // The red rim round the panel.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = _bloodColors[0].withValues(alpha: 0.7);
    if (rim) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: panel.width,
          height: panel.height,
        ),
        paint,
      );
    }
    paint.style = PaintingStyle.fill;
    for (final d in dots) {
      final reach = d.drip ? drip : grow;
      final x = d.fx * panel.width * 0.5 * (d.drip ? 1 : grow);
      var y = d.fy * panel.height * 0.5 * (d.drip ? 1 : grow);
      var h = d.px;
      if (d.drip) {
        // A drip starts on the lower edge and runs down.
        y = panel.height * 0.5;
        h = d.px + d.length * reach;
      }
      if (d.px * reach <= 0) continue;
      paint.color = _bloodColors[d.color];
      canvas.drawRect(
        Rect.fromLTWH(
          (x / 3).roundToDouble() * 3,
          (y / 3).roundToDouble() * 3,
          d.px,
          h,
        ),
        paint,
      );
    }
    canvas.restore();
    canvas.restore();
  }

  /// Art's element strip behind the word (fire, bolts, ice), when it has one
  /// and it is loaded: the frame of this moment, centred on the word.
  void _overlay(Canvas canvas, _Play p, double t) {
    final image = EffectOverlays.imageOf(p.kind);
    if (image == null) return;
    final frame = effectOverlayFrameAt(t, still: still);
    final w = p.art.textWidth * effectOverlayWidthPerText;
    final h = w * effectOverlayFrameH / effectOverlayFrameW;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
        frame * effectOverlayFrameW,
        0,
        effectOverlayFrameW,
        effectOverlayFrameH,
      ),
      Rect.fromCenter(
        center: Offset(p.art.size.width / 2, p.art.size.height / 2),
        width: w,
        height: h,
      ),
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  @override
  bool shouldRepaint(_WordsPainter old) => true;
}

/// The effect words on a fight screen: the layer over it, watching the
/// controller. A thin ConsumerWidget so a fight can place it in its stack.
class EffectWords extends ConsumerWidget {
  const EffectWords({super.key, required this.controller});
  final EffectWordsController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EffectWordLayer(
        controller: controller,
        reducedMotion: MediaQuery.of(context).disableAnimations,
      );
}
