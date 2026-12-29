// The tower lights up (the user's decision of 26 December 2026): every floor
// won lights a window of the tower's front, so the climb is seen; the best
// climb stays as embers; the floor that killed the hero is red. The Green
// Descent is the mirror: one lamp for each depth, lit going down.
//
// A picture only: it reads the run and the best floor it is given, and holds
// no number of its own. Both plates are Art's (claude/art,
// art/handoff/tower-lights): docs/maps/tower-lights/make_standin.py cuts
// their lights apart; the two tables below are all that moves with a plate.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/tower/descent_map.dart';
import '../data/tower/tower_tables.dart'
    show TowerFloorKind, towerBudgetOf, towerTop;
import '../screens/tower/ink/ink_palette.dart';

/// What one place of the picture shows. Three states and no legend: one
/// flame for every floor won, whoever held it.
enum TowerLight {
  /// A floor won in this run.
  fire,

  /// A floor of the best run, not won in this one.
  ember,

  /// The floor the hero fell on.
  fell,
}

/// The guardians: the floors after which the view pulls back for a second.
bool towerLightsGuardian(int floor, {required bool descent}) => descent
    ? descentSingleDepths[floor] != null &&
        descentSingleDepths[floor] != DescentNodeKind.fight
    : floor >= 1 &&
        floor <= towerTop &&
        towerBudgetOf(floor).kind != TowerFloorKind.fight;

/// The light of each place, 1 to the top (or the heart); null is dark.
/// [won] floors burn, the others up to [best] are embers, [fell] is red.
List<TowerLight?> towerLightsOf({
  required int won,
  int best = 0,
  int? fell,
  bool descent = false,
}) {
  final places = descent ? descentDepths : towerTop;
  return [
    for (var n = 1; n <= places; n++)
      n == fell
          ? TowerLight.fell
          : n <= won
              ? TowerLight.fire
              : n <= best
                  ? TowerLight.ember
                  : null,
  ];
}

const String _dir = 'assets/visuals/tower_lights/';

/// The pictures' size, as every Tower plate.
const Size towerLightsSize = Size(180, 320);

/// The tower's thirty windows in the picture's pixels, floor 1 first (left to
/// right, bottom to top), on Art's plate C.
const List<Rect> towerLightsWindows = [
  Rect.fromLTRB(56, 233, 70, 257),
  Rect.fromLTRB(83, 233, 97, 253),
  Rect.fromLTRB(110, 233, 124, 257),
  Rect.fromLTRB(56, 210, 70, 230),
  Rect.fromLTRB(83, 210, 97, 230),
  Rect.fromLTRB(110, 210, 125, 230),
  Rect.fromLTRB(56, 187, 70, 207),
  Rect.fromLTRB(83, 187, 97, 207),
  Rect.fromLTRB(110, 187, 124, 207),
  Rect.fromLTRB(56, 164, 70, 184),
  Rect.fromLTRB(83, 164, 97, 184),
  Rect.fromLTRB(110, 164, 124, 184),
  Rect.fromLTRB(55, 141, 70, 161),
  Rect.fromLTRB(83, 141, 97, 161),
  Rect.fromLTRB(110, 141, 124, 161),
  Rect.fromLTRB(56, 118, 70, 138),
  Rect.fromLTRB(83, 118, 97, 138),
  Rect.fromLTRB(110, 118, 124, 138),
  Rect.fromLTRB(56, 95, 70, 115),
  Rect.fromLTRB(83, 95, 97, 115),
  Rect.fromLTRB(110, 95, 124, 115),
  Rect.fromLTRB(56, 72, 70, 92),
  Rect.fromLTRB(83, 72, 97, 92),
  Rect.fromLTRB(110, 72, 124, 92),
  Rect.fromLTRB(56, 49, 70, 69),
  Rect.fromLTRB(83, 49, 97, 69),
  Rect.fromLTRB(110, 49, 124, 69),
  Rect.fromLTRB(56, 26, 70, 46),
  Rect.fromLTRB(83, 26, 97, 46),
  Rect.fromLTRB(110, 26, 124, 46),
];

/// The Descent's 24 lamps on Art's stair, depth 1 first: each box holds the
/// lamp and the pool of light under it. The lamps' light is kept in
/// [_lampLayers] pictures (every third depth in each), so that a box holds
/// only its own lamp.
const int _lampLayers = 3;
const List<Rect> towerLightsLamps = [
  Rect.fromLTRB(94, 54, 115, 74),
  Rect.fromLTRB(102, 64, 123, 84),
  Rect.fromLTRB(111, 74, 132, 94),
  Rect.fromLTRB(117, 86, 138, 106),
  Rect.fromLTRB(119, 98, 140, 118),
  Rect.fromLTRB(109, 110, 134, 133),
  Rect.fromLTRB(102, 120, 123, 140),
  Rect.fromLTRB(95, 129, 116, 149),
  Rect.fromLTRB(84, 139, 105, 159),
  Rect.fromLTRB(74, 149, 95, 169),
  Rect.fromLTRB(65, 160, 86, 180),
  Rect.fromLTRB(55, 169, 80, 192),
  Rect.fromLTRB(45, 178, 66, 198),
  Rect.fromLTRB(38, 189, 59, 209),
  Rect.fromLTRB(41, 200, 62, 220),
  Rect.fromLTRB(49, 210, 70, 230),
  Rect.fromLTRB(60, 220, 81, 240),
  Rect.fromLTRB(69, 228, 94, 251),
  Rect.fromLTRB(82, 235, 103, 255),
  Rect.fromLTRB(91, 244, 112, 264),
  Rect.fromLTRB(106, 250, 127, 270),
  Rect.fromLTRB(116, 258, 137, 278),
  Rect.fromLTRB(128, 265, 149, 285),
  Rect.fromLTRB(138, 274, 163, 297),
];

/// Where place [n] (1 first) lies in the picture.
Rect towerLightsPlace(int n, {required bool descent}) =>
    (descent ? towerLightsLamps : towerLightsWindows)[n - 1];

/// Where the light of place [n] burns: a window's middle, a lamp's flame
/// (the top of its box; the pool lies under it).
Offset _flameOf(int n, bool descent) {
  final place = towerLightsPlace(n, descent: descent);
  return descent ? Offset(place.center.dx, place.top + 7) : place.center;
}

/// The row of the picture kept above the page's foot: the door's sill, the
/// stair's last step.
double _footRow(bool descent) => descent ? 300 : 293;

/// Under this row no light burns: the lowest windows' ledge, the last lamp.
double _lowestRow(bool descent) => descent ? 298 : 259;

/// A fire's own colours turned into another light: each channel is the
/// fire's brightness times [k], plus [o].
ColorFilter _tone(List<double> k, List<double> o) => ColorFilter.matrix([
      for (var c = 0; c < 3; c++) ...[
        k[c] * 0.5,
        k[c] * 0.4,
        k[c] * 0.1,
        0,
        o[c]
      ],
      0, 0, 0, 1, 0, //
    ]);

final Map<TowerLight, ColorFilter?> _tones = {
  TowerLight.fire: null,
  TowerLight.ember: _tone([0.50, 0.13, 0.10], [26, 12, 18]),
  TowerLight.fell: _tone([0.85, 0.10, 0.12], [70, 6, 14]),
};

/// The tower's front (or the Descent's stair) with its lights.
class TowerLights extends StatelessWidget {
  const TowerLights({
    super.key,
    required this.won,
    this.best = 0,
    this.fell,
    this.descent = false,
    this.fresh,
    this.glow,
    this.veil = 0,
    this.topClear = 0,
    this.footClear = 0,
    this.focus,
    this.focusAt = 0.5,
    this.label,
  });

  /// Floors won in the run shown (0: none).
  final int won;

  /// The best floor ever reached: embers up to it.
  final int best;

  /// The floor the hero fell on: red.
  final int? fell;

  /// The Green Descent's stair and lamps instead of the tower.
  final bool descent;

  /// The place lit just now: it glows as [glow] runs from 0 to 1.
  final int? fresh;
  final Animation<double>? glow;

  /// How much of the page's colour lies over the stone (never the lights).
  final double veil;

  /// What covers the picture at the top and at the foot (a bar, buttons).
  /// The door's sill stands above [footClear]; the highest light stays
  /// below [topClear] (the deepest lamp above the foot, on the Descent).
  final double topClear;
  final double footClear;

  /// A place to hold at [focusAt] of the box's height (the floor one fell
  /// on, in the gap of the end page) instead.
  final int? focus;
  final double focusAt;

  /// What a screen reader says in place of the picture.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
        key: const Key('tower_lights'),
        image: true,
        label: label,
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth, h = box.maxHeight;
              final s = math.max(
                w / towerLightsSize.width,
                h / towerLightsSize.height,
              );
              final ph = towerLightsSize.height * s;
              final ox = (w - towerLightsSize.width * s) / 2;
              final lights = towerLightsOf(
                won: won,
                best: best,
                fell: fell,
                descent: descent,
              );
              var oy = (h - ph) / 2;
              final held = focus;
              if (held != null) {
                oy = h * focusAt -
                    towerLightsPlace(held, descent: descent).center.dy * s;
              } else if (footClear > 0) {
                // The door's sill above what covers the foot, as long as the
                // picture still reaches the page's foot; it rises past that
                // only to keep the lowest lights clear.
                oy = math.max(h - ph, h - footClear - _footRow(descent) * s);
                final lowest = _lowestRow(descent) * s;
                if (lowest + oy > h - footClear) oy = h - footClear - lowest;
              }
              // The picture never leaves a gap at the top, but under what
              // covers the page there when a place is held ([topClear]).
              final low =
                  math.min(0.0, h - (held == null ? footClear : 0) - ph);
              oy = oy.clamp(low, held == null ? 0.0 : topClear);
              // The furthest light stays in view: the highest window, the
              // deepest lamp.
              final far = lights.lastIndexWhere((l) => l != null) + 1;
              if (far > 0 && held == null) {
                final place = towerLightsPlace(far, descent: descent);
                if (!descent && place.top * s + oy < topClear + 4) {
                  oy = math.min(0.0, topClear + 4 - place.top * s);
                }
                if (descent && place.bottom * s + oy > h - footClear - 4) {
                  oy = math.max(low, h - footClear - 4 - place.bottom * s);
                }
              }
              // A whole row under the top edge, or none: a row the edge would
              // cut is pushed out of view, or pulled whole into it when one of
              // its windows is lit.
              if (!descent && held == null) {
                for (var i = 0; i < towerLightsWindows.length; i += 3) {
                  final top = towerLightsWindows[i].top * s + oy;
                  final bottom = towerLightsWindows[i].bottom * s + oy;
                  if (top >= topClear || bottom <= topClear) continue;
                  final lit = lights.skip(i).take(3).any((l) => l != null);
                  oy = lit
                      ? math.min(0.0, oy + topClear + 4 - top)
                      : math.max(low, oy - (bottom - topClear) - 2);
                  break;
                }
              }
              Widget picture(String name) => Image.asset(
                    '$_dir$name',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  );
              Widget toned(TowerLight light, Widget child) {
                final tone = _tones[light];
                return tone == null
                    ? child
                    : ColorFiltered(colorFilter: tone, child: child);
              }

              final frame =
                  Rect.fromLTWH(ox, oy, towerLightsSize.width * s, ph);
              return ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(child: ColoredBox(color: inkDeep)),
                    Positioned.fromRect(
                      key: const Key('tower_lights_plate'),
                      rect: frame,
                      child: picture(
                          descent ? 'stair_dark.png' : 'tower_dark.png'),
                    ),
                    // Where the picture ends above the page's foot (lifted to
                    // keep its lights clear of the buttons), its last rows fade
                    // into the ground: no straight edge.
                    if (frame.bottom < h - 0.5)
                      Positioned(
                        key: const Key('tower_lights_fade'),
                        left: 0,
                        right: 0,
                        top: frame.bottom - 14 * s,
                        height: 14 * s + 1,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [inkDeep.withValues(alpha: 0), inkDeep],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (veil > 0)
                      Positioned.fill(
                        child: ColoredBox(
                          color: Theme.of(context)
                              .colorScheme
                              .surface
                              .withValues(alpha: veil),
                        ),
                      ),
                    // One layer for each kind of light: the fires' picture cut
                    // to that kind's places, in its tone.
                    for (var k = 0; k < (descent ? _lampLayers : 1); k++)
                      for (final light in TowerLight.values)
                        if ([
                          for (var i = k;
                              i < lights.length;
                              i += descent ? _lampLayers : 1)
                            if (lights[i] == light)
                              towerLightsPlace(i + 1, descent: descent),
                        ]
                            case final places when places.isNotEmpty)
                          Positioned.fromRect(
                            rect: frame,
                            child: toned(
                              light,
                              ClipPath(
                                clipper: _Places(places),
                                child: picture(
                                  descent
                                      ? 'stair_fire_$k.png'
                                      : 'tower_fire.png',
                                ),
                              ),
                            ),
                          ),
                    if (fresh case final lit? when glow != null)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            key: const Key('tower_lights_glow'),
                            painter: _Glow(
                              glow!,
                              _flameOf(lit, descent) * s + Offset(ox, oy),
                              s,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );
}

/// The places of one kind of light, in the picture's pixels.
class _Places extends CustomClipper<Path> {
  _Places(this.windows);
  final List<Rect> windows;

  @override
  Path getClip(Size size) {
    final s = size.width / towerLightsSize.width;
    final path = Path();
    for (final r in windows) {
      path.addRect(
        Rect.fromLTRB(r.left * s, r.top * s, r.right * s, r.bottom * s),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(_Places old) => !_same(old.windows, windows);

  static bool _same(List<Rect> a, List<Rect> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// How strong the new light's halo is at [t] of its second: up in a fifth of
/// it, then down to nothing.
double towerLightsGlowAt(double t) =>
    t <= 0 || t >= 1 ? 0 : (t < 0.2 ? t / 0.2 : (1 - t) / 0.8);

/// The new light's halo: four stepped rings, as pixels would draw them.
class _Glow extends CustomPainter {
  _Glow(this.t, this.at, this.s) : super(repaint: t);
  final Animation<double> t;
  final Offset at;
  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    final k = towerLightsGlowAt(t.value);
    if (k <= 0) return;
    const rings = [(20.0, 0.10), (15.0, 0.14), (11.0, 0.20), (7.0, 0.28)];
    for (final (radius, alpha) in rings) {
      canvas.drawCircle(
        at,
        radius * s,
        Paint()
          ..isAntiAlias = false
          ..color = inkGold.withValues(alpha: alpha * k),
      );
    }
    canvas.drawCircle(
      at,
      4 * s,
      Paint()
        ..isAntiAlias = false
        ..color = inkPaper.withValues(alpha: 0.5 * k),
    );
  }

  @override
  bool shouldRepaint(_Glow old) => old.at != at || old.s != s;
}

/// The second after a guardian's win: the view pulls back to the tower, the
/// new window catches, and the page goes on. A tap skips it. Under Reduce
/// Motion the window is simply lit: no halo.
Future<void> showTowerLightsMoment(
  BuildContext context, {
  required int won,
  int best = 0,
  bool descent = false,
  String? label,
}) async {
  if (!towerLightsMomentOn) return;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    // The view draws its own ground, and comes and goes in one frame: it
    // covers the page while that page changes under it, and a route that
    // fades out lets taps through to a page not yet seen (a quick second
    // tap would choose a card there).
    barrierColor: inkDeep.withValues(alpha: 0),
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, __) =>
        _Moment(won: won, best: best, descent: descent, label: label),
  );
}

/// Tests that play a climb turn the second off (as towerEntryPlays).
bool towerLightsMomentOn = true;

/// How long the tower is shown after a guardian's win.
const Duration towerLightsMoment = Duration(milliseconds: 1000);

class _Moment extends StatefulWidget {
  const _Moment({
    required this.won,
    required this.best,
    required this.descent,
    this.label,
  });
  final int won;
  final int best;
  final bool descent;
  final String? label;

  @override
  State<_Moment> createState() => _MomentState();
}

class _MomentState extends State<_Moment> with SingleTickerProviderStateMixin {
  // The second's clock, halo or not: it closes the view when it ends.
  late final AnimationController _second =
      AnimationController(vsync: this, duration: towerLightsMoment)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _close();
        });
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _second.forward();
  }

  void _close() {
    if (_closed || !mounted) return;
    // Already gone (the phone's Back): a second pop would close the page
    // under the view.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _second.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      key: const Key('tower_lights_moment'),
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: TowerLights(
        won: widget.won,
        best: widget.best,
        descent: widget.descent,
        fresh: widget.won,
        glow: still ? null : _second,
        label: widget.label,
      ),
    );
  }
}
