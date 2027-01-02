// The way between the Tower's fights and its fires (the user's yes of
// 1 January 2027): a fight won, the camera walks on along the fight's own
// floor to its far door (the plate only, in whole steps: the figures and the
// words fade first, never resized), a short dark, then the floor page opens
// from the dark round its fire. Leaving the fire for the next fight, the dark
// comes down as the camera climbs one floor (up in the Tower; in the Descent
// it goes down a depth: the dark rises), and the fight opens from it.
//
// About 0.9 s in all against today's plain slides. A tap skips to the end of
// any step. Reduce Motion: short fades only. A giant's page keeps its own
// entrance, and after a giant the way out is a plain fade (its page is its
// own painting, not a floor to walk along).
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'fight_plates.dart' show FightPlateImages;
import 'tower_brutal_plates.dart'
    show BrutalPlate, brutalPlateOf, towerBrutalInk, towerWardenVeil;

/// The steps' lengths, in ms.
const int towerWalkOnMs = 450;
const int towerDarkMs = 100;
const int towerRevealMs = 250;
const int towerClimbMs = 400;
const int towerOpenMs = 150;

/// Reduce Motion's fades.
const int _fadeMs = 150;

/// A plain page route's length (MaterialPageRoute's), with the steps off.
const int _plainMs = 300;

/// Where the floor page's fire stands, as a fraction of the page (the
/// bonfire's scene: the fire right of the seated hero, near the foot).
const Alignment towerRevealCentre = Alignment(-0.36, 0.86);

/// While the climb's dark comes down over the floor page (from the tap on
/// Fight until the fight's page is pushed): the floor page refuses Back then.
final ValueNotifier<bool> towerClimbing = ValueNotifier(false);

/// Tests: every step's length at zero (the flow, not the look).
bool towerTransitionsOff = false;

bool _still(BuildContext context) =>
    towerTransitionsOff || MediaQuery.of(context).disableAnimations;

/// The fight's page, opened from the dark and left by the walk on.
class TowerFightRoute<T> extends PageRouteBuilder<T> {
  TowerFightRoute({
    required WidgetBuilder builder,
    required this.plate,
    required this.walkOn,
    this.giant = false,
    this.veil = false,
    this.onOpen,
  }) : super(
          pageBuilder: (context, _, __) => builder(context),
          // With the steps off (tests), the page route's own 300 ms as
          // before: the page under it stays built while it opens.
          transitionDuration: Duration(
              milliseconds: towerTransitionsOff ? _plainMs : towerOpenMs),
          reverseTransitionDuration: Duration(
              milliseconds:
                  towerTransitionsOff ? _plainMs : towerWalkOnMs + towerDarkMs),
        );

  /// The plate the fight is drawn on (its far floor is walked along).
  final String? plate;

  /// Whether the way out is the walk on (a fight won); else a fade.
  final bool Function() walkOn;

  /// A giant's page: its own entrance, a fade out.
  final bool giant;

  /// A guardian's floor: the plate is walked along under the same darker tone
  /// as the fight's.
  final bool veil;

  /// Once the page's first frame is drawn (its own black, the fight fading
  /// in over it): the climb's dark above goes then.
  final VoidCallback? onOpen;

  @override
  TickerFuture didPush() {
    final opening = super.didPush();
    if (onOpen case final open?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => open());
      WidgetsBinding.instance.scheduleFrame();
    }
    return opening;
  }

  OverlayEntry? _reveal;
  final ValueNotifier<bool> _revealGo = ValueNotifier(false);

  /// A tap during a step: straight to its end.
  void _skip() {
    final c = controller;
    if (c == null || !c.isAnimating) return;
    c.value = c.status == AnimationStatus.reverse ? 0 : 1;
  }

  @override
  bool didPop(T? result) {
    // The floor page under us opens from the dark: the dark is laid over it
    // now, under our own page, and opens once we are gone.
    final overlay = navigator?.overlay;
    if (overlay != null && overlayEntries.isNotEmpty && !towerTransitionsOff) {
      final entry = OverlayEntry(
          builder: (context) => _TowerReveal(
              go: _revealGo,
              onDone: () {
                _reveal?.remove();
                _reveal = null;
              }));
      _reveal = entry;
      overlay.insert(entry, below: overlayEntries.first);
      void started(AnimationStatus s) {
        if (s == AnimationStatus.dismissed) {
          animation?.removeStatusListener(started);
          _revealGo.value = true;
        }
      }

      animation?.addStatusListener(started);
    }
    return super.didPop(result);
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final still = _still(context);
    final Widget moving;
    if (animation.status == AnimationStatus.reverse &&
        walkOn() &&
        !giant &&
        !still &&
        plate != null) {
      moving = AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) =>
              _walkOn(1 - animation.value, child!, plate!, veil: veil));
    } else {
      // In from the dark (out into it when the fight is left another way).
      moving = Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Colors.black),
        FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child),
      ]);
    }
    return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _skip(),
        child: moving);
  }

  @override
  void dispose() {
    // The floor page's dark outlives this page: it opens now if it has not
    // (it takes itself away once open).
    _revealGo.value = true;
    super.dispose();
  }
}

/// The walk on at [t] (0 to 1 over the walk and the dark): the page's words
/// and figures fade in its first third, the plate alone pushes on to its far
/// door in four whole steps, then the dark.
Widget _walkOn(double t, Widget page, String plate, {bool veil = false}) {
  const walk = towerWalkOnMs / (towerWalkOnMs + towerDarkMs);
  final p = (t / walk).clamp(0.0, 1.0);
  final pageFade = (1 - p / 0.34).clamp(0.0, 1.0);
  final step = (p * 4).floor().clamp(0, 3);
  final dark = t <= walk ? 0.0 : ((t - walk) / (1 - walk)).clamp(0.0, 1.0);
  return Stack(fit: StackFit.expand, children: [
    const ColoredBox(color: Colors.black),
    LayoutBuilder(
        builder: (context, box) => CustomPaint(
            key: const Key('tower_walk_on'),
            painter: _WalkOnPainter(FightPlateImages.of(plate),
                zoom: 1 + 0.25 * step,
                // A brutalist plate: the page's own fit (to width, its floor
                // row where the page laid it).
                brutal: brutalPlateOf(plate),
                floorY: FightPlateImages.floorYs[plate],
                // The simple page cuts its sky on a short screen.
                veil: veil,
                crop: box.maxHeight < 700 ? 118 : 0))),
    if (pageFade > 0) Opacity(opacity: pageFade, child: page),
    if (dark > 0 || p >= 1)
      ColoredBox(
          color: Colors.black
              .withValues(alpha: p >= 1 ? math.max(dark, .35) : dark)),
  ]);
}

class _WalkOnPainter extends CustomPainter {
  _WalkOnPainter(this.image,
      {required this.zoom,
      required this.crop,
      this.brutal,
      this.floorY,
      this.veil = false});
  final ui.Image? image;
  final double zoom, crop;
  final BrutalPlate? brutal;
  final double? floorY;
  final bool veil;

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;
    // Never past the page (the phone's bars, a wide window's margins): the
    // dark covers the page only (QA's read of 2.10.567).
    canvas.clipRect(Offset.zero & size);
    final w = img.width.toDouble(), h = img.height.toDouble();
    if ((brutal, floorY) case (final b?, final y?)) {
      // As the page draws it (fight_backdrop.dart): fit to width, the floor
      // row at [y], ink round it; then the push towards the far door, about
      // the floor row's middle, which holds its place.
      final s = size.width / w;
      final base =
          Rect.fromLTWH(0, y - b.row * h / b.rows * s, size.width, h * s);
      final focus = Offset(size.width / 2, y - 40);
      final dst = Rect.fromLTRB(
          focus.dx + (base.left - focus.dx) * zoom,
          focus.dy + (base.top - focus.dy) * zoom,
          focus.dx + (base.right - focus.dx) * zoom,
          focus.dy + (base.bottom - focus.dy) * zoom);
      final paint = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false;
      canvas.drawRect(Offset.zero & size, Paint()..color = towerBrutalInk);
      canvas.drawImageRect(img, Offset.zero & Size(w, h), dst, paint);
      // Under the plate's last row (the page's die strip stood there): the
      // floor goes on to the foot in its own colour, no black band.
      if (dst.bottom < size.height) {
        canvas.drawImageRect(
            img,
            Rect.fromLTWH(0, h - 1, w, 1),
            Rect.fromLTRB(dst.left, dst.bottom - 1, dst.right, size.height),
            paint);
      }
      if (veil) {
        canvas.drawRect(Offset.zero & size, Paint()..color = towerWardenVeil);
      }
      return;
    }
    // The page's own fit (cover, centred, the sky cut on a short screen),
    // then the push towards the far door (about 45% down the plate).
    final box = Size(size.width, size.height + crop);
    final k = math.max(box.width / w, box.height / h) * zoom;
    final focus = Offset(w / 2, h * 0.45);
    final at = Offset(size.width / 2, (box.height * 0.45) - crop);
    final t = (zoom - 1) / 0.75;
    final c =
        Offset(w / 2 + (focus.dx - w / 2) * t, h / 2 + (focus.dy - h / 2) * t);
    final centre = Offset(size.width / 2,
        (box.height / 2 - crop) + (at.dy - (box.height / 2 - crop)) * t);
    final dst = Rect.fromCenter(
        center: centre - Offset((c.dx - w / 2) * k, (c.dy - h / 2) * k),
        width: w * k,
        height: h * k);
    canvas.drawImageRect(
        img,
        Offset.zero & Size(w, h),
        dst,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_WalkOnPainter old) =>
      old.image != image ||
      old.zoom != zoom ||
      old.crop != crop ||
      old.brutal != brutal ||
      old.floorY != floorY ||
      old.veil != veil;
}

/// The floor page opening from the dark round its fire.
class _TowerReveal extends StatefulWidget {
  const _TowerReveal({required this.go, required this.onDone});
  final ValueNotifier<bool> go;
  final VoidCallback onDone;

  @override
  State<_TowerReveal> createState() => _TowerRevealState();
}

class _TowerRevealState extends State<_TowerReveal>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    widget.go.addListener(_go);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
  }

  void _go() {
    if (!widget.go.value || _c.isAnimating) return;
    _c.duration =
        Duration(milliseconds: _still(context) ? _fadeMs : towerRevealMs);
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    widget.go.removeListener(_go);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (_c.isAnimating) _c.value = 1;
      },
      child: IgnorePointer(
          child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = _c.value;
                if (_still(context)) {
                  return ColoredBox(
                      color: Colors.black.withValues(alpha: 1 - t));
                }
                // A round of light from the fire, soft-edged, wide enough at
                // the end to leave no corner dark.
                return CustomPaint(
                    key: const Key('tower_reveal'),
                    size: Size.infinite,
                    painter: _RevealPainter(Curves.easeOut.transform(t)));
              })));
}

class _RevealPainter extends CustomPainter {
  _RevealPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = towerRevealCentre.alongSize(size);
    final far = size.longestSide * 1.25;
    final r = 24 + far * t;
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(centre, r, [
            Colors.transparent,
            Colors.transparent,
            Colors.black,
          ], [
            0,
            .6,
            1
          ]));
  }

  @override
  bool shouldRepaint(_RevealPainter old) => old.t != t;
}

/// The climb before the next fight: the dark comes down over the floor page
/// (goes up in the Descent) as the camera climbs a floor. Returns once the
/// page is covered, with the means to take the dark away (once the fight's
/// own page stands over it).
Future<VoidCallback> towerClimb(BuildContext context,
    {bool descent = false}) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: false);
  if (overlay == null || towerTransitionsOff) return () {};
  final done = Completer<void>();
  late final OverlayEntry entry;
  entry = OverlayEntry(
      builder: (context) =>
          _TowerClimb(descent: descent, onCovered: done.complete));
  overlay.insert(entry);
  await done.future;
  return () {
    if (entry.mounted) entry.remove();
  };
}

class _TowerClimb extends StatefulWidget {
  const _TowerClimb({required this.descent, required this.onCovered});
  final bool descent;
  final VoidCallback onCovered;

  @override
  State<_TowerClimb> createState() => _TowerClimbState();
}

class _TowerClimbState extends State<_TowerClimb>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);
  bool _told = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value > 0) return;
    _c.duration =
        Duration(milliseconds: _still(context) ? _fadeMs : towerClimbMs);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_told) {
        _told = true;
        widget.onCovered();
      }
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        if (_c.isAnimating) _c.value = 1;
      },
      child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_c.value);
            if (_still(context)) {
              return ColoredBox(color: Colors.black.withValues(alpha: t));
            }
            // The page itself slides away (the camera climbs past it) under
            // a dark that follows it in.
            return LayoutBuilder(builder: (context, box) {
              final h = box.maxHeight;
              return Stack(key: const Key('tower_climb_dark'), children: [
                Positioned(
                    left: 0,
                    right: 0,
                    top: widget.descent ? null : -h + h * t,
                    bottom: widget.descent ? -h + h * t : null,
                    height: h,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: widget.descent
                                    ? Alignment.bottomCenter
                                    : Alignment.topCenter,
                                end: widget.descent
                                    ? Alignment.topCenter
                                    : Alignment.bottomCenter,
                                colors: [
                          Colors.black,
                          Colors.black,
                          Colors.black.withValues(alpha: .8),
                        ],
                                stops: const [
                          0,
                          .8,
                          1
                        ])))),
              ]);
            });
          }));
}
