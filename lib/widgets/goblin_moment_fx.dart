// The goblin's two shots on the fight page (UX, 2.10.567): the weapon coming
// down on the aimed foe, and the backfire: the machine breaking in the
// goblin's hands. Flat ink masses, square chunks and a few sparks; no star.
// It only draws over the stage: the blow's damage and the hurt are the rule's
// and the page's own.
import 'dart:math';

import 'package:flutter/material.dart';

import '../screens/fight/fight_page_style.dart';
import 'goblin_blow_clips.dart';

class GoblinMomentFx extends StatefulWidget {
  const GoblinMomentFx({
    super.key,
    required this.shotSerial,
    required this.backfired,
    required this.picture,
    required this.bench,
    required this.hero,
    required this.foe,
    this.clip,
  });

  /// Goes up with each shot; the moment plays once for each.
  final int shotSerial;
  final bool backfired;

  /// The weapon's picture (96 x 96 at 1 dp, foot on row 92).
  final String picture;

  /// Where the weapon stands (the foot line's middle), the hero's middle and
  /// the aimed foe's middle and feet, in the stage's own coordinates.
  final Offset bench, hero;
  final Offset? foe;

  /// The weapon's own blow (goblin_blow_clips.dart), played on the foe; null:
  /// the weapon's picture comes down on it instead.
  final GoblinBlowClip? clip;

  @override
  State<GoblinMomentFx> createState() => _GoblinMomentFxState();
}

class _GoblinMomentFxState extends State<GoblinMomentFx>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  bool _backfire = false;
  Offset? _foe;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The clip's frames ready before the first shot, so it never stutters.
    for (final f in widget.clip?.frames ?? const <String>[]) {
      precacheImage(AssetImage(f), context);
    }
  }

  @override
  void didUpdateWidget(GoblinMomentFx old) {
    super.didUpdateWidget(old);
    if (widget.shotSerial != old.shotSerial && widget.shotSerial > 0) {
      _backfire = widget.backfired;
      _foe = widget.foe;
      // The clip takes its own time (its frames' durations).
      final clip = widget.clip;
      _c.duration = Duration(
          milliseconds: !_backfire && clip != null ? clip.totalMs : 900);
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            if (t == 0 || t == 1) return const SizedBox.expand();
            final foe = _foe;
            final clip = !_backfire && widget.clip != null;
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: CustomPaint(
                      painter: _FxPainter(
                          t: t,
                          backfire: _backfire,
                          clip: clip,
                          bench: widget.bench,
                          hero: widget.hero,
                          foe: foe))),
              // The weapon's own blow on the foe, frame by frame: its impact
              // point on the foe's feet.
              if (clip && foe != null)
                Builder(builder: (context) {
                  final c = widget.clip!;
                  final i = c.frameAt((t * c.totalMs).floor());
                  final o = c.originOf(i, foe);
                  return Positioned(
                      left: o.dx,
                      top: o.dy,
                      child: Image.asset(c.frames[i],
                          filterQuality: FilterQuality.none,
                          gaplessPlayback: true,
                          width: c.size.width,
                          height: c.size.height));
                })
              // The weapon falling on the foe (a shot only).
              else if (!_backfire && foe != null && t < .5)
                Builder(builder: (context) {
                  final k = (t / .3).clamp(0.0, 1.0);
                  final e = k * k;
                  final at = Offset(foe.dx, foe.dy - 40 - 150 * (1 - e));
                  return Positioned(
                      left: at.dx - 48,
                      top: at.dy - 92,
                      child: Opacity(
                          opacity: t < .3 ? 1 : 1 - (t - .3) / .2,
                          child: Transform.rotate(
                              angle: -.2 * (1 - e),
                              child: Image.asset(widget.picture,
                                  filterQuality: FilterQuality.none,
                                  width: 96,
                                  height: 96))));
                }),
            ]);
          }));
}

class _FxPainter extends CustomPainter {
  _FxPainter(
      {required this.t,
      required this.backfire,
      required this.clip,
      required this.bench,
      required this.hero,
      required this.foe});
  final double t;
  final bool backfire;
  final bool clip;
  final Offset bench, hero;
  final Offset? foe;

  // Flat masses in the page's own darks, a few sparks in its warm colours.
  static const _ink = fxOutline;
  static const _smoke = fxShadow;

  void _blob(Canvas canvas, Offset c, double r, Color col, int seed) {
    final rs = Random(seed);
    final path = Path();
    for (var i = 0; i < 12; i++) {
      final a = i * 2 * pi / 12;
      final rr = r * (.62 + rs.nextDouble() * .5);
      final p = Offset(c.dx + cos(a) * rr, c.dy + sin(a) * rr * .85);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = col);
  }

  void _sparks(Canvas canvas, Offset c, double reach, int seed, double age) {
    final rs = Random(seed);
    final cols = [fxAffliction, fxWindUp, fxPaper];
    for (var i = 0; i < 12; i++) {
      final a = rs.nextDouble() * 2 * pi;
      final r = reach * (.3 + rs.nextDouble() * .7) * (.4 + age);
      final s = 2.0 + rs.nextInt(3);
      canvas.drawRect(
          Rect.fromLTWH(c.dx + cos(a) * r, c.dy + sin(a) * r, s, s),
          Paint()
            ..color = cols[i % 3].withValues(alpha: (1 - age).clamp(0, 1)));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (clip) return;
    if (!backfire) {
      final f = foe;
      if (f == null || t < .3) return;
      final age = ((t - .3) / .7).clamp(0.0, 1.0);
      final a = (1 - age).clamp(0.0, 1.0);
      for (var i = 0; i < 6; i++) {
        final ang = pi + i * pi / 5;
        final d = 10 + 34 * age;
        _blob(
            canvas,
            Offset(f.dx + cos(ang) * d, f.dy - 8 + sin(ang) * d * .35),
            9 + 7 * (1 - age),
            _ink.withValues(alpha: .8 * a),
            10 + i);
      }
      _sparks(canvas, Offset(f.dx, f.dy - 30), 46, 5, age);
      return;
    }
    // The backfire: the mass bulges, then smoke, chunks and sparks at the
    // bench, a few sparks over the goblin.
    final age = t.clamp(0.0, 1.0);
    final a = (1 - age).clamp(0.0, 1.0);
    final c = bench.translate(0, -30);
    for (var i = 0; i < 7; i++) {
      final ang = i * 2 * pi / 7 + .4;
      final d = 8 + 40 * age;
      _blob(
          canvas,
          Offset(c.dx + cos(ang) * d, c.dy + sin(ang) * d * .8 - 20 * age),
          14 + 10 * age,
          _smoke.withValues(alpha: .85 * a),
          30 + i);
    }
    final rs = Random(3);
    for (var i = 0; i < 6; i++) {
      final ang = rs.nextDouble() * 2 * pi;
      final d = 10 + 56 * age;
      canvas.drawRect(
          Rect.fromCenter(
              center: Offset(c.dx + cos(ang) * d,
                  c.dy + sin(ang) * d * .8 + 30 * age * age),
              width: 6 + rs.nextInt(5).toDouble(),
              height: 5 + rs.nextInt(4).toDouble()),
          Paint()..color = fxShadow.withValues(alpha: a));
    }
    _sparks(canvas, c, 58, 9, age);
    _sparks(canvas, hero.translate(0, -24), 26, 21, age);
  }

  @override
  bool shouldRepaint(_FxPainter old) => old.t != t || old.backfire != backfire;
}
