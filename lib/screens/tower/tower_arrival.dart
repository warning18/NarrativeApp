// The floor-arrival pop-in (v2.10.149, the user's go of 4 December 2026): on
// reaching a floor, one row per effect it has on the fight (an ambush, an
// Elite, a hex, an affix, the weather, a Heat curse, a Warden or a boss),
// from Core's towerFloorEffectsOf. A plain floor gets only a short banner.
// It asks nothing: a tap closes it, or it fades by itself after about 1.5 s
// (the weather's row stays until a tap, v2.10.269).
// Taps pass through to the floor underneath; the floor is only dimmed.
import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/tap_notice.dart' show noticesWaitForTap;

import '../../widgets/effect_values.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_floor_effects.dart';
import '../../data/tower/tower_weather.dart' show towerRunWeatherAt;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/pixel_icon.dart';
import 'ink/ink_palette.dart';
import 'tower_sand_streaks.dart';
import 'tower_motion.dart';
import '../../widgets/ink_popup.dart' show inkPopupInside, inkPopupPanel;

/// Whether the weather's row keeps the pop-in up until a tap and opens it with
/// Art's vignette (v2.10.269; the taller panel scrolls on a small phone). The
/// tests turn it off (test/flutter_test_config.dart), as they turn off the
/// other new Tower looks: the floor's pop-in then closes by itself and the
/// fight tests tap Fight under it; the tests about the weather's pop-in turn it
/// back on.
///
///
/// Since 2.10.551 (the user on 2.10.548, an "Armoured" pop-in gone too
/// quickly: "all popins should disappear by tapping again, no timed one")
/// every other pop-in stays until a tap too, and the plain floor's banner
/// (it lets the tap that closes it go on to the floor): noticesWaitForTap,
/// off in the tests as this one is.
bool towerArrivalWeatherStays = true;

/// How long the pop-in stays, and the plain floor's banner, while they are
/// timed (the tests).
const Duration towerArrivalStay = Duration(milliseconds: 1500);
const Duration towerArrivalBannerStay = Duration(milliseconds: 800);

/// The picture of an effect's row (Art's 16 px icons, drawn 2x). A told
/// condition (rules 29) borrows the ambush's until it has its own.
String towerArrivalAsset(TowerFloorEffectKind kind) =>
    'assets/visuals/tower_arrival/arrival_'
    '${kind == TowerFloorEffectKind.condition ? 'ambush' : kind.name}.png';

/// The screen height from which the arrival's picture stands over three rows
/// or more ([TowerArrival]): below it the rows alone, all in sight.
const double towerArrivalTallEnough = 700;

/// The vignette of the weather's row (Art's 192 x 128 pictures, v2.10.269), or
/// null: the weather kinds with a picture (rain, fog, dust, ash, snow) and the
/// certain storms (a thunderstorm, a sandstorm).
String? towerArrivalVignetteOf(TowerFloorEffect e) {
  if (e.kind == TowerFloorEffectKind.storm) {
    return switch (e.args['name']) {
      'anomaly_thunderstorm' => 'storm',
      'anomaly_sandstorm' => 'sandstorm',
      _ => null,
    };
  }
  if (e.kind != TowerFloorEffectKind.weather) return null;
  final kind = e.nameKey.replaceFirst('weather_', '');
  return const {'rain', 'fog', 'dust', 'ash', 'snow'}.contains(kind)
      ? kind
      : null;
}

/// The floor's effects as the pop-in tells them (#1863, QA's finding 8): the
/// weather's row only on the first floor, when the sky changes from the floor
/// below, or when a guardian's storm is certain here. Otherwise the sky box's
/// small sign keeps it, and a tap on the sign opens it ([TowerSkyBox]).
List<TowerFloorEffect> towerArrivalEffectsOf(
  TowerRun run,
  List<TowerFloorEffect> effects,
) {
  final storm = effects.any((e) => e.kind == TowerFloorEffectKind.storm);
  if (storm || run.floor <= 1) return effects;
  final here = towerRunWeatherAt(run, run.floor)?.sky.kind;
  final below = towerRunWeatherAt(run, run.floor - 1)?.sky.kind;
  if (here != below) return effects;
  return [
    for (final e in effects)
      if (e.kind != TowerFloorEffectKind.weather) e,
  ];
}

/// Whether [effects] tell the sky alone (its weather, a certain storm): the
/// pop-in then says nothing of the foes' dice.
bool towerArrivalSkyOnly(List<TowerFloorEffect> effects) =>
    effects.isNotEmpty &&
    effects.every(
      (e) =>
          e.kind == TowerFloorEffectKind.weather ||
          e.kind == TowerFloorEffectKind.storm,
    );

/// The weather's rows of [run]'s floor (its sky and a certain storm): what a
/// tap on the sky box opens.
List<TowerFloorEffect> towerSkyRowsOf(TowerRun run, TowerData data) => [
      for (final e in towerFloorEffectsOf(run, data))
        if (e.kind == TowerFloorEffectKind.weather ||
            e.kind == TowerFloorEffectKind.storm)
          e,
    ];

/// Where the pop-in's panel starts: under the floor's header and its Stats,
/// Gear and Dice chips (the L3 of v2.10.152 found them over its first row).
const double towerArrivalTopInset = 124;

class TowerArrival extends ConsumerStatefulWidget {
  const TowerArrival({
    super.key,
    required this.floor,
    required this.effects,
    required this.onClose,
    this.dicePerceptionHint = false,
  });

  /// The floor reached, and what it does to the fight (empty on a plain one).
  final int floor;
  final List<TowerFloorEffect> effects;

  /// The party cannot read the foes' dice yet: say what lets it (v2.10.159).
  final bool dicePerceptionHint;

  /// Called once it is gone (a tap, or the end of its stay).
  final VoidCallback onClose;

  @override
  ConsumerState<TowerArrival> createState() => _TowerArrivalState();
}

class _TowerArrivalState extends ConsumerState<TowerArrival> {
  Timer? _timer;
  bool _shown = false;
  bool _closing = false;

  /// Too many rows for the screen (a late floor at high Heat, or a long
  /// language): the panel scrolls, stays until "Got it" and takes the taps.
  bool _scrolls = false;
  final _scroll = ScrollController();

  bool get _plain => widget.effects.isEmpty;

  /// What the floor does is announced until the player taps it away (the
  /// user, 8 Dec for the weather: "it must not close by itself"; 2.10.551 for
  /// every row): no timer, and the tap is the pop-in's own, it does not go on
  /// to the floor.
  /// Nothing to say (no row, no dice line), in the game: no band.
  bool get _silent => noticesWaitForTap && _plain && !widget.dicePerceptionHint;

  bool get _stays =>
      (!_plain || (noticesWaitForTap && widget.dicePerceptionHint)) &&
      (widget.effects.any((e) => e.kind == TowerFloorEffectKind.weather)
          ? towerArrivalWeatherStays
          : noticesWaitForTap);

  @override
  void initState() {
    super.initState();
    // In on the first frame; out after its stay.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
    // A floor with nothing to say has no band at all in the game (the
    // manager's call, 551: the header already says the floor, and a band to
    // tap away on every floor is friction); it closes at once. Whatever says
    // something waits for a tap.
    if (_silent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onClose();
      });
      return;
    }
    if (!_stays) {
      _timer = Timer(
        _plain ? towerArrivalBannerStay : towerArrivalStay,
        _close,
      );
    }
  }

  void _checkOverflow() {
    if (!mounted || _scrolls || _plain || !_scroll.hasClients) return;
    if (_scroll.position.maxScrollExtent > 0.5) {
      _timer?.cancel();
      setState(() => _scrolls = true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    setState(() => _shown = false);
    final motion = TowerMotion.read(context, ref);
    _timer = Timer(motion.of(TowerMotion.fade), () {
      if (mounted) widget.onClose();
    });
  }

  String _words(String stringKey, Map<String, String> args) {
    var text = tr(ref, stringKey);
    for (final MapEntry(:key, :value) in args.entries) {
      // A name argument is a string key (a storm's name): translate it.
      text = text.replaceAll('{$key}', key == 'name' ? tr(ref, value) : value);
    }
    // A row opens with a capital, whatever the sentence it was cut from.
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    if (_silent) return const SizedBox.shrink();
    final motion = TowerMotion.read(context, ref);
    final fadeIn = motion.of(const Duration(milliseconds: 120));
    if (!_plain) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkOverflow());
    }
    final panel = !_plain
        ? _panel()
        : widget.dicePerceptionHint
            // In the game the hint alone, on its panel, no "Floor N" band
            // (551: a band says nothing the header does not).
            ? noticesWaitForTap
                ? Container(
                    key: const Key('tower_arrival_hint_only'),
                    padding: inkPopupInside(context, gap: 4, thin: true),
                    decoration: inkPopupPanel(context, thin: true),
                    child: _hint(),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_banner(), _hint()],
                  )
            : _banner();
    return Listener(
      // A tap anywhere closes it and goes on to what is under it.
      behavior: HitTestBehavior.translucent,
      onPointerDown: _scrolls ? null : (_) => _close(),
      child: IgnorePointer(
        ignoring: !_scrolls && !_stays,
        child: AnimatedOpacity(
          key: const Key('tower_arrival'),
          opacity: _shown ? 1 : 0,
          duration: _shown ? fadeIn : motion.of(TowerMotion.fade),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!_plain) ColoredBox(color: inkBlack.withValues(alpha: 0.55)),
              if (_plain)
                Align(alignment: const Alignment(0, -0.6), child: panel)
              else
                // Under the header's chips, above the foot of the screen.
                Positioned(
                  top: towerArrivalTopInset,
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(child: panel),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner() => Container(
        key: const Key('tower_arrival_banner'),
        padding: inkPopupInside(
          context,
          gap: 4,
          thin: true,
        ).add(const EdgeInsets.symmetric(horizontal: 10)),
        decoration: inkPopupPanel(context, thin: true),
        child: Text(
          tr(ref, 'tower_arrival_floor').replaceAll('{n}', '${widget.floor}'),
          style: const TextStyle(
            fontFamily: InkFonts.display,
            fontSize: 20,
            color: inkPaper,
          ),
        ),
      );

  Widget _hint() => Padding(
        padding: const EdgeInsets.only(top: 12, left: 22, right: 22),
        child: Text(
          tr(ref, 'tower_perception_dice_hint_long'),
          key: const Key('tower_arrival_perception_hint'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: InkFonts.prose,
            fontSize: 12.5,
            height: 1.25,
            fontStyle: FontStyle.italic,
            color: inkGrey,
          ),
        ),
      );

  /// The picture over the rows: the storm's if there is one, else the
  /// weather's (null without either).
  String? get _vignette {
    if (!towerArrivalWeatherStays) return null;
    // On a short phone three rows or more (a guardian, the weather, its
    // storm) and the picture do not fit: the rows are what the player must
    // read, so the picture gives way (QA, 540: the storm's line hidden at
    // 360 x 640 with no sign that it scrolled).
    if (widget.effects.length >= 3 &&
        MediaQuery.sizeOf(context).height < towerArrivalTallEnough) {
      return null;
    }
    String? weather, storm;
    for (final e in widget.effects) {
      final v = towerArrivalVignetteOf(e);
      if (v == null) continue;
      if (e.kind == TowerFloorEffectKind.storm) {
        storm ??= v;
      } else {
        weather ??= v;
      }
    }
    return storm ?? weather;
  }

  Widget _panel() => Container(
        key: const Key('tower_arrival_panel'),
        margin: const EdgeInsets.symmetric(horizontal: 22),
        padding: inkPopupInside(context),
        decoration: inkPopupPanel(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                key: const Key('tower_arrival_scroll'),
                controller: _scroll,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_vignette case final v?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          width: 192,
                          height: 128,
                          child: TowerSandStreaks(
                            vignette: v,
                            child: Image.asset(
                              'assets/visuals/tower_arrival/weather_$v.png',
                              key: const Key('tower_arrival_vignette'),
                              width: 192,
                              height: 128,
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.none,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    for (final (i, e) in widget.effects.indexed)
                      Padding(
                        padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PixelIcon(
                              towerArrivalAsset(e.kind),
                              size: IconSize.s32,
                              fallback: const SizedBox(
                                width: IconSize.s32,
                                height: IconSize.s32,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _words(e.nameKey, e.args),
                                    key: Key('tower_arrival_row_$i'),
                                    style: TextStyle(
                                      fontFamily: InkFonts.display,
                                      fontSize: 17,
                                      color: e.red ? inkRed : inkPaper,
                                    ),
                                  ),
                                  // The values in it (a weather's "+20%") are bold, green
                                  // for a rise and red for a drop (the user's note 24).
                                  EffectValueText(
                                    _words(e.lineKey, e.args),
                                    style: const TextStyle(
                                      fontFamily: InkFonts.prose,
                                      fontSize: 13,
                                      height: 1.25,
                                      color: inkPaper,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (widget.dicePerceptionHint) _hint(),
                  ],
                ),
              ),
            ),
            if (_stays && !_scrolls)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  tr(ref, 'tower_arrival_tap'),
                  key: const Key('tower_arrival_tap'),
                  style: const TextStyle(
                    fontFamily: InkFonts.prose,
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: inkSand,
                  ),
                ),
              ),
            if (_scrolls)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: FilledButton(
                  key: const Key('tower_arrival_ok'),
                  onPressed: _close,
                  child: Text(tr(ref, 'tower_arrival_ok')),
                ),
              ),
          ],
        ),
      );
}
