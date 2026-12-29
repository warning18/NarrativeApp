// The hero's book, its Dice page (2.10.556): one row a face, the skill's
// emblem on its wave in the rarity's colour, its name, its dots and the one
// number it plays; a plain face quieter. A tap lights the face on the die; a
// double tap or a long press opens the skill's page: its print card large,
// then only what the card does not say.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/combat_engine.dart'
    show SkillPowerKind, maxSkillTier, skillPowerAt;
import '../../combat/enemy_intent.dart' show elementLabel;
import '../../combat/dice_faces.dart' show skillDescriptionOf, skillDisplayName;
import '../../combat/skill_extras.dart' show SkillExtras;
import '../../data/sim_combat.dart';
import '../../data/tower/tower_card_rarity.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import 'tower_skill_picture.dart' show towerSkillFramePath;
import '../../utils/pixel_icons/skill_icons.dart' show SkillIcons;
import '../../widgets/empty_face.dart';
import 'ink/ink_palette.dart';
import 'tower_basic_marks.dart';
import 'tower_ink_tabs.dart' show towerFaceKindAbbr;
import 'tower_book_kit.dart';
import 'tower_offer_view.dart' show towerStyledCardFor;
import 'tower_print_card.dart';
import 'tower_skill_info.dart';
import 'tower_styled_card.dart'
    show towerStyledCardHeight, towerStyledCardWidth;

/// [skillId]'s one number at [tier] for [hero], and its word (the card's).
(String, int)? towerBookPower(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  String skillId,
  int tier,
) {
  final skill = (data.skills[skillId] as Map?)?.cast<String, dynamic>();
  if (skill == null) return null;
  final p = skillPowerAt(
    skill,
    tier,
    baseDamage: hero.baseDamage,
    wardRanks: run.wardRanks,
    rankFloor: run.rankFloor,
  );
  if (p == null) return null;
  // A mage's mana is ink (the calling's own word).
  final word = run.professionId == 'mage' && p.kind.name == 'mana'
      ? tr(ref, 'face_mana_label_mage').toLowerCase()
      : tr(
          ref,
          'tower_card_power_${p.kind.name}',
        ).replaceAll('+{n}', '').replaceAll('{n}', '').trim().toLowerCase();
  return (word, p.value);
}

/// A skill's emblem (one size, whatever its file's) on the skill's wave in
/// its rarity's colours.
class TowerBookSkillEmblem extends StatelessWidget {
  const TowerBookSkillEmblem({
    super.key,
    required this.skillId,
    required this.rarity,
    this.small = false,
  });

  final String skillId;
  final int rarity;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final frame = towerSkillFramePath(skillId);
    return TowerBookOnShape(
      shape: TowerPrintShape.waveArc,
      rarity: rarity,
      scale: small ? 0.2 : 0.4,
      child: frame != null
          // A skill with a strong fight effect: its frame, the symbol in the
          // middle (the same picture as on its card, at the card's scale).
          ? Image.asset(
              frame,
              width: 192 * (small ? 0.2 : 0.4),
              height: 192 * (small ? 0.2 : 0.4),
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          : SkillIcons.hasOwn(skillId)
              // The game's own skill icon, one size whatever its file's.
              ? SkillPixelIcon(skillId, size: small ? 26 : 52)
              : const SizedBox.shrink(),
    );
  }
}

/// One face of the die as a row of the book.
class TowerBookFaceRow extends ConsumerWidget {
  const TowerBookFaceRow({
    super.key,
    required this.index,
    required this.face,
    required this.skillId,
    required this.selected,
    required this.onTap,
    required this.run,
    required this.data,
    required this.hero,
    required this.onSkillPage,
  });

  final int index;
  final Map<String, dynamic> face;

  /// The skill that casts from this face (its own, or the one placed on it),
  /// or null for a numbered face.
  final String? skillId;
  final bool selected;
  final VoidCallback onTap;
  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;

  /// Opens the page of the skill on the face.
  final void Function(String skillId) onSkillPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    // The new dice's empty face (rules 28): a dash, "Empty", no skill.
    final empty = towerFaceShowsEmpty(face, setSkill: skillId);
    final skill =
        !empty && (face['type'] == 'Skill' || (skillId?.isNotEmpty ?? false));
    final own = skill && skillId != null && skillId!.isNotEmpty;
    final type = '${face['type']}'.toLowerCase();
    // A mage's mana is ink (the calling's own word).
    final mageWord = tr(ref, 'face_kind_${type}_mage');
    final kindName =
        run.professionId == 'mage' && mageWord != 'face_kind_${type}_mage'
            ? mageWord
            : tr(ref, 'face_kind_$type');
    // A numbered face of a climb with basic skills plays its basic skill: the
    // row names it (Strike, Guard...) and its rank (v2.10.280).
    final basic = skill
        ? null
        : ref.watch(
            towerBasicMarksProvider)[type == 'skill' ? '' : '${face['type']}'];
    final name = empty
        ? tr(ref, 'die_face_empty')
        : basic != null
            ? skillDisplayName(basic.skillId, language: lang)
            : skill
                ? (own
                    ? skillDisplayName(skillId!, language: lang)
                    : '${face['faceName'] ?? face['type']}')
                : (kindName == 'face_kind_$type' ? type : kindName);
    final rarity = own
        ? towerCardRarityOf(
            TowerReward(TowerRewardKind.skill, id: skillId!),
            data,
          )
        : 0;
    final power = own
        ? towerBookPower(
            ref,
            run,
            data,
            hero,
            skillId!,
            hero.skillTiers[skillId] ?? 0,
          )
        : null;
    final infoId = own ? skillId : basic?.skillId;
    void info() {
      if (own) {
        onSkillPage(skillId!);
      } else if (infoId != null) {
        showTowerSkillInfo(context, ref, infoId, faceType: '${face['type']}');
      }
    }

    final quiet = towerBookInk.withValues(alpha: 0.6);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onDoubleTap: infoId == null ? null : info,
      onLongPress: infoId == null ? null : info,
      child: Container(
        constraints: BoxConstraints(minHeight: own ? 72 : 46),
        decoration: BoxDecoration(
          color: selected ? const Color(0x18C1121A) : null,
          border: Border(
            left: BorderSide(
              color: selected ? inkRed : Colors.transparent,
              width: 3,
            ),
            bottom: const BorderSide(color: towerBookRule, width: 1.5),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Center(
                child: Text('${index + 1}', style: towerBookType(15, quiet)),
              ),
            ),
            SizedBox(
              width: 84,
              height: own ? 72 : 46,
              child: own
                  ? TowerBookSkillEmblem(skillId: skillId!, rarity: rarity)
                  : Center(
                      child: empty
                          ? const EmptyFaceMark(size: 24)
                          : const SizedBox.shrink(),
                    ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: own || (basic?.rank ?? 0) > 0
                          ? towerBookType(
                              18,
                              towerBookInk,
                              weight: FontWeight.w700,
                            )
                          : towerBookType(16, quiet),
                    ),
                    if (own) ...[
                      const SizedBox(height: 4),
                      TowerBookDots(rarity),
                    ] else if ((basic?.rank ?? 0) > 0)
                      Text(
                        '${tr(ref, 'tower_skill_rank')} ${basic!.rank}',
                        style: towerBookType(12, quiet),
                      ),
                  ],
                ),
              ),
            ),
            if (power != null)
              TowerBookNumber('${power.$2}', power.$1)
            else if (!own && !skill && !empty)
              // A numbered face: its number at the right, its kind's short
              // word under it, the word the die above draws on it.
              TowerBookNumber(
                '${face['value'] ?? ''}',
                towerFaceKindAbbr('${face['type']}', lang),
              ),
          ],
        ),
      ),
    );
  }
}

/// The page of [skillId] (a double tap or a long press on its row): its print
/// card large, then what the card does not say: the whole sentence, the
/// faces that carry it, its rank and what the next rank gives, its element
/// (a skill's table cost is its strength in the story, not a price in the
/// Tower: its dots say it). [faces]: the face numbers (from 1) that cast it.
Future<void> showTowerBookSkill(
  BuildContext context,
  WidgetRef ref, {
  required TowerRun run,
  required TowerData data,
  required SimCharacter hero,
  required String skillId,
  required List<int> faces,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: tr(ref, 'close_button'),
    barrierColor: Colors.black.withValues(alpha: 0.6),
    pageBuilder: (dialogContext, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Material(
              type: MaterialType.transparency,
              child: _SkillPage(
                run: run,
                data: data,
                hero: hero,
                skillId: skillId,
                faces: faces,
                onClose: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SkillPage extends ConsumerWidget {
  const _SkillPage({
    required this.run,
    required this.data,
    required this.hero,
    required this.skillId,
    required this.faces,
    required this.onClose,
  });

  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;
  final String skillId;
  final List<int> faces;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final calling = run.professionId;
    final row = towerSkillWordsRow(skillId, data.skills[skillId]);
    final sentence = skillDescriptionOf(row, language: lang, calling: calling);
    final element = row['element']?.toString();
    final tier = hero.skillTiers[skillId] ?? 0;
    final now = towerBookPower(ref, run, data, hero, skillId, tier);
    final next = tier >= maxSkillTier
        ? null
        : towerBookPower(
            ref,
            run,
            data,
            hero,
            skillId,
            math.min(tier + 1, maxSkillTier),
          );
    // What the blow does to the foes beside its target ("To other foes 8"),
    // as the old pop-in said it.
    final record = (data.skills[skillId] as Map?)?.cast<String, dynamic>();
    final extras = record == null ? null : SkillExtras.fromRecord(record);
    final power = record == null
        ? null
        : skillPowerAt(
            record,
            tier,
            baseDamage: hero.baseDamage,
            wardRanks: run.wardRanks,
            rankFloor: run.rankFloor,
          );
    final splash = extras != null && power?.kind == SkillPowerKind.damage
        ? (power!.value * extras.splashShare).round()
        : 0;
    final reward = TowerReward(TowerRewardKind.skill, id: skillId);
    const ink = towerBookInk;
    Widget line(String label, Widget right) => Container(
          constraints: const BoxConstraints(minHeight: 44),
          decoration: const BoxDecoration(
            border:
                Border(bottom: BorderSide(color: towerBookRule, width: 1.5)),
          ),
          child: Row(
            children: [
              Text(label,
                  style: towerBookType(16, ink, weight: FontWeight.w700)),
              const SizedBox(width: 8),
              const Spacer(),
              Flexible(
                flex: 4,
                child: Align(alignment: Alignment.centerRight, child: right),
              ),
            ],
          ),
        );
    String t(String key) => trFor(lang, key, calling: calling);
    return LayoutBuilder(
      builder: (context, c) {
        final k = math.min(1.5, (c.maxWidth - 40) / towerStyledCardWidth);
        return SizedBox(
          height: math.min(c.maxHeight, 720),
          child: TowerBookPage(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TowerBookClose(
                    key: const Key('tower_book_skill_close'),
                    label: t('close_button'),
                    onTap: onClose,
                  ),
                ),
                Expanded(
                  child: ListView(
                    key: Key('tower_book_skill_$skillId'),
                    children: [
                      Center(
                        child: SizedBox(
                          width: towerStyledCardWidth * k,
                          height: towerStyledCardHeight * k,
                          child: FittedBox(
                            child: SizedBox(
                              width: towerStyledCardWidth,
                              height: towerStyledCardHeight,
                              child: towerStyledCardFor(ref, run, data, reward),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        sentence,
                        textAlign: TextAlign.center,
                        style: towerBookType(16, ink),
                      ),
                      const SizedBox(height: 10),
                      Container(height: 1.5, color: towerBookRule),
                      if (faces.isNotEmpty)
                        line(
                          t('tower_book_faces'),
                          Wrap(
                            spacing: 4,
                            children: [
                              for (final n in faces)
                                TowerBookSeal('$n', size: 26),
                            ],
                          ),
                        ),
                      line(
                        t('tower_skill_rank'),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < maxSkillTier; i++)
                              Container(
                                width: 14,
                                height: 14,
                                margin: const EdgeInsets.only(left: 4),
                                decoration: BoxDecoration(
                                  color:
                                      i < tier ? inkGold : Colors.transparent,
                                  border: Border.all(color: ink, width: 2),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (now != null && next != null && next.$2 != now.$2)
                        line(
                          t('tower_book_next_rank'),
                          Text(
                            '${now.$2} \u2192 ${next.$2} ${now.$1}',
                            style: towerBookType(
                              18,
                              ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (splash > 0)
                        line(
                          t(
                            extras!.splashTargets == 1
                                ? 'splash_label_one'
                                : 'splash_label',
                          ),
                          Text(
                            '$splash',
                            style: towerBookType(
                              18,
                              ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (element != null &&
                          element != 'None' &&
                          element.isNotEmpty)
                        line(
                          t('element_label'),
                          Text(
                            elementLabel(element, lang),
                            style: towerBookType(16, ink),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
