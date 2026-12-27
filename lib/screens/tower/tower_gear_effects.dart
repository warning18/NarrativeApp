// What a piece of gear does beyond its numbers, in the Tower (the December
// review: the fights used unique effects and set bonuses, and no gear card,
// replace sheet or detail line said so). A unique piece's effect, and its
// set: how many pieces would be worn with it, and the bonus they give (the
// one reached, or the next one).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/gear_effects.dart';
import '../../data/tower/tower_gear_choice.dart' show towerGearCompareOf;
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../widgets/item_stats.dart' show itemTraits;

/// [itemId]'s unique effect and set, as lines ("Unique: heals 20% of the
/// damage it deals", "Harbourwatch 2/3: +2 armour"). [worn] reads the piece
/// as the hero wears it now; otherwise as if it replaced the piece of its
/// slot. Empty for a plain piece.
List<String> towerGearEffectLines(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  String itemId, {
  bool worn = false,
}) {
  final lang = ref.watch(appLanguageProvider);
  final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
  final item = (items[itemId] as Map?)?.cast<String, dynamic>();
  if (item == null) return const [];
  final lines = [
    for (final trait in itemTraits(item, lang))
      if (trait.icon == Icons.auto_awesome) trait.note(lang),
  ];
  final sets = parseItemSets(
    ref.watch(localizedDbProvider(itemSetsSchema)).value ?? const {},
  );
  final set = setForItem(itemId, item, sets);
  if (set != null && set.tiers.isNotEmpty) {
    final equipped = towerHeroOf(run, data).equippedItemIds;
    final wearing = worn
        ? equipped
        : [
            for (final id in equipped)
              if (id != towerGearCompareOf(run, data, itemId).wornId) id,
            itemId,
          ];
    final n = set.piecesWornIn(wearing);
    final reached = set.tiers.where((t) => t.pieces <= n).lastOrNull;
    final next = set.tiers.where((t) => t.pieces > n).firstOrNull;
    final name = set.nameFor(lang);
    final max = set.itemIds.length;
    if (reached != null) {
      lines.add(
        tr(ref, 'tower_gear_set_on')
            .replaceAll('{set}', name)
            .replaceAll('{n}', '$n')
            .replaceAll('{max}', '$max')
            .replaceAll('{bonus}', reached.descriptionFor(lang)),
      );
    } else if (next != null) {
      lines.add(
        tr(ref, 'tower_gear_set_next')
            .replaceAll('{set}', name)
            .replaceAll('{n}', '$n')
            .replaceAll('{max}', '$max')
            .replaceAll('{k}', '${next.pieces}')
            .replaceAll('{bonus}', next.descriptionFor(lang)),
      );
    }
  }
  return lines;
}

/// What replacing the piece worn in [itemId]'s slot gives up: the worn
/// piece's unique effect, and a set bonus the hero has now and would lose.
List<String> towerGearLostLines(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  String itemId,
) {
  final lang = ref.watch(appLanguageProvider);
  final wornId = towerGearCompareOf(run, data, itemId).wornId;
  if (wornId == null) return const [];
  final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
  final worn = (items[wornId] as Map?)?.cast<String, dynamic>();
  final lost = <String>[
    for (final trait in itemTraits(worn, lang))
      if (trait.icon == Icons.auto_awesome)
        tr(ref, 'tower_gear_lost_effect').replaceAll('{effect}', trait.value),
  ];
  final sets = parseItemSets(
    ref.watch(localizedDbProvider(itemSetsSchema)).value ?? const {},
  );
  final equipped = towerHeroOf(run, data).equippedItemIds;
  final after = [
    for (final id in equipped)
      if (id != wornId) id,
    itemId,
  ];
  for (final active in activeSetsFor(equipped, sets)) {
    final now = active.set.tiers
        .where((t) => t.pieces <= active.piecesWorn)
        .lastOrNull;
    final then = active.set.piecesWornIn(after);
    if (now != null && then < now.pieces) {
      lost.add(
        tr(ref, 'tower_gear_lost_effect').replaceAll(
          '{effect}',
          '${active.set.nameFor(lang)}: ${now.descriptionFor(lang)}',
        ),
      );
    }
  }
  return lost;
}
