// The Tower's hero choice, step 2 (v2.10.182, the user's "build as drawn",
// docs/ux-shots/round-start-people): the chosen people's five callings
// together under the doll, each drawn as THAT people (an elf mage, an orc
// cleric), one tap picks it and the figure above follows. A calling not open
// yet keeps its padlock and its price (the main game's lock note). With
// Core's switch on, the hero's clans (3 to 5) show under the calling's card.
// Looks only: what is open, and the clans, are Core's.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_clans_open.dart'
    show towerClanPoolOf, towerClansOpenOn;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/hero_doll.dart';
import '../../widgets/pixel_banner.dart' show ClanFlag;
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart' show towerClanTitle;
import 'tower_coin_view.dart' show TowerMarksIcon;
import 'tower_providers.dart' show towerDataProvider;

/// The five callings of [people] as tiles, [shown] the one on the doll.
class TowerCallingTiles extends ConsumerWidget {
  const TowerCallingTiles({
    super.key,
    required this.people,
    required this.peopleName,
    required this.callings,
    required this.nameOf,
    required this.shown,
    required this.locks,
    required this.onTap,
  });

  final String people, peopleName;
  final List<String> callings;

  /// The order the tiles stand in: the picture the user approved.
  static const order = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];
  final String Function(String calling) nameOf;
  final String shown;

  /// The callings not open, by id, with the line saying what they cost.
  final Map<String, String> locks;
  final void Function(String calling) onTap;

  List<String> get _ordered => [
        for (final c in order)
          if (callings.contains(c)) c,
        for (final c in callings)
          if (!order.contains(c)) c,
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(heroDollFilesProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            tr(
              ref,
              'tower_callings_row',
            ).replaceAll('{people}', peopleName).toUpperCase(),
            key: const Key('rp_callings_row'),
            style: const TextStyle(
              fontFamily: InkFonts.prose,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: inkGold,
            ),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final id in _ordered) ...[
                Expanded(
                  child: _Tile(
                    key: Key('rp_calling_tile_$id'),
                    asset: heroDollFigureOf(people, id, 0, files: files).asset,
                    name: nameOf(id),
                    on: id == shown,
                    lock: locks[id],
                    onTap: () => onTap(id),
                  ),
                ),
                if (id != _ordered.last) const SizedBox(width: 5),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.asset,
    required this.name,
    required this.on,
    required this.lock,
    required this.onTap,
  });

  final String? asset, lock;
  final String name;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = lock != null;
    final price = locked ? RegExp(r'\d+').firstMatch(lock!)?.group(0) : null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: inkDark,
          border: Border.all(color: on ? inkGold : inkSlate, width: on ? 3 : 1),
        ),
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (asset != null)
                    Opacity(
                      opacity: locked ? 0.35 : 1,
                      child: Image.asset(
                        asset!,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        isAntiAlias: false,
                      ),
                    ),
                  if (locked)
                    Icon(
                      Icons.lock,
                      key: Key('rp_calling_lock_${name.toLowerCase()}'),
                      size: IconSize.s24,
                      color: inkPaper,
                    ),
                ],
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: InkFonts.prose,
                  fontSize: 12,
                  color: locked ? inkGrey : inkPaper,
                ),
              ),
            ),
            if (price != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    price,
                    style: const TextStyle(
                      fontFamily: InkFonts.prose,
                      fontSize: 10,
                      color: inkGold,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const TowerMarksIcon(size: IconSize.inline),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The hero's clans (Core's v2.10.181, the switch on): the 3 to 5 clans of
/// [people] with [calling], as small flags with their names, under the
/// calling's card. Nothing with the switch off (the pool is then the
/// record's, not the hero's).
class TowerHeroClans extends ConsumerWidget {
  const TowerHeroClans({
    super.key,
    required this.people,
    required this.calling,
  });

  final String people, calling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!towerClansOpenOn) return const SizedBox.shrink();
    final data = ref.watch(towerDataProvider).value;
    if (data == null) return const SizedBox.shrink();
    final pool = towerClanPoolOf(people, calling, data);
    if (pool.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(ref, 'tower_hero_clans').toUpperCase(),
            style: const TextStyle(
              fontFamily: InkFonts.prose,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: inkGold,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            key: const Key('rp_hero_clans'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in pool)
                SizedBox(
                  width: 58,
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: inkDark,
                          border: Border.all(color: inkSlate),
                        ),
                        child: ClanFlag(factionId: c, height: 40),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          towerClanTitle(ref, c),
                          key: Key('rp_hero_clan_$c'),
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: InkFonts.prose,
                            fontSize: 11,
                            color: inkPaper,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
