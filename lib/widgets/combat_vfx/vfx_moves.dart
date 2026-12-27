// The moves a slash, a bolt and a fireball add to their strips (v2.10.263,
// the user's pick of the animation review, proposal A for each): square
// pixels only, never a line. The bolt's spark gathers in the caster's hand and
// crosses with a short trail, then a ring of ten squares opens; the fireball's
// flame grows in the hand, and embers fall and a scorch glows after it bursts;
// each blow throws a few square sparks. The knockback, the shake and the
// number's pop are in [VfxRecoil] and the number's painter.
part of '../combat_vfx.dart';

/// How far a blow of [style] pushes its target back, in pixels, and how far it
/// shakes it.
({double knock, double shake}) vfxKnockOf(VfxStyle style) => switch (style) {
      VfxStyle.slash => (knock: 12.0, shake: 2.0),
      VfxStyle.bolt => (knock: 6.0, shake: 1.0),
      VfxStyle.fireball => (knock: 12.0, shake: 3.0),
      _ => (knock: 0.0, shake: 0.0),
    };

/// A pixel: a square [size] wide on the 2-pixel grid.
void _pixel(Canvas canvas, Offset at, Color color, double size) {
  canvas.drawRect(
    Rect.fromLTWH((at.dx / 2).floor() * 2, (at.dy / 2).floor() * 2, size, size),
    Paint()
      ..isAntiAlias = false
      ..color = color,
  );
}

extension _FxMoves on _Fx {
  /// The caller of every move below: nothing for a style without moves.
  void _moves() {
    if (!vfxHasMoves(burst.style) || !burst.hit) return;
    final at = vfxImpactAt(burst.style);
    final hand = sourceRect?.center ?? _from;
    switch (burst.style) {
      case VfxStyle.bolt:
        _gather(hand, 0, 0.14, secondary, 8);
        _boltFlight(hand, 0.14, at);
        _ring10(at);
      case VfxStyle.fireball:
        _gather(hand, 0, 0.15, primary, 14);
        _embersAndScorch(at);
      default:
        break;
    }
    _sparkSquares(at);
  }

  /// A spark or flame that grows in the caster's hand over [t0]..[t1], with
  /// squares drawn into it.
  void _gather(Offset hand, double t0, double t1, Color color, double max) {
    final k = _window(t, t0, t1 - t0);
    if (k == null) return;
    final size = (2 + (max - 2) * _easeOut(k)).roundToDouble();
    _pixel(canvas, hand - Offset(size / 2, size / 2), color, size);
    _pixel(
      canvas,
      hand - Offset(size / 4, size / 4),
      Colors.white,
      (size / 2).roundToDouble(),
    );
    for (var i = 0; i < 4; i++) {
      final a = i * pi / 2 + k * 3;
      final r = (1 - k) * s * 0.35 + 6;
      _pixel(canvas, hand + Offset(cos(a), sin(a)) * r, secondary, 2);
    }
  }

  /// The bolt crossing from [hand] to the target between [t0] and [t1], six
  /// squares of trail behind its head.
  void _boltFlight(Offset hand, double t0, double t1) {
    final k = _window(t, t0, t1 - t0);
    if (k == null) return;
    for (var i = 5; i >= 0; i--) {
      final back = (k - i * 0.05).clamp(0.0, 1.0);
      final p = Offset.lerp(hand, c, back)!;
      final size = i == 0 ? 8.0 : 6.0 - i * 0.7;
      _pixel(
        canvas,
        p - Offset(size / 2, size / 2),
        i == 0 ? Colors.white : secondary.withValues(alpha: 1 - i * 0.15),
        size.roundToDouble(),
      );
    }
  }

  /// Ten squares in a ring that opens from the target at the blow.
  void _ring10(double at) {
    final k = _window(t, at, 0.3);
    if (k == null) return;
    final r = s * 0.7 * _easeOut(k);
    for (var i = 0; i < 10; i++) {
      final a = i * 2 * pi / 10;
      _pixel(
        canvas,
        c + Offset(cos(a), sin(a)) * r,
        (i.isEven ? primary : secondary).withValues(alpha: 1 - k),
        4,
      );
    }
  }

  /// Embers that fall after the fireball bursts, and a scorch that glows on
  /// the floor under the target and fades.
  void _embersAndScorch(double at) {
    final k = _window(t, at, 0.5);
    if (k == null) return;
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(0, s * 0.45),
        width: s * 1.1,
        height: s * 0.28,
      ),
      _fill(primary, 0.28 * (1 - k)),
    );
    for (var i = 0; i < 9; i++) {
      final q = p[i];
      final a = -pi / 2 + (q.dx * 1.1);
      final out = s * 0.6 * q.speed * _easeOut(min(1, k * 2));
      final fall = k * k * s * 0.9;
      _pixel(
        canvas,
        c + Offset(cos(a) * out, sin(a) * out * 0.7 + fall),
        (i % 3 == 0 ? secondary : primary).withValues(alpha: 1 - k),
        k < 0.5 ? 4 : 2,
      );
    }
  }

  /// Cream, gold and the effect's colours: eight squares thrown from the
  /// target when the blow lands.
  void _sparkSquares(double at) {
    final k = _window(t, at, 0.3);
    if (k == null) return;
    for (var i = 0; i < 8; i++) {
      final q = p[i + 10];
      final a = q.angle;
      final d = s * 0.55 * q.speed * _easeOut(k);
      _pixel(
        canvas,
        c + Offset(cos(a) * d, sin(a) * d),
        (i.isEven ? Colors.white : secondary).withValues(alpha: 1 - k * 0.7),
        k < 0.6 ? 4 : 2,
      );
    }
  }
}
