// A skill's own picture on its Tower card (2.10.524, the user's pick, Art's A2
// on dark ink: art/handoff/skill-card-art/SPEC.md on claude/art): its icon in
// whole pixels on dark ink, a thin edge and a small wash at the foot in its
// element's fight colour. Drawn in code from the icons and the fight's ramps.
import 'package:flutter/material.dart';

import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../theme/palette.dart' show ApolloTones;
import '../../utils/pixel_icons/skill_icons.dart';
import '../../widgets/painted_fx.dart' show paintedElementColor, skillFxMap;
import 'ink/ink_palette.dart';
import 'tower_skill_pictures.dart';

/// The picture of [reward]'s card when it gives or ranks up a skill with a
/// drawing of its own, [element] its element; null, the card keeps its
/// vignette (the book, with an arrow for a rank-up).
Widget? towerSkillPictureOf(TowerReward reward, String? element) =>
    (reward.kind == TowerRewardKind.skill ||
                reward.kind == TowerRewardKind.rankUp) &&
            SkillIcons.hasOwn(reward.id)
        ? TowerSkillPicture(reward.id, element: element ?? '')
        : null;

/// The asset of [skillId]'s card picture when it has a fight effect's frame
/// (v2.10.557: the frame with the symbol in its middle), null when it keeps
/// its symbol alone. One table: tower_skill_pictures.dart.
String? towerSkillFramePath(String skillId) {
  final file = towerSkillPictures[skillId];
  return file == null ? null : 'assets/visuals/tower_skill_pics/$file';
}

/// The edge and wash of [skillId]'s picture: green for a poison, else its
/// [element]'s in the fight, slate without one.
Color towerSkillColor(String skillId, String element) =>
    skillFxMap[skillId]?.effect == 'poison'
        ? inkPoison
        : paintedElementColor(element) ?? Color(ApolloTones.smoke[1]);

class TowerSkillPicture extends StatelessWidget {
  const TowerSkillPicture(this.skillId, {super.key, required this.element});

  final String skillId, element;

  /// The picture's side in a window [height] tall: 64, else the next size
  /// down that keeps the 16 and 32 px icons in whole pixels.
  static double sideFor(double height) => height >= 64
      ? 64
      : height >= 32
          ? 32
          : 16;

  @override
  Widget build(BuildContext context) => CustomPaint(
        key: Key('tower_skill_picture_$skillId'),
        painter: _GroundPainter(towerSkillColor(skillId, element)),
        child: LayoutBuilder(
          builder: (context, box) {
            final frame = towerSkillFramePath(skillId);
            if (frame != null) {
              return Center(
                child: Image.asset(
                  frame,
                  height: box.maxHeight.isFinite ? box.maxHeight : null,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              );
            }
            final side = sideFor(box.maxHeight);
            return Center(
              child: Image.asset(
                SkillIcons.pathFor(skillId),
                width: side,
                height: side,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            );
          },
        ),
      );
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = inkCardGround);
    // The wash: the lower half, in steps of 2, up to 37%.
    final top = (size.height / 2).floorToDouble();
    for (var y = top; y < size.height; y += 2) {
      final h = y + 2 > size.height ? size.height - y : 2.0;
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, h),
        Paint()
          ..isAntiAlias = false
          ..color = color.withValues(
            alpha: 95 / 255 * (y - top) / (size.height - top),
          ),
      );
    }
    canvas.drawRect(
      (Offset.zero & size).deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) => old.color != color;
}
