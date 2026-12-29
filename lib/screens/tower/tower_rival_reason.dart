// Why the rival came (v2.10.336, rules 22: a rival comes only for a reason,
// and the player should see it): one line under the rival's words on its card
// and in its pop-in. The reason is Core's (towerRivalReasonOf); the words are
// Narrative's (tower_rival_reason_clan / tower_rival_reason_hunter). A climb
// begun on rules 21 has no reason, so no line.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_grudges.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';
import 'tower_offer_view.dart' show towerClanName;
import 'tower_providers.dart' show towerProvider;
import '../../data/tower/tower_enemy_name.dart';

/// The line naming why the rival came, or null when the climb has no reason
/// (begun on rules 21) or none is in hand.
String? towerRivalReasonLine(WidgetRef ref) {
  final run = ref.watch(towerProvider).value?.run;
  if (run == null) return null;
  final reason = towerRivalReasonOf(run);
  if (reason == null) return null;
  switch (reason.kind) {
    case TowerRivalReasonKind.clan:
      return tr(
        ref,
        'tower_rival_reason_clan',
      ).replaceAll('{clan}', towerClanName(ref, reason.id));
    case TowerRivalReasonKind.hunter:
      final enemies = ref.watch(localizedDbProvider(enemiesSchema)).value ??
          const <String, dynamic>{};
      final name = towerEnemyName(enemies[reason.id], reason.id);
      return tr(ref, 'tower_rival_reason_hunter').replaceAll('{enemy}', name);
  }
}

/// The reason's line as a widget (nothing when there is none), in the grey
/// of the card's small print, red-ruled on the left like a margin note.
class TowerRivalWhy extends ConsumerWidget {
  const TowerRivalWhy({super.key, this.centered = false});

  /// Centred for the pop-in, left for the card.
  final bool centered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final line = towerRivalReasonLine(ref);
    if (line == null) return const SizedBox.shrink();
    final text = Text(
      line,
      key: const Key('tower_rival_reason'),
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: inkGold,
            fontFamily: InkFonts.prose,
            fontStyle: FontStyle.italic,
          ),
    );
    return Padding(padding: const EdgeInsets.only(top: 6), child: text);
  }
}
