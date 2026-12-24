// The Tower's weather as the player can foresee it (rules 28, the user's go
// of 24 December 2026, Maps' mock-up): on the route, a small sign for the
// sky in force (gold edge) and the next one (paper edge); on the floor's
// sheet, how long the sky holds, what follows, and what it gives and takes.
// Read from tower_sky_news.dart; nothing here sets a number.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/climate.dart' show WeatherKind;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_sky_news.dart';
import '../../data/weather_effects.dart' show TowerSkyLever;
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import 'ink/ink_palette.dart';

/// Art's 16 px sign of [kind] (storm for a guardian's storm floor).
String towerSkySignAsset(WeatherKind kind, {bool storm = false}) =>
    'assets/visuals/tower_weather/weather_${storm ? 'storm' : kind.name}_16.png';

/// One sign of the route: [kind]'s picture at 1x in a 1 px frame, gold for
/// the sky in force, paper for the next.
class TowerSkySign extends StatelessWidget {
  const TowerSkySign(this.kind, {super.key, this.now = false});

  final WeatherKind kind;
  final bool now;

  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
            color: inkBlack,
            border: Border.all(color: now ? inkGold : inkPaper, width: 1)),
        child: Image.asset(towerSkySignAsset(kind),
            width: 16, height: 16, filterQuality: FilterQuality.none),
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

/// The sheet's sky box: the sky's sign, "Rain until floor 5, then clear" and
/// what it gives and takes ("Healing +15% · Fire −30%"). Under a clear sky
/// the second line tells the next harsh sky ahead ("Ash: …"), so the player
/// can prepare. A long press reads Narrative's whole sentence. Nothing on a
/// climb that foretells no sky.
class TowerSkyBox extends ConsumerWidget {
  const TowerSkyBox({super.key, required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spans = towerSkiesAhead(run);
    if (spans.isEmpty) return const SizedBox.shrink();
    final now = spans.first;
    final next = spans.length > 1 ? spans[1] : null;
    String sky(WeatherKind k) => tr(ref, 'weather_${k.name}');
    final head = next == null
        ? tr(ref, 'tower_sky_to_top').replaceAll('{sky}', sky(now.kind))
        : tr(ref, 'tower_sky_until')
            .replaceAll('{sky}', sky(now.kind))
            .replaceAll('{n}', '${now.until}')
            .replaceAll('{next}', sky(next.kind).toLowerCase());
    // The line of effects: the sky in force, else the next one when a clear
    // sky gives way to a harsh one.
    final told = now.pair != null ? now : next;
    final pair = told?.pair;
    const style = TextStyle(
        fontFamily: InkFonts.system,
        fontSize: 12,
        color: inkPaper,
        height: 1.3);
    Widget lever((TowerSkyLever, int) l, {required bool good}) {
      final name = tr(ref, 'tower_sky_lever_${l.$1.name}');
      final n = l.$2;
      return Text.rich(TextSpan(children: [
        TextSpan(text: name),
        if (l.$1 != TowerSkyLever.hidden)
          TextSpan(
              text: ' ${n > 0 ? '+' : '\u2212'}${n.abs()}\u00a0%',
              style: TextStyle(
                  color: good
                      ? const Color(0xFF8FD694)
                      : const Color(0xFFFF7A6E))),
      ]));
    }

    final sentence = pair == null
        ? null
        : tr(ref, 'tower_weather_${told!.kind.name}')
            .replaceAll('{good}', '${pair.good.$2.abs()}')
            .replaceAll('{bad}', '${pair.bad.$2.abs()}');
    final box = Container(
      key: const Key('tower_sky_box'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
      decoration: BoxDecoration(
          color: inkBlack, border: Border.all(color: inkPaper, width: 1.5)),
      child: DefaultTextStyle.merge(
        style: style,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // The route's sign, so the box and the rail read as one sky.
          TowerSkySign(now.kind, now: true),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(head, key: const Key('tower_sky_head')),
                  if (pair != null)
                    Wrap(
                        key: const Key('tower_sky_effects'),
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (!identical(told, now))
                            Text('${sky(told!.kind)}: '),
                          lever(pair.good, good: true),
                          const Text(' \u00b7 '),
                          lever(pair.bad, good: false),
                        ]),
                ]),
          ),
        ]),
      ),
    );
    if (sentence == null) return box;
    return Tooltip(
        message: sentence,
        triggerMode: TooltipTriggerMode.longPress,
        child: box);
  }
}
