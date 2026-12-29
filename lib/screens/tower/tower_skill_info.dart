// A double tap on a skill anywhere in the Tower opens its info pop-in (v2.10.333,
// the user's feedback of 12 December 2026: "If I double tap on a skill I should
// have its pop-in info details"). It is the detail dialog the skill and spell
// lists already use (showDetailDialog), filled from the Tower's own tables and
// the hero's rank; nothing here computes a number the engine does not.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/combat_engine.dart' show SkillPowerKind, skillPowerAt;
import '../../combat/dice_faces.dart' show skillDescriptionOf, skillDisplayName;
import '../../combat/skill_extras.dart' show SkillExtras;
import '../../data/description_text.dart' show withResolvedPlaceholders;
import '../../data/tower/tower_hero.dart' show towerHeroOf;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../utils/game_icons.dart' show elementIcon;
import '../../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import '../../widgets/detail_dialog.dart';
import 'tower_basic_marks.dart';
import 'tower_providers.dart' show towerDataProvider, towerProvider;

/// [skillId]'s row of the Tower's skills table ([raw]) as the player reads
/// it: the numbers its texts name filled in ("gain {mana} ink" → "gain 2
/// ink"), English, French and the mage's wording alike. For words only: the
/// engine keeps reading the table as it is.
Map<String, dynamic> towerSkillWordsRow(String skillId, Object? raw) {
  if (raw is! Map) return const <String, dynamic>{};
  final row = raw.cast<String, dynamic>();
  final filled = withResolvedPlaceholders('skills', {skillId: row})[skillId];
  return filled is Map<String, dynamic> ? filled : row;
}

/// The rank the hero has of [skillId] in the climb in hand (0 when none).
int towerSkillRank(WidgetRef ref, String skillId) {
  final run = ref.read(towerProvider).value?.run;
  final data = ref.read(towerDataProvider).value;
  if (run == null || data == null) return 0;
  return towerHeroOf(run, data).skillTiers[skillId] ?? 0;
}

/// Opens the info pop-in of [skillId] (its description, element, cost and the
/// hero's rank). [faceType] is set for a basic skill ('Attack', 'Defend'...),
/// which adds the bonus its rank gives to every face of that kind.
Future<void> showTowerSkillInfo(
  BuildContext context,
  WidgetRef ref,
  String skillId, {
  String? faceType,
}) {
  final lang = ref.read(appLanguageProvider);
  // The Tower hero's calling words its labels (app_strings.dart).
  final calling = ref.read(towerProvider).value?.run?.professionId;
  String t(String key) => trFor(lang, key, calling: calling);
  final data = ref.read(towerDataProvider).value;
  final skill = towerSkillWordsRow(skillId, data?.skills[skillId]);
  final element = skill['element']?.toString();
  final cost = (skill['cost'] as num?)?.toInt() ?? 0;
  final description = skillDescriptionOf(
    skill,
    language: lang,
    calling: calling,
  );
  final rank = towerSkillRank(ref, skillId);
  // What the blow does to the foes beside its target, as the offer card says
  // it ("others N": Whirlwind, Rain of Arrows).
  final run = ref.read(towerProvider).value?.run;
  final extras = SkillExtras.fromRecord(skill);
  final power = run == null || data == null
      ? null
      : skillPowerAt(
          skill,
          rank,
          baseDamage: towerHeroOf(run, data).baseDamage,
          wardRanks: run.wardRanks,
          rankFloor: run.rankFloor,
        );
  final splash = power?.kind == SkillPowerKind.damage
      ? (power!.value * extras.splashShare).round()
      : 0;
  return showDetailDialog(
    context,
    title: skillDisplayName(skillId, language: lang),
    description: description,
    leading: SkillPixelIcon(skillId, size: 32),
    icon: elementIcon(element),
    closeLabel: t('close_button'),
    rows: [
      MapEntry(t('tower_skill_rank'), '$rank'),
      if (faceType != null && rank > 0)
        MapEntry(
          t('tower_skill_bonus'),
          '+$rank ${t(towerBasicUnitKey(faceType))}',
        ),
      if (splash > 0)
        MapEntry(
          t(extras.splashTargets == 1 ? 'splash_label_one' : 'splash_label'),
          '$splash',
        ),
      if (element != null && element != 'None')
        MapEntry(t('element_label'), element),
      if (cost > 0) MapEntry(t('cost_label'), '$cost'),
    ],
  );
}
