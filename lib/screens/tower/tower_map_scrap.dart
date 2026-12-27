// The Hooded Stranger's scrap of map, read (v2.10.273): the floors ahead it
// shows (towerMapScrapOf), one line each in the ink style: the floor, what it
// holds (foes, a warden, a boss, an elite), its event, and the doors of the
// fork that opens after it. It opens at once on a purchase and from the chip
// under the coins for as long as the scrap reaches (TowerRun.mapUntil).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_events.dart' show TowerEventKind;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_stranger.dart';
import '../../data/tower/tower_tables.dart' show TowerFloorKind;
import '../../gamedata/db_schema.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/pixel_glyph.dart';
import 'ink/ink_palette.dart';
import 'tower_providers.dart' show towerDataProvider;
import '../../data/tower/tower_enemy_name.dart';

/// Whether [run] holds a scrap that still shows a floor ahead.
bool towerHasMapScrap(TowerRun run) => run.mapUntil >= run.floor;

PixelGlyphs? _eventGlyph(TowerEventKind? kind) => switch (kind) {
      TowerEventKind.test => PixelGlyphs.towerSetback,
      TowerEventKind.rival => PixelGlyphs.towerRival,
      TowerEventKind.shortcut => PixelGlyphs.towerShortcut,
      TowerEventKind.parley => PixelGlyphs.towerParley,
      TowerEventKind.merchant => PixelGlyphs.towerMerchant,
      TowerEventKind.bargain => PixelGlyphs.towerBargain,
      null => null,
    };

/// Opens the scrap over the floor.
Future<void> showTowerMapScrap(
  BuildContext context,
  TowerRun run,
  TowerData data,
) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      builder: (_) => TowerMapScrapSheet(run: run, data: data),
    );

class TowerMapScrapSheet extends ConsumerWidget {
  const TowerMapScrapSheet({super.key, required this.run, required this.data});

  final TowerRun run;
  final TowerData data;

  String _event(WidgetRef ref, TowerEventKind kind) => switch (kind) {
        TowerEventKind.test => tr(ref, 'tower_scrap_test'),
        TowerEventKind.rival => tr(ref, 'tower_scrap_rival'),
        TowerEventKind.shortcut => tr(ref, 'tower_scrap_shortcut'),
        TowerEventKind.parley => tr(ref, 'tower_scrap_parley'),
        TowerEventKind.merchant => tr(ref, 'tower_scrap_merchant'),
        TowerEventKind.bargain => tr(ref, 'tower_scrap_bargain'),
      };

  String _door(WidgetRef ref, String id) {
    final key = 'tower_door_kind_${_doorGroup(id)}';
    return tr(ref, key);
  }

  /// The door ids the forks draw, to the kinds the door step names.
  static String _doorGroup(String id) => switch (id) {
        'merchant' || 'bargain' => 'market',
        'test' || 'parley' || 'rival' || 'shortcut' => 'event',
        _ => id,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enemies =
        ref.watch(localizedDbProvider(enemiesSchema)).value ?? const {};
    final lines = towerMapScrapOf(run, data);
    String foes(List<String> ids) =>
        {for (final id in ids) towerEnemyName(enemies[id], id)}.join(', ');
    return SafeArea(
      key: const Key('tower_map_scrap'),
      child: Padding(
        // Clear of the iron sheet's frame (16 at its top and sides).
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tr(ref, 'tower_ware_map'),
              style: const TextStyle(
                fontFamily: InkFonts.display,
                fontSize: 18,
                color: inkPaper,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tr(ref, 'tower_scrap_reach').replaceAll('{n}', '${lines.length}'),
              style: const TextStyle(
                fontFamily: InkFonts.prose,
                fontSize: 12,
                color: inkGrey,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final l in lines)
                      Container(
                        key: Key('tower_map_line_${l.floor}'),
                        margin: const EdgeInsets.only(bottom: 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: inkDeep.withValues(alpha: 0.82),
                          border: Border(
                            left: BorderSide(
                              color: l.kind == TowerFloorKind.fight
                                  ? Colors.transparent
                                  : inkRed,
                              width: 3,
                            ),
                            bottom: BorderSide(
                              color: inkSlate.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                '${l.floor}',
                                style: const TextStyle(
                                  fontFamily: InkFonts.display,
                                  fontSize: 17,
                                  color: inkPaper,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    [
                                      tr(ref, 'tower_scrap_${l.kind.name}'),
                                      if (l.elite) tr(ref, 'tower_scrap_elite'),
                                    ].join(' · '),
                                    style: TextStyle(
                                      fontFamily: InkFonts.prose,
                                      fontSize: 13,
                                      color: l.kind == TowerFloorKind.fight &&
                                              !l.elite
                                          ? inkPaper
                                          : inkGold,
                                    ),
                                  ),
                                  Text(
                                    foes(l.enemyIds),
                                    style: const TextStyle(
                                      fontFamily: InkFonts.prose,
                                      fontSize: 11,
                                      height: 1.2,
                                      color: inkGrey,
                                    ),
                                  ),
                                  if (l.event != null &&
                                      _event(ref, l.event!).isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Row(
                                        children: [
                                          if (_eventGlyph(l.event)
                                              case final g?)
                                            PixelGlyph(g, size: IconSize.s16),
                                          const SizedBox(width: 4),
                                          Text(
                                            _event(ref, l.event!),
                                            style: const TextStyle(
                                              fontFamily: InkFonts.prose,
                                              fontSize: 11,
                                              color: inkSand,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (l.doors.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        '${tr(ref, 'tower_scrap_doors')}: '
                                        '${l.doors.map((d) => _door(ref, d)).join(' · ')}',
                                        style: const TextStyle(
                                          fontFamily: InkFonts.prose,
                                          fontSize: 11,
                                          color: inkSand,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chip under the coins that opens the scrap while it still reaches a
/// floor ahead.
class TowerMapScrapChip extends ConsumerWidget {
  const TowerMapScrapChip({super.key, required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(towerDataProvider).value;
    if (data == null || !towerHasMapScrap(run)) return const SizedBox.shrink();
    return GestureDetector(
      key: const Key('tower_map_chip'),
      behavior: HitTestBehavior.opaque,
      onTap: () => showTowerMapScrap(context, run, data),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          color: inkBlack,
          border: Border.all(color: inkSand, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PixelGlyph(PixelGlyphs.towerWareMap32, size: IconSize.s16),
            const SizedBox(width: 6),
            Text(
              tr(ref, 'tower_scrap_chip'),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper),
            ),
          ],
        ),
      ),
    );
  }
}
