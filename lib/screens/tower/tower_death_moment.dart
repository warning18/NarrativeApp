// The death moment (v2.10.171, the user's pick of 5 December 2026): when the
// hero dies in a Tower fight, a blood filter runs down over the fight from the
// top and uncovers a big "You died", one short line in italics about this
// death under it, then a Continue button that leads to the recap. The room
// under Continue is kept for a "Revive" button later (not built). Reduce
// Motion: no run, a plain fade.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_kit.dart' show InkButton;
import 'ink/ink_palette.dart';

/// How long the blood takes to run down the screen.
const Duration towerDeathRun = Duration(milliseconds: 1700);

/// The room kept under Continue for a button to come (a revive).
const double towerDeathSpareRoom = 72;

class TowerDeathMoment extends StatefulWidget {
  const TowerDeathMoment({
    super.key,
    required this.title,
    required this.line,
    required this.continueLabel,
    required this.onContinue,
  });

  final String title, line, continueLabel;

  /// Leads to the recap; null while the fight's loss is still being settled.
  final VoidCallback? onContinue;

  @override
  State<TowerDeathMoment> createState() => _TowerDeathMomentState();
}

class _TowerDeathMomentState extends State<TowerDeathMoment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: towerDeathRun,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final still = MediaQuery.of(context).disableAnimations;
    if (still) {
      // No run: a plain, short fade.
      _run.duration = const Duration(milliseconds: 300);
    }
    _run.forward();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      key: const Key('tower_death_moment'),
      behavior: HitTestBehavior.opaque,
      // A tap lets the blood finish at once.
      onTap: () => _run.value = 1,
      child: AnimatedBuilder(
        animation: _run,
        builder: (context, _) {
          final t = _run.value;
          // The blood covers the screen by 0.7 of the run; the words follow.
          final title = still ? t : ((t - 0.35) / 0.35).clamp(0.0, 1.0);
          final line = still ? t : ((t - 0.7) / 0.2).clamp(0.0, 1.0);
          final button = still ? t : ((t - 0.85) / 0.15).clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              still
                  ? Opacity(
                      opacity: t,
                      child: const ColoredBox(color: _bloodDark),
                    )
                  : CustomPaint(painter: _BloodPainter(t)),
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: title,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.title,
                              key: const Key('tower_death_title'),
                              maxLines: 1,
                              style: const TextStyle(
                                fontFamily: InkFonts.display,
                                fontSize: 64,
                                height: 1.05,
                                color: inkPaper,
                                shadows: [
                                  Shadow(blurRadius: 6, color: inkBlack),
                                  Shadow(offset: Offset(2, 3), color: inkBlack),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Opacity(
                          opacity: line,
                          child: Text(
                            widget.line,
                            key: const Key('tower_death_line'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: InkFonts.prose,
                              fontSize: 18,
                              height: 1.3,
                              fontStyle: FontStyle.italic,
                              color: inkPaper,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Opacity(
                          opacity: button,
                          child: SizedBox(
                            width: 260,
                            child: InkButton(
                              buttonKey: const Key('tower_death_continue'),
                              primary: true,
                              label: widget.continueLabel,
                              onPressed: button >= 1 ? widget.onContinue : null,
                            ),
                          ),
                        ),
                        // Kept for a button to come (a revive).
                        const SizedBox(height: towerDeathSpareRoom),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const Color _bloodDark = Color(0xF2420709);

/// The blood: a dark red sheet whose lower edge runs down with drips.
class _BloodPainter extends CustomPainter {
  _BloodPainter(this.t);

  final double t;

  // The drips are the same every time: where, how long, how wide.
  static final List<(double, double, double)> _drips = () {
    final r = math.Random(11);
    return [
      for (var i = 0; i < 24; i++)
        (r.nextDouble(), 0.05 + r.nextDouble() * 0.2, 5 + r.nextDouble() * 12),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    // The edge's level runs from above the top to below the foot.
    final eased = Curves.easeIn.transform((t / 0.7).clamp(0.0, 1.0));
    final level = -0.05 * size.height + eased * 1.3 * size.height;
    final path = Path()..moveTo(0, 0);
    final steps = (size.width / 2).ceil();
    for (var i = 0; i <= steps; i++) {
      final x = i * 2.0;
      var y = level + 8 * math.sin(x / 37) + 5 * math.sin(x / 11 + 2);
      for (final (at, len, width) in _drips) {
        final d = (x - at * size.width).abs();
        if (d < width) {
          y = math.max(
            y,
            level +
                len * size.height * math.sqrt(1 - (d / width) * (d / width)),
          );
        }
      }
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF0681014), Color(0xF52E070A)],
        ).createShader(Offset.zero & size),
    );
    // A wet edge along the foot of the blood.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0x99C1121A),
    );
  }

  @override
  bool shouldRepaint(_BloodPainter old) => old.t != t;
}
