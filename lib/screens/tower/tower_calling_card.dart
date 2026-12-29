// The Tower's and the Green Descent's calling card (2.10.548, the user's
// choice A3 of 28 December, after QA's newcomer review): the calling's own
// emblem large, its name and how hard it is for a new player, one plain
// sentence saying how it plays, and "Paths and clans" behind a tap. The
// story's page keeps its own card (race_profession_cards.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/pixel_glyph.dart';
import '../../widgets/race_profession_cards.dart' show ChoiceBook;
import '../race_profession_screen.dart' show PresetMark;
import 'ink/ink_palette.dart';
import 'tower_calling_tiles.dart' show TowerHeroClans;
import '../../widgets/ink_sheet.dart';

/// How hard each calling is for a new player, 1 to 3 (Core's cut of 28
/// December 2026 from how deep new players get with no unlock at Heat 0,
/// claude/core-sim-default, test/sim_job_app_fight_test.dart: the Kindler
/// and the Drawer pass floor 10 nearly always, the Carver most often, the
/// Inker and the Tracker least). A word on the card, never a rule.
const Map<String, int> towerCallingLevel = {
  'cleric': 1,
  'mage': 1,
  'warrior': 2,
  'rogue': 3,
  'ranger': 3,
};

/// The card's sentence, in plain large type.
const double towerCallingLineSize = 17;

/// The sentence of [calling]'s card: the Descent's own where its core
/// sleeps (the Inker's Edge, the Tracker's Aim).
String towerCallingLineKey(String calling, {required bool descent}) =>
    descent && (calling == 'rogue' || calling == 'ranger')
        ? 'descent_calling_line_$calling'
        : 'tower_calling_line_$calling';

class TowerCallingCard extends ConsumerWidget {
  const TowerCallingCard({
    super.key,
    required this.book,
    required this.id,
    required this.descent,
    required this.onTap,
    this.people,
    this.selected = false,
    this.lockedNote,
  });

  final ChoiceBook book;
  final String id;
  final bool descent;
  final VoidCallback onTap;

  /// The people picked, for the clans behind "Paths and clans".
  final String? people;
  final bool selected;

  /// Why the calling is shut ("Bought with marks"); null: open.
  final String? lockedNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = book.recordOf(ChoiceBook.folderProfessions, id);
    final locked = lockedNote != null;
    final level = towerCallingLevel[id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: locked ? 0.6 : 1,
        child: Material(
          key: Key('choice_card_$id'),
          color: const Color(0xFF151A22),
          shape: Border.all(
            color: selected ? inkGold : inkSlate,
            width: selected ? 2 : 1,
          ),
          child: InkWell(
            onTap: locked ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 14, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PresetMark(
                        folder: ChoiceBook.folderProfessions,
                        preset: record,
                        size: 72,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    book.nameOfChoice(
                                      ChoiceBook.folderProfessions,
                                      id,
                                    ),
                                    key: Key('choice_name_$id'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: InkFonts.display,
                                      fontSize: 21,
                                      color: inkPaper,
                                    ),
                                  ),
                                ),
                                if (level != null) TowerCallingLevel(level),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // Two lines' room for every sentence, so the page
                            // does not jump from a calling to the next.
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: MediaQuery.textScalerOf(context)
                                    .scale(towerCallingLineSize * 1.25 * 2),
                              ),
                              child: Text(
                                tr(
                                  ref,
                                  towerCallingLineKey(id, descent: descent),
                                ),
                                key: Key('tower_calling_line_$id'),
                                style: const TextStyle(
                                  fontFamily: InkFonts.prose,
                                  fontSize: towerCallingLineSize,
                                  height: 1.25,
                                  color: inkPaper,
                                ),
                              ),
                            ),
                            if (locked)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    const PixelGlyph(
                                      PixelGlyphs.lock,
                                      size: IconSize.s16,
                                      color: inkGold,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        lockedNote!,
                                        key: Key('choice_lock_$id'),
                                        style: const TextStyle(
                                          fontFamily: InkFonts.prose,
                                          fontSize: 13,
                                          color: inkGold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: Key('tower_calling_paths_$id'),
                      style: TextButton.styleFrom(
                        foregroundColor: inkGrey,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => _paths(context, ref),
                      icon: const Icon(Icons.info_outline, size: IconSize.s16),
                      label: Text(
                        tr(ref, 'tower_calling_paths'),
                        style: const TextStyle(
                          fontFamily: InkFonts.system,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The calling's paths and the clans that will court it, in a sheet.
  void _paths(BuildContext context, WidgetRef ref) {
    final branches = book
        .branchesOf(ChoiceBook.folderProfessions, id)
        .map((b) => b.name)
        .join(' · ');
    showInkSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          key: const Key('tower_calling_paths_sheet'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(ref, 'tower_calling_paths'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.account_tree_outlined,
                    size: IconSize.s16,
                    color: inkGold,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      branches,
                      key: Key('choice_branches_$id'),
                      style: const TextStyle(
                        fontFamily: InkFonts.prose,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (people case final p?) TowerHeroClans(people: p, calling: id),
            ],
          ),
        ),
      ),
    );
  }
}

/// One to three squares and the word (Easy, Medium, Hard): how hard a
/// calling is for a new player, read without colour.
class TowerCallingLevel extends ConsumerWidget {
  const TowerCallingLevel(this.level, {super.key});

  final int level;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
        key: Key('tower_calling_level_$level'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                color: i <= level ? inkPaper : null,
                border: Border.all(color: inkPaper, width: 1.5),
              ),
            ),
          const SizedBox(width: 4),
          Text(
            tr(ref, 'tower_calling_level_$level'),
            style: const TextStyle(
              fontFamily: InkFonts.system,
              fontSize: 13,
              color: inkPaper,
            ),
          ),
        ],
      );
}
