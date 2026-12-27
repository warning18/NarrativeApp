// The Tower's ladder (v1.847+; v1.900 as a stair of arched windows): 30 floors
// from the bottom (1) to the top (30), a window lit gold for each floor
// climbed, the floor the party stands on glowing with its number, the
// wardens (5, 15, 25) wider and the bosses (10, 20, 30) widest and ringed in
// blood, with their number in them.
import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/tower/tower_doors.dart' show TowerDoorKind;
import '../../data/tower/tower_tables.dart';
import '../../widgets/head_avatar.dart';
import '../../theme/motion.dart';
import '../../theme/palette.dart' show Palette;
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_door_signs.dart';
import '../../data/climate.dart' show WeatherKind;
import 'tower_sky_view.dart' show TowerSkySign, towerSkySignAsset;

/// The width the ladder takes.
const double towerLadderWidth = 40;

/// One fork of the climb on the rail (rules 12, Maps' spec): a flat landing
/// mark with three dots on the line above floor [after]; while its door step
/// is up the mark opens into the three doors' signs ([open]); once a door is
/// taken it closes to that door's sign in gold ([taken]) and stays.
class TowerForkMark {
  const TowerForkMark({required this.after, this.open, this.taken});

  /// The floor under the fork: the mark sits on the line between it and the
  /// next.
  final int after;

  /// The three doors on offer (the door step is up).
  final List<TowerDoorKind>? open;

  /// The door taken.
  final TowerDoorKind? taken;
}

class TowerLadder extends StatefulWidget {
  const TowerLadder({
    super.key,
    required this.floor,
    this.jump,
    this.best = 0,
    this.forks = const [],
    this.skipped = const [],
    this.skies = const [],
    this.storm,
  });

  /// The weather's signs on the rail (rules 29): the sky, the floor it stands
  /// by, and whether it is the one in force (gold edge) or the next (paper).
  final List<(WeatherKind, int, bool)> skies;

  /// A guardian's storm ahead: its floor, marked on the rail with the storm's
  /// sign (the forecast names it; null, no storm ahead).
  final int? storm;

  /// The floors passed without a fight (TowerRun.skippedFloors: a parley
  /// passed, a shortcut or a rival won): their notches count as climbed but
  /// carry a slash in place of the lit bar.
  final List<int> skipped;

  /// The forks of a door climb, from floor 1 (none on a climb without
  /// doors).
  final List<TowerForkMark> forks;

  /// The best floor any run reached (TowerProgress.bestFloor), or 0 for none:
  /// a small gold pennant in the margin left of its notch, until the climb
  /// passes it. None with no best yet, or a best of 30.
  final int best;

  /// How the last event moved the run: from this floor to [floor] (a skip up,
  /// a fall down), drawn as an arrow beside the rail.
  final (int, int)? jump;

  /// The floor the party stands on (1 to 30). When it changes, the hero's
  /// head on the rail walks to the new notch (see [TowerLadderState]).
  final int floor;

  static bool isWarden(int n) => n % 10 == 5;
  static bool isBoss(int n) => n % 10 == 0;

  @override
  State<TowerLadder> createState() => TowerLadderState();
}

/// How long the head takes to climb to its notch.
const Duration _towerStepDuration = Duration(milliseconds: 1000);

class TowerLadderState extends State<TowerLadder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _step = AnimationController(
    vsync: this,
    duration: _towerStepDuration,
  );
  late double _from = widget.floor.toDouble();
  late double _to = widget.floor.toDouble();

  /// The floor the head stands on now, between floors while it walks.
  double get headFloor =>
      _from + (_to - _from) * Curves.easeInOut.transform(_step.value);

  /// Puts the head on its notch at once (a tap, or reduced motion).
  void skip() {
    if (_step.isAnimating) _step.value = 1;
  }

  @override
  void didUpdateWidget(TowerLadder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.floor == widget.floor) return;
    final here = headFloor;
    _from = here;
    _to = widget.floor.toDouble();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _step.value = 1;
    } else {
      _step.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelSmall;
    const night = inkBlack;
    const dark = inkSlate;
    final floor = widget.floor;
    const isBoss = TowerLadder.isBoss;
    const isWarden = TowerLadder.isWarden;
    // The sky's sign the storm rides, if any: the one on its floor, or on
    // the floor next to it when the rows are too short for both (a 20 px
    // sign beside a 14 px storm needs rows of 18 px).
    int? ridden(double row) {
      final at = widget.storm;
      if (at == null || at == floor) return null;
      for (final (_, n, _) in widget.skies) {
        if (n == at || ((n - at).abs() == 1 && row < 18)) return n;
      }
      return null;
    }

    Widget stone(int n, bool rides) {
      final here = n == floor;
      final lit = n <= floor;
      final w = isBoss(n)
          ? towerLadderWidth - 4
          : isWarden(n)
              ? 28.0
              : 20.0;
      // The guardian's storm ahead (rules 29): drawn inside its own notch,
      // edged in the warning red, so it never leaves the rail. When the next
      // sky's sign stands on that floor, the storm rides its corner instead.
      final storm = n == widget.storm && n != floor && !rides;
      return Container(
        width: w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: night,
          border: Border.all(
            color: storm
                ? Palette.warnRed
                : isBoss(n)
                    ? inkRed
                    : dark,
            width: 1.2,
          ),
          boxShadow:
              here ? const [BoxShadow(color: inkRed, blurRadius: 6)] : null,
        ),
        // The notch stood on shows no number of its own: the head's tag
        // above carries it.
        child: here
            ? const SizedBox.shrink()
            : storm
                // Shrunk to fit: a large text size or a short rail must not
                // push the number or the sign out of the notch.
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _StormMark(),
                        if (isBoss(n)) ...[
                          const SizedBox(width: 2),
                          Text(
                            '$n',
                            style: label?.copyWith(color: inkGrey, height: 1),
                          ),
                        ],
                      ],
                    ),
                  )
                : isBoss(n)
                    ? Text('$n',
                        style: label?.copyWith(color: inkGrey, height: 1))
                    : isWarden(n)
                        // A ward floor: a red diamond in its wider notch, so the
                        // rail shows where the wardens stand (5, 15, 25).
                        ? Transform.rotate(
                            angle: pi / 4,
                            child: Container(
                              key: Key('tower_ladder_ward_$n'),
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: lit ? inkRed : inkRedDeep,
                                border: Border.all(
                                  color: lit ? inkPaper : dark,
                                  width: 0.8,
                                ),
                              ),
                            ),
                          )
                        : widget.skipped.contains(n) && lit
                            // Passed, not fought: a slash in place of the bar.
                            ? CustomPaint(
                                key: Key('tower_ladder_skipped_$n'),
                                size: Size(w * 0.4, 8),
                                painter: const _SlashPainter(),
                              )
                            : Container(
                                width: w * 0.36,
                                height: 4,
                                decoration:
                                    BoxDecoration(color: lit ? inkPaper : dark),
                              ),
      );
    }

    final rail = SizedBox(
      key: const Key('tower_ladder'),
      width: towerLadderWidth,
      child: LayoutBuilder(
        builder: (context, box) {
          final rides = ridden(box.maxHeight / towerTop) != null;
          return Column(
            children: [
              for (var n = towerTop; n >= 1; n--)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Center(
                      child: n == floor
                          ? KeyedSubtree(
                              key: const Key('tower_ladder_here'),
                              child: stone(n, rides),
                            )
                          : stone(n, rides),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    final jump = widget.jump;
    final best = widget.best;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        rail,
        // The best floor ever reached (Maps' design, option A): a small gold
        // pennant in the margin left of the rail, pointing at its notch; it
        // goes once the party is above it.
        if (best >= 1 && best < towerTop)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                key: const Key('tower_ladder_best'),
                opacity: floor <= best ? 1 : 0,
                duration: Motion.slow,
                child: CustomPaint(painter: _BestPainter(best)),
              ),
            ),
          ),
        // The forks of a door climb: a flat mark on the line between two
        // floors, opening into the three doors, closing to the door taken.
        if (widget.forks.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                key: const Key('tower_ladder_forks'),
                painter: _ForkPainter(widget.forks),
                child: _ForkSigns(widget.forks),
              ),
            ),
          ),
        // A thin bracket along each band (1 to 10, 11 to 20, 21 to 30): the
        // band the climb is in is drawn in paper, the others in slate.
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              key: const Key('tower_ladder_bands'),
              painter: _BandBracketPainter(floor),
            ),
          ),
        ),
        if (jump != null)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _JumpPainter(jump.$1, jump.$2, inkPaper, inkRed),
              ),
            ),
          ),
        // The weather's signs (rules 29): the sky in force and the next.
        if (widget.skies.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, box) {
                  final row = box.maxHeight / towerTop;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final (kind, at, now) in widget.skies)
                        Positioned(
                          key: Key('tower_ladder_sky_${now ? 'now' : 'next'}'),
                          left: ((box.maxWidth - 20) / 2).roundToDouble(),
                          top: ((towerTop - at) * row + row / 2 - 10)
                              .roundToDouble(),
                          child: TowerSkySign(kind, now: now),
                        ),
                      if ((ridden(row), widget.storm)
                          case (
                            final sky?,
                            final at?,
                          ))
                        Positioned(
                          key: const Key('tower_ladder_sky_storm'),
                          // Riding the next sky's sign: a small storm at its right
                          // corner on the side of the storm's floor (the top when
                          // they share it), still inside the rail.
                          left: ((box.maxWidth - 20) / 2 + 13).roundToDouble(),
                          top: ((towerTop - sky) * row +
                                  row / 2 +
                                  (at < sky ? 3 : -15))
                              .roundToDouble(),
                          child: const _StormMark(size: 12, edged: true),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        // The hero's head on the rail: it walks up (or down) to its notch.
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, box) {
                final row = box.maxHeight / towerTop;
                final size = min(row * 1.15, 26.0);
                // On a short screen the tag above the head would lie over the
                // notches around it (and the boss numbers): it moves onto the
                // head's lower edge as a badge instead.
                final short = row < 20;
                // With a fork open under the head on a short screen the tag would
                // cover the lower half of the head and the top of the middle
                // door's sign: it is left out (the header names the floor).
                final hideTag =
                    short && widget.forks.any((f) => f.open != null);
                return AnimatedBuilder(
                  animation: _step,
                  builder: (context, _) => Stack(
                    children: [
                      Positioned(
                        key: const Key('tower_ladder_head'),
                        left: (box.maxWidth - size) / 2,
                        top: (towerTop - headFloor) * row + row / 2 - size / 2,
                        width: size,
                        height: size,
                        child: HeadAvatar(id: 'hero', name: '', size: size),
                      ),
                      // The floor the head stands on, as a small gold tag above
                      // it: the head covers the notch's own number.
                      if (!hideTag)
                        Positioned(
                          key: const Key('tower_ladder_number'),
                          left: 0,
                          right: 0,
                          top: max(
                            0,
                            (towerTop - headFloor) * row +
                                row / 2 -
                                size / 2 -
                                (short ? -size + 9 : 15),
                          ),
                          child: Center(
                            child: DecoratedBox(
                              decoration: const BoxDecoration(color: inkRed),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Text(
                                  '${headFloor.round()}',
                                  style: label?.copyWith(
                                    fontFamily: InkFonts.prose,
                                    fontWeight: FontWeight.w800,
                                    color: inkPaper,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// An arrow along the rail from floor [from] to floor [to]: gold going up,
/// blood coming down, dashed, with its head on the floor the run lands on.
class _JumpPainter extends CustomPainter {
  _JumpPainter(this.from, this.to, this.up, this.down);

  final int from, to;
  final Color up, down;

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / towerTop;
    double y(int n) => (towerTop - n) * row + row / 2;
    final color = to > from ? up : down;
    final x = size.width + 5;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final y0 = y(from), y1 = y(to);
    final dir = y1 > y0 ? 1.0 : -1.0;
    var yy = y0;
    while ((y1 - yy) * dir > 8) {
      canvas.drawLine(Offset(x, yy), Offset(x, yy + dir * 6), paint);
      yy += dir * 11;
    }
    final head = Path()
      ..moveTo(x, y1)
      ..lineTo(x - 5, y1 - dir * 9)
      ..lineTo(x + 5, y1 - dir * 9)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
    canvas.drawCircle(Offset(x, y0), 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_JumpPainter old) =>
      old.from != from || old.to != to || old.up != up || old.down != down;
}

/// The thin bracket of each band down the rail's left edge: a line with a short
/// tick at each end, [floor]'s band in paper, the others in slate.
class _BandBracketPainter extends CustomPainter {
  _BandBracketPainter(this.floor);

  final int floor;

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / towerTop;
    for (var band = 0; band < 3; band++) {
      final top = (towerTop - (band * 10 + 10)) * row + 1.5;
      final bottom = (towerTop - (band * 10)) * row - 1.5;
      final here = (floor - 1) ~/ 10 == band;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = here ? inkPaper.withValues(alpha: 0.85) : inkSlate;
      canvas.drawPath(
        Path()
          ..moveTo(4, top)
          ..lineTo(0.75, top)
          ..lineTo(0.75, bottom)
          ..lineTo(4, bottom),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BandBracketPainter old) => old.floor != floor;
}

/// The best floor's pennant: 7 px wide and 8 px tall, gold with an ink edge,
/// in the margin left of the rail, its point at the notch of floor [best].
class _BestPainter extends CustomPainter {
  _BestPainter(this.best);

  final int best;

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / towerTop;
    final y = (towerTop - best) * row + row / 2;
    final path = Path()
      ..moveTo(-8, y - 4)
      ..lineTo(-1, y)
      ..lineTo(-8, y + 4)
      ..close();
    canvas.drawPath(path, Paint()..color = inkGold);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = inkBlack,
    );
  }

  @override
  bool shouldRepaint(_BestPainter old) => old.best != best;
}

/// The fork marks, on the line between floor `after` and the next: a flat box
/// of three dots (closed), three small boxes with their signs (open), one gold
/// box with the sign of the door taken. All sit 3 px lower on the line, clear
/// of the head standing on the floor above it.
/// A door's sign on the rail is its 16 px picture at 1x, in a black 16 px box;
/// the three open ones stand 17 px apart: the rail is 52 px wide, so the three
/// boxes (16 + 1 + 16 + 1 + 16 = 50) sit whole inside it.
const double _forkBox = 16;
const double _forkStep = 17;

/// The line's height under floor [after]: the marks 8 px lower on it, so the
/// head standing on the floor above never covers them.
double _forkY(int after, double rowHeight) =>
    (towerTop - after) * rowHeight + 8;

/// The pictures of the fork marks, over the boxes [_ForkPainter] draws.
class _ForkSigns extends StatelessWidget {
  const _ForkSigns(this.forks);

  final List<TowerForkMark> forks;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final row = box.maxHeight / towerTop;
          final mid = box.maxWidth / 2;
          Widget at(TowerDoorKind kind, double cx, double y) => Positioned(
                left: (cx - _forkBox / 2).roundToDouble(),
                top: (y - _forkBox / 2).roundToDouble(),
                child: TowerDoorIcon(kind),
              );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final f in forks) ...[
                if (f.open case final open?)
                  for (var i = 0; i < open.length; i++)
                    at(open[i], mid + (i - 1) * _forkStep, _forkY(f.after, row))
                else if (f.taken case final taken?)
                  at(taken, mid, _forkY(f.after, row)),
              ],
            ],
          );
        },
      );
}

class _ForkPainter extends CustomPainter {
  _ForkPainter(this.forks);

  final List<TowerForkMark> forks;

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / towerTop;
    final mid = size.width / 2;
    final fill = Paint()..color = inkBlack;
    for (final f in forks) {
      // The line between floor `after` (below) and the floor above it, the
      // marks 3 px lower on it so the head standing on the floor above never
      // covers them.
      final y = _forkY(f.after, row);
      final open = f.open;
      final taken = f.taken;
      if (open != null) {
        for (var i = 0; i < open.length; i++) {
          final cx = mid + (i - 1) * _forkStep;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(cx, y),
              width: _forkBox,
              height: _forkBox,
            ),
            fill,
          );
        }
      } else if (taken != null) {
        final box = Rect.fromCenter(
          center: Offset(mid, y),
          width: _forkBox + 2,
          height: _forkBox + 2,
        );
        canvas.drawRect(box, fill);
        canvas.drawRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = inkGold,
        );
      } else {
        final box = Rect.fromCenter(
          center: Offset(mid, y),
          width: 22,
          height: 7,
        );
        canvas.drawRect(box, fill);
        canvas.drawRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = inkSlate,
        );
        for (var i = -1; i <= 1; i++) {
          canvas.drawCircle(
            Offset(mid + i * 5.5, y),
            1.2,
            Paint()..color = inkGrey,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ForkPainter old) {
    if (old.forks.length != forks.length) return true;
    for (var i = 0; i < forks.length; i++) {
      final a = old.forks[i], b = forks[i];
      if (a.after != b.after ||
          a.taken != b.taken ||
          a.open?.join() != b.open?.join()) {
        return true;
      }
    }
    return false;
  }
}

/// The slash of a floor passed without a fight: a short diagonal in gold, in
/// the place of the lit bar.
class _SlashPainter extends CustomPainter {
  const _SlashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, 0),
      Paint()
        ..color = inkGold
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) => false;
}

/// The storm's own picture on the rail, at 1x when it fits; [edged] gives it
/// a warning-red frame on a black ground, for the corner of a sky's sign.
class _StormMark extends StatelessWidget {
  const _StormMark({this.size = 14, this.edged = false});

  final double size;
  final bool edged;

  @override
  Widget build(BuildContext context) {
    final picture = Image.asset(
      towerSkySignAsset(WeatherKind.rain, storm: true),
      width: size,
      height: size,
      filterQuality: FilterQuality.none,
    );
    if (!edged) {
      return KeyedSubtree(
        key: const Key('tower_ladder_sky_storm'),
        child: picture,
      );
    }
    return Container(
      padding: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color: inkBlack,
        border: Border.all(color: Palette.warnRed, width: 1),
      ),
      child: picture,
    );
  }
}
