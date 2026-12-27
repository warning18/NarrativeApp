// The end screen's look (v2.10.171, the user's pick of 5 December 2026: "the
// recap feels too white", variant V2): the floor on a blood-red band, the
// cards as dark slabs with a red rule on top, text in paper on the Tower's
// ink. Content and order are the same as before; only the look changed.
import 'package:flutter/material.dart';

import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';

/// The band's two colours by how the climb ended: blood for a death, a deep
/// gold for a win, slate for a climb left.
(Color, Color) towerEndBandColors({required bool won, required bool left}) =>
    won
        ? (const Color(0xFF6E5518), const Color(0xFF2E2410))
        : left
            ? (const Color(0xFF3A4A50), const Color(0xFF1C262B))
            : (const Color(0xFF7A0F14), const Color(0xFF3A090C));

/// The text theme of the end screen's cards: paper on ink.
TextTheme towerEndText(BuildContext context) => Theme.of(context)
    .textTheme
    .apply(bodyColor: inkPaper, displayColor: inkPaper);

/// The floor's band across the top: where the climb ended, and its line.
class TowerEndBand extends StatelessWidget {
  const TowerEndBand({
    super.key,
    required this.title,
    required this.line,
    required this.colors,
    this.titleKey,
    this.lineKey,
    this.extra,
  });

  final String title, line;
  final (Color, Color) colors;
  final Key? titleKey, lineKey;

  /// A line above the story's (the fight left).
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: MediaQuery.sizeOf(context).height < 700
            ? const EdgeInsets.fromLTRB(20, 12, 20, 10)
            : const EdgeInsets.fromLTRB(20, 20, 20, 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.$1, colors.$2],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              key: titleKey,
              style: const TextStyle(
                fontFamily: InkFonts.display,
                fontSize: 30,
                height: 1.1,
                color: inkPaper,
              ),
            ),
            const SizedBox(height: 6),
            if (extra != null) extra!,
            Text(
              line,
              key: lineKey,
              style: TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 16,
                height: 1.25,
                fontStyle: FontStyle.italic,
                color: inkPaper.withValues(alpha: 0.92),
              ),
            ),
          ],
        ),
      );
}

/// A card of the end screen: dark, a red rule on top, its title in red.
class TowerEndSlab extends StatelessWidget {
  const TowerEndSlab({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(textTheme: towerEndText(context)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: inkPaper),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.92),
            border: const Border(
              top: BorderSide(color: inkRed, width: 3),
              left: BorderSide(color: inkIron),
              right: BorderSide(color: inkIron),
              bottom: BorderSide(color: inkIron),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(
                  title!,
                  style: const TextStyle(
                    fontFamily: InkFonts.display,
                    fontSize: 14,
                    letterSpacing: 0.6,
                    color: inkRed,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}
