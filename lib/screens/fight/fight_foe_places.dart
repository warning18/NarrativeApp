// Where each foe stands on the fight page by the look of its front view (the
// user's ask of 24 December 2026: "find other places like slightly more on
// the right or on top right for some winged or less human creatures"). A
// small table and a few widgets for the page (UX-2's fight_simple.dart): the
// page keeps its own spots on the far floor line and shifts each foe from
// there. Same pixel sizes, still facing us, idle only. Looks only.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/tower_brutal_plates.dart' show towerBrutalInk;

/// How a foe's front view stands.
enum FoeStance {
  /// On its feet (most foes): its spot on the far floor line, unchanged.
  standing,

  /// A beast low to the ground or crawling: a little right, a little lower.
  low,

  /// Floats with no feet (a spirit): a little right, a little above the floor.
  floating,

  /// Flies: up in the air at the top right, a small shadow on the floor.
  winged,

  /// A large creature that is not a person: a little right, feet on the floor.
  large,
}

/// The front views sorted by look (the manager's list of 24 December), keyed
/// on the PICTURE drawn (its file name without `_south` and `.png`), not the
/// foe's id: several foes share one picture. A picture not listed stands.
const Map<String, FoeStance> _stances = {
  'angel_sentinel': FoeStance.winged,
  // The Pit Wretch ('demon_imp') stands: its picture has its feet and its
  // own shadow on the floor; lifted, a second shadow showed under it (the
  // user's screenshot of 30 December 2026).
  'void_wisp': FoeStance.floating,
  'void_manifestation': FoeStance.floating,
  'harbor_rat': FoeStance.low,
  'void_hound': FoeStance.low,
  'plague_hound': FoeStance.low,
  'rat_matriarch': FoeStance.low,
  'catacomb_ghoul': FoeStance.low,
  // Not human, on their feet: a little right ("winged or less human").
  'tear_spawn': FoeStance.large,
  'strand_colossus': FoeStance.large,
  'hollow_reflection': FoeStance.large,
  'descent_moss_warden': FoeStance.large,
};

/// The picture's key: `assets/visuals/boss_south/tear_spawn.png` and
/// `.../foes_front/void_hound_south.png` read `tear_spawn`, `void_hound`.
String foePictureKey(String picture) =>
    picture.split('/').last.replaceAll('.png', '').replaceAll('_south', '');

/// Rooted foes keep their spot whatever their look (a hand out of the ground).
const Set<String> _rooted = {'descent_waking_finger'};

/// The stance of the foe drawn with [picture] (its asset path, or its key).
FoeStance foeStanceOf(String picture) {
  final key = foePictureKey(picture);
  return _rooted.contains(key)
      ? FoeStance.standing
      : _stances[key] ?? FoeStance.standing;
}

/// How far a foe of a stance moves from its spot on the floor line.
/// [dx]: to the right, as a share of the floor's free width; [lift]: up, in
/// the foe's own figure heights (negative: lower, closer to us); [shadow]: a
/// small shadow stays on the floor under it; [hover]: the dp of its slow
/// hover (0 for none).
typedef FoePlace = ({double dx, double lift, bool shadow, double hover});

/// The winged foes' height, in figure heights above the floor line (two to
/// compare: 1.1 and 1.5).
double foeWingedLift = 1.5;

/// Pictures only: false puts every foe back on its plain spot (to compare).
bool foePlacesOn = true;

FoePlace foePlaceOf(FoeStance stance) =>
    switch (foePlacesOn ? stance : FoeStance.standing) {
      FoeStance.standing => (dx: 0, lift: 0, shadow: false, hover: 0),
      FoeStance.low => (dx: .08, lift: -.08, shadow: false, hover: 0),
      FoeStance.large => (dx: .18, lift: 0, shadow: false, hover: 0),
      FoeStance.floating => (dx: .08, lift: .25, shadow: true, hover: 3),
      FoeStance.winged => (
          dx: .42,
          lift: foeWingedLift,
          shadow: true,
          hover: 3
        ),
    };

/// Pictures only: a foe's look by its place in the fight (a stand-in front
/// view), to show cases the Tower does not deal today (a winged foe with
/// others). Empty in the game.
Map<int, String> foeLookOverride = {};

/// A foe's spot on the page, from its spot on the floor line: [cx] (its
/// centre) and [feetY], [figureH] its figure's height, [floorWidth] the
/// floor's free width; the result stays [margin] inside a [pageWidth] page.
({double cx, double feetY}) foeSpotOf(FoeStance stance,
    {required double cx,
    required double feetY,
    required double figureH,
    required double floorWidth,
    required double pageWidth,
    double floorLeft = 0,
    double figureW = 0,
    double margin = 8}) {
  final p = foePlaceOf(stance);
  final half = figureW / 2;
  // A flyer keeps to the right half of the floor whatever its rank, then
  // rises to the top right.
  final from = stance == FoeStance.winged
      ? math.max(cx, floorLeft + floorWidth / 2)
      : cx;
  return (
    cx: (from + p.dx * floorWidth).clamp(
        margin + half, math.max(margin + half, pageWidth - margin - half)),
    feetY: feetY - p.lift * figureH,
  );
}

/// A slow hover of [amplitude] dp (a 2.6 s breath); still under Reduce
/// Motion or at 0.
class FoeHover extends StatefulWidget {
  const FoeHover(
      {super.key, required this.child, this.amplitude = 3, this.phase = 0});

  final Widget child;
  final double amplitude;

  /// 0..1: where in its breath it starts (two flyers never bob together).
  final double phase;

  @override
  State<FoeHover> createState() => _FoeHoverState();
}

class _FoeHoverState extends State<FoeHover>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (still || widget.amplitude <= 0) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final t = (_c.value + widget.phase) % 1;
          // Whole dp, so the pixels stay sharp.
          final dy = (math.sin(t * 2 * math.pi) * widget.amplitude).round();
          return Transform.translate(
              offset: Offset(0, dy.toDouble()), child: child);
        },
      );
}

/// The small soft shadow a flyer leaves on the floor under it, [width] wide.
class FoeGroundShadow extends StatelessWidget {
  const FoeGroundShadow({super.key, this.width = 36});
  final double width;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SizedBox(
          key: const Key('foe_ground_shadow'),
          width: width,
          height: width / 4,
          child:
              CustomPaint(painter: FightContactShadowPainter(px: width / 12)),
        ),
      );
}

/// The shadow a figure casts where it touches the floor (the user's note of
/// 2 January 2027: the foes had no shadow on the ground): a flat pixel
/// ellipse in whole [px] steps, darker at its middle row, no soft halo.
class FightContactShadowPainter extends CustomPainter {
  const FightContactShadowPainter({required this.px});

  /// One pixel of the figure, in dp.
  final double px;

  @override
  void paint(Canvas canvas, Size size) {
    final step = math.max(1.0, px);
    final rows = math.max(2, (size.height / step).round());
    final h = size.height / rows;
    final mid = (rows - 1) / 2;
    for (var r = 0; r < rows; r++) {
      // An ellipse's width at this row, in whole pixels.
      final t = mid == 0 ? 0.0 : (r - mid) / (mid + .5);
      final share = math.sqrt(math.max(0, 1 - t * t));
      final w = (size.width * share / step).round() * step;
      if (w <= 0) continue;
      canvas.drawRect(
          Rect.fromLTWH((size.width - w) / 2, r * h, w, h),
          Paint()
            ..isAntiAlias = false
            ..color = towerBrutalInk.withValues(
                alpha: (r - mid).abs() < .6 ? .62 : .46));
    }
  }

  @override
  bool shouldRepaint(FightContactShadowPainter old) => old.px != px;
}

/// Where each foe's plate goes, as its top-left corner: [preferred] (the
/// page's own spot: a standing foe keeps its row) when given, else right
/// above its figure; beside the figure (left, then right) when that would
/// rise past [topLimit], leave the page or touch another plate or a rect of
/// [keepOff] (the hero's plate, the "Your turn" line). [figures]: each foe's
/// figure on the page.
List<Offset> foePlateSpotsOf({
  required List<Rect> figures,
  required List<Offset?> preferred,
  required Size plate,
  required double pageWidth,
  required double topLimit,
  List<Rect> keepOff = const [],
  double gap = 4,
}) {
  final placed = <Rect>[];
  bool free(Rect r, {bool figuresToo = true}) =>
      r.top >= topLimit &&
      r.left >= 0 &&
      r.right <= pageWidth &&
      !placed.any((p) => p.inflate(gap / 2).overlaps(r)) &&
      !keepOff.any((k) => k.overlaps(r)) &&
      // Never over a figure (its own or another's); the page's own row is
      // laid over the heads by design, so only its plates are checked.
      (!figuresToo || !figures.any((f) => f.deflate(2).overlaps(r)));
  Rect clampX(Rect r) => r.shift(Offset(
      r.left < 0
          ? -r.left
          : r.right > pageWidth
              ? pageWidth - r.right
              : 0,
      0));
  final out = List<Offset>.filled(figures.length, Offset.zero);
  // The plates that keep the page's row go first; the others find room
  // round them.
  final order = [
    for (var i = 0; i < figures.length; i++)
      if (preferred[i] != null) i,
    for (var i = 0; i < figures.length; i++)
      if (preferred[i] == null) i,
  ];
  for (final i in order) {
    final f = figures[i];
    final above = clampX(Rect.fromLTWH(f.center.dx - plate.width / 2,
        f.top - gap - plate.height, plate.width, plate.height));
    // Beside it: level with its middle, never above the top limit.
    final mid = math.max(topLimit, f.center.dy - plate.height / 2);
    final options = [
      if (preferred[i] case final p?) p & plate,
      above,
      Rect.fromLTWH(f.left - gap - plate.width, mid, plate.width, plate.height),
      Rect.fromLTWH(f.right + gap, mid, plate.width, plate.height),
      // Below its figure, last (a flyer's plate between it and the floor).
      clampX(Rect.fromLTWH(f.center.dx - plate.width / 2, f.bottom + gap,
          plate.width, plate.height)),
    ];
    final row = preferred[i] == null ? null : options.first;
    final pick = row != null && free(row, figuresToo: false)
        ? row
        : options.firstWhere(free, orElse: () => options.first);
    placed.add(pick);
    out[i] = pick.topLeft;
  }
  return out;
}
