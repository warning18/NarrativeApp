// A die's faces as discs (v2.10.163, the pictures of docs/ux-shots/round-die-faces):
// the value and the kind (ATK, DEF, HEAL, MANA) on a round dark disc, a skill
// face a gold star ringed in gold (SKL). The Dice tab draws them round its
// die; the die reward card and each "Fight with <die>" button show a row of
// them, and a tap on a disc says what it is (a skill face: the skill's name).
import '../../widgets/tap_notice.dart' show tipStay;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show skillDescriptionOf, skillDisplayName;
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart' show trFor;
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import '../../widgets/empty_face.dart';
import 'ink/ink_palette.dart';
import 'tower_basic_marks.dart';
import 'tower_ink_tabs.dart' show towerFaceKindAbbr;

/// A face's kind in the player's language: "Attack" / "Attaque", "Guard" /
/// "Garde" (the words the fight uses), never the data's English name in a
/// French game (#1730). In English a face keeps its own name ("Strike") when
/// [ownName] asks for it.
String towerFaceWord(
  String type,
  AppLanguage lang, {
  String? faceName,
  bool ownName = false,
}) {
  if (lang == AppLanguage.en && ownName && (faceName?.isNotEmpty ?? false)) {
    return faceName!;
  }
  final key = 'face_kind_${type.toLowerCase()}';
  final word = trFor(lang, key);
  return word == key ? (faceName ?? type) : word;
}

/// The face as a line, "Attack 3": a Skill face, or one worth nothing, has
/// no number ("Skill 0" read oddly).
String towerFaceLine(
  Map<String, dynamic> face,
  AppLanguage lang, {
  bool ownName = false,
}) {
  // The new dice's empty face (rules 28): "Empty".
  if (towerFaceShowsEmpty(face)) return trFor(lang, 'die_face_empty');
  final word = towerFaceWord(
    '${face['type']}',
    lang,
    faceName: face['faceName'] as String?,
    ownName: ownName,
  );
  final value = (face['value'] as num?)?.toInt() ?? 0;
  return face['type'] == 'Skill' || value <= 0 ? word : '$word $value';
}

/// What a face is, as a tip: a skill face its skill (the one set on it,
/// else the one it is linked to, else its own name), a numbered face its
/// name and value.
String towerFaceTip(
  Map<String, dynamic> face,
  AppLanguage lang, {
  String? assigned,
  Map<String, dynamic>? skills,
}) {
  if (towerFaceShowsEmpty(face, setSkill: assigned)) {
    return trFor(lang, 'die_face_empty');
  }
  if (face['type'] == 'Skill') {
    final linked = face['linkedSkillID'] as String?;
    final id = assigned ?? linked;
    final name = id != null
        ? skillDisplayName(id, language: lang)
        : towerFaceWord(
            'Skill',
            lang,
            faceName: face['faceName'] as String?,
            ownName: true,
          );
    // What the skill does, from the skills' own text (v2.10.311, the user:
    // "I should be able to tap on any face to see what it does").
    final row = id == null ? null : skills?[id];
    final words = row is Map ? skillDescriptionOf(row, language: lang) : '';
    return words.isEmpty ? name : '$name: $words';
  }
  final name = towerFaceLine(face, lang, ownName: true);
  final n = '${face['value']}';
  final effectKey = switch ('${face['type']}') {
    'Attack' => 'face_tip_deals',
    'Defend' => 'face_tip_blocks',
    'Heal' => 'face_tip_heals',
    'Mana' => 'face_tip_mana',
    _ => null,
  };
  return effectKey == null
      ? name
      : '$name: ${trFor(lang, effectKey).replaceAll('{n}', n)}';
}

/// A skill face's mark: the icon of the skill set on it, else the gold star.
Widget _skillMark(String? skillId, double size, Color star) =>
    skillId != null && skillId.isNotEmpty
        ? SkillPixelIcon(skillId, size: size * 1.4)
        : Icon(Icons.auto_awesome, size: size, color: star);

/// One face as a disc of [side] px.
class TowerFaceDisc extends StatelessWidget {
  const TowerFaceDisc({
    super.key,
    this.lang = AppLanguage.en,
    required this.face,
    required this.side,
    this.selected = false,
    this.skillId,
    this.label,
    this.basic,
    this.compact = false,
    this.onTap,
  });

  /// The dice sheet's small disc (2.10.523, the manager: "2 looked like a
  /// 9"): no word, the number large, the kind told by the ring's colour and
  /// a small icon at its foot.
  final bool compact;

  final Map<String, dynamic> face;
  final double side;

  /// The language of the kind's abbreviation under the mark.
  final AppLanguage lang;

  /// The basic skill a numbered face plays (Strike, Guard, ...) and its rank,
  /// when the climb has basic skills: a small badge on the disc, the ring gold
  /// once the skill has a rank (v2.10.280).
  final TowerBasicMark? basic;
  final bool selected;

  /// The skill set on a skill face of the die in play (diceSkillAssignments):
  /// its own icon stands in place of the gold star.
  final String? skillId;

  /// The words under the mark in place of the kind's abbreviation (a skill's
  /// name on the place-your-skill wheel), shrunk to fit the disc.
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // A face that casts a skill (its own, or the one placed on it) is a skill
    // disc, whatever its number.
    // The new dice's empty face (rules 28): a dimmer ring, a dash, "EMPTY".
    if (towerFaceShowsEmpty(face, setSkill: skillId)) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          key: const Key('tower_face_disc_empty'),
          width: side,
          height: side,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: inkDark,
            border: Border.all(
              color: selected ? inkRed : inkSlate,
              width: selected ? 2.5 : 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: side * 0.3,
                height: (side * 0.06).clamp(1.5, 4.0),
                margin: EdgeInsets.symmetric(vertical: side * 0.1),
                color: inkGrey,
              ),
              SizedBox(
                width: side * 0.8,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    trFor(lang, 'die_face_empty').toUpperCase(),
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: InkFonts.prose,
                      fontSize: side * 0.17,
                      height: 1.2,
                      color: inkGrey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final skill = face['type'] == 'Skill' || (skillId?.isNotEmpty ?? false);
    final badge = skill ? null : basic;
    final ranked = badge != null && badge.rank > 0;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _disc(skill, ranked),
          if (badge != null)
            Positioned(
              right: -side * 0.06,
              top: -side * 0.06,
              child: Container(
                key: Key('tower_face_badge_${badge.skillId}'),
                width: side * 0.4,
                height: side * 0.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: inkBlack,
                  border: Border.all(
                    color: ranked ? inkGold : inkGrey,
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: SkillPixelIcon(badge.skillId, size: side * 0.3),
              ),
            ),
        ],
      ),
    );
  }

  /// The kind's colour and icon on a [compact] disc.
  static (Color, IconData)? _kindOf(String type) => switch (type) {
        'Attack' => (inkRed, Icons.flash_on),
        'Defend' => (inkIce, Icons.shield),
        'Heal' => (inkPoison, Icons.favorite),
        'Mana' => (inkVerdigris, Icons.water_drop),
        _ => null,
      };

  Widget _compactDisc(bool skill) {
    final kind = skill ? (inkGold, Icons.star) : _kindOf('${face['type']}');
    final ring = kind?.$1 ?? inkPaper;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: inkDark,
              border: Border.all(
                color: selected ? inkRed : ring,
                width: selected ? 2.5 : 2,
              ),
            ),
            alignment: Alignment.center,
            child: skill
                ? _skillMark(skillId, side * 0.5, inkGold)
                : Text(
                    '${face['value']}',
                    style: TextStyle(
                      fontFamily: InkFonts.display,
                      fontSize: side * 0.56,
                      height: 1,
                      color: inkPaper,
                    ),
                  ),
          ),
          if (kind != null && !skill)
            Positioned(
              right: -side * 0.08,
              bottom: -side * 0.08,
              child: Container(
                width: side * 0.42,
                height: side * 0.42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: inkBlack,
                  border: Border.all(color: ring, width: 1),
                ),
                alignment: Alignment.center,
                child: Icon(kind.$2, size: side * 0.28, color: ring),
              ),
            ),
        ],
      ),
    );
  }

  Widget _disc(bool skill, bool ranked) {
    if (compact) return _compactDisc(skill);
    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: inkDark,
        border: Border.all(
          color: selected ? inkRed : (skill || ranked ? inkGold : inkPaper),
          width: selected ? 2.5 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          skill
              ? _skillMark(skillId, side * 0.34, inkGold)
              : Text(
                  '${face['value']}',
                  style: TextStyle(
                    fontFamily: InkFonts.display,
                    fontSize: side * 0.36,
                    height: 1.1,
                    color: inkPaper,
                  ),
                ),
          if (label != null)
            SizedBox(
              width: side * 0.8,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label!,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: InkFonts.prose,
                    fontSize: side * 0.17,
                    height: 1.2,
                    color: inkPaper,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            Text(
              towerFaceKindAbbr('${face['type']}', lang),
              style: TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: side * 0.17,
                height: 1.2,
                color: inkGrey,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

/// A wrapping row of a die's faces, each a disc that says what it is on a
/// tap. [assigned]: the skills set on the faces of the die in play, by index.
class TowerFaceRow extends ConsumerWidget {
  const TowerFaceRow({
    super.key,
    required this.faces,
    required this.side,
    this.assigned = const {},
    this.alignment = WrapAlignment.start,
    this.compact = false,
  });

  final List<Map<String, dynamic>> faces;
  final double side;

  /// The dice sheet's discs ([TowerFaceDisc.compact]).
  final bool compact;
  final Map<String, String> assigned;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final marks = ref.watch(towerBasicMarksProvider);
    final skills = ref.watch(localizedDbProvider(skillsSchema)).value;
    return Wrap(
      alignment: alignment,
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final (i, f) in faces.indexed)
          Tooltip(
            key: Key('tower_face_$i'),
            message: towerFaceTip(
              f,
              lang,
              assigned: assigned['$i'],
              skills: skills,
            ),
            triggerMode: TooltipTriggerMode.tap,
            showDuration: tipStay(const Duration(seconds: 4)),
            child: TowerFaceDisc(
              lang: lang,
              face: f,
              side: side,
              skillId: assigned['$i'],
              compact: compact,
              basic: compact ? null : marks['${f['type']}'],
            ),
          ),
      ],
    );
  }
}

/// A face as it is drawn on the die's own faces (the Dice tab, the place-your-
/// skill step): a skill face a gold star, the others their value and kind.
Widget towerDieGlyph(
  Map<String, dynamic> f, {
  String? skillId,
  AppLanguage lang = AppLanguage.en,
  bool kind = true,
}) {
  if (towerFaceShowsEmpty(f, setSkill: skillId)) {
    return const EmptyFaceMark(size: 38);
  }
  if (f['type'] == 'Skill' || (skillId?.isNotEmpty ?? false)) {
    return _skillMark(skillId, IconSize.s32, const Color(0xFFFFE08A));
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '${f['value']}',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          height: 1,
          color: Colors.white,
        ),
      ),
      // [kind]: the face's kind (ATK, DEF...) under its value; a small plate
      // leaves it to the name under it.
      if (kind)
        Text(
          towerFaceKindAbbr('${f['type']}', lang),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white70,
          ),
        ),
    ],
  );
}
