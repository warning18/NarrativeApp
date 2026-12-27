// A foe that leaves the fight says so on the board (issue #1849): its card
// runs off to the side under a word ("Flees!"), comes back dimmed and keeps
// a small tag ("Fled"), so it never reads as a foe struck down. And one line
// on the board when a pack breaks. Look only: the rules that make a foe flee
// are the fight's.
import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// [child], a foe's card, with its flight shown when [fled] turns true.
class FoeFlight extends StatefulWidget {
  const FoeFlight({
    super.key,
    required this.fled,
    required this.word,
    required this.tag,
    required this.child,
  });

  /// The foe has left the fight alive.
  final bool fled;

  /// The word over the card as it runs ("Flees!").
  final String word;

  /// The tag the card keeps afterwards ("Fled").
  final String tag;

  final Widget child;

  @override
  State<FoeFlight> createState() => _FoeFlightState();
}

class _FoeFlightState extends State<FoeFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didUpdateWidget(FoeFlight old) {
    super.didUpdateWidget(old);
    if (widget.fled && !old.fled) _run.forward(from: 0);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.fled) return widget.child;
    final still = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
      animation: _run,
      child: widget.child,
      builder: (context, child) {
        final running = _run.isAnimating;
        final t = _run.value;
        // The run-off: out to the side over the first third, gone for a
        // beat, then back in its place (dimmed by the board, as any foe
        // out of the fight).
        final out = Curves.easeIn.transform((t / 0.33).clamp(0.0, 1.0));
        final back = Curves.easeOut.transform(
          ((t - 0.7) / 0.3).clamp(0.0, 1.0),
        );
        final gone = running && !still ? out * (1 - back) : 0.0;
        // The word holds for most of the run, then fades.
        final word = running ? (1 - ((t - 0.8) / 0.2).clamp(0.0, 1.0)) : 0.0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Opacity(
              opacity: 1 - gone,
              child: Transform.translate(
                offset: Offset(36 * gone, 0),
                child: child,
              ),
            ),
            if (!running || t > 0.7)
              // Over the bar (its "0/76" says nothing of a foe that ran), clear
              // of the name.
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: const Alignment(0, 0.3),
                    child: _Label(
                      widget.tag,
                      key: const Key('foe_fled_tag'),
                      small: true,
                    ),
                  ),
                ),
              ),
            if (word > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Opacity(
                      opacity: word,
                      child: _Label(
                        widget.word,
                        key: const Key('foe_flees_word'),
                        small: false,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One line on the board for about two and a half seconds when [broken]
/// turns true ("Their leader is down, and the pack breaks.").
class PackBreakLine extends StatefulWidget {
  const PackBreakLine({super.key, required this.broken, required this.text});

  final bool broken;
  final String text;

  @override
  State<PackBreakLine> createState() => _PackBreakLineState();
}

class _PackBreakLineState extends State<PackBreakLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didUpdateWidget(PackBreakLine old) {
    super.didUpdateWidget(old);
    if (widget.broken && !old.broken) _show.forward(from: 0);
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _show,
      builder: (context, _) {
        if (!_show.isAnimating) return const SizedBox.shrink();
        final t = _show.value;
        final opacity = (t < 0.08 ? t / 0.08 : (1 - (t - 0.85) / 0.15)).clamp(
          0.0,
          1.0,
        );
        return IgnorePointer(
          child: Opacity(
            opacity: opacity,
            child: Center(
              child: _Label(
                widget.text,
                key: const Key('pack_break_line'),
                small: false,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Light lettering on a dark plate with one outline, as the board's tags.
class _Label extends StatelessWidget {
  const _Label(this.text, {super.key, required this.small});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        (small ? theme.textTheme.labelSmall : theme.textTheme.titleSmall)
            ?.copyWith(
              color: Palette.seamLight,
              fontWeight: FontWeight.w800,
              letterSpacing: small ? 0.6 : 0.2,
            );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.black.withValues(alpha: 0.82),
        border: Border.all(color: Palette.seamLight, width: small ? 1 : 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: small ? 4 : 8,
          vertical: small ? 1 : 3,
        ),
        child: Text(
          small ? text.toUpperCase() : text,
          maxLines: 2,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
  }
}
