// The marks screen's Perks and Looks (v2.10.1, UX-2): the three tabs, the
// eight perks (owned, worn in a slot, bought for marks once the tree is
// full) and the five banner trims. Prices, slots and words are Core's and
// Narrative's (towerPerks, towerTrims, TowerProgress); this file draws them.
// Marks are a pale square; a perk's picture is its letter until Art draws it.
import '../../widgets/weather_holes.dart' show NoWeather;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_clans_open.dart'
    show towerCallingsOpenOn, towerClansOpenOn, towerUnlockOffered;
import '../../data/tower/tower_coins.dart';
import '../../data/tower/tower_progress.dart' show TowerProgress;
import '../../data/tower/tower_tables.dart' show towerRulesLive, towerUnlocks;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/pixel_icon.dart' show PixelIcon;
import '../../theme/stitched_ink.dart';
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart' show towerClanRankSwitchOn;
import 'tower_heat_view.dart' show towerSeamRadius;
import 'tower_providers.dart';
import '../../widgets/ink_popup.dart';

/// What each tab can buy now, for the numbers that light (the Marks screen's
/// tabs and the end page's Marks button): ONE count for both. An unlock counts
/// only when it is offered (a clan or a calling not yet open is not shown on
/// the screen, so it does not light a number), and the Looks only while their
/// tab shows.
({int unlocks, int perks, int looks}) towerMarksCounts(TowerProgress p) => (
      unlocks: [
        for (final u in towerUnlocks)
          if (p.canBuy(u.id) &&
              towerUnlockOffered(
                u,
                on: towerClansOpenOn,
                callings: towerCallingsOpenOn,
              ))
            u,
      ].length,
      perks: [
        for (final pk in towerPerks)
          if (p.canBuyPerk(pk.id)) pk,
      ].length,
      looks: !towerLooksTabOn
          ? 0
          : [
              for (final t in towerTrims)
                if (p.canBuyTrim(t.id)) t,
            ].length,
    );

/// Unlocks | Perks | Looks.
/// Whether the Looks tab shows. The trims are bought here but nothing draws
/// them yet (the banner's trim), so the tab stays hidden, and the trims a
/// player already bought stay in the save. A test turns it on.
bool towerLooksTabOn = false;

class TowerMarksTabs extends ConsumerWidget {
  const TowerMarksTabs({
    super.key,
    required this.tab,
    required this.onTab,
    this.lit = 0,
    this.litPerks = 0,
    this.litLooks = 0,
  });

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
    // The tabs keep their numbers (the Looks stay 2 when hidden).
    final shown = [
      for (var i = 0; i < keys.length; i++)
        if (i != 2 || towerLooksTabOn) i,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          for (final i in shown) ...[
            if (i != shown.first) const SizedBox(width: 6),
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
                    border: Border.all(color: inkPaper, width: 1.2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          tr(ref, keys[i]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontFamily: InkFonts.display,
                                    color: i == tab ? inkOnPaper : inkPaper,
                                  ),
                        ),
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
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A perk's picture: an item or a glyph already drawn (32 px native), at a
/// whole multiple of its pixels on this screen (4x), dimmed until it can be
/// had.
class _PerkPicture extends StatelessWidget {
  const _PerkPicture(this.id, {required this.lit});

  final String id;
  final bool lit;

  static const _asset = {
    'purse': 'assets/icons/items/charm_lucky_coin.png',
    'deep_pockets': 'assets/icons/items/potion_major.png',
    'early_word': 'assets/icons/items/hollow_court_seal.png',
    'old_friend': 'assets/icons/items/sword_t3.png',
    'second_wind': 'assets/icons/items/phoenix_sigil.png',
    'keen_eye': 'assets/icons/glyphs/tower_ware_blood32.png',
    'free_hand': 'assets/icons/glyphs/tower_ware_dice_cut32.png',
    'fourth_card': 'assets/icons/glyphs/tower_ware_rare32.png',
  };

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Whole device pixels per picture pixel, about 52 dp across.
    final k = (52 * dpr / 32).round().clamp(1, 8);
    final size = 32 * k / dpr;
    final path = _asset[id];
    return SizedBox(
      width: 56,
      height: 56,
      child: Center(
        child: path == null
            ? SizedBox(width: size, height: size)
            : ColorFiltered(
                colorFilter: lit
                    ? const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.srcOver,
                      )
                    : ColorFilter.mode(
                        Colors.black.withValues(alpha: .55),
                        BlendMode.srcATop,
                      ),
                child: PixelIcon(path, size: size),
              ),
      ),
    );
  }
}

/// The Buy button of the shop: the same one everywhere, the price on it. The
/// game's flat red (the fight's own), one size, never slanted; when it cannot
/// be paid, black with a grey line.
class TowerBuyButton extends StatelessWidget {
  const TowerBuyButton({
    super.key,
    required this.ref,
    required this.cost,
    required this.can,
    required this.onBuy,
  });

  final WidgetRef ref;
  final int cost;
  final bool can;
  final VoidCallback onBuy;

  /// Every Buy button is this wide and tall.
  static const double width = 124, height = 40;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: Material(
          color: can ? inkRed : inkBlack,
          shape: RoundedRectangleBorder(
            side: can ? BorderSide.none : const BorderSide(color: inkGrey),
            borderRadius: BorderRadius.circular(2),
          ),
          child: InkWell(
            onTap: can ? onBuy : null,
            child: Center(
              child: Text(
                '${tr(ref, 'tower_buy')} \u00b7 $cost',
                maxLines: 1,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontFamily: InkFonts.display,
                      color: can ? inkPaper : inkGrey,
                    ),
              ),
            ),
          ),
        ),
      );
}

/// One row: [lead], a name, a line, and what stands on the right.
class _ShopRow extends StatelessWidget {
  const _ShopRow({
    super.key,
    required this.lead,
    required this.name,
    required this.line,
    required this.trailing,
    this.on = false,
    this.dim = false,
    this.onTap,
  });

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
                color: on ? inkPaper : inkGrey,
                width: on ? 2.5 : 1,
              ),
            ),
            child: Row(
              children: [
                lead,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: InkFonts.display,
                          color: inkPaper,
                        ),
                      ),
                      if (line.isNotEmpty)
                        Text(
                          line,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: inkPaper,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
              ],
            ),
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
        border: Border.all(color: inkPaper, width: 1.2),
      ),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper),
      ),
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
      final can = progress.canBuyPerk(perk.id);
      return _ShopRow(
        key: Key('tower_perk_${perk.id}'),
        lead: _PerkPicture(perk.id, lit: owned || can),
        name: name,
        line: tr(ref, perk.lineKeyFor(towerRulesLive)),
        on: slot >= 0,
        dim: !owned && !can,
        onTap: owned
            ? () => notifier.toggleWorn(perk.id)
            : can
                ? () => notifier.buyPerk(perk.id)
                : !progress.treeFull
                    // A shut tap says why, once, where the finger is.
                    ? () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(tr(ref, 'tower_perks_locked'))),
                      )
                    : null,
        trailing: slot >= 0
            ? _status(
                context,
                // One slot: just "Worn"; more: "Worn 1", "Worn 2".
                towerPerkSlots == 1
                    ? tr(ref, 'tower_perk_worn')
                    : tr(
                        ref,
                        'tower_perk_worn_n',
                      ).replaceAll('{n}', '${slot + 1}'),
              )
            : owned
                ? _status(context, tr(ref, 'tower_perk_owned'))
                : TowerBuyButton(
                    key: Key('tower_buy_perk_${perk.id}'),
                    ref: ref,
                    cost: perk.cost,
                    can: can,
                    onBuy: () => notifier.buyPerk(perk.id),
                  ),
      );
    }

    Widget rowsOf() =>
        Column(children: [for (final perk in towerPerks) perkRow(perk)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // How many can be worn (the limit), once one is owned; "Worn" on the
        // row says which. (The box of slots above the list is gone.)
        if (progress.perks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${tr(ref, 'tower_perk_worn')} '
              '${progress.wornPerks.length}/$towerPerkSlots',
              key: const Key('tower_perks_worn_count'),
              style: theme.textTheme.titleSmall?.copyWith(
                fontFamily: InkFonts.display,
                color: inkPaper,
              ),
            ),
          ),
        // Perks can be bought only once every Unlock is bought: say so once,
        // and keep the list folded while it is shut.
        if (!progress.treeFull)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              tr(ref, 'tower_perks_locked'),
              key: const Key('tower_perks_locked'),
              style: theme.textTheme.bodyMedium?.copyWith(color: inkGold),
            ),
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
                style: theme.textTheme.titleSmall?.copyWith(color: inkPaper),
              ),
              children: [rowsOf()],
            ),
          )
        else
          rowsOf(),
      ],
    );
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
    // Three to a line: the swatch, the name, then the price on the Buy button
    // or the state.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sealed like the Perks: said once, in gold.
        if (!progress.treeFull)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              tr(ref, 'tower_looks_locked'),
              key: const Key('tower_looks_locked'),
              style: theme.textTheme.bodyMedium?.copyWith(color: inkGold),
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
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
                      : ash
                          // The Ash trim says how it is earned, on a tap.
                          ? () => ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(content: Text(tr(ref, trim.nameKey))),
                            )
                          : null,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(towerSeamRadius),
                      color: inkBlack,
                      border: Border.all(
                        color: shown ? inkPaper : inkGrey,
                        width: shown ? 2.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        _TrimSwatch(trim.id, lit: true),
                        const SizedBox(height: 6),
                        Text(
                          tr(ref, trim.nameKey).split(':').first.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontFamily: InkFonts.display,
                            color: inkPaper,
                          ),
                        ),
                        const SizedBox(height: 6),
                        shown
                            ? _status(context, tr(ref, 'tower_perk_worn'))
                            : owned
                                ? _status(context, tr(ref, 'tower_perk_owned'))
                                : ash
                                    ? const Icon(
                                        Icons.lock_outline,
                                        size: IconSize.s16,
                                        color: inkGrey,
                                      )
                                    : SizedBox(
                                        width: double.infinity,
                                        child: FittedBox(
                                          child: TowerBuyButton(
                                            key: Key(
                                                'tower_buy_trim_${trim.id}'),
                                            ref: ref,
                                            cost: trim.cost,
                                            can: can,
                                            onBuy: () =>
                                                notifier.buyTrim(trim.id),
                                          ),
                                        ),
                                      ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final trim in [...towerTrims, towerAshTrim]) tile(trim),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A trim's strip as it will dress the banner's edge: its colour and its
/// pattern, drawn here (no art), dimmed while it cannot be had.
class _TrimSwatch extends StatelessWidget {
  const _TrimSwatch(this.id, {required this.lit});

  final String id;
  final bool lit;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: lit ? 1 : .5,
        child: SizedBox(
          height: 22,
          width: double.infinity,
          child: CustomPaint(painter: _TrimPainter(id)),
        ),
      );
}

class _TrimPainter extends CustomPainter {
  _TrimPainter(this.id);
  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    final (base, mark) = switch (id) {
      'moth' => (const Color(0xFF6B5B4B), const Color(0xFF2B221C)),
      'stitch' => (const Color(0xFF8A2B2B), const Color(0xFFEADFC4)),
      'brass' => (const Color(0xFFB08A2E), const Color(0xFF6E5415)),
      'bone' => (const Color(0xFFE2D9C2), const Color(0xFFB7AB8E)),
      'lamp' => (const Color(0xFFE0A03A), const Color(0xFFFFE9A8)),
      _ => (inkPaper, inkSlate),
    };
    canvas.drawRect(Offset.zero & size, p..color = base);
    p.color = mark;
    switch (id) {
      case 'moth':
        // Eaten holes along the edge.
        for (var x = 4.0; x < size.width - 4; x += 12) {
          canvas.drawRect(Rect.fromLTWH(x, 3 + (x % 5), 4, 4), p);
          canvas.drawRect(Rect.fromLTWH(x + 5, size.height - 8, 3, 3), p);
        }
      case 'stitch':
        // A dashed seam down the middle.
        for (var x = 2.0; x < size.width - 4; x += 8) {
          canvas.drawRect(Rect.fromLTWH(x, size.height / 2 - 1, 5, 2), p);
        }
      case 'brass':
        // A rail above and below.
        canvas.drawRect(Rect.fromLTWH(0, 3, size.width, 2), p);
        canvas.drawRect(Rect.fromLTWH(0, size.height - 5, size.width, 2), p);
      case 'bone':
        // Knuckled joints.
        for (var x = 6.0; x < size.width - 6; x += 14) {
          canvas.drawRect(Rect.fromLTWH(x, 5, 8, size.height - 10), p);
        }
      case 'lamp':
        // A glow in the middle.
        canvas.drawRect(
          Rect.fromLTWH(size.width * .3, 0, size.width * .4, size.height),
          p,
        );
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_TrimPainter old) => old.id != id;
}

/// The door's perk slots (hidden while no perk is owned): one box a slot,
/// the perk worn there or "Slot n: choose"; a tap picks among the owned ones.
class TowerDoorPerks extends ConsumerWidget {
  const TowerDoorPerks({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    int slot,
    List<String> worn,
  ) async {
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
              ?.copyWith(fontFamily: InkFonts.display, color: inkPaper),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
        children: [
          for (final id in progress.perks)
            SimpleDialogOption(
              key: Key('tower_door_pick_$id'),
              onPressed: () => Navigator.of(ctx).pop(id),
              child: Text(
                tr(ref, 'tower_perk_$id'),
                style: Theme.of(ctx)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: inkPaper),
              ),
            ),
          SimpleDialogOption(
            key: const Key('tower_door_pick_none'),
            // "Back to the menu" leaves the slot as it was (it took the
            // worn perk off, the December review).
            onPressed: () => Navigator.of(ctx).pop(),
            // Gold, as every Cancel of the Tower's pop-ups (a TextButton's).
            child: Text(
              tr(ref, 'cancel'),
              style: Theme.of(ctx)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: Theme.of(ctx).colorScheme.primary),
            ),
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
        if (id.isNotEmpty) id,
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(towerProvider).value!.progress;
    if (progress.perks.isEmpty) return const SizedBox.shrink();
    final worn = progress.wornPerks;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(ref, 'tower_door_perks'),
          style: theme.textTheme.titleSmall?.copyWith(
            fontFamily: InkFonts.display,
            color: inkPaper,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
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
                        width: i < worn.length ? 2.5 : 1,
                      ),
                    ),
                    child: Text(
                      i < worn.length
                          ? tr(ref, 'tower_perk_${worn[i]}')
                          : tr(
                              ref,
                              'tower_door_slot',
                            ).replaceAll('{n}', '${i + 1}'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: i < worn.length ? inkPaper : inkGrey,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
