// The fight's effects, in words (562, the user's request through the
// manager, 30 December 2026):
// - [FightEffectsPanel]: a tap on a plate shows only what acts on that
//   fighter now (icon, name, its figure, the turns left), "No effect" when
//   nothing does;
// - [FightGlossary]: the (i) button beside the note opens every effect a
//   player can meet in a Tower or Descent fight (Core's list, section 9 of
//   docs/proposals/fight-effects-rules.md), those in play on top, then short
//   groups; a tap opens the detail, Back returns to the same place.
// Words are Narrative's (glossary_* strings); figures come from the live
// rules through [GlossaryScope.figures], never typed.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/palette.dart' show Palette;
import '../tower/ink/ink_palette.dart'
    show inkGold, inkGrey, inkIce, inkPaper, inkPoison;
import 'fight_page_style.dart' show fxAffliction, fxGuard, fxWindUp;

/// The glossary's groups, in the order they are listed.
enum GlossaryGroup { harmful, elements, helpful, yours, sky, foes }

/// One effect of the glossary: its id (its strings are `glossary_<id>`,
/// `glossary_<id>_line`, `glossary_<id>_detail`), its sign and its group.
class GlossaryItem {
  const GlossaryItem(this.id, this.icon, this.color, this.group);

  final String id;
  final IconData icon;
  final Color color;
  final GlossaryGroup group;
}

const _red = Palette.warnRed;

/// Every effect a player can meet in a Tower or Descent fight (Core's
/// section 9). The callings' gauges and the oaths are filtered to the
/// player's own by [GlossaryScope].
const List<GlossaryItem> glossaryItems = [
  GlossaryItem(
      'poison', Icons.science_outlined, inkPoison, GlossaryGroup.harmful),
  GlossaryItem(
      'burn', Icons.local_fire_department, fxAffliction, GlossaryGroup.harmful),
  GlossaryItem('stun', Icons.flash_off, fxWindUp, GlossaryGroup.harmful),
  GlossaryItem('weaken', Icons.trending_down, Colors.purpleAccent,
      GlossaryGroup.harmful),
  GlossaryItem('frozen', Icons.severe_cold, inkIce, GlossaryGroup.harmful),
  GlossaryItem('shrugged', Icons.restart_alt, inkGrey, GlossaryGroup.harmful),
  GlossaryItem('chill', Icons.ac_unit, inkIce, GlossaryGroup.elements),
  GlossaryItem('charge', Icons.bolt, fxWindUp, GlossaryGroup.elements),
  GlossaryItem(
      'shocked', Icons.electric_bolt, fxWindUp, GlossaryGroup.elements),
  GlossaryItem('conduct', Icons.cable, inkIce, GlossaryGroup.elements),
  GlossaryItem(
      'shatter', Icons.broken_image_outlined, inkIce, GlossaryGroup.elements),
  GlossaryItem(
      'firestorm', Icons.whatshot, fxAffliction, GlossaryGroup.elements),
  GlossaryItem('freeze', Icons.severe_cold, inkIce, GlossaryGroup.elements),
  GlossaryItem('sandblast', Icons.grain, inkGold, GlossaryGroup.elements),
  GlossaryItem('eclipse', Icons.brightness_3, inkPaper, GlossaryGroup.elements),
  GlossaryItem('momentum', Icons.double_arrow, inkGold, GlossaryGroup.helpful),
  GlossaryItem('block', Icons.shield, fxGuard, GlossaryGroup.helpful),
  GlossaryItem('armour_meter', Icons.security, fxGuard, GlossaryGroup.helpful),
  GlossaryItem('fury', Icons.local_fire_department, _red, GlossaryGroup.yours),
  GlossaryItem('edge', Icons.content_cut, inkPaper, GlossaryGroup.yours),
  GlossaryItem('aim', Icons.gps_fixed, inkGold, GlossaryGroup.yours),
  GlossaryItem('ink', Icons.water_drop, inkIce, GlossaryGroup.yours),
  GlossaryItem('brittle_page', Icons.auto_stories, inkIce, GlossaryGroup.yours),
  GlossaryItem('watchfire', Icons.fireplace, fxAffliction, GlossaryGroup.yours),
  GlossaryItem('oath_dominion', Icons.flag, inkGold, GlossaryGroup.yours),
  GlossaryItem('oath_vigil', Icons.flag, inkGold, GlossaryGroup.yours),
  GlossaryItem('oath_compact', Icons.flag, inkGold, GlossaryGroup.yours),
  GlossaryItem('oath_mire', Icons.flag, inkGold, GlossaryGroup.yours),
  GlossaryItem('oath_crows', Icons.flag, inkGold, GlossaryGroup.yours),
  GlossaryItem(
      'sky_rain', Icons.water_drop_outlined, inkIce, GlossaryGroup.sky),
  GlossaryItem('sky_fog', Icons.cloud, inkGrey, GlossaryGroup.sky),
  GlossaryItem('sky_dust', Icons.blur_on, inkGold, GlossaryGroup.sky),
  GlossaryItem('sky_ash', Icons.grain, inkGrey, GlossaryGroup.sky),
  GlossaryItem('sky_snow', Icons.ac_unit, inkPaper, GlossaryGroup.sky),
  GlossaryItem(
      'storm_thunder', Icons.thunderstorm, fxWindUp, GlossaryGroup.sky),
  GlossaryItem('storm_sand', Icons.storm, inkGold, GlossaryGroup.sky),
  GlossaryItem('ground_ambush', Icons.visibility_off, _red, GlossaryGroup.sky),
  GlossaryItem('ground_dark', Icons.dark_mode, inkGrey, GlossaryGroup.sky),
  GlossaryItem('ground_cramped', Icons.compress, inkGrey, GlossaryGroup.sky),
  GlossaryItem('ground_high', Icons.terrain, fxGuard, GlossaryGroup.sky),
  GlossaryItem(
      'ground_shrine', Icons.temple_buddhist, inkGold, GlossaryGroup.sky),
  GlossaryItem('windup', Icons.hourglass_top, fxWindUp, GlossaryGroup.foes),
  GlossaryItem('guard', Icons.shield, fxGuard, GlossaryGroup.foes),
  GlossaryItem('rally', Icons.campaign, _red, GlossaryGroup.foes),
  GlossaryItem('tamper', Icons.casino_outlined, inkPoison, GlossaryGroup.foes),
  GlossaryItem(
      'venomous', Icons.science_outlined, inkPoison, GlossaryGroup.foes),
  GlossaryItem('armoured', Icons.security, inkGrey, GlossaryGroup.foes),
  GlossaryItem('skittish', Icons.directions_run, inkGrey, GlossaryGroup.foes),
  GlossaryItem('frenzied', Icons.mood_bad, _red, GlossaryGroup.foes),
  GlossaryItem('pack_leader', Icons.groups, inkGold, GlossaryGroup.foes),
  GlossaryItem('squad_roles', Icons.diversity_3, inkGrey, GlossaryGroup.foes),
  GlossaryItem('responses', Icons.reply, _red, GlossaryGroup.foes),
  GlossaryItem('elite', Icons.star, inkGold, GlossaryGroup.foes),
  GlossaryItem(
      'boss_phase', Icons.change_circle_outlined, _red, GlossaryGroup.foes),
  GlossaryItem('kind_beast', Icons.pets, inkGrey, GlossaryGroup.foes),
  GlossaryItem('kind_undead', Icons.sentiment_very_dissatisfied, inkGrey,
      GlossaryGroup.foes),
  GlossaryItem('tide', Icons.waves, inkIce, GlossaryGroup.foes),
  GlossaryItem('execute', Icons.close, _red, GlossaryGroup.foes),
];

/// Each calling's gauge entries.
const Map<String, List<String>> glossaryCallingGauges = {
  'warrior': ['fury'],
  'rogue': ['edge'],
  'ranger': ['aim'],
  'mage': ['ink', 'brittle_page'],
  'cleric': ['watchfire'],
};

/// Who reads the glossary: the player's calling and sworn clan (one gauge,
/// one oath), what is in play now, and the live figures ({n}, {a}, {b}) by
/// entry id.
class GlossaryScope {
  const GlossaryScope({
    this.calling,
    this.oath,
    this.inPlay = const {},
    this.figures = const {},
    this.descent = false,
  });

  /// A Descent fight: the entries that count floors say depths.
  final bool descent;

  /// The entries with a Descent wording of their own.
  static const Set<String> descentWorded = {'oath_dominion', 'oath_vigil'};

  /// The key of [id]'s detail for this fight.
  String detailKey(String id) => descent && descentWorded.contains(id)
      ? 'glossary_${id}_detail_descent'
      : 'glossary_${id}_detail';

  final String? calling;
  final String? oath;
  final Set<String> inPlay;
  final Map<String, Map<String, String>> figures;

  /// The entries this player can meet, in the list's order.
  List<GlossaryItem> get items => [
        for (final i in glossaryItems)
          if (_mine(i.id)) i,
      ];

  bool _mine(String id) {
    if (id.startsWith('oath_')) return oath != null && id == 'oath_$oath';
    final gauges = glossaryCallingGauges.values.expand((g) => g);
    if (gauges.contains(id)) {
      return calling != null &&
          (glossaryCallingGauges[calling] ?? const []).contains(id);
    }
    return true;
  }

  String fill(String id, String text) {
    var t = text;
    for (final MapEntry(:key, :value) in (figures[id] ?? const {}).entries) {
      t = t.replaceAll('{$key}', value);
    }
    return t;
  }
}

/// The glossary: in play on top, then the groups; a tap opens the detail,
/// Back returns to the list where it was.
class FightGlossary extends ConsumerStatefulWidget {
  const FightGlossary({super.key, required this.scope, this.startAt});

  final GlossaryScope scope;

  /// An entry to open at once (a plate panel's row).
  final String? startAt;

  @override
  ConsumerState<FightGlossary> createState() => _FightGlossaryState();
}

class _FightGlossaryState extends ConsumerState<FightGlossary> {
  late String? _open = widget.startAt;

  /// Where the list stood when an entry was opened: Back returns there.
  double _offset = 0;

  ScrollPosition? get _scroll => Scrollable.maybeOf(context)?.position;

  void _openEntry(String id) {
    _offset = _scroll?.pixels ?? 0;
    setState(() => _open = id);
    // The detail opens at its top, its Back in sight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = _scroll;
      if (mounted && s != null && s.hasContentDimensions) s.jumpTo(0);
    });
  }

  void _back() {
    setState(() => _open = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = _scroll;
      if (mounted && s != null && s.hasContentDimensions) {
        s.jumpTo(_offset.clamp(s.minScrollExtent, s.maxScrollExtent));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null) {
      final item = glossaryItems.firstWhere((i) => i.id == open);
      return _GlossaryDetail(
        item: item,
        scope: widget.scope,
        inPlay: widget.scope.inPlay.contains(item.id),
        onBack: _back,
      );
    }
    final items = widget.scope.items;
    final inPlay = [
      for (final i in items)
        if (widget.scope.inPlay.contains(i.id)) i
    ];
    final theme = Theme.of(context);
    Widget heading(String key) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
          child: Text(tr(ref, key).toUpperCase(),
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: Palette.seamLight, letterSpacing: 1.2)),
        );
    // A column: the sheet around it scrolls (the strip's sheet does).
    return Padding(
      key: const Key('fight_glossary'),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr(ref, 'glossary_title'), style: theme.textTheme.titleMedium),
          if (inPlay.isNotEmpty) ...[
            heading('glossary_in_play'),
            for (final i in inPlay) _row(i, lit: true),
          ],
          for (final g in GlossaryGroup.values)
            if (items.any((i) =>
                i.group == g && !widget.scope.inPlay.contains(i.id))) ...[
              heading('glossary_${g.name}'),
              for (final i in items)
                if (i.group == g && !widget.scope.inPlay.contains(i.id))
                  _row(i),
            ],
        ],
      ),
    );
  }

  Widget _row(GlossaryItem i, {bool lit = false}) => GlossaryRow(
        key: Key('glossary_row_${i.id}'),
        item: i,
        name: tr(ref, 'glossary_${i.id}'),
        line: widget.scope.fill(i.id, tr(ref, 'glossary_${i.id}_line')),
        lit: lit,
        onTap: () => _openEntry(i.id),
      );
}

/// One row of the list: the sign, the name, its line; 48 dp at least.
class GlossaryRow extends StatelessWidget {
  const GlossaryRow({
    super.key,
    required this.item,
    required this.name,
    required this.line,
    required this.onTap,
    this.lit = false,
  });

  final GlossaryItem item;
  final String name, line;
  final bool lit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.apolloOutline,
                border: Border.all(
                    color: lit
                        ? item.color
                        : Palette.seamLight.withValues(alpha: .4),
                    width: lit ? 2 : 1),
              ),
              child: Icon(item.icon, size: IconSize.s16, color: item.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text(line,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontSize: 13, color: Palette.seamLight)),
                  ]),
            ),
            const Icon(Icons.chevron_right,
                size: IconSize.s16, color: Palette.seamLight),
          ]),
        ),
      ),
    );
  }
}

class _GlossaryDetail extends ConsumerWidget {
  const _GlossaryDetail({
    required this.item,
    required this.scope,
    required this.inPlay,
    required this.onBack,
  });

  final GlossaryItem item;
  final GlossaryScope scope;
  final bool inPlay;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      key: Key('glossary_detail_${item.id}'),
      padding: const EdgeInsets.fromLTRB(8, 0, 12, 16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              key: const Key('glossary_back'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, size: IconSize.s16),
              label: Text(tr(ref, 'glossary_back')),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(item.icon, size: IconSize.s24, color: item.color),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(tr(ref, 'glossary_${item.id}'),
                              style: theme.textTheme.titleLarge)),
                    ]),
                    if (inPlay)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(tr(ref, 'glossary_in_play'),
                            style: theme.textTheme.labelMedium
                                ?.copyWith(color: item.color)),
                      ),
                    const SizedBox(height: 8),
                    Text(
                        scope.fill(
                            item.id, tr(ref, 'glossary_${item.id}_line')),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(scope.fill(item.id, tr(ref, scope.detailKey(item.id))),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontSize: 15, height: 1.35)),
                  ]),
            ),
          ]),
    );
  }
}

/// One effect acting on a fighter now, as the plate panel lists it.
class FightEffectRow {
  const FightEffectRow({
    required this.icon,
    required this.color,
    required this.name,
    this.figure,
    this.turns,
    this.line = '',
    this.glossaryId,
    this.badge,
  });

  final IconData icon;

  /// A drawn sign in place of [icon] (the people's sword, the swell's cup),
  /// so the panel shows the same sign as the page.
  final Widget? badge;
  final Color color;
  final String name;

  /// Its real number ("3", "2/3"), or null.
  final String? figure;

  /// The turns left, or null when it lasts (stacks, the fight).
  final int? turns;

  /// What it does now, in one sentence.
  final String line;

  /// Its glossary entry, for the detail.
  final String? glossaryId;
}

/// What acts on one fighter now: one row per effect, "No effect" when none.
/// [footer]: the foe's next move, or the way to the hero's sheet.
class FightEffectsPanel extends ConsumerWidget {
  const FightEffectsPanel({
    super.key,
    required this.name,
    required this.rows,
    this.footer,
    this.onRow,
  });

  final String name;
  final List<FightEffectRow> rows;
  final Widget? footer;
  final void Function(FightEffectRow row)? onRow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      key: const Key('fight_effects_panel'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(tr(ref, 'glossary_none'),
                    key: const Key('fight_effects_none'),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Palette.seamLight)),
              ),
            for (final r in rows)
              InkWell(
                onTap: r.glossaryId == null || onRow == null
                    ? null
                    : () => onRow!(r),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: Palette.apolloOutline,
                                border: Border.all(color: r.color, width: 2)),
                            child: r.badge ??
                                Icon(r.icon,
                                    size: IconSize.s16, color: r.color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // The name and its figure, then the turns
                                  // left: never squeezed side by side.
                                  Wrap(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(r.name,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w700)),
                                        if (r.figure != null)
                                          Text(r.figure!,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                      color: r.color,
                                                      fontWeight:
                                                          FontWeight.w800)),
                                      ]),
                                  if (r.turns != null)
                                    Text(
                                        r.turns == 1
                                            ? tr(ref, 'glossary_turn')
                                            : tr(ref, 'glossary_turns')
                                                .replaceAll(
                                                    '{n}', '${r.turns}'),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                                color: Palette.seamLight)),
                                  if (r.line.isNotEmpty)
                                    Text(r.line,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                                fontSize: 13,
                                                color: Palette.seamLight)),
                                ]),
                          ),
                        ]),
                  ),
                ),
              ),
            if (footer != null) ...[
              const SizedBox(height: 6),
              Divider(
                  height: 2,
                  thickness: 2,
                  color: Palette.seamLight.withValues(alpha: .3)),
              const SizedBox(height: 4),
              footer!,
            ],
          ]),
    );
  }
}
