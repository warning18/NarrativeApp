// The Tower's three tabs in ink (v2.10.270, the user's pick of the ink-tabs
// board; Art's pieces in assets/visuals/tower_ink/ink_*.png): a hanging tag for
// each tab, a panel with a chipped-stone top edge and no box, round stone seals
// for the Stats numbers, round slot tokens round a standing hero for the Gear,
// and, in the Dice tab, the die floating in an alcove above a pedestal with a
// row for every face (its value and its skill). Pixel pieces only; the words
// and numbers are drawn here in code.
import '../../widgets/weather_holes.dart' show NoWeather;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show skillDisplayName;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import 'ink/ink_palette.dart';
import 'tower_basic_marks.dart';
import 'tower_skill_info.dart';
import '../../widgets/empty_face.dart';

/// The folder of the tabs' pieces.
/// The short word a face's kind wears on a row (Attack, Defend, Skill, Heal,
/// Mana) in [lang], shared by every die list of the Tower.
String towerFaceKindAbbr(String type, AppLanguage lang) => switch (type) {
      'Attack' => trFor(lang, 'atk_abbrev'),
      'Defend' => trFor(lang, 'face_kind_def_abbr'),
      'Skill' => trFor(lang, 'face_kind_skill_abbr'),
      'Heal' => trFor(lang, 'face_kind_heal_abbr'),
      'Mana' => trFor(lang, 'face_kind_mana_abbr'),
      _ => '',
    };

const String towerInkTabFolder = 'assets/visuals/tower_ink/';

Image _piece(
  String name, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.fill,
  Key? key,
}) =>
    Image.asset(
      '$towerInkTabFolder$name.png',
      key: key,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.none,
      isAntiAlias: false,
      errorBuilder: (_, __, ___) =>
          SizedBox(width: width ?? 0, height: height ?? 0),
    );

/// The panel's top edge: Art's chipped stone, tiled across the width.
class InkPanelEdge extends StatelessWidget {
  const InkPanelEdge({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 16,
        width: double.infinity,
        child: Image.asset(
          '${towerInkTabFolder}ink_panel_edge.png',
          repeat: ImageRepeat.repeatX,
          fit: BoxFit.fitHeight,
          alignment: Alignment.topLeft,
          filterQuality: FilterQuality.none,
          isAntiAlias: false,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      );
}

/// A hanging tag for a tab: the dark cloth, or the red one when it is open;
/// [child] (the tab's picture and word) hangs on it.
class InkTabTag extends StatelessWidget {
  const InkTabTag({super.key, required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) => SizedBox(
        width: 40,
        height: 72,
        child: Stack(
          children: [
            Positioned.fill(
              child: _piece(open ? 'ink_tab_active' : 'ink_tab_idle'),
            ),
            Positioned.fill(
              child: Padding(
                  padding: const EdgeInsets.only(top: 10), child: child),
            ),
          ],
        ),
      );
}

/// A round stone seal with a number in it and a word under it (HP, Level,
/// Armour, Damage); red for the health.
class InkSeal extends StatelessWidget {
  const InkSeal({
    super.key,
    required this.value,
    required this.label,
    this.red = false,
  });

  final String value;
  final String label;
  final bool red;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                    child: _piece(red ? 'ink_seal_red' : 'ink_seal')),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      value,
                      style: inkDisplay(17, inkPaper, height: null),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style:
                inkProse(10.5, red ? inkRed : inkGrey, weight: FontWeight.w700),
          ),
        ],
      );
}

/// The ability radar's parchment: a round wash under the grid and the shape.
class InkRadarPaper extends StatelessWidget {
  const InkRadarPaper({super.key, required this.side});

  final double side;

  @override
  Widget build(BuildContext context) =>
      _piece('ink_radar_paper', width: side, height: side);
}

/// A round slot token of the Gear tab: empty with the silhouette of what it
/// takes, or holding [child]; red-ringed when [active].
class InkSlotToken extends StatelessWidget {
  const InkSlotToken({
    super.key,
    required this.silhouette,
    required this.active,
    this.child,
    this.size = 72,
  });

  /// 'head', 'weapon', 'banner', 'body', 'legs' or 'feet'.
  final String silhouette;
  final bool active;
  final Widget? child;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
                child: _piece(active ? 'ink_slot_active' : 'ink_slot')),
            if (child != null)
              child!
            else
              _piece('ink_slot_$silhouette',
                  width: size * 0.5, height: size * 0.5),
          ],
        ),
      );
}

/// The standing hero's plinth: a plain stone slab under the feet.
class InkPlinth extends StatelessWidget {
  const InkPlinth({super.key, this.width = 192});

  final double width;

  @override
  Widget build(BuildContext context) =>
      _piece('ink_plinth', width: width, height: width * 20 / 64);
}

/// The die floating in its alcove above the round pedestal (Art's picture, the
/// user's pick): [die] is drawn in the recess, over the pedestal.
class InkAlcove extends StatelessWidget {
  const InkAlcove({super.key, required this.die});

  final Widget die;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 192,
        height: 256,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: _piece('ink_alcove')),
            Positioned(
              bottom: 22,
              child: _piece('ink_alcove_pedestal', width: 112, height: 84),
            ),
            Positioned(top: 78, child: die),
          ],
        ),
      );
}

/// One face of the die as a row of the list under the alcove: its number in a
/// round badge (a skill face: the skill's icon), its kind and its skill's name.
class InkFaceRow extends ConsumerWidget {
  const InkFaceRow({
    super.key,
    required this.index,
    required this.face,
    required this.skillId,
    required this.kindAbbr,
    required this.selected,
    required this.onTap,
    this.effect,
  });

  /// One line under the name (the die sheet of an offer: what the skill does);
  /// null in the Dice tab, where the row stays one line high.
  final String? effect;

  final int index;
  final Map<String, dynamic> face;

  /// The skill that casts from this face (its own, or the one placed on it),
  /// or null for a numbered face.
  final String? skillId;
  final String kindAbbr;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    // The new dice's empty face (rules 28): a dash, "Empty", no skill.
    final empty = towerFaceShowsEmpty(face, setSkill: skillId);
    final skill =
        !empty && (face['type'] == 'Skill' || (skillId?.isNotEmpty ?? false));
    final type = '${face['type']}'.toLowerCase();
    final kindName = tr(ref, 'face_kind_$type');
    // A numbered face of a climb with basic skills plays its basic skill: the
    // row names it (Strike, Guard...) and shows its mark (v2.10.280).
    final basic = skill
        ? null
        : ref.watch(
            towerBasicMarksProvider)[type == 'skill' ? '' : '${face['type']}'];
    final name = empty
        ? tr(ref, 'die_face_empty')
        : basic != null
            ? skillDisplayName(basic.skillId, language: lang)
            : skill
                ? (skillId != null && skillId!.isNotEmpty
                    ? skillDisplayName(skillId!, language: lang)
                    : '${face['faceName'] ?? face['type']}')
                : (kindName == 'face_kind_$type' ? type : kindName);
    final panel = inkDeep.withValues(alpha: selected ? 0.96 : 0.82);
    // A double tap opens the skill's info pop-in (v2.10.333).
    final infoId = skill
        ? (skillId != null && skillId!.isNotEmpty ? skillId : null)
        : basic?.skillId;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onDoubleTap: infoId == null
          ? null
          : () => showTowerSkillInfo(
                context,
                ref,
                infoId,
                faceType: basic == null ? null : '${face['type']}',
              ),
      child: Container(
        constraints: BoxConstraints(minHeight: effect == null ? 40 : 52),
        margin: const EdgeInsets.only(bottom: 3),
        // Ink, not stone (the user's word on the cobbled plates): a dark ink
        // panel under a thin rule, a red thread down the left of the one open.
        decoration: BoxDecoration(
          color: panel,
          border: Border(
            left: BorderSide(
              color: selected ? inkRed : Colors.transparent,
              width: 3,
            ),
            bottom: BorderSide(
              color: inkSlate.withValues(alpha: 0.7),
              width: 1,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: Text(
                '${index + 1}',
                style: inkProse(11, inkGrey, weight: FontWeight.w700),
              ),
            ),
            SizedBox(
              width: 32,
              height: 32,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: _piece('ink_value_badge')),
                  empty
                      ? const EmptyFaceMark(size: 22)
                      : skill
                          ? (skillId != null && skillId!.isNotEmpty
                              ? SkillPixelIcon(skillId!, size: IconSize.s24)
                              : const Icon(
                                  Icons.auto_awesome,
                                  size: IconSize.s16,
                                  color: inkGold,
                                ))
                          : Text(
                              '${face['value']}',
                              style: inkDisplay(15, inkPaper, height: null),
                            ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // The empty face has no kind: its word stands at the kind's place.
            if (!empty) ...[
              Text(
                kindAbbr,
                style: inkProse(11, inkGrey, weight: FontWeight.w700),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: inkProse(
                      13,
                      skill || (basic?.rank ?? 0) > 0 ? inkGold : inkPaper,
                      weight: FontWeight.w400,
                    ),
                  ),
                  if (effect != null && effect!.isNotEmpty)
                    Text(
                      effect!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: inkProse(11, inkGrey, weight: FontWeight.w400),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
