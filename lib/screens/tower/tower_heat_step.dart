// The Tower's Heat step (v2.10.138, the user's one-choice rule): a new climb
// asks its Heat on a screen of its own, not on the door. Two tabs: the ladder
// (the plain climb and the open levels) and à la carte (2 or 3 of the five
// rules, once a win at Smoke or more has opened it). One Climb button answers
// the step with the climb's Heat (TowerRun.heat) or backs out with null.
import 'descent_words.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_discovery.dart' show TowerFeature;
import '../../data/tower/tower_heat_carte.dart';
import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_tables.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/fit_title.dart';
import '../../widgets/pixel_glyph.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_backdrop.dart';
import 'tower_heat_view.dart';
import 'tower_discovery.dart';
import 'tower_look.dart';
import 'tower_vica.dart';

/// The Heat step, in the Tower's night theme; pops with the Heat chosen.
class TowerHeatStepScreen extends StatelessWidget {
  const TowerHeatStepScreen({
    super.key,
    required this.progress,
    this.descent = false,
  });

  final TowerProgress progress;

  /// The Heat of a Green Descent: its words (#1760).
  final bool descent;

  @override
  Widget build(BuildContext context) => TowerNight(
        child: _HeatStepBody(progress: progress, descent: descent),
      );
}

class _HeatStepBody extends ConsumerStatefulWidget {
  const _HeatStepBody({required this.progress, this.descent = false});

  final bool descent;

  final TowerProgress progress;

  @override
  ConsumerState<_HeatStepBody> createState() => _HeatStepState();
}

class _HeatStepState extends ConsumerState<_HeatStepBody> {
  bool _carteTab = false;
  late int _ladder = widget.progress.heatOpen;
  final Set<TowerHeatRule> _picks = {};

  bool get _carteOpen => towerCarteOpen(widget.progress);

  /// The Heat this step would answer now, or null (à la carte, too few or
  /// too many picks).
  int? get _heat => _carteTab ? towerCarteHeatOf(_picks) : _ladder;

  String _marksText(double factor) {
    var s = factor.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    if (ref.read(appLanguageProvider) == AppLanguage.fr) {
      s = s.replaceAll('.', ',');
    }
    return s;
  }

  Widget _tab(
    ThemeData theme,
    String key,
    String label,
    bool on,
    VoidCallback onTap, {
    bool locked = false,
  }) {
    return Expanded(
      child: InkWell(
        key: Key(key),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(towerSeamRadius),
            color: on ? inkRed : inkBlack,
            border: Border.all(color: on ? inkRed : inkGrey, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (locked) ...[
                const Icon(
                  Icons.lock_outline,
                  size: IconSize.s16,
                  color: inkGrey,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFamily: InkFonts.display,
                      color: locked ? inkGrey : inkPaper,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ruleRow(ThemeData theme, TowerHeatRule rule) {
    final on = _picks.contains(rule);
    final full = !on && _picks.length >= towerCartePicksMax;
    final level = towerHeatLevelOf(rule.level)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Opacity(
        opacity: full ? .45 : 1,
        child: InkWell(
          key: Key('tower_carte_${rule.name}'),
          onTap: full
              ? null
              : () => setState(() {
                    on ? _picks.remove(rule) : _picks.add(rule);
                  }),
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(towerSeamRadius),
              color: inkBlack,
              border: Border.all(
                color: on ? towerHeatEmber : inkGrey,
                width: on ? 2.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36,
                  child: Icon(
                    on ? Icons.check_box : Icons.check_box_outline_blank,
                    size: IconSize.s24,
                    color: on ? towerHeatEmber : inkPaper,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              tr(ref, level.nameKey),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontFamily: InkFonts.display,
                                color: inkPaper,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const PixelGlyph(
                            PixelGlyphs.towerHeat,
                            size: IconSize.s16,
                          ),
                        ],
                      ),
                      Text(
                        tr(ref, level.lineKey),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: inkPaper,
                        ),
                      ),
                      Text(
                        tr(
                          ref,
                          'tower_carte_weight',
                        ).replaceAll('{n}', '${(rule.weight * 100).round()}'),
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
      ),
    );
  }

  List<Widget> _carte(ThemeData theme) {
    if (!_carteOpen) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            tr(
              ref,
              towerKeyFor('tower_carte_locked', descent: widget.descent),
            ).replaceAll(
              '{heat}',
              towerHeatName(ref, towerCarteOpenHeat, descent: widget.descent),
            ),
            key: const Key('tower_carte_locked'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: inkGrey),
          ),
        ),
      ];
    }
    final key = towerCarteHeatOf(_picks);
    final progress = widget.progress;
    final recordKey = key == null ? null : towerCarteKey(key);
    return [
      for (final rule in TowerHeatRule.values) _ruleRow(theme, rule),
      const SizedBox(height: 6),
      Text(
        key == null
            ? tr(ref, 'tower_carte_hint')
            : tr(
                ref,
                'tower_carte_marks',
              ).replaceAll('{n}', _marksText(towerCarteMarksFactor(_picks))),
        key: const Key('tower_carte_footer'),
        style: theme.textTheme.titleSmall?.copyWith(
          fontFamily: InkFonts.display,
          color: inkPaper,
        ),
      ),
      if (recordKey != null && (progress.carteBest[recordKey] ?? 0) > 0) ...[
        const SizedBox(height: 4),
        Text(
          [
            tr(
              ref,
              'tower_carte_best',
            ).replaceAll('{n}', '${progress.carteBest[recordKey]}'),
            if (progress.carteWon.contains(recordKey))
              tr(ref, 'tower_carte_won'),
          ].join(' · '),
          key: const Key('tower_carte_record'),
          style: theme.textTheme.bodySmall?.copyWith(color: inkGrey),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = widget.progress;
    final heat = _heat;
    // Vica says the Heat the first time it is there to pick (2.10.416).
    if (towerDiscoveryOn &&
        towerLockOpen(TowerFeature.heat, progress) &&
        ref.watch(towerDiscoveryProvider.select((d) => d.loaded))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(towerDiscoveryProvider.notifier).reach('heat');
      });
    }
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: FitTitle(tr(ref, 'tower_heat_step_title')),
            actions: const [FeedbackSlot()],
          ),
          body: TowerBackdrop(
            floor: 1,
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      children: [
                        Row(
                          children: [
                            _tab(
                              theme,
                              'tower_heat_tab_ladder',
                              tr(ref, 'tower_heat_tab_ladder'),
                              !_carteTab,
                              () => setState(() => _carteTab = false),
                            ),
                            const SizedBox(width: 8),
                            _tab(
                              theme,
                              'tower_heat_tab_carte',
                              tr(ref, 'tower_heat_tab_carte'),
                              _carteTab,
                              () => setState(() => _carteTab = true),
                              locked: !_carteOpen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_carteTab)
                          ..._carte(theme)
                        else ...[
                          if (progress.heatWonBy.values.any((h) => h >= 0)) ...[
                            TowerHeatRecord(wonBy: progress.heatWonBy),
                            const SizedBox(height: 10),
                          ],
                          TowerVicaTarget(
                            id: 'heat',
                            child: TowerHeatPicker(
                              open: progress.heatOpen,
                              selected: _ladder,
                              descent: widget.descent,
                              onChanged: (h) => setState(() => _ladder = h),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: InkButton(
                      buttonKey: const Key('tower_heat_climb'),
                      primary: true,
                      height: 46,
                      label: tr(
                        ref,
                        towerKeyFor('tower_climb', descent: widget.descent),
                      ),
                      onPressed: heat == null
                          ? null
                          : () => Navigator.of(context).pop(heat),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned.fill(child: TowerVicaGuide(ids: towerVicaHeatIds)),
      ],
    );
  }
}
