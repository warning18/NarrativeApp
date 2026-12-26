// The marks screen's Perks and Looks (v2.10.1, UX-2): the three tabs, the
// eight perks (owned, worn in a slot, bought for marks once the tree is
// full) and the five banner trims. Prices, slots and words are Core's and
// Narrative's (towerPerks, towerTrims, TowerProgress); this file draws them.
// Marks are a pale square; a perk's picture is its letter until Art draws it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_coins.dart';
import '../../data/tower/tower_tables.dart' show towerRulesLive;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart' show PixelIcon;
import '../../theme/stitched_ink.dart';
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart' show towerClanRankSwitchOn;
import 'tower_heat_view.dart' show towerSeamRadius;
import 'tower_providers.dart';
import '../../widgets/ink_popup.dart';

/// Unlocks | Perks | Looks.
class TowerMarksTabs extends ConsumerWidget {
  const TowerMarksTabs(
      {super.key,
      required this.tab,
      required this.onTab,
      this.lit = 0,
      this.litPerks = 0,
      this.litLooks = 0});

  final int tab;
  final ValueChanged<int> onTab;

  /// How many things each tab can buy now: its gold number shows only above 0.
  final int lit, litPerks, litLooks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = [
      'tower_marks_tab_unlocks',
      'tower_marks_tab_perks',
      'tower_marks_tab_looks',
      // Clan rank (a trial, off by default): the clans' ranks.
      if (towerClanRankSwitchOn(ref)) 'tower_clans_tab',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              key: Key('tower_marks_tab_$i'),
              onTap: () => onTab(i),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(towerSeamRadius),
                    color: i == tab ? inkPaper : inkBlack,
                    border: Border.all(color: inkPaper, width: 1.2)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(
                    child: Text(tr(ref, keys[i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontFamily: InkFonts.display,
                            color: i == tab ? inkOnPaper : inkPaper)),
                  ),
                  if ((i == 0
                          ? lit
                          : i == 1
                              ? litPerks
                              : i == 2
                                  ? litLooks
                                  : 0) >
                      0)
                    Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: Text(
                            '${i == 0 ? lit : i == 1 ? litPerks : litLooks}',
                            key: Key('tower_marks_tab_lit_$i'),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    fontFamily: InkFonts.display,
                                    color: i == tab ? inkRedDeep : inkGold,
                                    fontWeight: FontWeight.w800))),
                ]),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

/// A pale square and the number: marks.
class _MarksCost extends StatelessWidget {
  const _MarksCost(this.n);

  final int n;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        PixelIcon(ItemIcons.pathFor('marks'), size: IconSize.s16),
        const SizedBox(width: 4),
        Text('$n',
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper)),
      ]);
}

/// One row: [lead], a name, a line, and what stands on the right.
class _ShopRow extends StatelessWidget {
  const _ShopRow(
      {super.key,
      required this.lead,
      required this.name,
      required this.line,
      required this.trailing,
      this.on = false,
      this.dim = false,
      this.onTap});

  final Widget lead;
  final String name;
  final String line;
  final Widget trailing;
  final bool on;
  final bool dim;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: dim ? 0.55 : 1,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(towerSeamRadius),
                color: inkBlack,
                border: Border.all(
                    color: on ? inkPaper : inkGrey, width: on ? 2.5 : 1)),
            child: Row(children: [
              lead,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontFamily: InkFonts.display, color: inkPaper)),
                      if (line.isNotEmpty)
                        Text(line,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: inkPaper)),
                    ]),
              ),
              const SizedBox(width: 8),
              trailing,
            ]),
          ),
        ),
      ),
    );
  }
}

Widget _status(BuildContext context, String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(towerSeamRadius),
          border: Border.all(color: inkPaper, width: 1.2)),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper)),
    );

/// The eight perks: a worn one says its slot, an owned one can be put on or
/// off with a tap, one not owned is bought with its marks.
class TowerPerksTab extends ConsumerWidget {
  const TowerPerksTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(towerProvider).value!.progress;
    final notifier = ref.read(towerProvider.notifier);
    final theme = Theme.of(context);
    Widget perkRow(TowerPerk perk) {
      final owned = progress.perks.contains(perk.id);
      final slot = progress.worn.indexOf(perk.id);
      final name = tr(ref, perk.nameKey);
      return _ShopRow(
        key: Key('tower_perk_${perk.id}'),
        lead: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(towerSeamRadius),
              border: Border.all(color: inkPaper, width: 1)),
          child: Text(name.substring(0, 1),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontFamily: InkFonts.display, color: inkPaper)),
        ),
        name: name,
        line: tr(ref, perk.lineKeyFor(towerRulesLive)),
        on: slot >= 0,
        dim: !owned && !progress.canBuyPerk(perk.id),
        onTap: owned
            ? () => notifier.toggleWorn(perk.id)
            : progress.canBuyPerk(perk.id)
                ? () => notifier.buyPerk(perk.id)
                : !progress.treeFull
                    // A shut tap says why, once, where the finger is.
                    ? () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                          content: Text(tr(ref, 'tower_perks_locked'))))
                    : null,
        trailing: slot >= 0
            ? _status(
                context,
                // One slot: just "Worn"; more: "Worn 1", "Worn 2".
                towerPerkSlots == 1
                    ? tr(ref, 'tower_perk_worn')
                    : tr(ref, 'tower_perk_worn_n')
                        .replaceAll('{n}', '${slot + 1}'))
            : owned
                ? _status(context, tr(ref, 'tower_perk_owned'))
                : _MarksCost(perk.cost),
      );
    }

    Widget rowsOf() => Column(children: [
          for (final perk in towerPerks) perkRow(perk),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // The slots the perks are worn in, here and no longer above the tabs.
      if (progress.perks.isNotEmpty)
        const Padding(
            padding: EdgeInsets.only(bottom: 10), child: TowerDoorPerks()),
      // Perks can be bought only once every Unlock is bought: say so once,
      // and keep the list folded while it is shut.
      if (!progress.treeFull)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(tr(ref, 'tower_perks_locked'),
              key: const Key('tower_perks_locked'),
              style: theme.textTheme.bodyMedium?.copyWith(color: inkGold)),
        ),
      if (!progress.treeFull)
        Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: const Key('tower_perks_fold'),
            tilePadding: EdgeInsets.zero,
            iconColor: inkPaper,
            collapsedIconColor: inkPaper,
            title: Text(
                '${tr(ref, 'tower_marks_tab_perks')} \u00b7 ${towerPerks.length}',
                style: theme.textTheme.titleSmall?.copyWith(color: inkPaper)),
            children: [rowsOf()],
          ),
        )
      else
        rowsOf(),
    ]);
  }
}

/// The banner trims: five sold for marks, the Ash trim earned at Ash. An
/// owned one is shown with a tap (a second tap shows none).
class TowerLooksTab extends ConsumerWidget {
  const TowerLooksTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(towerProvider).value!.progress;
    final notifier = ref.read(towerProvider.notifier);
    final theme = Theme.of(context);
    // Three to a line: the swatch, the name, then the price or its state.
    return LayoutBuilder(builder: (context, box) {
      final w = (box.maxWidth - 16) / 3;
      Widget tile(TowerTrim trim) {
        final owned = progress.trimsOwned.contains(trim.id);
        final shown = progress.trim == trim.id;
        final ash = trim.id == towerAshTrim.id;
        final can = !ash && progress.canBuyTrim(trim.id);
        return SizedBox(
          width: w,
          child: InkWell(
            key: Key('tower_trim_${trim.id}'),
            onTap: owned
                ? () => notifier.showTrim(shown ? null : trim.id)
                : can
                    ? () => notifier.buyTrim(trim.id)
                    : ash
                        // The Ash trim says how it is earned, on a tap.
                        ? () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                              SnackBar(content: Text(tr(ref, trim.nameKey))))
                        : null,
            child: Opacity(
              opacity: !owned && !can && !ash ? 0.55 : 1,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(towerSeamRadius),
                    color: inkBlack,
                    border: Border.all(
                        color: shown ? inkPaper : inkGrey,
                        width: shown ? 2.5 : 1)),
                child: Column(children: [
                  SizedBox(
                      height: 18,
                      width: double.infinity,
                      child: ColoredBox(color: ash ? inkPaper : inkSlate)),
                  const SizedBox(height: 6),
                  Text(tr(ref, trim.nameKey).split(':').first.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: InkFonts.display, color: inkPaper)),
                  const SizedBox(height: 4),
                  shown
                      ? _status(context, tr(ref, 'tower_perk_worn'))
                      : owned
                          ? _status(context, tr(ref, 'tower_perk_owned'))
                          : ash
                              ? const Icon(Icons.lock_outline,
                                  size: IconSize.s16, color: inkGrey)
                              : _MarksCost(trim.cost),
                ]),
              ),
            ),
          ),
        );
      }

      return Wrap(spacing: 8, runSpacing: 8, children: [
        for (final trim in [...towerTrims, towerAshTrim]) tile(trim),
      ]);
    });
  }
}

/// The door's perk slots (hidden while no perk is owned): one box a slot,
/// the perk worn there or "Slot n: choose"; a tap picks among the owned ones.
class TowerDoorPerks extends ConsumerWidget {
  const TowerDoorPerks({super.key});

  Future<void> _pick(
      BuildContext context, WidgetRef ref, int slot, List<String> worn) async {
    final progress = ref.read(towerProvider).value!.progress;
    final chosen = await showDialog<String?>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: inkPopupFill,
        shape: InkPopupBorder(pixel: inkPopupPixel(ctx)),
        // What one picks, then the perks, then Cancel; clear of the frame's
        // rivets at the top and foot.
        title: Text(
            tr(ref, 'tower_door_pick_title').replaceAll('{n}', '${slot + 1}'),
            key: const Key('tower_door_pick_title'),
            style: Theme.of(ctx)
                .textTheme
                .titleMedium
                ?.copyWith(fontFamily: InkFonts.display, color: inkPaper)),
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
        children: [
          for (final id in progress.perks)
            SimpleDialogOption(
              key: Key('tower_door_pick_$id'),
              onPressed: () => Navigator.of(ctx).pop(id),
              child: Text(tr(ref, 'tower_perk_$id'),
                  style: Theme.of(ctx)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: inkPaper)),
            ),
          SimpleDialogOption(
            key: const Key('tower_door_pick_none'),
            // "Back to the menu" leaves the slot as it was (it took the
            // worn perk off, the December review).
            onPressed: () => Navigator.of(ctx).pop(),
            // Gold, as every Cancel of the Tower's pop-ups (a TextButton's).
            child: Text(tr(ref, 'cancel'),
                style: Theme.of(ctx)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: Theme.of(ctx).colorScheme.primary)),
          ),
        ],
      ),
    );
    if (chosen == null) return;
    final next = [...worn];
    while (next.length < towerPerkSlots) {
      next.add('');
    }
    next[slot] = chosen;
    await ref.read(towerProvider.notifier).wearPerks([
      for (final id in next)
        if (id.isNotEmpty) id
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(towerProvider).value!.progress;
    if (progress.perks.isEmpty) return const SizedBox.shrink();
    final worn = progress.wornPerks;
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr(ref, 'tower_door_perks'),
          style: theme.textTheme.titleSmall
              ?.copyWith(fontFamily: InkFonts.display, color: inkPaper)),
      const SizedBox(height: 6),
      Row(children: [
        for (var i = 0; i < towerPerkSlots; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              key: Key('tower_door_slot_$i'),
              onTap: () => _pick(context, ref, i, worn),
              child: Container(
                height: 44,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(towerSeamRadius),
                    color: inkBlack,
                    border: Border.all(
                        color: i < worn.length ? inkPaper : inkGrey,
                        width: i < worn.length ? 2.5 : 1)),
                child: Text(
                    i < worn.length
                        ? tr(ref, 'tower_perk_${worn[i]}')
                        : tr(ref, 'tower_door_slot')
                            .replaceAll('{n}', '${i + 1}'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: i < worn.length ? inkPaper : inkGrey)),
              ),
            ),
          ),
        ],
      ]),
    ]);
  }
}
