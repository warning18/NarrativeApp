// The empty face of the Tower's new dice (the user's OK of 24 December 2026,
// docs/ux-shots/empty-face): a face with nothing on it reads as empty, not
// broken. A dark inset with a dashed edge and a grey dash, on the fight's
// die, on the die's faces (the Dice tab) and where a new skill is placed.
// Once a skill is set on it, it looks like any skill face.
//
// Off until Core's dice ship (rules 28): Core's isTowerEmptyFace
// (lib/combat/dice_faces.dart) comes with them; until then the same test
// stands here behind [towerEmptyFaceLookOn].
import 'package:flutter/material.dart';

/// Whether the empty face wears its own look: on with the rules 28 dice
/// (v2.10.483).
bool towerEmptyFaceLookOn = true;

/// The skill an empty face is linked to while nothing is set on it (Core).
const String towerBlankSkillId = 'tower_blank';

/// Whether a face linked to [linkedSkillId], with [setSkill] set on it, is
/// shown as empty (the blank skill itself, as some screens pass it, sets
/// nothing).
bool towerShowsEmpty(String? linkedSkillId, {String? setSkill}) =>
    towerEmptyFaceLookOn &&
    linkedSkillId == towerBlankSkillId &&
    (setSkill == null || setSkill.isEmpty || setSkill == towerBlankSkillId);

/// Whether the die face [face] (its data) is shown as empty.
bool towerFaceShowsEmpty(Map<String, dynamic> face, {String? setSkill}) =>
    face['type'] == 'Skill' &&
    towerShowsEmpty(face['linkedSkillID'] as String?, setSkill: setSkill);

/// The empty face's mark: a dark inset [size] wide, its edge dashed, a grey
/// dash in the middle.
class EmptyFaceMark extends StatelessWidget {
  const EmptyFaceMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        key: const Key('empty_face_mark'),
        width: size,
        height: size,
        child: CustomPaint(painter: _EmptyFacePainter()),
      );
}

class _EmptyFacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: s,
      height: s,
    );
    final r = RRect.fromRectAndRadius(box, Radius.circular(s * 0.14));
    canvas.drawRRect(r, Paint()..color = Colors.black.withValues(alpha: 0.62));
    // The dashed edge, a little inside.
    final edge = Paint()
      ..color = Colors.white38
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * 0.045).clamp(1.0, 3.0);
    final inner = box.deflate(s * 0.1);
    final dash = s * 0.1, gap = s * 0.07;
    void side(Offset a, Offset b) {
      final length = (b - a).distance;
      final dir = (b - a) / length;
      for (var d = 0.0; d < length; d += dash + gap) {
        final end = (d + dash).clamp(0.0, length);
        canvas.drawLine(a + dir * d, a + dir * end, edge);
      }
    }

    side(inner.topLeft, inner.topRight);
    side(inner.topRight, inner.bottomRight);
    side(inner.bottomRight, inner.bottomLeft);
    side(inner.bottomLeft, inner.topLeft);
    // The dash: nothing on this face.
    canvas.drawLine(
      box.center.translate(-s * 0.16, 0),
      box.center.translate(s * 0.16, 0),
      Paint()
        ..color = Colors.white54
        ..strokeWidth = (s * 0.08).clamp(1.5, 5.0)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_EmptyFacePainter old) => false;
}
