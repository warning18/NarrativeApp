// "What the marks mean": one line for each mark a fighter's panel shows, with
// the mark itself drawn small beside it (v2.10.311, the user: "the things
// marked in yellow aren't in it, so I can't know what they are"). The hero's
// and the foe's info sheets of the Tower fight carry one.
import 'package:flutter/material.dart';

import '../screens/tower/ink/ink_palette.dart';
import '../theme/stitched_ink.dart' show InkFonts;

/// One mark and what it says.
typedef FightMarkRow = ({Widget mark, String text});

/// The four gold corners round a fighter a picked die is aimed at, small.
class FightBracketMark extends StatelessWidget {
  const FightBracketMark({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _Corners()),
      );
}

class _Corners extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = inkGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.square;
    final a = s.width * 0.34;
    for (final (x, y, dx, dy) in [
      (1.0, 1.0, 1.0, 1.0),
      (s.width - 1, 1.0, -1.0, 1.0),
      (1.0, s.height - 1, 1.0, -1.0),
      (s.width - 1, s.height - 1, -1.0, -1.0),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + dx * a, y), p);
      canvas.drawLine(Offset(x, y), Offset(x, y + dy * a), p);
    }
  }

  @override
  bool shouldRepaint(_Corners old) => false;
}

/// The legend: [title], then each row's mark and words.
class FightMarkLegend extends StatelessWidget {
  const FightMarkLegend({super.key, required this.title, required this.rows});

  final String title;
  final List<FightMarkRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('fight_mark_legend'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(
            fontFamily: InkFonts.display,
            fontSize: 15,
            color: inkPaper,
          ),
        ),
        const SizedBox(height: 6),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  child: Align(alignment: Alignment.topCenter, child: row.mark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    row.text,
                    style: const TextStyle(
                      fontFamily: InkFonts.prose,
                      fontSize: 12.5,
                      height: 1.25,
                      color: inkGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
