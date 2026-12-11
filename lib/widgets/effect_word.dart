// The fight's effect words ("Critical!", "Burning!"...): a hand-lettered word
// that pops at a fighter's head when something notable happens to them.
//
// Two lettering styles, a setting to compare them (v2.10.317):
//  - Brush (default): dashed off in quick brush strokes, an offset brush
//    contour and a bristle swipe dragged under the word.
//  - Graffiti: overlapping bubble letters, a rough double outline, a spray
//    halo, spikes, arrows, drips.
// Both are white letters with the word's colour on the contour and the shadow
// (Apollo palette), in Knewave (SIL OFL, assets/fonts/Knewave-OFL.txt).
//
// A word is drawn once into a picture (cached by text, kind and style) and the
// layer only scales, moves and fades it, so a fight with many words stays
// cheap. The layer anchors a word on the figure's head (FigureAnchors).
//
// Motion: it pops in 0-120 ms (0.45 -> 1.28 -> 1.0), holds to 520 ms, then
// fades and rises 10 px to 700 ms; the brush style wipes on left to right
// over its first 110 ms, the graffiti style bounces. Reduce Motion: no pop,
// no rise, a 400 ms still, then a 200 ms fade. A word starts 150 ms after the
// fight's numbers and effects have finished (the hit's number floats first, a
// word never covers it) and 100 ms after the word before it. All the fight's
// words play one at a time, each after the one before.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../providers/combat_settings_provider.dart';
import '../theme/palette.dart';
import 'figure_anchors.dart';

/// Which lettering the effect words use: false = Brush (the default),
/// true = Graffiti. Kept from one fight to the next.
final effectWordGraffitiProvider =
    StateNotifierProvider<PersistedFlagNotifier, bool>((ref) =>
        PersistedFlagNotifier('effect_word_graffiti', defaultValue: false));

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
}

class _Fam {
  const _Fam(this.light, this.base, this.dark, this.ink);
  final Color light, base, dark, ink;
}

// Apollo palette (docs/art/palette-apollo.md).
const _fams = <EffectWordKind, _Fam>{
  EffectWordKind.crit: _Fam(Palette.pixelEmber, Palette.apolloBlood,
      Color(0xFF752438), Color(0xFF241527)),
  EffectWordKind.burn: _Fam(Palette.apolloSand, Color(0xFFDE9E41),
      Color(0xFFBE772B), Color(0xFF341C27)),
  EffectWordKind.stun: _Fam(Color(0xFFFFF6E0), Palette.goldDark,
      Color(0xFFDE9E41), Color(0xFF341C27)),
  EffectWordKind.dodge: _Fam(Color(0xFFEBEDE9), Color(0xFFA4DDDB),
      Color(0xFF4F8FBA), Palette.apolloNavy),
  EffectWordKind.parry: _Fam(Color(0xFFC7CFCC), Palette.apolloSky,
      Color(0xFF3C5E8B), Palette.apolloNavy),
  EffectWordKind.momentum: _Fam(Color(0xFFFFF6E0), Palette.apolloSand,
      Color(0xFFBE772B), Color(0xFF341C27)),
  EffectWordKind.charged: _Fam(Color(0xFFFFF6E0), Palette.apolloSky,
      Color(0xFF3C5E8B), Palette.apolloNavy),
  EffectWordKind.doused: _Fam(Color(0xFFA4DDDB), Color(0xFF4F8FBA),
      Color(0xFF253A5E), Palette.apolloNavy),
  EffectWordKind.poison: _Fam(Color(0xFFD0DA91), Color(0xFF75A743),
      Color(0xFF468232), Color(0xFF19332D)),
  EffectWordKind.frozen: _Fam(Palette.apolloCream, Palette.apolloIce,
      Palette.apolloMid, Palette.apolloNavy),
  EffectWordKind.shatter: _Fam(Palette.apolloCream, Palette.apolloSky,
      Color(0xFF3C5E8B), Palette.apolloNavy),
  EffectWordKind.shocked: _Fam(Color(0xFFFFF6E0), Palette.goldDark,
      Color(0xFFDE9E41), Color(0xFF341C27)),
  EffectWordKind.chain: _Fam(Color(0xFFFFF6E0), Palette.apolloSky,
      Color(0xFF3C5E8B), Palette.apolloNavy),
  EffectWordKind.putout: _Fam(Color(0xFFC7CFCC), Color(0xFF577277),
      Color(0xFF202E37), Color(0xFF090A14)),
};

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
final Map<String, EffectWordArt> _artCache = {};

/// The picture of [text] as a [kind] word in the chosen style (cached).
EffectWordArt effectWordArt(String text, EffectWordKind kind, bool graffiti) {
  final key = '$text|${kind.name}|$graffiti';
  return _artCache.putIfAbsent(key, () => _record(text, kind, graffiti));
}

/// Forgets the cached pictures (tests that swap fonts).
void clearEffectWordArt() => _artCache.clear();

EffectWordArt _record(String text, EffectWordKind k, bool graffiti) {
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
      fontFamily: 'Knewave', fontSize: sz, height: 1.0, foreground: fg);
  final probe = [
    for (final l in letters)
      TextPainter(
          text: TextSpan(text: l, style: ts(Paint())),
          textDirection: TextDirection.ltr)
        ..layout()
  ];
  final gap = graffiti ? -sz * 0.06 : 0.0;
  final adv = <double>[
    for (final p in probe)
      (p.width + gap) * (graffiti ? 1.0 : r.range(0.9, 1.12))
  ];
  final total = adv.fold<double>(0.0, (a, b) => a + b);
  final startX = (w - total) / 2;
  const midY = h / 2;
  final bounds =
      Rect.fromLTWH(startX - 40, midY - size * 1.3, total + 80, size * 2.6);
  // The skew is part of the lettering: each kind leans its own way.
  final lean = switch (k) {
        EffectWordKind.dodge => -0.45,
        EffectWordKind.momentum => -0.3,
        EffectWordKind.parry => -0.1,
        EffectWordKind.crit => -0.2,
        _ => -0.18,
      } *
      (graffiti ? 0.3 : 0.9);
  canvas.translate(w / 2, h / 2);
  canvas.transform(Matrix4.skewX(lean).storage);
  canvas.translate(-w / 2, -h / 2);

  final place = <_Placed>[];
  var x = startX;
  for (var i = 0; i < letters.length; i++) {
    final double dy, rot, sx, sy;
    if (graffiti) {
      dy = r.range(-0.07, 0.07) * size;
      rot = r.range(-0.1, 0.1);
      sx = r.range(1.0, 1.1);
      sy = r.range(0.98, 1.14);
    } else {
      dy = r.range(-0.11, 0.11) * size + math.sin(i * 1.3) * size * 0.05;
      rot = r.range(-0.12, 0.12);
      sx = r.range(0.92, 1.3);
      sy = r.range(0.88, 1.16);
    }
    place.add(
        _Placed(letters[i], x, midY - probe[i].height / 2 + dy, rot, sx, sy));
    x += adv[i];
  }

  void drawG(Color col,
      {double extra = 0,
      Offset shift = Offset.zero,
      MaskFilter? blur,
      double rotAdd = 0,
      double scAdd = 1}) {
    for (var i = 0; i < place.length; i++) {
      final p = place[i];
      canvas.save();
      canvas.translate(p.x + probe[i].width / 2 + shift.dx,
          p.y + probe[i].height / 2 + shift.dy);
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
            textDirection: TextDirection.ltr)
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
            ..isAntiAlias = false);
    }
  }

  if (!graffiti) {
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
            ..color = (i % 3 == 0 ? f.dark : f.base)
                .withValues(alpha: r.range(0.55, 0.95))
            ..strokeCap = StrokeCap.round);
    }
    for (var i = 0; i < 14; i++) {
      blot(
          Offset(r.range(startX - 14, startX + total + 22),
              midY + r.range(-size * 0.9, size * 0.95)),
          r.range(0.8, 2.6),
          f.base);
    }
    drawG(f.dark,
        extra: size * 0.1,
        shift: const Offset(size * 0.1, size * 0.13),
        rotAdd: 0.05);
    drawG(f.ink,
        extra: size * 0.2, shift: const Offset(size * 0.03, size * 0.04));
    drawG(f.base,
        extra: size * 0.15,
        shift: const Offset(size * 0.045, size * 0.05),
        rotAdd: -0.03,
        scAdd: 1.03);
  } else {
    // Spray overspray halo in the word's colour.
    canvas.saveLayer(bounds, Paint());
    drawG(f.base,
        extra: size * 0.36,
        blur: const MaskFilter.blur(BlurStyle.normal, size * 0.16));
    canvas.restore();
    for (var i = 0; i < 150; i++) {
      final ang = r.range(0, math.pi * 2);
      final rad = math.pow(r.next(), 0.7) * size * 1.5;
      final cx = startX +
          total / 2 +
          math.cos(ang) * (total / 2 + size * 0.25) * rad / (size * 1.5);
      final cy = midY + math.sin(ang) * size * 0.95 * rad / (size * 1.5);
      blot(Offset(cx, cy), r.range(0.5, 1.5),
          (i.isEven ? f.base : f.light).withValues(alpha: r.range(0.5, 0.95)));
    }
    drawG(f.ink,
        extra: size * 0.28, shift: const Offset(size * 0.06, size * 0.1));
    drawG(f.dark,
        extra: size * 0.25, shift: const Offset(size * 0.05, size * 0.07));
    drawG(f.ink, extra: size * 0.22);
    drawG(f.base, extra: size * 0.17);
    drawG(f.ink, extra: size * 0.1);
  }

  // The white face.
  canvas.saveLayer(bounds, Paint());
  drawG(Palette.apolloCream, extra: graffiti ? size * 0.04 : 0);
  if (!graffiti) {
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
              ..color = black);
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
            ..color = black);
    }
  } else {
    for (var i = 0; i < 34; i++) {
      final xx = startX + r.range(0, total);
      final yy = midY + r.range(size * 0.1, size * 0.7);
      canvas.drawLine(
          Offset(xx, yy),
          Offset(xx + 5, yy - 7),
          Paint()
            ..strokeWidth = 1.2
            ..color = f.base.withValues(alpha: 0.32)
            ..blendMode = BlendMode.srcATop);
    }
    for (final p in place) {
      canvas.drawLine(
          Offset(p.x + size * 0.08, p.y + size * 0.18),
          Offset(p.x + size * 0.2, p.y + size * 0.1),
          Paint()
            ..strokeWidth = 2.4
            ..color = Palette.white
            ..strokeCap = StrokeCap.round);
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
            ..isAntiAlias = false);
    }
  }
  if (k == EffectWordKind.parry) {
    canvas.drawLine(
        Offset(startX - 6, midY + size * 0.5),
        Offset(startX + total + 6, midY - size * 0.5),
        Paint()
          ..strokeWidth = 4
          ..color = f.base.withValues(alpha: 0.6)
          ..blendMode = BlendMode.srcATop);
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

  if (graffiti) {
    for (var i = 0; i < place.length; i += 2) {
      final p = place[i];
      final tx = p.x + probe[i].width * 0.5, ty = p.y + size * 0.02;
      final path = Path()
        ..moveTo(tx - 5, ty + 3)
        ..lineTo(tx + r.range(-3, 3), ty - size * r.range(0.22, 0.4))
        ..lineTo(tx + 5, ty + 3)
        ..close();
      canvas.drawPath(
          path,
          Paint()
            ..color = f.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.4
            ..strokeJoin = StrokeJoin.miter);
      canvas.drawPath(path, Paint()..color = f.base);
    }
    for (final dir in [-1, 1]) {
      final ax = dir < 0 ? startX - size * 0.35 : startX + total + size * 0.35;
      const ay = midY + size * 0.1;
      final path = Path()
        ..moveTo(ax - dir * 9, ay - 11)
        ..lineTo(ax + dir * 6, ay)
        ..lineTo(ax - dir * 9, ay + 11);
      for (final (wd, col) in [(6.0, f.ink), (3.0, f.base)]) {
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = wd
              ..color = col
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round);
      }
    }
    for (var i = 1; i < place.length; i += 3) {
      final dx = place[i].x + probe[i].width * 0.5;
      final top = midY + size * 0.52, len = size * r.range(0.25, 0.55);
      for (final (wd, col) in [(7.0, f.ink), (4.0, f.base)]) {
        canvas.drawLine(
            Offset(dx, top),
            Offset(dx, top + len),
            Paint()
              ..strokeWidth = wd
              ..color = col
              ..strokeCap = StrokeCap.round);
      }
      canvas.drawCircle(Offset(dx, top + len + 3), 4.8, Paint()..color = f.ink);
      canvas.drawCircle(
          Offset(dx, top + len + 3), 3.2, Paint()..color = f.base);
    }
    for (var i = 0; i < 3; i++) {
      final c =
          Offset(startX + r.range(0, total), midY - size * r.range(0.85, 1.1));
      final q = Path()
        ..moveTo(c.dx, c.dy - 8)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + 8, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + 8)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - 8, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - 8);
      canvas.drawPath(q, Paint()..color = Palette.apolloCream);
    }
  }
  if (k == EffectWordKind.stun) {
    for (var i = 0; i < 4; i++) {
      star(
          Offset(startX + total * (0.1 + i * 0.27) + r.range(-6, 6),
              midY - size * 1.05 + r.range(-4, 6)),
          size * r.range(0.14, 0.22),
          i.isEven ? Palette.apolloCream : f.base);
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
            fx - 6, base - fh * 0.5, fx + r.range(-3, 3), base - fh)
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
    for (var j = 0; j < 4; j++) {
      final path = Path();
      var px = startX - 8 + j * total / 3.2, py = midY - size * 1.0;
      path.moveTo(px, py);
      for (var i = 0; i < 5; i++) {
        px += r.range(5, 9);
        py += (i.isEven ? 1 : -0.4) * size * 0.26;
        path.lineTo(px + (i.isEven ? 6 : -6), py);
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.4
            ..color = outline
            ..isAntiAlias = false);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = j.isEven ? Palette.apolloCream : Palette.goldDark
            ..isAntiAlias = false);
    }
  }
  if ((k == EffectWordKind.doused || k == EffectWordKind.poison) && !graffiti) {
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
            ..strokeJoin = StrokeJoin.round);
      canvas.drawPath(p, Paint()..color = i.isEven ? f.light : f.base);
    }
    for (var i = 0; i < 4; i++) {
      final c = Offset(startX + total * (0.12 + i * 0.25) + r.range(-6, 6),
          midY - size * r.range(0.8, 1.05));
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
            ..strokeWidth = 3);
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
        ..lineTo(cx + math.cos(rot + 2.3) * sz2 * 0.8,
            cy + math.sin(rot + 2.3) * sz2 * 0.8)
        ..lineTo(cx + math.cos(rot + 4.1) * sz2 * 1.1,
            cy + math.sin(rot + 4.1) * sz2 * 1.1)
        ..close();
      canvas.drawPath(
          p,
          Paint()
            ..color = f.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeJoin = StrokeJoin.round);
      canvas.drawPath(p, Paint()..color = i.isEven ? f.light : f.base);
    }
  }
  if (k == EffectWordKind.shocked) {
    for (var j = 0; j < 5; j++) {
      final path = Path();
      var px = startX + total * (j + 0.3) / 5 + r.range(-6, 6);
      var py = midY - size * 1.08;
      path.moveTo(px, py);
      for (var i = 0; i < 4; i++) {
        px += (i.isEven ? 1 : -1) * r.range(5, 9);
        py += size * 0.28;
        path.lineTo(px, py);
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = f.ink
            ..strokeJoin = StrokeJoin.miter);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = j.isEven ? Palette.apolloCream : f.base
            ..strokeJoin = StrokeJoin.miter);
    }
    for (var i = 0; i < 5; i++) {
      final c = Offset(startX + r.range(-10, total + 10),
          midY + r.range(-size * 0.8, size * 0.9));
      for (final (dx, dy) in [(5.0, 0.0), (0.0, 5.0)]) {
        canvas.drawLine(
            c - Offset(dx, dy),
            c + Offset(dx, dy),
            Paint()
              ..strokeWidth = 2
              ..color = Palette.apolloCream
              ..strokeCap = StrokeCap.round);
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
          height: wide ? 12 : 20);
      canvas.drawOval(
          rect,
          Paint()
            ..color = f.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7);
      canvas.drawOval(
          rect,
          Paint()
            ..color = f.base
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.4);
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
            ..strokeJoin = StrokeJoin.miter);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = Palette.apolloCream
            ..strokeJoin = StrokeJoin.miter);
    }
  }
  if (k == EffectWordKind.putout) {
    // Smoke puffs rise off the word, and steam wavers.
    for (var i = 0; i < 6; i++) {
      final c = Offset(startX + total * (i + 0.5) / 6 + r.range(-8, 8),
          midY - size * (0.75 + i % 3 * 0.18));
      final rad = size * r.range(0.1, 0.2);
      canvas.drawCircle(c, rad + 2, Paint()..color = f.ink);
      canvas.drawCircle(
          c,
          rad,
          Paint()
            ..color = (i.isEven ? f.light : f.base).withValues(alpha: 0.95));
    }
    for (var i = 0; i < 4; i++) {
      final x1 = startX + total * (i + 0.5) / 4;
      final path = Path()..moveTo(x1, midY - size * 0.62);
      for (var j = 1; j <= 3; j++) {
        path.quadraticBezierTo(
            x1 + (j.isOdd ? 7 : -7),
            midY - size * (0.62 + j * 0.16),
            x1,
            midY - size * (0.62 + j * 0.16 + 0.08));
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = f.light.withValues(alpha: 0.8)
            ..strokeCap = StrokeCap.round);
    }
  }

  if (k == EffectWordKind.poison) {
    for (var i = 0; i < 5; i++) {
      final bx = r.range(startX, startX + total);
      final by = midY - size * r.range(0.8, 1.15);
      canvas.drawCircle(
          Offset(bx, by), r.range(2.2, 4), Paint()..color = outline);
      canvas.drawCircle(
          Offset(bx, by), r.range(1.2, 2.6), Paint()..color = f.light);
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
  _Play(this.art, this.figure, this.delayMs, this.graffiti, this.prev);
  final EffectWordArt art;
  final GlobalKey figure;
  final double delayMs;
  final bool graffiti;

  /// The word that plays just before this one: this one starts after it has
  /// finished (one strict line for the whole fight: no word over another).
  final _Play? prev;

  /// When it starts, on the layer's clock; set at its first frame.
  double? startMs;

  /// How long it has waited for the fight's effects to finish.
  double heldMs = 0;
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
  void show(String text, EffectWordKind kind, GlobalKey figure,
      {required bool graffiti, int delayMs = 0}) {
    if (_plays.length >= _maxQueue) return;
    final prev = _plays.isEmpty ? null : _tail;
    // Held by the fight's own effects, a word follows them: its own delay
    // (a status effect's) is the effects' business then.
    final delay = holdWhile == null ? delayMs : 0;
    final play = _Play(effectWordArt(text, kind, graffiti), figure,
        (delay + leadMs).toDouble(), graffiti, prev);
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
    _plays.removeWhere((p) =>
        p.startMs != null &&
        now - p.startMs! > EffectWordLayer.lengthFor(still));
    if (_plays.length < before) notifyListeners();
  }
}

/// Draws the words over the fight. Ignores touches.
class EffectWordLayer extends StatefulWidget {
  const EffectWordLayer(
      {super.key, required this.controller, this.reducedMotion = false});
  final EffectWordsController controller;
  final bool reducedMotion;

  static const double lengthMs = 700;
  static const double stillLengthMs = 600;
  static double lengthFor(bool still) => still ? stillLengthMs : lengthMs;

  /// How wide a word shows, in logical pixels (its letters).
  static const double wordWidth = 96;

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
                EffectWordsController.gapMs);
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
  _WordsPainter(
      {required this.plays,
      required this.now,
      required this.still,
      required this.toLocal});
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
      final t = now - start;
      if (t < 0) continue;
      final head = FigureAnchors.pointOf(p.figure, FigureAnchor.head);
      if (head == null) continue;
      final k = EffectWordLayer.wordWidth / p.art.textWidth;
      var at = to(head);
      // Keep the word on the screen, whatever the figure's place.
      const half = EffectWordLayer.wordWidth * 0.6;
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
        if (p.graffiti && t < 200) {
          // Bubbles bounce: 0.4 up past 1.3, back under 1, then rest.
          final u = t / 200;
          scale = 1 +
              (-0.6 * math.pow(1 - u, 2)) * math.cos(u * math.pi * 2.2) +
              0.25 * math.sin(u * math.pi);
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
      canvas.translate(at.dx, at.dy + lift - h * 0.28);
      canvas.scale(scale * k);
      canvas.translate(-p.art.size.width / 2, -p.art.size.height / 2);
      if (!p.graffiti && !still && t < 110) {
        // The brush wipes on from the left.
        canvas.clipRect(Rect.fromLTWH(
            0, 0, p.art.size.width * (t / 110), p.art.size.height));
      }
      if (alpha < 1) {
        canvas.saveLayer(Offset.zero & p.art.size,
            Paint()..color = Colors.white.withValues(alpha: alpha));
        canvas.drawPicture(p.art.picture);
        canvas.restore();
      } else {
        canvas.drawPicture(p.art.picture);
      }
      canvas.restore();
    }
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
