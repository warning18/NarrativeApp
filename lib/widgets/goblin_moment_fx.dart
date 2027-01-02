// The goblin's two shots on the fight page (UX, 2.10.567): the weapon coming
// down on the aimed foe, and the backfire: the machine breaking in the
// goblin's hands. Flat ink masses, square chunks and a few sparks; no star.
// It only draws over the stage: the blow's damage and the hurt are the rule's
// and the page's own.
import 'dart:math';

import 'package:flutter/material.dart';

import '../screens/fight/fight_page_style.dart';
import '../theme/palette.dart' show Palette;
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
    this.backfireClip,
    this.benchScale = 1,
    this.playing,
    this.ownFirstFrame = false,
    this.parts = 1,
    this.foes = const [],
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

  /// The weapon's own blow (goblin_blow_clips.dart), played on the foe or on
  /// its bench; null: the weapon's picture comes down on the foe instead.
  final GoblinBlowClip? clip;

  /// The backfire's clip for the parts that broke; null: flat ink masses.
  final GoblinBlowClip? backfireClip;

  /// Told whether a moment is playing (the page then takes every tap: the tap
  /// that skips it presses nothing under it).
  final ValueNotifier<bool>? playing;

  /// The bench weapon's drawn size over the art's 96: the backfire on the
  /// bench is drawn at that scale (a short screen's weapon is smaller).
  final double benchScale;

  /// The backfire's first frame is the Boom Hammer's: the other weapons show
  /// their own picture in its place.
  final bool ownFirstFrame;

  /// The parts the shot spent (the crossbow fires one bolt for each).
  final int parts;

  /// Every living foe's feet (the bomb's cloud covers them all).
  final List<Offset> foes;

  @override
  State<GoblinMomentFx> createState() => GoblinMomentFxState();
}

class GoblinMomentFxState extends State<GoblinMomentFx>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  bool _backfire = false;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      final on = status == AnimationStatus.forward;
      // Not inside a build (a shot starts as the page rebuilds).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.playing?.value = on;
      });
    });
  }

  Offset? _foe;
  List<Offset> _foes = const [];
  int _parts = 1;

  /// The clip this shot plays: the backfire's or the weapon's own.
  GoblinBlowClip? get _clip => _backfire ? widget.backfireClip : widget.clip;

  /// A tap ends the moment at once.
  void skip() {
    if (_c.isAnimating) _c.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The clips' frames ready before the first shot, so none stutters.
    for (final clip in [widget.clip, widget.backfireClip]) {
      for (final f in clip?.frames ?? const <String>[]) {
        precacheImage(AssetImage(f), context);
      }
    }
    if (widget.clip?.bolt case final b?) precacheImage(AssetImage(b), context);
  }

  @override
  void didUpdateWidget(GoblinMomentFx oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shotSerial != oldWidget.shotSerial && widget.shotSerial > 0) {
      _backfire = widget.backfired;
      _foe = widget.foe;
      _foes = widget.foes.isEmpty && widget.foe != null
          ? [widget.foe!]
          : widget.foes;
      _parts = widget.parts;
      // Reduce Motion: the impact frame alone, held a moment.
      _still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      final clip = _clip;
      _c.duration = Duration(
          milliseconds:
              _still ? 450 : clip?.playMs(_foes.length, parts: _parts) ?? 900);
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// A frame drawn with its [GoblinBlowClip.wrapCentre] on [centre].
  Widget _wrapImage(GoblinBlowClip c, int i, Offset centre) {
    final o = centre - c.wrapCentre;
    return Positioned(
        left: o.dx,
        top: o.dy,
        // The steam's masses touch the top of Art's canvas: the top rows
        // dissolve rather than end flat.
        child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Palette.alpha00Paper100, Palette.white],
                stops: [0, .16]).createShader(r),
            child: Image.asset(c.frames[i],
                filterQuality: FilterQuality.none,
                gaplessPlayback: true,
                width: c.size.width,
                height: c.size.height)));
  }

  Widget _clipImage(GoblinBlowClip c, int i, Offset anchor,
      {bool flip = false, double opacity = 1}) {
    final s = c.onBench && _backfire ? widget.benchScale : 1.0;
    // The hammer shows on the first frame of the large burst, the first two
    // of the medium and the first three of the small (until the smoke).
    final hammerFrames = identical(c, backfireSmall)
        ? 3
        : identical(c, backfireMedium)
            ? 2
            : 1;
    if (_backfire && i < hammerFrames && widget.ownFirstFrame) {
      // Not the hammer: the weapon itself, on the bench, as it was.
      return Positioned(
          left: anchor.dx - 48 * s,
          top: anchor.dy - 96 * s,
          child: Image.asset(widget.picture,
              filterQuality: FilterQuality.none,
              gaplessPlayback: true,
              width: 96 * s,
              height: 96 * s));
    }
    final o = c.originOf(i, anchor);
    Widget image = Image.asset(c.frames[i],
        filterQuality: FilterQuality.none,
        gaplessPlayback: true,
        width: c.size.width,
        height: c.size.height);
    if (s != 1) {
      image = Transform(
          alignment: FractionalOffset(
              c.impact.dx / c.size.width, c.impact.dy / c.size.height),
          transform: Matrix4.diagonal3Values(s, s, 1),
          child: image);
    }
    // Mirrored about the frame's middle column (the mass stands on it).
    return Positioned(
        left: o.dx,
        top: o.dy,
        child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: flip ? Transform.flip(flipX: true, child: image) : image));
  }

  /// The bomb on the ground between the foes, then its cloud over every foe,
  /// one after the other, mirrored on every second; the cloud fades last.
  Widget _spreadBurst(GoblinBlowClip c, double ms) {
    final mid = Offset(
        _foes.map((f) => f.dx).reduce((a, b) => a + b) / _foes.length,
        _foes.map((f) => f.dy).reduce((a, b) => a + b) / _foes.length);
    final first = c.durations.first;
    if (_still) {
      return Stack(clipBehavior: Clip.none, children: [
        for (final f in _foes) _clipImage(c, c.impactFrame, f),
      ]);
    }
    return Stack(clipBehavior: Clip.none, children: [
      if (ms < first) _clipImage(c, 0, mid),
      for (final (k, f) in _foes.indexed)
        Builder(builder: (context) {
          final local = ms - k * GoblinBlowClip.spreadStaggerMs;
          if (local < first) return const SizedBox.shrink();
          final over = local - c.totalMs;
          if (over >= c.fadeMs) return const SizedBox.shrink();
          return _clipImage(c, c.frameAt(local.floor()), f,
              flip: k.isOdd, opacity: over > 0 ? 1 - over / c.fadeMs : 1);
        }),
    ]);
  }

  /// One bolt for each part, flying from the turned crossbow's muzzle to the
  /// foe, one after the other.
  List<Widget> _bolts(GoblinBlowClip c, double ms) {
    final foe = _foe;
    if (foe == null || c.bolt == null) return const [];
    final from = c.originOf(c.impactFrame, widget.bench) + c.muzzle;
    final to = foe.translate(0, -36);
    final angle = atan2(to.dy - from.dy, to.dx - from.dx);
    return [
      for (var k = 0; k < _parts; k++)
        Builder(builder: (context) {
          final start = GoblinBlowClip.boltsFromMs +
              k * GoblinBlowClip.boltStaggerMs.toDouble();
          final f = (ms - start) / GoblinBlowClip.boltFlightMs;
          if (f < 0 || f >= 1) return const SizedBox.shrink();
          final at = Offset.lerp(from, to, f)!;
          return Positioned(
              left: at.dx - 20,
              top: at.dy - 6.5,
              child: Transform.rotate(
                  angle: angle,
                  child: Image.asset(c.bolt!,
                      filterQuality: FilterQuality.none,
                      width: 40,
                      height: 13)));
        }),
    ];
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            if (t == 0 || t == 1) return const SizedBox.expand();
            final foe = _foe;
            final c = _clip;
            final anchor = c == null
                ? null
                : c.onBench
                    ? widget.bench
                    : foe;
            if (c != null && c.spread && !_backfire && _foes.isNotEmpty) {
              return _spreadBurst(c, t * _c.duration!.inMilliseconds);
            }
            if (_still && c != null && anchor != null) {
              return Stack(clipBehavior: Clip.none, children: [
                _clipImage(c, c.impactFrame, anchor),
              ]);
            }
            final ms = t * (_c.duration!.inMilliseconds);
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: CustomPaint(
                      painter: _FxPainter(
                          t: t,
                          backfire: _backfire,
                          clip: c != null,
                          bench: widget.bench,
                          hero: widget.hero,
                          foe: foe))),
              // The weapon's own blow, frame by frame: its impact point on
              // the foe's feet (or on the bench's foot).
              if (c != null && anchor != null)
                if (c.wrapFrom >= 0 && c.frameAt(ms.floor()) >= c.wrapFrom)
                  _wrapImage(c, c.frameAt(ms.floor()), widget.hero)
                else
                  _clipImage(c, c.frameAt(ms.floor()), anchor),
              if (c != null && !_backfire) ..._bolts(c, ms),
              // The weapon falling on the foe (a shot with no clip).
              if (c == null && !_backfire && foe != null && t < .5)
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
