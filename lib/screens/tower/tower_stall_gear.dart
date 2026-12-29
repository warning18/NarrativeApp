// The Hooded Stranger's sealed bundle: the piece is paid for, then the gear
// question every found piece asks (TowerGearReplace: Worn / New) says whether
// it is worn (#1743). With nothing in its slot it is worn at once (#1944).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_events.dart' show towerBuy;
import '../../data/tower/tower_gear_choice.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import 'ink/ink_palette.dart';
import 'tower_gear_replace.dart';
import 'tower_providers.dart';

/// [run] buying [id] at its stall, saved, then the gear question of a sealed
/// bundle's piece. Closed before the answer, the piece stays as bought (worn
/// when it scores at least the worn one). The run after the purchase.
Future<TowerRun> towerBuyAsking(
  BuildContext context,
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  String id,
) async {
  final tower = ref.read(towerProvider.notifier);
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  final next = towerBuy(run, data, id);
  await tower.setRun(next);
  final piece = towerSealedPieceToAsk(run, next, data, id);
  if (piece == null) return next;
  if (!context.mounted) return next;
  final wear = await showGeneralDialog<bool>(
    context: context,
    barrierColor: inkBlack.withValues(alpha: 0.6),
    transitionDuration: Duration.zero,
    pageBuilder: (dialog, _, __) => themes.wrap(
      PopScope(
        canPop: false,
        child: SafeArea(
          child: TowerGearReplace(
            // Against the hero as they stood before the purchase.
            run: run,
            data: data,
            itemId: piece,
            onReplace: () => Navigator.of(dialog).pop(true),
            onKeep: () => Navigator.of(dialog).pop(false),
          ),
        ),
      ),
    ),
  );
  if (wear == null) return next;
  final answered = towerAnswerSealed(next, piece, wear);
  await tower.setRun(answered);
  return answered;
}
