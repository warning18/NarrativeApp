// The Tower's Spells tab (v2.10.333, the user's feedback of 12 December 2026:
// "Only the skills on die can be played. Add another tab ... for the spells"):
// the spells the hero knows, one row each (icon, name, mana cost, the first
// sentence of what it does), a double tap for the info pop-in the spell lists
// use. Read only: it shows what the hero already carries (SimCharacter's
// knownSpells); no rule here.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/spells.dart' show SpellSpec;
import '../../data/sim_combat.dart' show SimCharacter;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show inkProse;
import '../../utils/game_icons.dart'
    show
        spellEffectColor,
        spellEffectIcon,
        spellEffectLabelKey,
        spellTargetLabelKey;
import '../../widgets/detail_dialog.dart';
import 'ink/ink_palette.dart';

/// The first sentence of [text].
String _firstSentence(String text) {
  final cut = text.indexOf(RegExp(r'[.!?](\s|$)'));
  return (cut < 0 ? text : text.substring(0, cut + 1)).trim();
}

class TowerSpellsView extends ConsumerWidget {
  const TowerSpellsView({super.key, required this.hero});

  final SimCharacter hero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spells = hero.knownSpells;
    if (spells.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            tr(ref, 'tower_spells_empty'),
            key: const Key('tower_spells_empty'),
            textAlign: TextAlign.center,
            style: inkProse(13, inkGrey, weight: FontWeight.w400),
          ),
        ),
      );
    }
    return ListView(
      key: const Key('tower_spells_list'),
      padding: const EdgeInsets.only(top: 8, right: 8),
      children: [for (final s in spells) _SpellRow(spell: s)],
    );
  }
}

class _SpellRow extends ConsumerWidget {
  const _SpellRow({required this.spell});

  final SpellSpec spell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final effect = _firstSentence(spell.descriptionFor(lang));
    return GestureDetector(
      key: Key('tower_spell_${spell.id}'),
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () => _info(context, ref, lang),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        margin: const EdgeInsets.only(bottom: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: inkDeep.withValues(alpha: 0.82),
          border: Border(
            bottom: BorderSide(color: inkSlate.withValues(alpha: 0.7)),
          ),
        ),
        child: Row(
          children: [
            Icon(
              spellEffectIcon(spell.effect),
              size: IconSize.s24,
              color: spellEffectColor(spell.effect),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    spell.nameFor(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: inkProse(13, inkGold, weight: FontWeight.w400),
                  ),
                  if (effect.isNotEmpty)
                    Text(
                      effect,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: inkProse(11, inkGrey, weight: FontWeight.w400),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${spell.manaCost} ${tr(ref, 'mana_label')}',
              key: Key('tower_spell_mana_${spell.id}'),
              style: inkProse(12, inkPaper, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  void _info(BuildContext context, WidgetRef ref, AppLanguage lang) {
    String t(String key) => trFor(lang, key);
    showDetailDialog(
      context,
      title: spell.nameFor(lang),
      description: spell.descriptionFor(lang),
      leading: Icon(
        spellEffectIcon(spell.effect),
        color: spellEffectColor(spell.effect),
        size: IconSize.s32,
      ),
      closeLabel: t('close_button'),
      rows: [
        MapEntry(t('cost_label'), '${spell.manaCost} ${t('mana_label')}'),
        MapEntry(t('effect_label'), t(spellEffectLabelKey(spell.effect))),
        MapEntry(t('target_label'), t(spellTargetLabelKey(spell.target))),
        if (spell.element != 'None')
          MapEntry(t('element_label'), spell.element),
      ],
    );
  }
}
