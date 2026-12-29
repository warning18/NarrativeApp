// The death recap of the Tower's end screen (R4 of docs/proposals/
// tower-round-core.md; the data is Core's, tower_recap.dart): what killed the
// climb, the last blows, and the hint the bot's table gives for next time.
// A panel in the end screen's column.
import 'descent_words.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show foeSkillDisplayName;
import '../../combat/enemy_affix.dart';
import '../../gamedata/db_schema.dart';
import '../../data/tower/tower_recap.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/stitched_ink.dart';
import 'ink/ink_palette.dart';
import '../fight_screen.dart' show foeFigureOf;
import 'tower_end_style.dart';
import '../../data/tower/tower_enemy_name.dart';

/// The words of a recap: the killer's name and place, its blows and the hint.
class TowerRecapWords {
  const TowerRecapWords({
    required this.foe,
    required this.place,
    required this.tags,
    required this.blows,
    required this.potions,
    required this.hint,
  });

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
  WidgetRef ref,
  TowerKiller killer,
  String hint, {
  bool descent = false,
}) {
  final lang = ref.watch(appLanguageProvider);
  final enemies = ref.watch(localizedDbProvider(enemiesSchema)).value ??
      const <String, dynamic>{};
  String foeName(String id) =>
      id.isEmpty ? '' : towerEnemyName(enemies[id], id);
  String skillName(String id) => id == 'hit'
      ? tr(ref, 'tower_recap_plain_hit')
      : foeSkillDisplayName(id, language: lang);
  final tags = [
    // Two foes, two words, as on the flag and in the fight (2.10.541): a
    // warden is Gardien, a boss Boss, Tower and Descent.
    if (killer.boss)
      tr(ref, killer.warden ? 'tower_banner_warden' : 'tower_banner_boss'),
    if (killer.elite) tr(ref, 'tower_recap_elite'),
    for (final name in killer.affixes)
      if (affixFromName(name) case final affix?) tr(ref, affixLabelKey(affix)),
  ];
  return TowerRecapWords(
    foe: foeName(killer.foeId),
    place: killer.round > 0
        ? tr(ref, towerKeyFor('tower_recap_place', descent: descent))
            .replaceAll('{floor}', '${killer.floor}')
            .replaceAll('{round}', '${killer.round}')
        : tr(
            ref,
            towerKeyFor('tower_recap_floor', descent: descent),
          ).replaceAll('{floor}', '${killer.floor}'),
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
    potions: tr(
      ref,
      'tower_recap_potions',
    ).replaceAll('{n}', '${killer.potionsLeft}'),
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
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      blows[i].line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: i == blows.length - 1
                          ? style.copyWith(
                              color: last, fontWeight: FontWeight.w800)
                          : style,
                    ),
                  ),
                  Text(
                    '−${blows[i].damage}',
                    style: (i == blows.length - 1
                            ? style.copyWith(
                                color: last,
                                fontWeight: FontWeight.w800,
                              )
                            : style)
                        .copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
}

/// The recap as a panel of the end screen: the picture and the killer on
/// top, the last blows, the potions left and the hint under them.
class TowerRecapPanel extends ConsumerWidget {
  const TowerRecapPanel({
    super.key,
    required this.killer,
    required this.hint,
    this.descent = false,
    this.compact = false,
  });

  /// The end screen's own: the killer and the hint only (the blows and the
  /// potions left are one tap away, TowerRecapDetails).
  final bool compact;

  final TowerKiller killer;
  final String hint;

  /// After a Green Descent: depths, not floors (#1760).
  final bool descent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = towerRecapWordsOf(ref, killer, hint, descent: descent);
    final paper = towerEndText(context);
    return TowerEndSlab(
      key: const Key('tower_recap_panel'),
      title: compact ? null : tr(ref, 'tower_recap_title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: compact ? 56 : 64,
                decoration: BoxDecoration(
                  border: Border.all(color: inkIron, width: 2),
                ),
                // The killer's own figure, as the fight draws it.
                child: ColoredBox(
                  color: inkBlack,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      child: foeFigureOf(killer.foeId),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.foe,
                      key: const Key('tower_recap_foe'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: paper.titleMedium?.copyWith(
                        fontFamily: InkFonts.display,
                        color: inkRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(w.place, style: paper.bodySmall),
                    if (w.tags.isNotEmpty)
                      Text(
                        w.tags.join(' · '),
                        style: paper.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact && w.blows.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              tr(ref, 'tower_recap_blows').toUpperCase(),
              style: paper.labelSmall?.copyWith(letterSpacing: 0.8),
            ),
            const SizedBox(height: 3),
            _Blows(blows: w.blows, style: paper.bodyMedium!, last: inkRed),
          ],
          if (!compact) ...[
            const SizedBox(height: 4),
            Text(w.potions, style: paper.bodySmall),
          ],
          if (w.hint.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: inkRed, width: 3)),
              ),
              child: Text(
                w.hint,
                key: const Key('tower_recap_hint'),
                style: paper.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the compact recap leaves out: the last blows and the potions left.
class TowerRecapDetails extends ConsumerWidget {
  const TowerRecapDetails({
    super.key,
    required this.killer,
    required this.hint,
    this.descent = false,
  });

  final TowerKiller killer;
  final String hint;
  final bool descent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = towerRecapWordsOf(ref, killer, hint, descent: descent);
    final paper = towerEndText(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (w.blows.isNotEmpty) ...[
          Text(
            tr(ref, 'tower_recap_blows').toUpperCase(),
            style: paper.labelSmall?.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: 3),
          _Blows(blows: w.blows, style: paper.bodyMedium!, last: inkRed),
        ],
        const SizedBox(height: 4),
        Text(w.potions, style: paper.bodySmall),
      ],
    );
  }
}
