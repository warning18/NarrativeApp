// What a Green Descent stop's choice does, and what it did (2.10.451, #1761):
// an effect line under each choice's button, before it is taken, and an
// outcome line under the stop's result, in plain words with the health
// change (the page shows no health). Narrative's words
// (descent_<stem>_effect_<n>, _outcome_<n>, _outcome_pass_<n> /
// _outcome_fail_<n> after a check, _outcome_fed_0 / _outcome_hexed_0 for the
// fig), the figures read from Core's constants (descent_stops.dart), never
// typed. Small widgets, so another scene (the bonfire) can reuse them. No
// rule here.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/descent_stops.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import 'ink/ink_palette.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;

/// Whether the lines that promise a Hex's effect show (the inscription's
/// failed reading, the fig's hex). A Hex does nothing in a
/// descent until #1757 is fixed: until then those lines are left out, and
/// only this switch turns them on.
const bool descentHexWordsOn = false;

/// The lines that speak of a Hex (left out while [descentHexWordsOn] is off).
const Set<String> _hexKeys = {
  'descent_inscription_outcome_fail_0',
  'descent_fig_fruit_outcome_hexed_0',
};

int _pct(double share) => (share * 100).round();

/// The figures a stop's line reads: `{n}` (a percentage or a count) and
/// `{d}` (the seed's depths), by stem and choice.
Map<String, String> _figures(String stem, int option, {bool? passed}) {
  final n = switch ((stem, option)) {
    ('rest', 0) => _pct(descentRestHeal),
    ('lost_path', 1) => _pct(descentLostPathCost),
    ('collapse', 0) => _pct(descentCollapseFailCost),
    ('collapse', 1) => _pct(descentCollapseFallCost),
    ('fig_fruit', 0) => _pct(descentFigHeal),
    ('bridge', 0) => _pct(descentBridgeFailCost),
    ('den', 1) => descentHoardCoins,
    ('camp', 1) => descentCampPotions,
    ('pool', 0) => _pct(descentPoolHeal),
    ('seed', 0) => descentSeedCoins,
    ('diary', 0) => _pct(descentDiaryHeal),
    ('diary', 1) => descentDiaryCoins,
    _ => null,
  };
  return {
    if (n != null) '{n}': '$n',
    if (stem == 'seed') '{d}': '$descentSeedDepths',
  };
}

String? _line(AppLanguage language, String key, Map<String, String> fill) {
  if (!descentHexWordsOn && _hexKeys.contains(key)) return null;
  var text = trFor(language, key);
  if (text == key) return null;
  for (final MapEntry(:key, :value) in fill.entries) {
    text = text.replaceAll(key, value);
  }
  return text;
}

/// The choices that heal and do nothing else: at full health they say so
/// instead of a share that would give nothing (#1946). The fig's own line
/// promises no figure, only its outcome does.
bool _healsOnly(String stem, int option) =>
    option == 0 && const {'rest', 'pool', 'diary'}.contains(stem);

const String _fullKey = 'tower_door_figure_rest_full';

/// What choice [option] of the stop [stem] does, said before it is taken;
/// null when the stop has no such line (or it waits for #1757). [healthFull]:
/// the hero has nothing to heal.
String? descentEffectLine(
  AppLanguage language,
  String stem,
  int option, {
  bool healthFull = false,
}) =>
    healthFull && _healsOnly(stem, option)
        ? trFor(language, _fullKey)
        : _line(
            language, 'descent_${stem}_effect_$option', _figures(stem, option));

/// What choice [option] of the stop [stem] did: [passed] after a check,
/// [hexed] for the fig, [stat] the ability a train or a read gave (its
/// skills.json name, e.g. `strength`). Null when the result says it all
/// (the trader, the treasure) or the line waits for #1757. [healthFull]: the
/// hero had nothing to heal when choosing.
String? descentOutcomeLine(
  AppLanguage language,
  String stem,
  int option, {
  bool? passed,
  bool hexed = false,
  String? stat,
  bool healthFull = false,
}) {
  if (healthFull &&
      (_healsOnly(stem, option) ||
          (stem == 'fig_fruit' && option == 0 && !hexed))) {
    return trFor(language, _fullKey);
  }
  final key = switch ((stem, option, passed)) {
    ('fig_fruit', 0, _) => hexed
        ? 'descent_fig_fruit_outcome_hexed_0'
        : 'descent_fig_fruit_outcome_fed_0',
    (_, _, final bool p) =>
      'descent_${stem}_outcome_${p ? 'pass' : 'fail'}_$option',
    _ => 'descent_${stem}_outcome_$option',
  };
  return _line(language, key, {
    ..._figures(stem, option, passed: passed),
    if (stat != null) '{stat}': trFor(language, abilityAbbrevKey(stat)),
  });
}

/// The effect line's size: 12 pt or more (the manager's floor for 451).
const double descentEffectFontSize = 13;

/// The effect line under a choice's button: what the player decides on, in
/// paper white on a calm dark ground, the season's leaves behind it.
class DescentStopEffect extends StatelessWidget {
  const DescentStopEffect(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        // A calm dark ground under the words, the width of the button above:
        // they read over the moss, the hand and the stairs (451's board).
        child: InkSeasonBehind(
          minWidth: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: inkBlack.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: inkPaper.withValues(alpha: 0.9),
                      fontSize: descentEffectFontSize,
                      height: 1.3,
                    ),
              ),
            ),
          ),
        ),
      );
}

/// The outcome line under a stop's result: what changed, in plain words.
class DescentStopOutcome extends ConsumerWidget {
  const DescentStopOutcome(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkSeasonBehind(
        minWidth: 0,
        tight: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: inkGold, fontWeight: FontWeight.w700, height: 1.25),
        ),
      );
}
