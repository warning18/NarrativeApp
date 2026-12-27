// Clan rank on screen (v2.10.164, the user's go of 4 December 2026, the
// pictures in docs/ux-shots/round-clan-rank/): the marks screen's Clans tab,
// the greetings and the gold strips on the landing's cards, the sheet that
// offers a start sworn to a clan of rank 4, and the end screen's favour
// card. Core's rules (tower_clan_rank.dart) and Narrative's words only; the
// favour is always counted, the rewards wait for the switch (Settings,
// Tower: Clan rank), so none of this shows with it off.
import '../../data/tower/tower_clans_open.dart' show towerClansOpenOn;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_clan_rank.dart';
import '../../data/tower/tower_mastery.dart' show towerFavourOf;
import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/pixel_banner.dart';
import 'ink/ink_palette.dart';
import 'tower_end_style.dart';
import 'tower_mastery_view.dart' show TowerMasteryBar;
import 'tower_offer_view.dart' show towerClanName;
import 'ink/ink_kit.dart';

/// Whether Clan rank is on: a rule of the game since v2.10.201
/// ([towerClanRankOn]; the test hook can still turn it off).
bool towerClanRankSwitchOn(WidgetRef ref) => towerClanRankOn;

/// A clan's display name with a capital ("Dominion").
String towerClanTitle(WidgetRef ref, String clanId) {
  final name = towerClanName(ref, clanId);
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

/// A clan's full two-word name ("Lantern Dominion"), for where the clan is
/// the subject; [towerClanTitle] stays for tight lines.
String towerClanFull(WidgetRef ref, String clanId) {
  final full = tr(ref, 'tower_clan_full_$clanId');
  return full.startsWith('tower_clan_full_')
      ? towerClanTitle(ref, clanId)
      : full;
}

/// A clan's one-line motto ('' when it has none).
String towerClanMotto(WidgetRef ref, String clanId) {
  final m = tr(ref, 'tower_clan_motto_$clanId');
  return m.startsWith('tower_clan_motto_') ? '' : m;
}

/// The rank's name ('' for rank 0).
String towerClanRankName(WidgetRef ref, int rank) =>
    rank < 1 ? '' : tr(ref, 'tower_clan_rank_$rank');

(int, int) _span(int rank) => (
      rank > 0 ? towerClanRanks[rank - 1] : 0,
      towerClanRanks[rank < towerClanRanks.length ? rank : 4],
    );

Widget _disc(String clan, {double size = 40, bool gold = false}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: inkDark,
        border:
            Border.all(color: gold ? inkGold : inkIron, width: gold ? 2 : 1),
      ),
      child: ClanFlag(factionId: clan, height: size * 0.62),
    );

/// The clan's people greeting the hero by rank (1, 3 and 5 have lines):
/// [speaker] is 'merchant', 'guardian' or 'bargain'. Nothing below rank 1 or
/// without a line for that speaker.
class TowerClanGreeting extends ConsumerWidget {
  const TowerClanGreeting({
    super.key,
    required this.clan,
    required this.speaker,
    required this.rank,
  });

  final String clan, speaker;
  final int rank;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rank < 1) return const SizedBox.shrink();
    final step = rank >= 5 ? 5 : (rank >= 3 ? 3 : 1);
    final line = tr(ref, 'tower_greet_${clan}_${speaker}_$step');
    if (line.startsWith('tower_greet_')) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      key: Key('tower_clan_greeting_$speaker'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: inkDark.withValues(alpha: 0.6),
        border: const Border(left: BorderSide(color: inkGold, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClanFlag(factionId: clan, height: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(ref, 'tower_clan_rank_line')
                      .replaceAll('{clan}', towerClanTitle(ref, clan))
                      .replaceAll('{rank}', towerClanRankName(ref, rank))
                      .toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(color: inkGold),
                ),
                Text(
                  '« $line »',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: inkPaper,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A gold strip: what the rank gives on this card (the parley's edge, the
/// Bargain's lower cost) and the rank that gives it.
class TowerClanEdge extends ConsumerWidget {
  const TowerClanEdge({super.key, required this.text, required this.rank});

  final String text;
  final int rank;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: inkGold),
          color: inkGold.withValues(alpha: 0.12),
        ),
        child: Text(
          '$text · ${towerClanRankName(ref, rank)}',
          style:
              Theme.of(context).textTheme.labelLarge?.copyWith(color: inkGold),
        ),
      );
}

/// The lead of a card of [clan]'s: its greeting by [speaker] and, when
/// [edge] names one, the gold strip. Empty below rank 1.
Widget towerClanLead(
  WidgetRef ref,
  Map<String, int> ranks,
  String? clan,
  String speaker, {
  String? edge,
  int edgeRank = 0,
}) {
  final rank = clan == null ? 0 : (ranks[clan] ?? 0);
  if (clan == null || rank < 1) return const SizedBox.shrink();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TowerClanGreeting(clan: clan, speaker: speaker, rank: rank),
      if (edge != null && rank >= edgeRank)
        TowerClanEdge(text: edge, rank: edgeRank),
    ],
  );
}

/// One clan of the Clans tab, in a half-width tile: its emblem large, its
/// name, its rank in pips; the bar and the favour only once it has any. A tap
/// says its motto and what the next rank gives.
class TowerClanRow extends ConsumerWidget {
  const TowerClanRow({super.key, required this.clan, required this.favour});

  final String clan;
  final int favour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rank = towerClanRankOf(favour);
    final next = towerClanToNextOf(favour);
    return GestureDetector(
      key: Key('tower_clan_$clan'),
      behavior: HitTestBehavior.opaque,
      onTap: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              [
                // The rank's name moved here from the tile (pips say the rank).
                if (rank >= 1) '$rank \u00b7 ${towerClanRankName(ref, rank)}',
                if (towerClanMotto(ref, clan).isNotEmpty)
                  towerClanMotto(ref, clan),
                if (next != null)
                  tr(ref, 'tower_clan_next_at')
                      .replaceAll('{n}', '${rank + 1}')
                      .replaceAll(
                        '{what}',
                        tr(ref, 'tower_clan_next_${rank + 1}'),
                      ),
              ].join('\n'),
            ),
          ),
        ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        decoration: BoxDecoration(
          color: inkDark.withValues(alpha: 0.6),
          border: Border.all(color: rank >= 5 ? inkGold : inkIron),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _disc(clan, size: 76, gold: rank >= 5),
            const SizedBox(height: 8),
            // The full two-word name, on two lines in the tile.
            Text(
              towerClanFull(ref, clan),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: inkPaper,
                fontFamily: InkFonts.system,
              ),
            ),
            const SizedBox(height: 6),
            // Rank in pips: five, filled as far as the rank.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 1; i <= 5; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: i <= rank ? inkGold : Colors.transparent,
                      border: Border.all(
                        color: i <= rank ? inkGold : inkGrey,
                        width: 1,
                      ),
                    ),
                  ),
              ],
            ),
            if (favour > 0) ...[
              const SizedBox(height: 8),
              TowerMasteryBar(
                before: favour,
                after: favour,
                rankSpan: rank >= 5 ? (0, 1) : _span(rank),
              ),
              const SizedBox(height: 4),
              Text(
                next == null
                    ? tr(ref, 'tower_clan_title_$clan')
                    : '$favour / ${towerClanRanks[rank]}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: next == null ? inkGold : inkGrey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The marks screen's Clans tab: one row for each clan the hero may meet.
class TowerClansTab extends ConsumerWidget {
  const TowerClansTab({super.key, required this.progress});

  final TowerProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clans = [
      // With the clans open (tower_clans_open.dart) every clan may be met,
      // and any favour earned shows (#1740).
      for (final c in towerClansOrder)
        if (towerClansOpenOn ||
            progress.clans.contains(c) ||
            (progress.favour[c] ?? 0) > 0)
          c,
    ];
    return Column(
      key: const Key('tower_clans_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(ref, 'tower_clans_intro'),
          style:
              Theme.of(context).textTheme.bodySmall?.copyWith(color: inkGrey),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in clans)
                SizedBox(
                  width: (box.maxWidth - 8) / 2,
                  child: TowerClanRow(clan: c, favour: progress.favour[c] ?? 0),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The clans in the order the Tower lists them.
const List<String> towerClansOrder = [
  'dominion',
  'vigil',
  'compact',
  'mire',
  'crows',
  'penitents',
];

/// The sheet at the start of a climb that offers an oath to a clan of rank 4
/// or more: [clans] (towerClanStartOathsOf). The clan picked, '' for none
/// (swear on the way up), null when the sheet is dismissed.
Future<String?> showTowerSwornSheet(BuildContext context, List<String> clans) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SwornSheet(clans),
    );

class _SwornSheet extends ConsumerStatefulWidget {
  const _SwornSheet(this.clans);
  final List<String> clans;

  @override
  ConsumerState<_SwornSheet> createState() => _SwornSheetState();
}

class _SwornSheetState extends ConsumerState<_SwornSheet> {
  String _pick = '';

  Widget _choice(String clan, String label, String? sub) {
    final on = _pick == clan;
    final theme = Theme.of(context);
    return GestureDetector(
      key: Key('tower_sworn_${clan.isEmpty ? 'none' : clan}'),
      onTap: () => setState(() => _pick = clan),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: on ? inkGold.withValues(alpha: 0.14) : inkDark,
          border: Border.all(color: on ? inkGold : inkIron, width: on ? 2 : 1),
        ),
        child: Row(
          children: [
            if (clan.isNotEmpty) ...[
              ClanFlag(factionId: clan, height: 28),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: inkPaper,
                      fontFamily: InkFonts.system,
                    ),
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: inkGrey,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              on ? Icons.radio_button_checked : Icons.radio_button_off,
              color: on ? inkGold : inkGrey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        // Clear of the iron sheet's frame (16 at its top and sides).
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr(ref, 'tower_clan_sworn_title'),
              style: theme.textTheme.titleLarge?.copyWith(
                color: inkPaper,
                fontFamily: InkFonts.display,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tr(ref, 'tower_clan_sworn_hint'),
              style: theme.textTheme.bodyMedium?.copyWith(color: inkGrey),
            ),
            const SizedBox(height: 10),
            _choice('', tr(ref, 'tower_clan_sworn_none'), null),
            for (final c in widget.clans)
              _choice(c, towerClanFull(ref, c), towerClanMotto(ref, c)),
            const SizedBox(height: 6),
            // It moves on (like Fight, Climb again): the slanted red
            // plate, clear of the sheet's frame.
            InkButton(
              buttonKey: const Key('tower_sworn_go'),
              primary: true,
              label: tr(ref, 'tower_clan_sworn_go'),
              onPressed: () => Navigator.of(context).pop(_pick),
            ),
          ],
        ),
      ),
    );
  }
}

/// The end screen's card: the favour each clan earned this climb, the bar,
/// a seal on a new rank and the title at rank 5.
class TowerClanEndCard extends ConsumerWidget {
  const TowerClanEndCard({
    super.key,
    required this.run,
    required this.progress,
  });

  final TowerRun run;
  final TowerProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earned = towerFavourOf(run);
    if (earned.isEmpty) return const SizedBox.shrink();
    final paper = towerEndText(context);
    Widget line(String clan, int gain) {
      final after = progress.favour[clan] ?? gain;
      final before = (after - gain).clamp(0, after);
      final rank = towerClanRankOf(after);
      final up = rank > towerClanRankOf(before);
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              color: inkBlack,
              child: ClanFlag(factionId: clan, height: 34),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${towerClanTitle(ref, clan)} +$gain',
                          style: paper.titleMedium,
                        ),
                      ),
                      if (up)
                        Container(
                          key: Key('tower_clan_seal_$clan'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: inkGold,
                            border: Border.all(color: inkBlack, width: 2),
                          ),
                          child: Text(
                            tr(
                              ref,
                              'tower_mastery_seal',
                            ).replaceAll('{n}', '$rank'),
                            style: paper.titleSmall?.copyWith(
                              color: inkBlack,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TowerMasteryBar(
                    before: up ? 0 : before,
                    after: up ? towerClanRanks[rank - 1] : after,
                    rankSpan: up
                        ? (
                            rank >= 2 ? towerClanRanks[rank - 2] : 0,
                            towerClanRanks[rank - 1],
                          )
                        : (rank >= 5 ? (0, 1) : _span(rank)),
                    light: false,
                  ),
                  if (rank >= 1)
                    Text(
                      tr(ref, 'tower_clan_rank_line')
                          .replaceAll('{clan}', towerClanTitle(ref, clan))
                          .replaceAll('{rank}', towerClanRankName(ref, rank)),
                      style: paper.titleSmall?.copyWith(
                        color: inkRed,
                        fontFamily: InkFonts.display,
                      ),
                    ),
                  if (rank == 5)
                    Text(
                      tr(ref, 'tower_clan_title_$clan'),
                      style: paper.titleMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: inkRed,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return TowerEndSlab(
      key: const Key('tower_clan_card'),
      title: tr(ref, 'tower_clan_end_title'),
      child: Column(
        children: [
          for (final c in towerClansOrder)
            if (earned.containsKey(c)) line(c, earned[c]!),
        ],
      ),
    );
  }
}
