import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/icon_sizes.dart';
import '../theme/palette.dart';

// The practice fight's hints in the user's approved look (18 December): the
// fight dims, a gold frame marks what is explained, a parchment bubble with a
// tail points at it, "n of N", Skip and Next. The fight stays playable under
// it: the dim and the frame take no touch, only the bubble does.

class PracticeHint extends StatelessWidget {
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
  final String skipLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final Key? stepKey;
  final Key nextKey;
  final Key skipKey;

  /// The speaker's picture beside the words (the guide dog sitting, v2.10.396;
  /// null: words only).
  final String? portrait;

  @override
  Widget build(BuildContext context) {
    final t = target;
    final width = math.min(size.width - 24, 420.0);
    final left = (size.width - width) / 2;
    final above = t != null && t.center.dy > size.height / 2;
    final noTail = t == null;
    final tailX =
        t == null ? width / 2 : (t.center.dx - left).clamp(24.0, width - 24);
    final bubble = SizedBox(
      key: stepKey,
      width: width,
      child: _Bubble(
        portrait: portrait,
        title: title,
        text: text,
        counter: counter,
        nextLabel: nextLabel,
        skipLabel: skipLabel,
        onNext: onNext,
        onSkip: onSkip,
        nextKey: nextKey,
        skipKey: skipKey,
        tailX: tailX,
        tailDown: above && !noTail,
        tailUp: !above && !noTail,
      ),
    );
    return Stack(children: [
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
              key: const Key('practice_dim'), painter: _DimPainter(t)),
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
      if (t == null)
        Positioned(
            left: left, top: size.height * 0.3, width: width, child: bubble)
      else if (above)
        Positioned(
            left: left,
            bottom: math.max(8, size.height - t.top + 18),
            width: width,
            child: bubble)
      else
        Positioned(
            left: left,
            top: math.min(size.height - 170, t.bottom + 18),
            width: width,
            child: bubble),
    ]);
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
          RRect.fromRectAndRadius(h.inflate(4), const Radius.circular(8)));
    }
    canvas.drawPath(all..fillType = PathFillType.evenOdd, dim);
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.hole != hole;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    this.portrait,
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

  final String? portrait;
  final String title, text, counter, nextLabel, skipLabel;
  final VoidCallback onNext, onSkip;
  final Key nextKey, skipKey;
  final double tailX;
  final bool tailDown, tailUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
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
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (portrait != null) ...[
                  _Portrait(portrait!),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title.isNotEmpty) ...[
                          Text(title,
                              key: const Key('practice_speaker'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                  color: Palette.practiceEdge,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                        ],
                        Text(text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: Palette.practiceInk, height: 1.25)),
                      ]),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Text(counter,
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: Palette.practiceQuiet)),
                const Spacer(),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      TextButton(
                        key: skipKey,
                        onPressed: onSkip,
                        style: TextButton.styleFrom(
                            foregroundColor: Palette.practiceQuiet,
                            minimumSize: const Size(44, 36)),
                        child: Text(skipLabel),
                      ),
                      const SizedBox(width: 4),
                      FilledButton(
                        key: nextKey,
                        onPressed: onNext,
                        style: FilledButton.styleFrom(
                            backgroundColor: Palette.practiceGreen,
                            foregroundColor: Palette.apolloCream,
                            minimumSize: const Size(64, 36)),
                        child: Text(nextLabel),
                      ),
                    ]),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
      if (tailDown) _tail(up: false),
    ]);
  }

  Widget _tail({required bool up}) => SizedBox(
        height: 14,
        width: double.infinity,
        child: CustomPaint(painter: _TailPainter(tailX, up)),
      );
}

/// The speaker sitting in a small framed square, drawn pixel for pixel.
class _Portrait extends StatelessWidget {
  const _Portrait(this.asset);
  final String asset;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('practice_coach_dog'),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Palette.practiceEdge.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Palette.practiceEdge, width: 1.5),
        ),
        child: Image.asset(asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => const Icon(Icons.pets,
                size: IconSize.s32, color: Palette.practiceEdge)),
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
          ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.x != x || old.up != up;
}
