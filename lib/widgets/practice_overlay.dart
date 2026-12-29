import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart';
import 'vica_dog.dart';

// The practice fight's hints in the user's approved look (18 December): the
// fight dims, a gold frame marks what is explained, a parchment bubble with a
// tail points at it, "n of N", Skip and Next. The fight stays playable under
// it: the dim and the frame take no touch, only the bubble does.

class PracticeHint extends StatefulWidget {
  const PracticeHint({
    super.key,
    required this.size,
    required this.target,
    required this.title,
    required this.text,
    required this.counter,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
    this.stepKey,
    this.portrait,
    this.nextKey = const Key('practice_next'),
    this.skipKey = const Key('practice_end'),
  });

  /// The overlay's own size, and [target] in its coordinates (null: nothing
  /// is lit, the bubble sits mid-screen).
  final Size size;
  final Rect? target;
  final String title;
  final String text;
  final String counter;
  final String nextLabel;

  /// Empty: no Skip, only [nextLabel] (the Tower's one-line moments). An
  /// empty [nextLabel]: no Next either (the bubble waits for a gesture).
  final String skipLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final Key? stepKey;
  final Key nextKey;
  final Key skipKey;

  /// The speaker's sitting picture (guidePortraitAsset): when there is one the
  /// guide dog walks to the lit part and speaks beside it, as in the story's
  /// tour (v2.10.404); null: words only, in the middle of the screen.
  final String? portrait;

  @override
  State<PracticeHint> createState() => _PracticeHintState();
}

class _PracticeHintState extends State<PracticeHint>
    with TickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    value: 1,
  );
  late final AnimationController _gait = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  bool _placed = false;
  bool _arrived = false;
  int _walkId = 0;

  @override
  void dispose() {
    _move.dispose();
    _gait.dispose();
    super.dispose();
  }

  /// The bubble's height for the words at [width]: the words in the player's
  /// text size, the title line, the counter row, the padding and the tail.
  double _bubbleHeight(double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final style =
        Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.25);
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout(maxWidth: math.max(1.0, width - 28));
    final words = painter.height;
    painter.dispose();
    return 20 +
        (widget.title.isEmpty ? 0 : scaler.scale(22)) +
        words +
        8 +
        math.max(44.0, scaler.scale(14) + 30) +
        14;
  }

  /// Where the dog's box sits for the lit part: under it when there is more
  /// room below, else over it; mid-screen when nothing is lit. Also whether
  /// the bubble goes above her.
  (Offset, bool) _place(double bubble) {
    final size = widget.size;
    final pad = MediaQuery.paddingOf(context);
    final top = pad.top + 56;
    final bottom = size.height - pad.bottom - 12;
    final room = math.min(bubble, math.max(0.0, bottom - top - vicaDogSize));
    final t = widget.target;
    if (t == null || t.height > size.height * 0.5) {
      return (
        Offset(
          (size.width - vicaDogSize) / 2,
          math.min(
            math.max((top + bottom + room) / 2 - vicaDogSize / 2, top + room),
            bottom - vicaDogSize,
          ),
        ),
        true,
      );
    }
    final x = (t.center.dx - vicaDogSize / 2)
        .clamp(8.0, math.max(8.0, size.width - vicaDogSize - 8))
        .toDouble();
    final below = bottom - t.bottom - room >= t.top - top - room;
    if (below) {
      final y = math.min(
        t.bottom + 8 - vicaSitTop,
        bottom - vicaDogSize - room,
      );
      return (Offset(x, math.max(top, y)), false);
    }
    final y = math.max(t.top - 6 - vicaDogSize, top + room);
    return (Offset(x, math.min(y, bottom - vicaDogSize)), true);
  }

  Future<void> _walkTo(Offset to) async {
    final id = ++_walkId;
    final now = _placed
        ? Offset.lerp(_from, _to, Curves.easeInOut.transform(_move.value))!
        : Offset(-vicaDogSize, to.dy);
    _placed = true;
    final still = MediaQuery.of(context).disableAnimations;
    final distance = (to - now).distance;
    setState(() {
      _from = now;
      _to = to;
      _arrived = distance < 2 || still;
    });
    if (_arrived) {
      _move.value = 1;
      return;
    }
    _move.duration = Duration(
      milliseconds: (distance / 320 * 1000).clamp(250, 1500).round(),
    );
    _gait.repeat();
    await _move.forward(from: 0).orCancel.catchError((_) {});
    if (!mounted || id != _walkId) return;
    _gait.stop();
    setState(() => _arrived = true);
  }

  Offset? _wanted;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final size = w.size;
    final t = w.target;
    final width = math.min(size.width - 24, 340.0);
    final left = (size.width - width) / 2;
    final dogOn = w.portrait != null;
    final (dogAt, above) =
        dogOn ? _place(_bubbleHeight(width)) : (Offset.zero, false);
    if (dogOn && dogAt != _wanted) {
      _wanted = dogAt;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _wanted == dogAt) _walkTo(dogAt);
      });
    }
    final alignment = vicaAlignmentOfSit(w.portrait);
    final noTail = !dogOn && t == null;
    final tailX = dogOn
        ? (_to.dx + vicaDogSize / 2 - left).clamp(24.0, width - 24)
        : (t == null
            ? width / 2
            : (t.center.dx - left).clamp(24.0, width - 24));
    final bubbleAbove =
        dogOn ? above : (t != null && t.center.dy > size.height / 2);
    final bubble = SizedBox(
      key: w.stepKey,
      width: width,
      child: _Bubble(
        title: w.title,
        text: w.text,
        counter: w.counter,
        nextLabel: w.nextLabel,
        skipLabel: w.skipLabel,
        onNext: w.onNext,
        onSkip: w.onSkip,
        nextKey: w.nextKey,
        skipKey: w.skipKey,
        tailX: tailX,
        tailDown: bubbleAbove && !noTail,
        tailUp: !bubbleAbove && !noTail,
      ),
    );
    final Widget placed;
    if (dogOn) {
      // The bubble sits beside the dog, once she has arrived.
      final pad = MediaQuery.paddingOf(context);
      placed = AnimatedBuilder(
        animation: Listenable.merge([_move, _gait]),
        builder: (context, _) {
          final tt = Curves.easeInOut.transform(_move.value);
          final dog = _placed
              ? Offset.lerp(_from, _to, tt)!
              : Offset(-vicaDogSize, _to.dy);
          final delta = _to - _from;
          final walking = !_arrived && delta.distance > 1;
          final dogTop = _to.dy + (_arrived ? vicaSitTop : 0);
          return Stack(
            children: [
              Positioned(
                left: dog.dx,
                top: dog.dy,
                child: IgnorePointer(
                  child: VicaDog(
                    alignment: alignment,
                    walking: walking,
                    delta: delta,
                    gait: _gait.value,
                  ),
                ),
              ),
              if (_arrived)
                if (bubbleAbove)
                  Positioned(
                    left: left,
                    bottom: math.max(pad.bottom + 4, size.height - dogTop - 4),
                    width: width,
                    child: bubble,
                  )
                else
                  Positioned(
                    left: left,
                    top: math.min(size.height - 170, _to.dy + vicaDogSize + 2),
                    width: width,
                    child: bubble,
                  ),
            ],
          );
        },
      );
    } else if (t == null) {
      placed = Positioned(
        left: left,
        top: size.height * 0.3,
        width: width,
        child: bubble,
      );
    } else if (bubbleAbove) {
      placed = Positioned(
        left: left,
        bottom: math.max(8, size.height - t.top + 18),
        width: width,
        child: bubble,
      );
    } else {
      placed = Positioned(
        left: left,
        top: math.min(size.height - 170, t.bottom + 18),
        width: width,
        child: bubble,
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              key: const Key('practice_dim'),
              painter: _DimPainter(t),
            ),
          ),
        ),
        if (t != null)
          Positioned.fromRect(
            rect: t.inflate(4),
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('practice_light'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Palette.goldDark, width: 3),
                ),
              ),
            ),
          ),
        if (dogOn) Positioned.fill(child: placed) else placed,
      ],
    );
  }
}

/// The screen dimmed but for the lit part.
class _DimPainter extends CustomPainter {
  _DimPainter(this.hole);

  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()
      ..color = Colors.black.withValues(alpha: hole == null ? 0.3 : 0.55);
    final all = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h != null) {
      all.addRRect(
        RRect.fromRectAndRadius(h.inflate(4), const Radius.circular(8)),
      );
    }
    canvas.drawPath(all..fillType = PathFillType.evenOdd, dim);
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.hole != hole;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.title,
    required this.text,
    required this.counter,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
    required this.nextKey,
    required this.skipKey,
    required this.tailX,
    required this.tailDown,
    required this.tailUp,
  });

  final String title, text, counter, nextLabel, skipLabel;
  final VoidCallback onNext, onSkip;
  final Key nextKey, skipKey;
  final double tailX;
  final bool tailDown, tailUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = FilledButton(
      key: nextKey,
      onPressed: onNext,
      style: FilledButton.styleFrom(
        backgroundColor: Palette.practiceGreen,
        foregroundColor: Palette.apolloCream,
        minimumSize: const Size(64, 36),
      ),
      child: Text(nextLabel),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tailUp) _tail(up: true),
        Material(
          color: Palette.practiceParchment,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Palette.practiceEdge, width: 2.5),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (title.isNotEmpty) ...[
                            Text(
                              title,
                              key: const Key('practice_speaker'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: Palette.practiceEdge,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Palette.practiceInk,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (skipLabel.isEmpty && counter.isEmpty)
                  // One button (the Tower's lines): at the bubble's right edge.
                  Align(
                    alignment: Alignment.centerRight,
                    child: nextLabel.isEmpty ? const SizedBox.shrink() : next,
                  )
                else
                  Row(
                    children: [
                      Text(
                        counter,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Palette.practiceQuiet,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (skipLabel.isNotEmpty) ...[
                                TextButton(
                                  key: skipKey,
                                  onPressed: onSkip,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Palette.practiceQuiet,
                                    minimumSize: const Size(44, 36),
                                  ),
                                  child: Text(skipLabel),
                                ),
                                const SizedBox(width: 4),
                              ],
                              // No Next while a gesture moves the bubble on.
                              if (nextLabel.isNotEmpty) next,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (tailDown) _tail(up: false),
      ],
    );
  }

  // The tail only points: a touch on it reaches what it points at (the die
  // a gesture step asks to hold, 2.10.445).
  Widget _tail({required bool up}) => IgnorePointer(
        child: SizedBox(
          height: 14,
          width: double.infinity,
          child: CustomPaint(painter: _TailPainter(tailX, up)),
        ),
      );
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.x, this.up);

  final double x;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (up) {
      path
        ..moveTo(x - 12, size.height)
        ..lineTo(x, 0)
        ..lineTo(x + 12, size.height);
    } else {
      path
        ..moveTo(x - 12, 0)
        ..lineTo(x, size.height)
        ..lineTo(x + 12, 0);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Palette.practiceParchment);
    canvas.drawPath(
      path,
      Paint()
        ..color = Palette.practiceEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.x != x || old.up != up;
}
