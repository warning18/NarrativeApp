// The practice fight's coach on the new fight page (#1747, the manager's ask
// of 25 December: "the practice fight still teaches the old fight page").
// Two looks, the scene never covered:
// - a step that asks for a gesture (roll, reroll, confirm, fill the gauge)
//   or points at one part says it in one short line at the top of the scene,
//   the part lit in gold; the die strip and its buttons stay free;
// - a step to read (the welcome, what the gauge does, the end) opens in the
//   strip sheet's place, as a tap on a mark does on this page.
// Skip always ends the practice. The fight stays playable: only the line, the
// sheet and their buttons take taps.
import 'package:flutter/material.dart';

import '../theme/palette.dart';
import 'ink_popup.dart';

/// How a practice step is shown on the new page.
enum PracticeStripLook {
  /// One short line at the top of the scene, the part it speaks of lit.
  line,

  /// The strip sheet: the words over the die strip, in its frame.
  sheet,
}

class PracticeStripCoach extends StatelessWidget {
  const PracticeStripCoach({
    super.key,
    required this.size,
    required this.look,
    required this.stripTop,
    required this.target,
    required this.title,
    required this.text,
    required this.counter,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
    this.portrait,
    this.stepKey,
  });

  /// The overlay's size, the strip's top and [target] in its coordinates.
  final Size size;
  final PracticeStripLook look;
  final double? stripTop;
  final Rect? target;
  final String title;
  final String text;
  final String counter;

  /// Empty: no Next (the step waits for its gesture).
  final String nextLabel;
  final String skipLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final String? portrait;
  final Key? stepKey;

  @override
  Widget build(BuildContext context) {
    final t = target;
    return Stack(children: [
      // The lit part: a gold frame, no dim (the scene stays as it is).
      if (t != null)
        Positioned.fromRect(
          rect: t.inflate(4),
          child: IgnorePointer(
            child: DecoratedBox(
              key: const Key('practice_lit'),
              decoration: BoxDecoration(
                border: Border.all(color: Palette.apolloSand, width: 2.5),
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                      color: Palette.apolloSand.withValues(alpha: 0.45),
                      blurRadius: 10),
                ],
              ),
            ),
          ),
        ),
      if (look == PracticeStripLook.line) _line(context) else _sheet(context),
    ]);
  }

  Widget _face(double side) => portrait == null
      ? const SizedBox.shrink()
      : ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(portrait!,
              width: side,
              height: side,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) => SizedBox(width: side)));

  TextStyle _words(BuildContext context, double size) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
          .copyWith(color: inkPopupText, fontSize: size, height: 1.25);

  Widget _skip(BuildContext context) => TextButton(
        key: const Key('practice_end'),
        onPressed: onSkip,
        style: TextButton.styleFrom(
            minimumSize: const Size(44, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: inkPopupTextOff),
        child: Text(skipLabel),
      );

  Widget _next() => InkPopupButton(
      key: const Key('practice_next'), label: nextLabel, onPressed: onNext);

  /// One short line at the top of the scene, under the title bar.
  Widget _line(BuildContext context) {
    var top = MediaQuery.paddingOf(context).top + 52;
    // Never over the part it speaks of (the foe's plate on a short phone
    // stands right under the title bar): under it then.
    final t = target;
    if (t != null && t.top < top + 76 && t.bottom < size.height * 0.5) {
      top = t.bottom + 8;
    }
    return Positioned(
      left: 10,
      right: 10,
      top: top,
      child: Material(
        key: stepKey,
        color: inkPopupFill.withValues(alpha: 0.94),
        shape: const InkPopupBorder.notice(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          child: Row(children: [
            _face(34),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  if (title.isNotEmpty)
                    Text(title,
                        style: _words(context, 11).copyWith(
                            color: Palette.apolloSand,
                            fontWeight: FontWeight.w700)),
                  Text(text,
                      key: const Key('practice_line_text'),
                      style: _words(context, 13.5)),
                ])),
            if (nextLabel.isNotEmpty) ...[
              const SizedBox(width: 6),
              _next(),
            ],
            _skip(context),
          ]),
        ),
      ),
    );
  }

  /// The words in the strip sheet's place, over the die strip.
  Widget _sheet(BuildContext context) {
    final top = stripTop ?? size.height * 0.62;
    return Positioned(
      left: 12,
      right: 12,
      top: top + 8,
      bottom: 8 + MediaQuery.paddingOf(context).bottom,
      child: Material(
        key: stepKey,
        color: inkPopupFill,
        shape: const InkPopupBorder(),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _face(30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _words(context, 12).copyWith(
                        color: Palette.apolloSand,
                        fontWeight: FontWeight.w700)),
              ),
              // Skip and Next on the title's row: the words get the rest. The
              // counter and Skip give way to a long Next (End practice).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(counter,
                        style: _words(context, 11)
                            .copyWith(color: inkPopupTextOff)),
                    _skip(context),
                  ]),
                ),
              ),
              if (nextLabel.isNotEmpty) _next(),
            ]),
            const SizedBox(height: 6),
            Expanded(
                child: SingleChildScrollView(
                    child: Text(text,
                        key: const Key('practice_sheet_text'),
                        style:
                            _words(context, text.length > 110 ? 12.5 : 13.5)))),
          ]),
        ),
      ),
    );
  }
}
