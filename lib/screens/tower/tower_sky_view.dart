// The Tower's weather as the player can foresee it (rules 29, the user's go
// of 24 December 2026, Maps' mock-up): on the route, a small sign for the
// sky in force (gold edge) and the next one (paper edge); on the floor's
// sheet, how long the sky holds, what follows, and what it gives and takes.
// Read from tower_sky_news.dart; nothing here sets a number.
import '../../widgets/weather_holes.dart' show NoWeather;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/battlefield_condition.dart';
import '../../data/climate.dart' show WeatherKind;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_sky_news.dart';
import '../../data/weather_effects.dart' show TowerSkyLever;
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/player_session_provider.dart';
import '../../theme/palette.dart' show Palette;
import '../../widgets/ink_popup.dart' show InkPopupFrame;
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../tutorial/guide_tour.dart' show guidePortraitAsset;
import 'ink/ink_palette.dart';

/// Art's 16 px sign of [kind] (storm for a guardian's storm floor).
String towerSkySignAsset(WeatherKind kind, {bool storm = false}) =>
    'assets/visuals/tower_weather/weather_${storm ? 'storm' : kind.name}_16.png';

/// One sign of the route: [kind]'s picture at 1x in a 1 px frame, gold for
/// the sky in force, paper for the next.
class TowerSkySign extends StatelessWidget {
  const TowerSkySign(
    this.kind, {
    super.key,
    this.now = false,
    this.storm = false,
  });

  final WeatherKind kind;
  final bool now;

  /// A guardian's storm: the storm's own sign, edged in the warning red.
  final bool storm;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) => Container(
        width: 20,
        height: 20,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: inkBlack,
          border: Border.all(
            color: storm
                ? Palette.warnRed
                : now
                    ? inkGold
                    : inkPaper,
            width: 1,
          ),
        ),
        child: Image.asset(
          towerSkySignAsset(kind, storm: storm),
          width: 16,
          height: 16,
          filterQuality: FilterQuality.none,
        ),
      );
}

/// The route's sign for [run]: the coming change of sky, at the floor it
/// begins (the sky in force is told on the floor's sheet, its sign in the
/// box). None when the sky holds to the top.
List<(WeatherKind, int, bool)> towerSkySigns(TowerRun run) {
  final spans = towerSkiesAhead(run);
  if (spans.length < 2) return const [];
  return [(spans[1].kind, spans[1].from, false)];
}

/// The floor of the guardian's storm ahead, for its sign on the rail: in the
/// sky in force or the next one, never on the storm's own floor (the hero's
/// head stands there; the sky box says it). Null, no storm ahead.
int? towerStormSignFloor(TowerRun run) {
  final at = towerStormAheadOf(run)?.floor;
  return at == null || at <= run.floor ? null : at;
}

/// The guardian's storm of the sky in force, else of the next one.
TowerStormAhead? towerStormAheadOf(TowerRun run) {
  final spans = towerSkiesAhead(run);
  for (final s in spans.take(2)) {
    if (s.storm != null) return s.storm;
  }
  return null;
}

/// The skies with a row of effects and Narrative's key for it.
const Set<WeatherKind> _skiesTold = {
  WeatherKind.rain,
  WeatherKind.fog,
  WeatherKind.dust,
  WeatherKind.ash,
  WeatherKind.snow,
};

/// The hard skies Vica warns of by the fire (Narrative's pick, approved).
const Set<WeatherKind> towerSkiesVicaWarns = {
  WeatherKind.fog,
  WeatherKind.ash,
  WeatherKind.snow,
};

/// [template]'s `{n}` slots filled in turn with [values], the figures with
/// their sign and % in [figure]'s colour.
List<InlineSpan> _figures(String template, List<int> values, Color figure) {
  final slot = RegExp('[+\u2212]?\\{n\\}(\u00a0?%)?');
  final spans = <InlineSpan>[];
  var at = 0, used = 0;
  for (final m in slot.allMatches(template)) {
    if (m.start > at) {
      spans.add(TextSpan(text: template.substring(at, m.start)));
    }
    final n = used < values.length ? values[used++] : 0;
    spans.add(
      TextSpan(
        text: m.group(0)!.replaceFirst('{n}', '$n'),
        style: TextStyle(color: figure),
      ),
    );
    at = m.end;
  }
  if (at < template.length) spans.add(TextSpan(text: template.substring(at)));
  return spans;
}

/// The sheet's sky box: the sky's sign, "Rain until floor 5, then clear" and
/// what it gives and takes ("Healing +15% · Fire and Burn −30%"). Under a
/// clear sky the second line tells the next harsh sky ahead ("Ash: …"), so
/// the player can prepare; by the fire ([fire]) Vica warns of a hard one. A
/// long press reads the whole sentence. Nothing on a climb that foretells no
/// sky.
class TowerSkyBox extends ConsumerWidget {
  const TowerSkyBox({
    super.key,
    required this.run,
    this.fire = false,
    this.onOpen,
    this.rail = false,
    this.bare = false,
  });

  /// Inside a frame of its own (the opened forecast): no edge, no margin.
  final bool bare;

  /// The Descent's four stretches under the forecast (the opened forecast).
  final bool rail;

  final TowerRun run;

  /// A tap on the box opens the weather's pop-in (#1863: it no longer opens
  /// by itself on a floor whose sky has not changed). Null: no tap.
  final VoidCallback? onOpen;

  /// A rest by the fire: Vica speaks when the next sky is a hard one.
  final bool fire;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    final spans = towerSkiesAhead(run);
    if (spans.isEmpty) return const SizedBox.shrink();
    final now = spans.first;
    final next = spans.length > 1 ? spans[1] : null;
    String sky(WeatherKind k) => tr(ref, 'weather_${k.name}');
    String lower(String w) =>
        w.isEmpty ? w : w[0].toLowerCase() + w.substring(1);
    final head = next == null
        ? tr(
            ref,
            run.isDescent ? 'descent_forecast_last' : 'tower_forecast_last',
          ).replaceAll('{sky}', sky(now.kind))
        : tr(
            ref,
            run.isDescent ? 'descent_forecast_until' : 'tower_forecast_until',
          )
            .replaceAll('{sky}', sky(now.kind))
            .replaceAll('{n}', '${now.until}')
            .replaceAll('{next}', lower(sky(next.kind)));
    // The row of effects: the sky in force, else the next one when a clear
    // sky gives way to a harsh one.
    final told = now.pair != null ? now : next;
    final pair = told?.pair;
    const style = TextStyle(
      fontFamily: InkFonts.system,
      fontSize: 12,
      color: inkPaper,
      height: 1.3,
    );
    InlineSpan? effects;
    if (pair != null && _skiesTold.contains(told!.kind)) {
      // Good first, bad second, as Narrative's row reads; a half with no
      // figure (Fog's hidden move) takes none.
      // After the next sky's name and its colon the row reads on: its first
      // word takes a small letter.
      final row = tr(ref, 'tower_forecast_${told.kind.name}_effect');
      final halves = (identical(told, now) ? row : towerLowerFirst(row)).split(
        ' \u00b7 ',
      );
      List<int> of((TowerSkyLever, int) l) =>
          l.$1 == TowerSkyLever.hidden ? const [] : [l.$2.abs()];
      effects = TextSpan(
        children: [
          if (!identical(told, now))
            TextSpan(text: '${sky(told.kind)}${towerColon(ref)}'),
          ..._figures(halves.first, of(pair.good), Palette.gainGreen),
          if (halves.length > 1) ...[
            const TextSpan(text: ' \u00b7 '),
            ..._figures(halves[1], of(pair.bad), Palette.warnRed),
          ],
        ],
      );
    }
    final warns =
        fire && next != null && towerSkiesVicaWarns.contains(next.kind);
    // The guardian's storm of this stretch, a line of its own under the
    // forecast, its own floor included: the box stands in for the older
    // climbs' tags there. One in the next stretch is only marked on the rail.
    final storm = now.storm;
    final stormLine = storm == null
        ? null
        : tr(
            ref,
            run.isDescent ? 'descent_forecast_storm' : 'tower_forecast_storm',
          )
            .replaceAll('{name}', tr(ref, 'anomaly_${storm.id}'))
            .replaceAll('{n}', '${storm.floor}');
    final stormSentence = storm == null
        ? null
        : tr(
            ref,
            'tower_storm_${storm.id}',
          ).replaceAll('{n}', '${storm.percent}');
    final sentence = pair == null
        ? null
        // Alone (the box's long-press tip), the sentence starts with a capital.
        : towerUpperFirst(
            tr(ref, 'tower_weather_${told!.kind.name}')
                .replaceAll('{good}', '${pair.good.$2.abs()}')
                .replaceAll('{bad}', '${pair.bad.$2.abs()}'),
          );
    final box = Container(
      key: const Key('tower_sky_box'),
      margin: bare ? EdgeInsets.zero : EdgeInsets.only(top: fire ? 6 : 10),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
      decoration: bare
          ? const BoxDecoration(color: inkBlack)
          : BoxDecoration(
              color: inkBlack,
              border: Border.all(color: inkPaper, width: 1.5),
            ),
      child: DefaultTextStyle.merge(
        style: style,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The route's sign, so the box and the rail read as one sky.
                TowerSkySign(now.kind, now: true),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(head, key: const Key('tower_sky_head')),
                      if (effects != null)
                        Text.rich(effects, key: const Key('tower_sky_effects')),
                      if (stormLine != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              Image.asset(
                                towerSkySignAsset(now.kind, storm: true),
                                width: 16,
                                height: 16,
                                filterQuality: FilterQuality.none,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  stormLine,
                                  key: const Key('tower_sky_storm'),
                                  style: const TextStyle(
                                    color: Palette.warnRed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (rail && run.isDescent) DescentStretchRail(run: run),
            if (warns) TowerSkyVicaLine(kind: next.kind),
          ],
        ),
      ),
    );
    final tip = [sentence, stormSentence].nonNulls.join('\n\n');
    final open = onOpen;
    final tapped = open == null
        ? box
        : GestureDetector(
            key: const Key('tower_sky_open'),
            behavior: HitTestBehavior.opaque,
            onTap: open,
            child: box,
          );
    if (tip.isEmpty) return tapped;
    return Tooltip(
      message: tip,
      triggerMode: TooltipTriggerMode.longPress,
      child: tapped,
    );
  }
}

/// Vica by the fire, warning of the hard sky ahead: her sitting picture and
/// her line, in the box under the forecast.
class TowerSkyVicaLine extends ConsumerWidget {
  const TowerSkyVicaLine({super.key, required this.kind});

  final WeatherKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        key: Key('tower_sky_vica_${kind.name}'),
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Image.asset(
                guidePortraitAsset(
                    ref.watch(playerSessionProvider).alignmentLabel),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr(ref, 'vica_weather_${kind.name}'),
                style: const TextStyle(
                  fontFamily: InkFonts.prose,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                  height: 1.3,
                  color: inkPaper,
                ),
              ),
            ),
          ],
        ),
      );
}

/// The red tag of a fight's [condition] on the floor's sheet, before it
/// (Narrative's short words; the figures are the condition's own).
String towerConditionTag(WidgetRef ref, BattlefieldCondition condition) {
  final words = tr(ref, '${conditionLabelKey(condition)}_tag');
  return switch (condition) {
    BattlefieldCondition.highGround => words.replaceAll(
        '{n}',
        '${((highGroundBlockMultiplier - 1) * 100).round()}',
      ),
    BattlefieldCondition.shrine => words.replaceAll(
        '{n}',
        '${((shrineHealMultiplier - 1) * 100).round()}',
      ),
    BattlefieldCondition.cramped => words.replaceAll(
        '{n}',
        '$crampedMaxActingEnemies',
      ),
    _ => words,
  };
}

/// A colon as the reader's language writes it: French keeps a no-break space
/// before it.
String towerColon(WidgetRef ref) =>
    ref.watch(appLanguageProvider) == AppLanguage.fr ? '\u00a0: ' : ': ';

/// [s] with its first letter a capital (a sentence standing alone).
String towerUpperFirst(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// [s] with its first letter small (read on after a colon).
String towerLowerFirst(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

/// The Descent's 24 depths in four stretches of six, one sky each: the depth
/// in force gold, the depths behind it slate, a guardian closing each stretch
/// (outlined square), the stretches named, the sky of each one's sign above.
class DescentStretchRail extends ConsumerWidget {
  const DescentStretchRail({super.key, required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depth = run.floor;
    final stretchNow = ((depth - 1) ~/ 6).clamp(0, 3);
    const small = TextStyle(
      fontFamily: InkFonts.system,
      fontSize: 10,
      color: inkGrey,
      height: 1.2,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            key: const Key('descent_stretch_rail'),
            height: 28,
            child: Row(
              children: [
                for (var s = 0; s < 4; s++) ...[
                  if (s > 0) const SizedBox(width: 3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            for (var d = 1; d <= 6; d++)
                              Expanded(
                                child: Container(
                                  height: 10,
                                  margin: const EdgeInsets.only(right: 1),
                                  decoration: BoxDecoration(
                                    color: s * 6 + d == depth
                                        ? inkGold
                                        : s * 6 + d < depth
                                            ? inkSlate
                                            : inkDark,
                                    border: d == 6
                                        ? Border.all(color: inkPaper)
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tr(ref, 'descent_stretch_${s + 1}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small.copyWith(
                            color: s == stretchNow ? inkGold : inkGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(tr(ref, 'descent_forecast_legend'), style: small),
        ],
      ),
    );
  }
}

/// The weather as one small sign (the user's "almost empty", 26 December):
/// the sky in force, gold-edged, in a 48 dp touch cell. It grows only when
/// the sky changes within [soon] depths (the next sky's sign and the depth it
/// comes) or a guardian's storm is announced in this stretch (the storm's
/// sign and its depth). A tap opens the forecast ([onOpen]).
class TowerSkyChip extends ConsumerWidget {
  const TowerSkyChip({
    super.key,
    required this.run,
    required this.onOpen,
    this.soon = 2,
    this.floorWord = false,
    this.stormColor = Palette.warnRed,
  });

  final TowerRun run;
  final VoidCallback onOpen;
  final int soon;

  /// The floors said with their word ("fl. 6", « ét. 6 »), not bare (the
  /// fire's chip, 2.10.521).
  final bool floorWord;

  /// The colour of the storm's floor (white on the fire).
  final Color stormColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) {
    final spans = towerSkiesAhead(run);
    if (spans.isEmpty) return const SizedBox.shrink();
    final now = spans.first;
    final next = spans.length > 1 ? spans[1] : null;
    final changing = next != null && next.from - run.floor <= soon;
    final storm = now.storm;
    const style = TextStyle(
      fontFamily: InkFonts.system,
      fontSize: 12,
      color: inkPaper,
      height: 1,
    );
    String at(int n) => floorWord
        ? tr(ref, 'tower_sky_chip_floor').replaceAll('{n}', '$n')
        : '$n';
    // In the order of the floors: a storm before the next sky when it comes
    // first.
    final parts = [
      if (changing)
        (
          at: next.from,
          kids: <Widget>[
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward, size: 12, color: inkPaper),
            const SizedBox(width: 4),
            TowerSkySign(next.kind),
            const SizedBox(width: 3),
            Text(
              at(next.from),
              key: const Key('tower_sky_next_floor'),
              style: style,
            ),
          ],
        ),
      if (storm != null)
        (
          at: storm.floor,
          kids: <Widget>[
            const SizedBox(width: 6),
            TowerSkySign(now.kind, storm: true),
            const SizedBox(width: 3),
            Text(
              at(storm.floor),
              key: const Key('tower_sky_storm_floor'),
              style: style.copyWith(color: stormColor),
            ),
          ],
        ),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return Semantics(
      button: true,
      label: tr(ref, 'weather_${now.kind.name}'),
      child: GestureDetector(
        key: const Key('tower_sky_chip'),
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TowerSkySign(now.kind, now: true),
              for (final p in parts) ...p.kids,
            ],
          ),
        ),
      ),
    );
  }
}

/// The forecast in an iron pop-up, opened from the weather chip: the sky
/// until which floor (or depth) and what follows, its effects, a storm
/// announced on a guardian; the Descent's four stretches under it. A tap
/// outside closes it. It always opens, a clear sky's too (QA's recount of
/// fire B: the next sky's effect is said nowhere else).
Future<void> showTowerForecast(BuildContext context, TowerRun run) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Center(
        key: const Key('tower_forecast'),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkPopupFrame(
              pad: const EdgeInsets.fromLTRB(10, 2, 10, 12),
              child: TowerSkyBox(run: run, rail: run.isDescent, bare: true),
            ),
          ),
        ),
      ),
    );

/// The Descent's forecast, opened from the weather chip: the approved box
/// (the sky until which depth and what follows, its two effects, a storm
/// announced on a guardian) with the four stretches under it, in an iron
/// pop-up; a tap outside closes it.
Future<void> showDescentForecast(BuildContext context, TowerRun run) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Center(
        key: const Key('descent_forecast'),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkPopupFrame(
              pad: const EdgeInsets.fromLTRB(10, 2, 10, 12),
              child: TowerSkyBox(run: run, rail: true, bare: true),
            ),
          ),
        ),
      ),
    );
