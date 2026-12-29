// The Tower's Heat in the ink (v2.9.1, UX-2): the door's picker, the chip on
// a floor with its curse list, and the end screen's lines. Rules, names and
// words are Core's and Narrative's (towerHeatLevels, tower_heat_* strings);
// this file only draws them. Paper and ink, one spot of colour: the picked
// level's ring and the chip's line take the level's flame colour, never red.
import 'descent_words.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_tables.dart';
import '../../gamedata/db_schema.dart' show professionsSchema;
import '../../providers/game_db_providers.dart' show localizedDbProvider;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/pixel_glyph.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import '../../data/tower/tower_calling_name.dart';
import '../../widgets/ink_popup.dart';

/// Ashen Ink's `ember` (the picked level's ring and the chip's line, levels 1
/// to 4) and `ash` (the last level); the plain climb stays grey. Never red.
const Color towerHeatEmber = Color(0xFFE0762B);
const Color _ember = towerHeatEmber;
const Color _ash = Color(0xFF8A8478);

/// The Ashen Ink corner of panels, rows, chips and tabs (`radius-seam`, 4 px).
const double towerSeamRadius = 4;

Color _towerHeatColor(int heat) => heat <= 0
    ? inkGrey
    : heat >= towerHeatMax
        ? _ash
        : _ember;

/// A level's name; the plain climb for 0.
String towerHeatName(WidgetRef ref, int heat, {bool descent = false}) =>
    towerIsCarte(heat)
        // À la carte: the rules picked, "Smoke + Ash".
        ? [
            for (final level in towerHeatLevels)
              if (towerHeatHas(heat, level.heat)) tr(ref, level.nameKey),
          ].join(' + ')
        : tr(
            ref,
            towerHeatLevelOf(heat)?.nameKey ??
                towerKeyFor(towerHeatPlainKey, descent: descent),
          );

String _towerHeatLine(WidgetRef ref, int heat, {bool descent = false}) => tr(
      ref,
      towerKeyFor(
        towerHeatLevelOf(heat)?.lineKey ?? towerHeatPlainLineKey,
        descent: descent,
      ),
    );

/// "1.25", "1.5", "2": no trailing zero (the French comma comes from the
/// reader's language).
String towerHeatMarksText(WidgetRef ref, int heat) {
  final f = towerHeatMarksFactor(heat);
  var s = f.toStringAsFixed(2);
  s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return ref.read(appLanguageProvider) == AppLanguage.fr
      ? s.replaceAll('.', ',')
      : s;
}

String _towerHeatMarksLine(WidgetRef ref, int heat) => tr(
      ref,
      'tower_heat_marks',
    ).replaceAll('{n}', towerHeatMarksText(ref, heat));

Widget _flames(int n, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < n; i++)
          const PixelGlyph(PixelGlyphs.towerHeat, size: IconSize.s24),
      ],
    );

/// The door's picker: the plain climb and the open levels, one row each (its
/// flames, name, marks, and its curse in one line), the next one locked.
/// Hide it while nothing is open (`open` 0).
class TowerHeatPicker extends ConsumerWidget {
  const TowerHeatPicker({
    super.key,
    required this.open,
    required this.selected,
    required this.onChanged,
    this.descent = false,
  });

  /// Chosen for a Green Descent: its words (#1760).
  final bool descent;

  /// The highest level a new run may take (TowerProgress.heatOpen).
  final int open;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var h = 0; h <= towerHeatMax; h++)
          if (h <= open + 1) _row(context, ref, theme, h),
      ],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, ThemeData theme, int h) {
    final locked = h > open;
    final on = h == selected && !locked;
    final ink = locked ? inkGrey : inkPaper;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        key: Key('tower_heat_$h'),
        onTap: locked ? null : () => onChanged(h),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(towerSeamRadius),
            color: inkBlack,
            border: Border.all(
              color: on ? _towerHeatColor(h) : (locked ? inkSlate : inkGrey),
              width: on ? 2.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 88,
                child: locked
                    ? Icon(Icons.lock_outline, size: IconSize.s16, color: ink)
                    : h == 0
                        ? Icon(
                            Icons.horizontal_rule,
                            size: IconSize.s16,
                            color: ink,
                          )
                        // Up to four 24 px flames in 88 px: they shrink to fit.
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child:
                                _flames(h, on ? _towerHeatColor(h) : inkPaper),
                          ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      towerHeatName(ref, h, descent: descent),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFamily: InkFonts.display,
                        color: ink,
                      ),
                    ),
                    Text(
                      locked
                          ? tr(
                              ref,
                              towerKeyFor(
                                'tower_heat_locked',
                                descent: descent,
                              ),
                            ).replaceAll(
                              '{heat}',
                              towerHeatName(ref, h - 1, descent: descent),
                            )
                          : _towerHeatLine(ref, h, descent: descent),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: locked ? inkGrey : inkPaper,
                      ),
                    ),
                    if (h > 0 && !locked)
                      Text(
                        _towerHeatMarksLine(ref, h),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: InkFonts.prose,
                          color: inkGrey,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The best Heat each calling has won (TowerProgress.heatWonBy), one chip a
/// calling that has a win: its name and the level's. The levels a new climb
/// may take stay account-wide (the picker above). Nothing while no calling
/// has won.
class TowerHeatRecord extends ConsumerWidget {
  const TowerHeatRecord({super.key, required this.wonBy});

  /// Calling id to the highest Heat won with it (a calling with no win is
  /// absent or below 0).
  final Map<String, int> wonBy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = [
      for (final e in wonBy.entries)
        if (e.value >= 0) e,
    ]..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final professions =
        ref.watch(localizedDbProvider(professionsSchema)).value ?? const {};
    // The calling's name as the Tower says it (tower_calling_name.dart).
    String name(String id) => towerCallingNameIn(professions, id);
    return Column(
      key: const Key('tower_heat_record'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(ref, 'tower_heat_by_calling'),
          style: theme.textTheme.labelMedium?.copyWith(color: inkGrey),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final e in entries)
              Container(
                key: Key('tower_heat_record_${e.key}'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(towerSeamRadius),
                  color: inkBlack,
                  border: Border.all(
                    color: _towerHeatColor(e.value),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (e.value > 0) ...[
                      const PixelGlyph(
                        PixelGlyphs.towerHeat,
                        size: IconSize.s16,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        '${name(e.key)} · ${towerHeatName(ref, e.value)}',
                        style: theme.textTheme.labelLarge?.copyWith(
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
    );
  }
}

/// The chip under a floor's number: the level's flame and name, in its colour
/// line; it opens the curse list.
class TowerHeatChip extends ConsumerWidget {
  const TowerHeatChip({super.key, required this.heat, this.fever = false});

  final int heat;

  /// A Green Descent's run: the chip says Fever, not the Heat's name.
  final bool fever;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        key: const Key('tower_heat_chip'),
        onTap: () => _showTowerHeatCurses(context, ref, heat),
        child: Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(towerSeamRadius),
            color: inkBlack,
            border: Border.all(color: _towerHeatColor(heat), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PixelGlyph(PixelGlyphs.towerHeat, size: IconSize.s24),
              const SizedBox(width: 4),
              Text(
                fever
                    ? '${tr(ref, 'descent_fever')} $heat'
                    : towerHeatName(ref, heat),
                style: theme.textTheme.labelLarge?.copyWith(color: inkPaper),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every curse in force at [heat], the newest tagged.
Future<void> _showTowerHeatCurses(
  BuildContext context,
  WidgetRef ref,
  int heat,
) =>
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final rows = towerHeatCursesOf(heat);
        final frame = InkPopupBorder(pixel: inkPopupPixel(ctx));
        return Dialog(
          backgroundColor: inkPopupFill,
          shape: frame,
          child: Padding(
            // The text keeps clear of the frame's ring.
            padding: EdgeInsets.symmetric(
              horizontal: frame.inset + 6,
              vertical: frame.inset + 4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(ref, 'tower_heat_curses_title'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: InkFonts.display,
                    color: inkPaper,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final l in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      tr(ref, l.nameKey),
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontFamily: InkFonts.display,
                                        color: inkPaper,
                                      ),
                                    ),
                                    if (l == rows.last) ...[
                                      const SizedBox(width: 8),
                                      InkTag(tr(ref, 'tower_heat_curse_new')),
                                    ],
                                  ],
                                ),
                                Text(
                                  tr(ref, l.lineKey),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: inkPaper,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // It only closes: a flat line, clear of the frame.
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const Key('tower_heat_curses_close'),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(tr(ref, 'tower_continue')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

/// The end screen's Heat lines (on paper): the level and its marks, the level
/// opened by a win, or Ash conquered.
class TowerHeatEndLines extends ConsumerWidget {
  const TowerHeatEndLines({
    super.key,
    required this.heat,
    required this.openedNew,
    this.won = false,
  });

  final int heat;

  /// A level opened by this win (run.heat > the record's heatWon before).
  final bool openedNew;
  final bool won;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (heat <= 0 && !openedNew) return const SizedBox.shrink();
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: inkPaper, fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (heat > 0)
          Text(
            tr(ref, 'tower_heat_end')
                .replaceAll('{heat}', towerHeatName(ref, heat))
                .replaceAll('{n}', towerHeatMarksText(ref, heat)),
            key: const Key('tower_end_heat'),
            style: style,
          ),
        if (won && openedNew && heat < towerHeatMax)
          Text(
            tr(
              ref,
              'tower_heat_opened',
            ).replaceAll('{heat}', towerHeatName(ref, heat + 1)),
            key: const Key('tower_end_heat_opened'),
            style: style,
          ),
        if (won && heat >= towerHeatMax)
          Text(
            tr(ref, 'tower_heat_ash_done'),
            key: const Key('tower_end_heat_ash'),
            style: style,
          ),
      ],
    );
  }
}
