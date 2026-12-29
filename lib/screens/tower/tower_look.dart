// The Tower's look (v1.900, UX-2's option B): the whole climb in the night
// theme (the dark scheme of the app's palette, on the Tower's own screens
// only), its panels in the double-ink-line and bevel style, the foe standing
// in its panel when it has art.
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/climate.dart' show WeatherKind;
import '../../providers/palette_provider.dart';
import '../../theme/frame_style.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/weather_holes.dart' show WeatherBehindPieces;
import 'ink/ink_images.dart';
import 'ink/ink_mist.dart';
import 'ink/ink_palette.dart';
import 'ink/ink_seasons.dart';
import 'ink/ink_storm.dart';
import 'ink/ink_weather.dart';
import 'tower_sky.dart';
import 'tower_sky_hole.dart';
import 'tower_sky_overlay.dart';
import 'tower_providers.dart';
import '../../widgets/fight_sprites.dart';
import '../../widgets/ink_popup.dart';

/// Whether the panels under it wear the Tower's double ink line and bevel.
class TowerPanelStyle extends InheritedWidget {
  const TowerPanelStyle({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TowerPanelStyle>() != null;

  @override
  bool updateShouldNotify(TowerPanelStyle old) => false;
}

/// The frame material of the Tower's panels and buttons: the interface gets
/// less cheap as the climb goes on (floors 1 to 10 wood, 11 to 20 iron, 21 to
/// 30 silver), and gilt for good once a run has been won.
FrameMaterial towerMaterialOf({required int floor, required bool climbed}) {
  if (climbed) return FrameMaterial.gilt;
  if (floor <= 10) return FrameMaterial.wood;
  if (floor <= 20) return FrameMaterial.iron;
  return FrameMaterial.silver;
}

/// The Tower's screens wear this: the dark scheme of the current palette, the
/// frames of the floor's material and the bevel panels. Each Tower screen is a
/// thin wrapper that puts its body under it, so the body's own theme reads,
/// and the dialogs it opens, are dark. [floor] overrides the run's floor (the
/// end screen, where the run is already cleared).
class TowerNight extends ConsumerWidget {
  const TowerNight({
    super.key,
    required this.child,
    this.floor,
    this.frames = true,
    this.sky = false,
    this.drift = true,
    this.snow = true,
    this.skyOverlay = true,
    this.skyBottom = 0,
  });

  final Widget child;
  final int? floor;

  /// Whether the weather follows the floor (the floor and the fight): its
  /// sky, with the storm and the Heat's embers (v2.10.53). The door, the marks
  /// and the end screen have no floor and keep the Tower's snow.
  final bool sky;

  /// Whether a sky with no storm adds the light fall layer (the fight's
  /// backdrop draws its own particles).
  final bool drift;

  /// Whether the scope's snow falls over everything under it (the simple
  /// fight pages draw their own weather and stop it at the die strip).
  final bool snow;

  /// Whether the Tower's storm (and sandstorm) streaks are drawn over [child]
  /// here. The fight's new pages draw them themselves, between their scene
  /// and their words and buttons, so they turn it off.
  final bool skyOverlay;

  /// How far above the bottom the floor's sky stops (the simple fight page's
  /// die strip is never rained on).
  final double skyBottom;

  /// Whether the theme carries the wood, iron and silver frame pieces (the
  /// fight, in ink, has none).
  final bool frames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(appPaletteProvider);
    final state = ref.watch(towerProvider).value;
    final material = towerMaterialOf(
      floor: floor ?? state?.run?.floor ?? 1,
      climbed: (state?.progress.wins ?? 0) > 0,
    );
    // The band's own decorations on the frame: the night rooms, the stone
    // stairs, the void.
    final floorNow = floor ?? state?.run?.floor ?? 1;
    final runSeed = state?.run?.seed ?? 0;
    final floorSky = sky
        ? (state?.run == null
            ? towerSkyOf(runSeed, floorNow)
            : towerSkyOfRun(state!.run, floorNow))
        : null;
    final embers = sky ? towerEmberCount(state?.run?.heat ?? 0) : 0;
    // The season of the floor (a light accent under its weather: none on a
    // storm, ash or snow floor).
    final seasonOnFloor = towerSeasonsLive &&
            drift &&
            floorSky != null &&
            towerSeasonFits(floorSky)
        ? seasonOfFloor(floorNow)
        : null;
    final env = floorNow <= 10
        ? EnvDecor.towerNight
        : floorNow <= 20
            ? EnvDecor.towerStone
            : EnvDecor.towerVoid;
    // The pieces are small and loaded ahead (main.dart); until they are
    // there the Tower wears its plain bevel, so no panel is drawn bare.
    final ready = FrameImages.ready(material, env);
    if (!ready) FrameImages.preload(material, env);
    // The ink frames (v1.1004), the same way: loaded once, ahead.
    if (!InkImages.ready) unawaited(InkImages.preload());
    // The fight's dialogs wear the iron pop-up frame (consistency plan, PR 2).
    InkPopupBorder.preload();
    final popupPixel = inkPopupPixel(context);
    // The phone's bars: the weather stops at them, as the scene does.
    final bars = MediaQuery.paddingOf(context);
    return ValueListenableBuilder<int>(
      valueListenable: FrameImages.loaded,
      builder: (context, _, __) => Theme(
        data: _sheets(
          _popups(
            _inkButtons(
              buildAppTheme(
                palette.schemeFor(Brightness.dark),
                frames: frames && FrameImages.ready(material, env)
                    ? FrameStyle(
                        material: material,
                        env: env,
                        compactScale: 2,
                        seed: floorNow,
                      )
                    : null,
              ),
            ),
            frames ? null : popupPixel,
          ),
          popupPixel,
        ),
        // Snow on the ink pieces, harder with the band: 0.4, 0.7, 1.0; on the
        // floor and in the fight, the floor's own sky (tower_sky.dart).
        child: WeatherScope(
          id: 'tower',
          season: seasonOnFloor,
          kind: snow ? (floorSky?.kind ?? WeatherKind.snow) : WeatherKind.clear,
          fall: floorSky?.fall ??
              (floorNow <= 10
                  ? 0.4
                  : floorNow <= 20
                      ? 0.7
                      : 1.0),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              TowerPanelStyle(child: child),
              // The fog's wisp over the page, panels and all: very light,
              // soft, no blocks (ink_mist.dart). Not in the phone's bars:
              // the scene stops at them, and the wisp drew pale rings on
              // their black bands (2.10.523, the manager's board).
              Positioned(
                left: 0,
                right: 0,
                top: bars.top,
                bottom: bars.bottom,
                child: const WeatherBehindPieces(child: InkMist(wisp: true)),
              ),
              // The floor's weather over the pieces, easing between floors,
              // drifting and building (tower_sky_overlay.dart).
              // The weather and the embers move all the time: each on its
              // own layer, so they never repaint the page under them.
              if (skyOverlay)
                Positioned(
                  left: 0,
                  right: 0,
                  top: bars.top,
                  bottom: math.max(skyBottom, bars.bottom),
                  // Behind an open tab panel (tower_sky_hole.dart).
                  child: TowerSkyBehindPanel(
                    child: WeatherBehindPieces(
                      child: ClipRect(
                        child: RepaintBoundary(
                          child: TowerSkyOverlay(
                            sky: floorSky,
                            seed: runSeed,
                            floor: floorNow,
                            drift: drift,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (embers > 0)
                Positioned.fill(
                  child: RepaintBoundary(child: InkEmberLayer(count: embers)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Tower's buttons in ink (v1.1005): a flat red block with paper text for
/// the one that matters, a black block with a paper line for the rest; square.
/// The Tower's colours for everything that reads [InkColors] (the level up, the
/// spoils sheet, the offers): paper for the main action and healing, red only
/// for blood and danger, cold greys for the rest (v1.1010).
const InkColors _towerInkColors = InkColors(
  gold: inkPaper,
  blood: inkRed,
  ember: inkRed,
  tide: inkGrey,
  voidColor: inkGrey,
  heal: inkPaper,
  seam: inkSlate,
  ash: inkGrey,
);

/// A button the season's leaves and petals go behind, never over its label
/// ("?ake" for Take): its box hides what falls there (InkSeasonBehind).
Widget _behindSeason(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) =>
    InkSeasonBehind(minWidth: 0, child: child ?? const SizedBox.shrink());

/// The fight's theme (no frames) with its dialogs in the iron pop-up frame,
/// [pixel] logical pixels per art pixel; [t] as it is when null.
ThemeData _popups(ThemeData t, double? pixel) =>
    pixel == null ? t : inkPopupDialogs(t, pixel: pixel);

/// The Tower's and the Descent's bottom sheets in the iron sheet frame, on
/// every Tower page (consistency PR 3).
ThemeData _sheets(ThemeData t, double pixel) =>
    inkPopupNotices(inkPopupSheets(t, pixel: pixel), pixel: pixel);

ThemeData _inkButtons(ThemeData t) {
  const square = RoundedRectangleBorder();
  return t.copyWith(
    extensions: [
      for (final e in t.extensions.values)
        if (e is! InkColors) e,
      _towerInkColors,
    ],
    textButtonTheme: TextButtonThemeData(
      style: (t.textButtonTheme.style ?? const ButtonStyle()).copyWith(
        backgroundBuilder: _behindSeason,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: inkRed,
        foregroundColor: inkPaper,
        disabledBackgroundColor: inkSlate,
        disabledForegroundColor: inkGrey,
        shape: square,
        backgroundBuilder: _behindSeason,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: inkRed,
        foregroundColor: inkPaper,
        disabledBackgroundColor: inkSlate,
        disabledForegroundColor: inkGrey,
        elevation: 0,
        shape: square,
        backgroundBuilder: _behindSeason,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: inkBlack,
        foregroundColor: inkPaper,
        side: const BorderSide(color: inkPaper),
        shape: square,
        backgroundBuilder: _behindSeason,
      ),
    ),
  );
}

/// A foe standing: its sprite, as drawn (facing west, toward the hero).
class TowerFoeFigure extends StatelessWidget {
  const TowerFoeFigure(this.enemyId, {super.key, this.size = 56});

  final String enemyId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final set = enemyFightSprite(enemyId);
    if (set == null) return const SizedBox.shrink();
    return ValueListenableBuilder<int>(
      valueListenable: FightSpriteImages.loaded,
      builder: (context, _, __) {
        final image = FightSpriteImages.idleOf(set);
        return SizedBox(
          key: Key('tower_foe_$enemyId'),
          width: size,
          height: size,
          child: image == null
              ? null
              : CustomPaint(
                  painter: _FoePainter(image, set.frameWidth, set.frameHeight),
                ),
        );
      },
    );
  }
}

class _FoePainter extends CustomPainter {
  _FoePainter(this.image, this.w, this.h);

  final ui.Image image;
  final int w, h;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      );

  @override
  bool shouldRepaint(_FoePainter old) => old.image != image;
}
