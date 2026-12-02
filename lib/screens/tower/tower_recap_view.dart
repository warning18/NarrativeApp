// The death recap of the Tower's end screen (R4 of docs/proposals/
// tower-round-core.md; the data is Core's, tower_recap.dart): what killed the
// climb, the last blows, and the hint the bot's table gives for next time.
// Two looks: a panel in the end screen's column, and a full card (the fall
// card, the same frame as the Tower's cards) over the same lines.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show skillDisplayName;
import '../../combat/enemy_affix.dart';
import '../../gamedata/db_schema.dart';
import '../../data/tower/tower_recap.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/stitched_ink.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_card_art.dart';
import 'tower_styled_card.dart';

/// The words of a recap: the killer's name and place, its blows and the hint.
class TowerRecapWords {
  const TowerRecapWords(
      {required this.foe,
      required this.place,
      required this.tags,
      required this.blows,
      required this.potions,
      required this.hint});

  /// The foe that dealt the killing blow ("Slum Thug"; "" for none).
  final String foe;

  /// "Floor 17 · round 4".
  final String place;

  /// Elite, Boss and the foe's affixes, in the reader's language.
  final List<String> tags;

  /// The last blows taken, oldest first: "Slum Thug · Heavy Swing" and the
  /// health it took.
  final List<({String line, int damage})> blows;

  /// "Potions left: 1".
  final String potions;

  /// The hint's words ("" when Narrative's line is not there yet).
  final String hint;
}

/// [killer]'s words for the reader (the hint of [run] through its table).
TowerRecapWords towerRecapWordsOf(
    WidgetRef ref, TowerKiller killer, String hint) {
  final lang = ref.watch(appLanguageProvider);
  final enemies = ref.watch(localizedDbProvider(enemiesSchema)).value ??
      const <String, dynamic>{};
  String foeName(String id) =>
      id.isEmpty ? '' : '${(enemies[id] as Map?)?['enemyName'] ?? id}';
  String skillName(String id) => id == 'hit'
      ? tr(ref, 'tower_recap_plain_hit')
      : skillDisplayName(id, language: lang);
  final tags = [
    if (killer.boss) tr(ref, 'tower_recap_boss'),
    if (killer.elite) tr(ref, 'tower_recap_elite'),
    for (final name in killer.affixes)
      if (affixFromName(name) case final affix?) tr(ref, affixLabelKey(affix)),
  ];
  return TowerRecapWords(
    foe: foeName(killer.foeId),
    place: killer.round > 0
        ? tr(ref, 'tower_recap_place')
            .replaceAll('{floor}', '${killer.floor}')
            .replaceAll('{round}', '${killer.round}')
        : tr(ref, 'tower_recap_floor').replaceAll('{floor}', '${killer.floor}'),
    tags: tags,
    blows: [
      for (final h in killer.hits)
        (
          line: h.source.isEmpty
              ? skillName(h.skill)
              : '${foeName(h.source)} · ${skillName(h.skill)}',
          damage: h.damage,
        ),
    ],
    potions: tr(ref, 'tower_recap_potions')
        .replaceAll('{n}', '${killer.potionsLeft}'),
    hint: hint,
  );
}

/// The last blows, one a line, the killing one in red and bold.
class _Blows extends StatelessWidget {
  const _Blows({required this.blows, required this.style, required this.last});

  final List<({String line, int damage})> blows;
  final TextStyle style;
  final Color last;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < blows.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(children: [
                Expanded(
                    child: Text(blows[i].line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: i == blows.length - 1
                            ? style.copyWith(
                                color: last, fontWeight: FontWeight.w800)
                            : style)),
                Text('−${blows[i].damage}',
                    style: (i == blows.length - 1
                            ? style.copyWith(
                                color: last, fontWeight: FontWeight.w800)
                            : style)
                        .copyWith(fontFeatures: const [
                      FontFeature.tabularFigures()
                    ])),
              ]),
            ),
        ],
      );
}

/// The recap as a panel of the end screen: the picture and the killer on
/// top, the last blows, the potions left and the hint under them.
class TowerRecapPanel extends ConsumerWidget {
  const TowerRecapPanel({super.key, required this.killer, required this.hint});

  final TowerKiller killer;
  final String hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = towerRecapWordsOf(ref, killer, hint);
    final theme = Theme.of(context);
    final paper =
        theme.textTheme.apply(bodyColor: inkOnPaper, displayColor: inkOnPaper);
    return InkPaperPanel(
      key: const Key('tower_recap_panel'),
      title: tr(ref, 'tower_recap_title'),
      padding: const EdgeInsets.fromLTRB(46, 22, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 96,
              height: 64,
              decoration:
                  BoxDecoration(border: Border.all(color: inkBlack, width: 2)),
              child: Image.asset(towerCardVignette('fall'),
                  fit: BoxFit.cover, filterQuality: FilterQuality.none),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.foe,
                      key: const Key('tower_recap_foe'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: paper.titleMedium?.copyWith(
                          fontFamily: InkFonts.display, color: inkRed)),
                  const SizedBox(height: 2),
                  Text(w.place, style: paper.bodySmall),
                  if (w.tags.isNotEmpty)
                    Text(w.tags.join(' · '),
                        style: paper.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ]),
          if (w.blows.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(tr(ref, 'tower_recap_blows').toUpperCase(),
                style: paper.labelSmall?.copyWith(letterSpacing: 0.8)),
            const SizedBox(height: 3),
            _Blows(blows: w.blows, style: paper.bodyMedium!, last: inkRedDeep),
          ],
          const SizedBox(height: 4),
          Text(w.potions, style: paper.bodySmall),
          if (w.hint.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                  border: Border(left: BorderSide(color: inkRed, width: 3))),
              child: Text(w.hint,
                  key: const Key('tower_recap_hint'),
                  style:
                      paper.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The recap as the fall card: the Tower's card frame (black stock, red
/// edge) with the picture, the killer on its band and the hint as its text;
/// the blows under it, on the night.
class TowerRecapCard extends ConsumerWidget {
  const TowerRecapCard({super.key, required this.killer, required this.hint});

  final TowerKiller killer;
  final String hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = towerRecapWordsOf(ref, killer, hint);
    final theme = Theme.of(context);
    final night =
        theme.textTheme.apply(bodyColor: inkPaper, displayColor: inkPaper);
    return Column(
      key: const Key('tower_recap_card'),
      children: [
        // The card is drawn at 122 x 201; here it is drawn twice that wide.
        SizedBox(
          width: towerStyledCardWidth * 1.8,
          height: towerStyledCardHeight * 1.8,
          child: FittedBox(
            child: TowerStyledCard(
              style: TowerCardStyle.fall,
              kind: w.place,
              name: w.foe,
              text: w.hint.isEmpty ? w.tags.join(' · ') : w.hint,
              vignette: towerCardVignette('fall'),
              badge: const Icon(Icons.close, size: 16, color: inkOnPaper),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // The blows on a black plate under the card, as wide as the card.
        Container(
          width: towerStyledCardWidth * 1.8,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          decoration: BoxDecoration(
              color: inkBlack,
              border: Border.all(color: inkRed, width: 2),
              borderRadius: BorderRadius.circular(6)),
          child: Column(children: [
            _Blows(blows: w.blows, style: night.bodyMedium!, last: inkGold),
            const SizedBox(height: 2),
            Text(w.potions, style: night.bodySmall),
          ]),
        ),
      ],
    );
  }
}
