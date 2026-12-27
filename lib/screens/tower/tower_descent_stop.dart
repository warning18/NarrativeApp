// A stop of the Green Descent (UX-2): the node that is not a fight (a rest, a
// trader, a treasure, one of the ten events) stands as a scene with its
// choices, then what the choice gave, then the way on. It shows Core's stop
// (descent_stops.dart) and Narrative's strings (descent_<id>_title / _scene /
// _choice_<n> / _result_<n>, or _pass_<n> / _fail_<n> for a check); it holds
// no rule.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/descent_map.dart' show descentDepths;
import '../../data/tower/descent_stops.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'descent_stop_lines.dart';
import 'ink/ink_kit.dart';
import 'tower_bonfire.dart' show TowerBonfireInfo;
import 'ink/ink_palette.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;

/// The strings' stem of [view]'s stop: `rest`, `shop`, `treasure` or the
/// event's id.
String descentStopStem(DescentStopView view) => switch (view.kind) {
      DescentStopKind.event => descentEventId(view.event!),
      DescentStopKind.rest => 'rest',
      DescentStopKind.shop => 'shop',
      DescentStopKind.treasure => 'treasure',
    };

/// The key of what choice [option] gave ([passed]: a check's outcome), or
/// null when the stop says nothing of it (the trader and the treasure go
/// straight on).
String? descentStopResultKey(
  AppLanguage language,
  String stem,
  int option, {
  bool? passed,
}) {
  final key = passed == null
      ? 'descent_${stem}_result_$option'
      : 'descent_${stem}_${passed ? 'pass' : 'fail'}_$option';
  return trFor(language, key) == key ? null : key;
}

/// The words keep the season's leaves behind them.
Widget _behind(Widget text) =>
    InkSeasonBehind(minWidth: 0, tight: true, child: text);

class DescentStopScreen extends ConsumerWidget {
  const DescentStopScreen({
    super.key,
    required this.stem,
    required this.depth,
    required this.options,
    this.resultKey,
    this.effects = const [],
    this.outcome,
    this.onChoose,
    this.onContinue,
    this.health,
    this.healthText = '',
  });

  final String stem;
  final int depth;

  /// How many choices the stop offers.
  final int options;

  /// What the choice taken gave (a string key): the screen then shows it with
  /// "Continue" in place of the choices.
  final String? resultKey;

  /// What each choice does, under its button (#1761); null: no line.
  final List<String?> effects;

  /// What the choice taken did, in plain words, under the result (#1761).
  final String? outcome;
  final ValueChanged<int>? onChoose;
  final VoidCallback? onContinue;

  /// The hero's health (0 to 1) and its words, under the depth: a rest is
  /// where one needs it (v2.10.452). Null: no band.
  final double? health;
  final String healthText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return ListView(
      key: const Key('tower_descent_stop'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _behind(
          Text(
            tr(
              ref,
              'descent_depth_of',
            ).replaceAll('{n}', '$depth').replaceAll('{max}', '$descentDepths'),
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 1.2,
              color: inkGrey,
            ),
          ),
        ),
        if (health != null) ...[
          const SizedBox(height: 8),
          TowerBonfireInfo(
            health: health!,
            healthText: healthText,
            healthKey: const Key('tower_descent_health'),
            foes: const [],
          ),
        ],
        const SizedBox(height: 6),
        _behind(
          Text(
            tr(ref, 'descent_${stem}_title'),
            key: const Key('tower_descent_stop_title'),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: InkFonts.display,
              color: inkPaper,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _behind(
          Text(
            tr(ref, 'descent_${stem}_scene'),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              color: inkPaper,
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (resultKey case final key?) ...[
          _behind(
            Text(
              tr(ref, key),
              key: const Key('tower_descent_stop_result'),
              style: theme.textTheme.bodyLarge?.copyWith(color: inkPaper),
            ),
          ),
          if (outcome case final line?) ...[
            const SizedBox(height: 8),
            DescentStopOutcome(
              line,
              key: const Key('tower_descent_stop_outcome'),
            ),
          ],
          const SizedBox(height: 16),
          InkButton(
            buttonKey: const Key('tower_descent_stop_continue'),
            primary: true,
            label: tr(ref, 'descent_stop_continue'),
            onPressed: onContinue,
          ),
        ] else
          for (var i = 0; i < options; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            InkButton(
              buttonKey: Key('tower_descent_stop_choice_$i'),
              primary: i == 0,
              label: tr(ref, 'descent_${stem}_choice_$i'),
              onPressed: onChoose == null ? null : () => onChoose!(i),
            ),
            if (i < effects.length && effects[i] != null)
              DescentStopEffect(
                effects[i]!,
                key: Key('tower_descent_stop_effect_$i'),
              ),
          ],
      ],
    );
  }
}
