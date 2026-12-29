// The gear card's one step (v2.10.46): after a loot card's gear is chosen, the
// piece worn in its slot beside the new one with what changes, and one
// question: replace it (or equip it, with nothing worn) or keep what you wear.
// Change, while the card is still on the table, goes back to the cards.
import 'package:flutter/material.dart';

import '../../widgets/fit_words_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_gear_choice.dart' show towerGearCompareOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/item_stats.dart';
import 'tower_gear_effects.dart';
import 'tower_sheet_over_snow.dart';
import 'ink/ink_palette.dart';
import '../../widgets/ink_popup.dart' show inkPopupInside, inkPopupPanel;

class TowerGearReplace extends ConsumerWidget {
  const TowerGearReplace({
    super.key,
    required this.run,
    required this.data,
    required this.itemId,
    required this.onReplace,
    required this.onKeep,
    this.onChange,
  });

  final TowerRun run;
  final TowerData data;

  /// The new piece.
  final String itemId;

  /// Replace (or Equip, with nothing worn), and Keep mine (or Leave them).
  final VoidCallback onReplace;
  final VoidCallback onKeep;

  /// Back to the cards; null once the card has been taken (the piece waits
  /// on the run, TowerRun.pendingGear).
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLanguageProvider);
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    Map<String, dynamic>? row(String? id) =>
        id == null ? null : (items[id] as Map?)?.cast<String, dynamic>();
    final compare = towerGearCompareOf(run, data, itemId);
    final worn = row(compare.wornId);
    final fresh = row(itemId);
    final newName = '${fresh?['itemName'] ?? itemId}';
    final wornName = '${worn?['itemName'] ?? ''}';
    String sub(String key) => tr(
          ref,
          key,
        ).replaceAll('{new}', newName).replaceAll('{worn}', wornName);
    final empty = compare.wornId == null;

    Widget tile(
      String caption,
      String? id,
      Map<String, dynamic>? item, {
      Map<String, dynamic>? against,
      bool wornNow = false,
    }) {
      // What the piece does beyond its numbers (a unique, its set).
      // The worn piece's own is named by the red "Lost" line above.
      final effects = id == null || wornNow
          ? const <String>[]
          : towerGearEffectLines(ref, run, data, id, worn: wornNow);
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: inkBlack,
          border: Border.all(color: inkPaper, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FitWordsText(
              caption.toUpperCase(),
              intrinsicSafe: true,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: inkProse(
                9.5,
                inkGrey,
                height: 1.25,
                weight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: id == null ? inkSlate : inkGrey),
                borderRadius: BorderRadius.circular(6),
              ),
              child: id == null
                  ? Text('—', style: inkDisplay(20, inkGrey))
                  : ItemPixelIcon(
                      id,
                      item?['itemType']?.toString(),
                      size: IconSize.s32,
                    ),
            ),
            const SizedBox(height: 6),
            FitWordsText(
              id == null
                  ? tr(ref, 'tower_gear_empty_slot')
                  : newOrWorn(item, id),
              intrinsicSafe: true,
              maxLines: 4,
              textAlign: TextAlign.center,
              style: inkDisplay(13, inkPaper),
            ),
            if (item != null) ...[
              const SizedBox(height: 4),
              ItemStatChips(
                item: item,
                equipped: against,
                language: lang,
                compact: true,
                deltaVsEmpty: against != null || empty,
              ),
            ],
            for (final line in effects)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  line,
                  key: Key('tower_gear_effect_$id'),
                  textAlign: TextAlign.center,
                  style: inkProse(10.5, inkGold, height: 1.25),
                ),
              ),
          ],
        ),
      );
    }

    // A dark sheet over the floor, in the overlay above the snow, with the
    // approved full-width buttons: red Replace, gold Keep mine, grey Change.
    return TowerSheetOverSnow(
      under: const SizedBox.expand(),
      sheet: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
        child: Align(
          alignment: Alignment.topCenter,
          // The words and the two pieces scroll; the buttons stay pinned under
          // them, on screen at 360 x 640 in French too.
          child: Container(
            key: const Key('tower_gear_replace'),
            // The ring's own width, as the old 14 + 2 border: the two
            // pieces keep their room at 320 and 360 x 640 in French.
            padding: inkPopupInside(context, gap: 0),
            decoration: inkPopupPanel(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sub(
                            empty
                                ? 'tower_gear_equip_title'
                                : 'tower_gear_replace_title',
                          ),
                          style: inkDisplay(18, inkPaper),
                        ),
                        const SizedBox(height: 6),
                        // An empty slot loses nothing: the "Equip" title and the
                        // empty tile say so, so the warning is only for a swap.
                        if (!empty)
                          Text(
                            tr(ref, 'tower_gear_lost_line'),
                            style: inkProse(12.5, inkGrey, height: 1.25),
                          ),
                        // A worn unique or set bonus the swap gives up, named.
                        for (final line in towerGearLostLines(
                          ref,
                          run,
                          data,
                          itemId,
                        ))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              line,
                              key: const Key('tower_gear_lost_effect'),
                              style: inkProse(
                                12.5,
                                inkRed,
                                height: 1.25,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        SizedBox(height: empty ? 8 : 14),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: tile(
                                  tr(ref, 'tower_gear_worn'),
                                  compare.wornId,
                                  worn,
                                  wornNow: true,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.arrow_forward,
                                  color: inkPaper,
                                  size: IconSize.s16,
                                ),
                              ),
                              Expanded(
                                child: tile(
                                  tr(ref, 'tower_gear_new'),
                                  itemId,
                                  fresh,
                                  against: worn,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Keep mine and Replace side by side (Replace red), Change a
                // small link under them: the two pieces' numbers stay in
                // sight at 360 x 640 (the manager's note on 2.10.455).
                Row(
                  children: [
                    // Keep mine the wider: its words hold on one line.
                    Expanded(
                      flex: 4,
                      child: OutlinedButton(
                        key: const Key('tower_gear_replace_keep'),
                        // A real second choice: the white outline, in
                        // the same letters as Replace (consistency PR 5).
                        style: OutlinedButton.styleFrom(
                          foregroundColor: inkPaper,
                          side: const BorderSide(color: inkPaper),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: onKeep,
                        child: FitWordsText(
                          tr(
                            ref,
                            empty ? 'tower_gear_leave' : 'tower_gear_keep',
                          ),
                          maxLines: 1,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: FilledButton(
                        key: const Key('tower_gear_replace_yes'),
                        style: FilledButton.styleFrom(
                          backgroundColor: inkRed,
                          foregroundColor: inkPaper,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: onReplace,
                        child: FitWordsText(
                          tr(
                            ref,
                            empty ? 'tower_gear_equip' : 'tower_gear_replace',
                          ),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                if (onChange != null)
                  TextButton(
                    key: const Key('tower_gear_replace_change'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 36),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                    ),
                    onPressed: onChange,
                    child: Text(
                      tr(ref, 'tower_change'),
                      style: inkProse(
                        12.5,
                        inkGrey,
                        height: 1.2,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String newOrWorn(Map<String, dynamic>? item, String id) =>
      '${item?['itemName'] ?? id}';
}
