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
    this.lineTop,
    this.lineRooms = const [],
    this.stacked = false,
    this.lineAvoid = const [],
    this.veils = const [],
    this.last = false,
    this.sheetRoom,
  });

  /// Where the sheet may open at the top of the scene (null: over the die
  /// strip, a short phone's only place).
  final Rect? sheetRoom;

  /// The last step: its End practice is the one way out (no Skip beside it).
  final bool last;

  /// Where the line's top stands: over the page's "Your turn" word, which it
  /// hides while it is there (null: under the title bar).
  final double? lineTop;

  /// A short phone: the places the line may take, in the strip so the foe's
  /// plate and the figures stay readable, best first. The line takes the
  /// first its height fits in (empty: at [lineTop]).
  final List<PracticeLineRoom> lineRooms;

  /// A long line: its Next and Skip go under the words, which get the whole
  /// width (never a narrow column beside the buttons).
  final bool stacked;

  /// Words of the page the line must not half-cover (the round's line, left
  /// of the die): it covers them whole or clears them.
  final List<Rect> lineAvoid;

  /// The game's own red buttons while Next is asked: veiled grey, so only one
  /// red button asks for the tap.
  final List<Rect> veils;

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
    return Stack(
      children: [
        // The game's red buttons while Next is asked: a grey veil that takes
        // the tap (Next is the one red button then).
        for (final v in veils)
          Positioned.fromRect(
            rect: v,
            child: AbsorbPointer(
              child: DecoratedBox(
                key: const Key('practice_veil'),
                decoration: BoxDecoration(
                  color: inkPopupFill.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        // The lit part: a gold outline only, never a fill (its words stay as
        // bright as they are); no dim (the scene stays as it is).
        if (t != null)
          Positioned.fromRect(
            rect: t.inflate(4),
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('practice_lit'),
                decoration: BoxDecoration(
                  border: Border.all(color: Palette.apolloSand, width: 2.5),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        if (look == PracticeStripLook.line) _line(context) else _sheet(context),
      ],
    );
  }

  Widget _face(double side) => portrait == null
      ? const SizedBox.shrink()
      : ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(
            portrait!,
            width: side,
            height: side,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => SizedBox(width: side),
          ),
        );

  TextStyle _words(BuildContext context, double size) =>
      (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
        color: inkPopupText,
        fontSize: size,
        height: 1.25,
      );

  /// Skip: readable (the cream of the words, underlined) and 44 dp to tap.
  Widget _skip(BuildContext context) => TextButton(
        key: const Key('practice_end'),
        onPressed: onSkip,
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          foregroundColor: inkPopupText,
        ),
        child: Text(
          skipLabel,
          style: _words(context, 13).copyWith(
            decoration: TextDecoration.underline,
            decorationColor: inkPopupText,
          ),
        ),
      );

  Widget _next() => InkPopupButton(
        key: const Key('practice_next'),
        label: nextLabel,
        onPressed: onNext,
      );

  /// One short line at the top of the scene, under the title bar; on a short
  /// phone in the first of [lineRooms] it fits in.
  Widget _line(BuildContext context) {
    final small = lineRooms.isNotEmpty;
    final words = Material(
      key: stepKey,
      color: inkPopupFill,
      shape: const InkPopupBorder.notice(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        child: () {
          final says = Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // On a short phone the portrait alone says who speaks.
                if (title.isNotEmpty && !small)
                  Text(
                    title,
                    style: _words(context, 11).copyWith(
                      color: Palette.apolloSand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(
                  text,
                  key: const Key('practice_line_text'),
                  style: _words(context, small ? 12.5 : 13.5),
                ),
              ],
            ),
          );
          final buttons = [
            if (nextLabel.isNotEmpty) ...[const SizedBox(width: 6), _next()],
            _skip(context),
          ];
          final face = [_face(small ? 26 : 34), const SizedBox(width: 8)];
          if (!stacked) return Row(children: [...face, says, ...buttons]);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [...face, says, const SizedBox(width: 6)]),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: buttons),
            ],
          );
        }(),
      ),
    );
    if (small) {
      return Positioned.fill(
        child: CustomSingleChildLayout(
          delegate: _RoomsLayout(lineRooms, lineAvoid),
          child: words,
        ),
      );
    }
    return Positioned(
      left: 10,
      right: 10,
      top: lineTop ?? MediaQuery.paddingOf(context).top + 52,
      child: words,
    );
  }

  /// The words in the strip sheet's place, over the die strip.
  Widget _sheet(BuildContext context) {
    final room = sheetRoom;
    if (room != null) {
      return Positioned(
        left: room.left,
        right: size.width - room.right,
        top: room.top,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: room.height),
          child: _sheetBody(context, shrink: true),
        ),
      );
    }
    final top = stripTop ?? size.height * 0.62;
    return Positioned(
      left: 12,
      right: 12,
      top: top + 8,
      bottom: 8 + MediaQuery.paddingOf(context).bottom,
      child: _sheetBody(context),
    );
  }

  Widget _sheetBody(BuildContext context, {bool shrink = false}) {
    return Material(
      key: stepKey,
      color: inkPopupFill,
      shape: const InkPopupBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        // The frame's foot takes some of the height: room under the words.
        padding: EdgeInsets.fromLTRB(20, 14, 16, shrink ? 22 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Row(
              children: [
                _face(30),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _words(context, 12).copyWith(
                      color: Palette.apolloSand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Skip and Next on the title's row: the words get the rest. The
                // counter gives way to a long Next (End practice); Skip keeps
                // its 44 dp.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      counter,
                      style: _words(
                        context,
                        12,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                // The last step's End practice does what Skip does.
                if (!last) _skip(context),
                if (nextLabel.isNotEmpty) _next(),
              ],
            ),
            const SizedBox(height: 6),
            // At the top of the scene the sheet is as tall as its words (up
            // to its room: a larger phone text scrolls); over the die strip
            // it fills the strip.
            Flexible(
              fit: shrink ? FlexFit.loose : FlexFit.tight,
              child: SingleChildScrollView(
                child: Text(
                  text,
                  key: const Key('practice_sheet_text'),
                  style: _words(context, text.length > 110 ? 12.5 : 13.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A place the practice line may take on a short phone: [rect]; with [foot],
/// the line's foot sits on its bottom (just above the part it points at).
class PracticeLineRoom {
  const PracticeLineRoom(this.rect, {this.foot = false});

  final Rect rect;
  final bool foot;
}

/// Puts the line in the first room its height fits in; in the tallest one if
/// none.
class _RoomsLayout extends SingleChildLayoutDelegate {
  _RoomsLayout(this.rooms, [this.avoid = const []]);

  final List<PracticeLineRoom> rooms;
  final List<Rect> avoid;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: rooms.first.rect.width)
          .copyWith(minHeight: 0, maxHeight: constraints.maxHeight);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final room = rooms.firstWhere(
      (r) => r.rect.height >= childSize.height,
      orElse: () =>
          rooms.reduce((a, b) => b.rect.height > a.rect.height ? b : a),
    );
    final r = room.rect;
    final h = childSize.height;
    var y = room.foot ? r.bottom - h : r.top;
    // Never half on the page's own words: cover them whole, or clear them.
    for (final a in avoid) {
      final cut = Rect.fromLTWH(r.left, y, childSize.width, h).intersect(a);
      if (cut.width <= 1 || cut.height <= 1 || cut == a) continue;
      final over = a.top - 2;
      final below = a.bottom + 2;
      if (over >= r.top && over + h >= a.bottom) {
        y = over;
      } else if (below + h <= r.bottom) {
        y = below;
      } else if (a.top - 2 - h >= r.top) {
        y = a.top - 2 - h;
      }
    }
    return Offset(r.left, y);
  }

  @override
  bool shouldRelayout(_RoomsLayout old) =>
      old.rooms.length != rooms.length ||
      old.avoid.length != avoid.length ||
      [for (var i = 0; i < avoid.length; i++) old.avoid[i] != avoid[i]]
          .any((d) => d) ||
      [
        for (var i = 0; i < rooms.length; i++)
          old.rooms[i].rect != rooms[i].rect ||
              old.rooms[i].foot != rooms[i].foot,
      ].any((d) => d);
}
