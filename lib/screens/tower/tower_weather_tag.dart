// The weather before the fight (rules 13, switched on by the climb's own
// flag): under the foes, a tag with the floor's sky and what it does to the
// hits ("Rain · Fire −30% · Water +20% · Lightning +20%"); a tap reads the
// sentence. A storm floor's storm is certain, so a red tag names it. Nothing
// when the climb plays no weather, or the sky changes nothing (a clear day).
import '../../widgets/tap_notice.dart' show tipStay;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/enemy_intent.dart' show elementLabel;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_weather.dart'
    show TowerFightWeather, towerFloorWeatherOf;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import 'ink/ink_kit.dart';
import 'tower_discovery.dart';
import 'tower_vica.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;

/// The tag line of [weather]: 'Rain · Fire −30% · Water +20%'.
String towerWeatherLine(WidgetRef ref, TowerFightWeather weather) {
  final language = ref.watch(appLanguageProvider);
  return [
    tr(ref, 'weather_${weather.sky.kind.name}'),
    for (final (element, pct) in weather.effects.elementTags)
      '${elementLabel(element, language)} ${pct > 0 ? '+' : '−'}${pct.abs()}%',
  ].join(' · ');
}

class TowerWeatherTags extends ConsumerWidget {
  const TowerWeatherTags({super.key, required this.run, required this.data});

  final TowerRun run;
  final TowerData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = towerFloorWeatherOf(run, data);
    if (weather == null) return const SizedBox.shrink();
    final effectKey = weather.effects.effectKey;
    final storm = weather.stormCertain ? weather.anomaly : null;
    if (effectKey == null && storm == null) return const SizedBox.shrink();
    final name = storm == null ? null : tr(ref, 'anomaly_${storm.anomaly.id}');
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          if (effectKey != null)
            TowerVicaTarget(
              id: 'weather',
              child: _Tapped(
                key: const Key('tower_weather_tag'),
                message: weather.effects.fill(tr(ref, effectKey)),
                child: towerTagBehind(
                  InkTag(
                    towerShows(ref, 'weather')
                        ? towerWeatherLine(ref, weather)
                        : tr(ref, 'weather_${weather.sky.kind.name}'),
                  ),
                ),
              ),
            ),
          if (name != null)
            _Tapped(
              key: const Key('tower_storm_tag'),
              message: tr(ref, 'anomaly_omen_storm').replaceAll('{name}', name),
              child: towerTagBehind(InkTag(name, red: true)),
            ),
        ],
      ),
    );
  }
}

/// A tag the season's leaves and petals fall behind, not over.
Widget towerTagBehind(Widget tag) =>
    InkSeasonBehind(minWidth: 0, tight: true, child: tag);

/// A tag whose tap reads its sentence.
class _Tapped extends StatelessWidget {
  const _Tapped({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label: message,
        child: Tooltip(
          message: message,
          triggerMode: TooltipTriggerMode.tap,
          showDuration: tipStay(const Duration(seconds: 6)),
          child: child,
        ),
      );
}
