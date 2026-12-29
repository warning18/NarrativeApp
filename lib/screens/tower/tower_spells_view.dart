// The hero's book (2.10.556): one row a spell, its picture on the spell's
// spray in its rarity's colour, its name, its dots and its cost.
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
import '../../data/tower/tower_card_rarity.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import 'tower_book_kit.dart';
import 'tower_card_art.dart'
    show towerCardEmblem, towerCardVignette, towerSpellFamily;
import 'tower_print_card.dart' show TowerPrintShape;
import '../../utils/game_icons.dart'
    show
        spellEffectColor,
        spellEffectIcon,
        spellEffectLabelKey,
        spellTargetLabelKey;
import '../../widgets/detail_dialog.dart';

class TowerSpellsView extends ConsumerWidget {
  const TowerSpellsView({
    super.key,
    required this.hero,
    required this.run,
    required this.data,
  });

  final SimCharacter hero;
  final TowerRun run;
  final TowerData data;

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
            style: towerBookType(15, towerBookInk.withValues(alpha: 0.7)),
          ),
        ),
      );
    }
    return ListView(
      key: const Key('tower_spells_list'),
      children: [
        for (final s in spells) _SpellRow(spell: s, run: run, data: data),
      ],
    );
  }
}

class _SpellRow extends ConsumerWidget {
  const _SpellRow({required this.spell, required this.run, required this.data});

  final SpellSpec spell;
  final TowerRun run;
  final TowerData data;

  /// The spell's own picture, as its print card draws it: the damage
  /// spells' scroll, the others' scene in a medallion.
  Widget _picture() {
    final family = towerSpellFamily(
      '${(data.spells[spell.id] as Map?)?['effect'] ?? ''}',
    );
    final emblem = towerCardEmblem('spell', variant: family);
    return emblem != null && emblem.contains('emblem_spell')
        ? Image.asset(
            'assets/visuals/tower_print/item_spell_damage.png',
            width: 82.5,
            height: 57,
            filterQuality: FilterQuality.none,
          )
        : ClipOval(
            child: Image.asset(
              towerCardVignette('spell', variant: family),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),
          );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final rarity = towerCardRarityOf(
      TowerReward(TowerRewardKind.spell, id: spell.id),
      data,
    );
    // A mage's mana is ink (the calling's own word).
    final mana = tr(
      ref,
      run.professionId == 'mage' ? 'face_mana_label_mage' : 'mana_label',
    ).toLowerCase();
    return GestureDetector(
      key: Key('tower_spell_${spell.id}'),
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () => _info(context, ref, lang),
      onLongPress: () => _info(context, ref, lang),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: towerBookRule, width: 1.5)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              height: 72,
              child: TowerBookOnShape(
                shape: TowerPrintShape.waveSpray,
                rarity: rarity,
                child: _picture(),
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
                      spell.nameFor(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: towerBookType(
                        18,
                        towerBookInk,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TowerBookDots(rarity),
                  ],
                ),
              ),
            ),
            KeyedSubtree(
              key: Key('tower_spell_mana_${spell.id}'),
              child: TowerBookNumber('${spell.manaCost}', mana),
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
