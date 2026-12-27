// Weather on the ink pieces (v2.1, UX-2): snow, dust, ash and rain build up on
// a piece while a screen is open, a tap knocks them off, fog is a veil. Snow
// is a field since v2.10.17 (ink_snowfall.dart): the pieces register their top
// edge with the scope, one painter draws the falling flakes and the drifts.
//
// - ONE clock per screen: a [WeatherScope] holds the seconds on screen and
//   tells the pieces below it twice a second (a periodic timer, not a ticker:
//   no frame is asked for between two steps). Pieces repaint from it without
//   rebuilding, and a cap re-lays its path only when its quantised level moves.
// - The level of a cap is `seconds / (30 / fall)`, 0 to 1: 30 s to heavy in the
//   hardest fall, longer in a light one. It stops at [inkCapMaxHeight], above
//   the label's room (a cap sits on the top edge, outside the box).
// - A tap on a piece (the tap goes on to the button) knocks its cap off in a
//   puff over 450 ms, then it builds again from nothing. The controller lives
//   only while it knocks.
// - The level is kept in memory per scope id: a rebuild keeps it, leaving and
//   coming back returns it less the time away (a loss of 1 per 120 s of cap).
// - Reduce motion: a fixed medium cap (level 0.5), no timer, no falling.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../data/climate.dart' show WeatherKind;
import 'ink_palette.dart';
import 'ink_season_settle.dart';
import 'ink_seasons.dart' show TowerSeason, towerSeasonLeavesOn;
import 'ink_seed.dart';
import 'ink_snowfall.dart';
import '../../../widgets/weather_holes.dart' show WeatherBehindPieces;
import 'ink_storm.dart' show towerGust;

/// The tallest a cap grows, in logical pixels above the piece's top edge.
const double inkCapMaxHeight = 12;

/// How long a cap takes to reach its heavy height at [fall] (0 to 1).
double _inkSecondsToHeavy(double fall) => 30 / fall.clamp(0.3, 1.0);

/// The level (0 to 1) of a cap [seconds] after it started at [fall].
double _inkLevelAfter(double seconds, double fall) =>
    (seconds / _inkSecondsToHeavy(fall)).clamp(0.0, 1.0);

/// The level a reduced-motion screen shows.
const double inkMediumLevel = 0.5;

/// The levels kept between visits, in memory: scope id to (seconds, saved at).
class InkWeatherStore {
  InkWeatherStore._();
  static final Map<String, (double, DateTime)> _kept = {};

  static void save(String id, double seconds) =>
      _kept[id] = (seconds, DateTime.now());

  /// The seconds a scope starts with: those it had, less the time away
  /// (1 of level per 120 s away, in seconds of build-up).
  static double restore(String id, double fall, [DateTime? now]) {
    final k = _kept[id];
    if (k == null) return 0;
    final away = (now ?? DateTime.now()).difference(k.$2).inSeconds;
    final loss = away * _inkSecondsToHeavy(fall) / 120;
    return math.max(0, k.$1 - loss);
  }

  static void reset() => _kept.clear();
}

/// What can be seen of [box]: [alpha] the product of the opacities above it
/// (0 when an ancestor is offstage), [clip] the rect, in global coordinates,
/// the clips above it leave visible (null: none).
({double alpha, Rect? clip}) inkSightOf(RenderBox box) {
  var alpha = 1.0;
  Rect? clip;
  RenderObject child = box;
  var parent = box.parent;
  while (parent != null) {
    if (parent is RenderOffstage) {
      if (parent.offstage) alpha = 0;
    } else if (parent is RenderOpacity) {
      alpha *= parent.opacity;
    } else if (parent is RenderAnimatedOpacity) {
      alpha *= parent.opacity.value;
    }
    final c = parent.describeApproximatePaintClip(child);
    if (c != null) {
      final g = MatrixUtils.transformRect(parent.getTransformTo(null), c);
      clip = clip == null ? g : clip.intersect(g);
    }
    child = parent;
    parent = parent.parent;
  }
  return (alpha: alpha.clamp(0.0, 1.0), clip: clip);
}

/// A panel the season's leaves and petals fall behind without being a weather
/// piece (no cap, no frost): it registers its box with the scope's clock.
class InkSeasonBehind extends StatefulWidget {
  const InkSeasonBehind({
    super.key,
    required this.child,
    this.minWidth = inkSettleMinWidth,
    this.tight = false,
  });

  final Widget child;

  /// The narrowest box that hides the season's fall: a panel is at least
  /// [inkSettleMinWidth] wide; a title or a tab may be less.
  final double minWidth;

  /// Sized to [child] (a line of text in a stretched column covers its own
  /// width, not the row's).
  final bool tight;

  @override
  State<InkSeasonBehind> createState() => _InkSeasonBehindState();
}

class _InkSeasonBehindState extends State<InkSeasonBehind>
    implements SeasonOccluder {
  final GlobalKey _boxKey = GlobalKey(debugLabel: 'ink_season_behind');
  InkWeatherClock? _clock;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final clock = _InkWeather.maybeOf(context);
    // Always registered: the season's and the reward's leaves both go behind.
    final wanted = clock;
    if (identical(wanted, _clock)) return;
    _clock?.occluders.remove(this);
    _clock = wanted;
    wanted?.occluders.add(this);
  }

  @override
  Rect? occluderRect() {
    final box = snowBox(_boxKey);
    if (box == null || box.size.width < widget.minWidth) return null;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return null;
    final sight = inkSightOf(box);
    if (sight.alpha < 0.5) return null;
    var r = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (sight.clip != null) r = r.intersect(sight.clip!);
    return r.isEmpty ? null : r;
  }

  @override
  void dispose() {
    _clock?.occluders.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = KeyedSubtree(key: _boxKey, child: widget.child);
    return widget.tight
        ? Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: body,
          )
        : body;
  }
}

/// A panel or a button that things falling over the screen go behind: the
/// season's leaves and petals (ink_seasons.dart) are not drawn over its box.
abstract class SeasonOccluder {
  /// The box, in global coordinates, that hides what falls behind it, or null
  /// when it hides none (too small to be a panel, hidden, clipped away).
  Rect? occluderRect();
}

/// The one clock of a screen. The pieces below read it.
class InkWeatherClock {
  InkWeatherClock._(
    this.kind,
    this.fall,
    this.reduceMotion,
    this.snow,
    this.seconds,
    this.season,
  );

  factory InkWeatherClock(
    WeatherKind kind,
    double fall, {
    required double start,
    required bool reduceMotion,
    TowerSeason? season,
  }) {
    // Snow runs on the field's own clock.
    final snow = kind == WeatherKind.snow
        ? SnowField(fall: fall, reduceMotion: reduceMotion, start: start)
        : null;
    return InkWeatherClock._(
      kind,
      fall,
      reduceMotion,
      snow,
      snow?.time ?? ValueNotifier<double>(start),
      season,
    );
  }

  /// Screen seconds, for the layers that move every frame (the drift, the
  /// storm, the embers, the seasons). The snow's own clock is this one (thirty
  /// a second); any other weather ticks it from ONE vsync ticker only while a
  /// layer holds it, so a screen with none asks for no frame between two of
  /// the caps' steps. A slow layer takes only every other tick of it.
  late final ValueNotifier<double> frames = snow?.time ?? ValueNotifier(0);

  int _holds = 0;
  VoidCallback? _framesOn, _framesOff;

  /// A layer asks for the frame clock (and gives it back with
  /// [releaseFrames]); the one timer runs while any holds it.
  void holdFrames() {
    if (++_holds == 1) _framesOn?.call();
  }

  void releaseFrames() {
    if (_holds > 0 && --_holds == 0) _framesOff?.call();
  }

  /// The frame timers running (the test of "one clock for every layer").
  static int frameTimers = 0;

  /// The snow of this screen (null for any other weather): its pieces and
  /// its clock.
  final SnowField? snow;

  /// The pieces the season's falling layer goes behind (they register while
  /// the season is on).
  final List<SeasonOccluder> occluders = [];

  final WeatherKind kind;
  final double fall;
  final bool reduceMotion;

  /// The season the pieces wear (leaves and petals resting on their top edge,
  /// frost at their corners), or null (no season on this floor).
  final TowerSeason? season;

  /// Seconds on screen, steps of half a second (a fixed one under reduce
  /// motion). Pieces repaint when it moves.
  final ValueNotifier<double> seconds;

  /// How many clocks are running (the test of "one per screen").
  static int live = 0;

  bool get active => kind != WeatherKind.clear && kind != WeatherKind.cloud;

  /// Whether the half-second clock runs (a weather that builds up on the
  /// pieces, or a season that settles on them).
  bool get steps => active || season != null;
}

class _InkWeather extends InheritedWidget {
  const _InkWeather({required this.clock, required super.child});
  final InkWeatherClock clock;

  static InkWeatherClock? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InkWeather>()?.clock;

  @override
  bool updateShouldNotify(_InkWeather old) =>
      old.clock.kind != clock.kind ||
      old.clock.season != clock.season ||
      old.clock.fall != clock.fall ||
      old.clock.reduceMotion != clock.reduceMotion;
}

/// The weather clock of the scope above [context], or null (no scope).
InkWeatherClock? inkWeatherClockOf(BuildContext context) =>
    _InkWeather.maybeOf(context);

/// The snow field of the weather scope above [context], or null (no scope, or
/// another weather).
SnowField? inkSnowFieldOf(BuildContext context) =>
    _InkWeather.maybeOf(context)?.snow;

/// While mounted, the scope's overlay leaves the flakes out: the fight draws
/// them itself, behind its figures (SnowFlakesLayer).
class SnowFlakesHandOff extends StatefulWidget {
  const SnowFlakesHandOff({super.key, required this.child});

  final Widget child;

  @override
  State<SnowFlakesHandOff> createState() => _SnowFlakesHandOffState();
}

class _SnowFlakesHandOffState extends State<SnowFlakesHandOff> {
  SnowField? _field;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final f = inkSnowFieldOf(context);
    if (f != _field) {
      _field?.overlayFlakes = true;
      _field = f;
      f?.overlayFlakes = false;
    }
  }

  @override
  void dispose() {
    _field?.overlayFlakes = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The weather of a screen: put it above the pieces. Without one (the home
/// menu, the story) the pieces draw no weather.
class WeatherScope extends StatefulWidget {
  const WeatherScope({
    super.key,
    required this.id,
    required this.kind,
    required this.fall,
    required this.child,
    this.season,
  });

  /// The season the pieces wear (null: none).
  final TowerSeason? season;

  /// What keeps the level between visits (the Tower's screens share one).
  final String id;
  final WeatherKind kind;

  /// How hard it falls, 0 to 1.
  final double fall;
  final Widget child;

  @override
  State<WeatherScope> createState() => _WeatherScopeState();
}

class _WeatherScopeState extends State<WeatherScope>
    with SingleTickerProviderStateMixin {
  InkWeatherClock? _clock;
  Timer? _timer;
  Ticker? _frameTicker;
  bool _frameRunning = false;
  double _frameFrom = 0;
  bool? _reduce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_clock == null || reduce != _reduce) _start(reduce);
  }

  @override
  void didUpdateWidget(WeatherScope old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind ||
        old.fall != widget.fall ||
        old.season != widget.season) {
      _start(_reduce ?? false, keepSeconds: true);
    }
  }

  void _start(bool reduce, {bool keepSeconds = false}) {
    final had = keepSeconds ? _clock?.seconds.value : null;
    _stop();
    _reduce = reduce;
    final start = reduce
        ? inkMediumLevel * _inkSecondsToHeavy(widget.fall)
        : (had ?? InkWeatherStore.restore(widget.id, widget.fall));
    final clock = InkWeatherClock(
      widget.kind,
      widget.fall,
      start: start,
      reduceMotion: reduce,
      season: widget.season,
    );
    _clock = clock;
    InkWeatherClock.live++;
    if (!reduce && clock.snow == null) {
      // The frame clock of any other weather (clear included): one timer,
      // while a layer holds it.
      clock._framesOn = () {
        if (_frameRunning) return;
        _frameRunning = true;
        InkWeatherClock.frameTimers++;
        _frameFrom = clock.frames.value;
        _frameTicker ??= createTicker((e) {
          final c = _clock;
          if (c != null) c.frames.value = _frameFrom + e.inMicroseconds / 1e6;
        });
        _frameTicker!.start();
      };
      clock._framesOff = _stopFrameTimer;
    }
    if (clock.steps && !reduce) {
      if (clock.snow != null) {
        // The snow moves: thirty frames a second, time on screen.
        _timer = Timer.periodic(
          const Duration(milliseconds: 33),
          (_) => clock.seconds.value += 0.033,
        );
      } else {
        // Half a second a tick: time on screen, not wall time (a paused app
        // builds nothing up), and a cap re-lays at most twice a second.
        _timer = Timer.periodic(
          const Duration(milliseconds: 500),
          (_) => clock.seconds.value += 0.5,
        );
      }
    }
  }

  void _stopFrameTimer() {
    if (!_frameRunning) return;
    _frameRunning = false;
    _frameTicker?.stop();
    InkWeatherClock.frameTimers--;
  }

  void _stop() {
    final clock = _clock;
    _timer?.cancel();
    _timer = null;
    _stopFrameTimer();
    if (clock == null) return;
    clock._framesOn = null;
    clock._framesOff = null;
    if (!clock.reduceMotion) {
      InkWeatherStore.save(widget.id, clock.seconds.value);
    }
    InkWeatherClock.live--;
    _clock = null;
  }

  @override
  void dispose() {
    final clock = _clock;
    _stop();
    _frameTicker?.dispose();
    clock?.seconds.dispose();
    if (clock != null && clock.snow == null) clock.frames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = _clock!;
    final snow = clock.snow;
    // The snow is drawn over everything under the scope, by one painter.
    final child = snow == null
        ? widget.child
        : Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              Positioned.fill(
                  child:
                      WeatherBehindPieces(child: SnowfallLayer(field: snow))),
            ],
          );
    return _InkWeather(clock: clock, child: child);
  }
}

/// A piece under the weather: it draws the cap, the wet or the veil over its
/// child, and a tap on it (which still goes on to the child) knocks the cap
/// off. Without a [WeatherScope] above, or in clear weather, it is the child.
class InkWeatherPiece extends StatefulWidget {
  const InkWeatherPiece({
    super.key,
    required this.seed,
    required this.child,
    this.edge,
    this.edgeInset,
    this.knockOn,
    this.knockWhen,
  });

  final InkSeed seed;
  final Widget child;

  /// The top edge the snow rests on, in the piece's own coordinates, from its
  /// left end to its right; the whole top by default (a slanted panel gives
  /// its slanted top).
  final (Offset, Offset)? edge;

  /// Without an [edge]: how far the drift's ends sit in from the piece's box,
  /// and how far down its top lies (`left`, `top`, `right`), for a piece whose
  /// painted top edge is inside its box (a frame with a clear margin). The
  /// drift never reaches past the corners of what is drawn.
  final EdgeInsets? edgeInset;

  /// Knocks the snow off whenever [knockOn] notifies and [knockWhen] says so
  /// (a blow landing on a panel).
  final Listenable? knockOn;
  final bool Function()? knockWhen;

  @override
  State<InkWeatherPiece> createState() => InkWeatherPieceState();
}

class InkWeatherPieceState extends State<InkWeatherPiece>
    with TickerProviderStateMixin
    implements SnowPiece, SeasonOccluder {
  AnimationController? _knock;
  double _baseline = 0;
  InkWeatherClock? _clock;

  // ---- Snow (the field of the scope; ink_snowfall.dart) ----

  final GlobalKey _boxKey = GlobalKey(debugLabel: 'ink_weather_piece');
  SnowField? _field;
  ModalRoute<dynamic>? _route;
  final List<double> _knocks = [];

  /// The snow this piece is registered with (what the tests read).
  SnowField? get snowField => _field;

  @override
  int get snowId => widget.seed.n;

  @override
  List<double> get snowKnocks => _knocks;

  @override
  (Offset, Offset)? snowEdge() {
    // Not under a route that covers it (a dialog, another page).
    if (_route != null && !_route!.isCurrent) return null;
    final box = snowBox(_boxKey);
    if (box == null) return null;
    final inset = widget.edgeInset ?? const EdgeInsets.fromLTRB(4, 0, 4, 0);
    final e = widget.edge ??
        (
          Offset(inset.left, inset.top),
          Offset(math.max(inset.left, box.size.width - inset.right), inset.top),
        );
    return (box.localToGlobal(e.$1), box.localToGlobal(e.$2));
  }

  /// A panel's box (a piece at least [inkSettleMinWidth] wide and 24 high)
  /// that is on screen and shown: what the season's leaves and petals go
  /// behind.
  @override
  Rect? occluderRect() {
    final box = snowBox(_boxKey);
    if (box == null) return null;
    if (box.size.width < inkSettleMinWidth || box.size.height < 24) {
      return null;
    }
    if (_route != null && !_route!.isCurrent) return null;
    final sight = snowSight();
    if (sight.alpha < 0.5) return null;
    var r = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (sight.clip != null) r = r.intersect(sight.clip!);
    return r.isEmpty ? null : r;
  }

  void _useOccluder(InkWeatherClock? clock) {
    final wanted = clock;
    if (identical(wanted, _occluded)) return;
    _occluded?.occluders.remove(this);
    _occluded = wanted;
    wanted?.occluders.add(this);
  }

  InkWeatherClock? _occluded;

  @override
  ({double alpha, Rect? clip}) snowSight() {
    final box = snowBox(_boxKey);
    return box == null ? (alpha: 0, clip: null) : inkSightOf(box);
  }

  /// A tap, or a blow on a panel: the snow of this piece comes off.
  void _snowKnock() {
    final f = _field;
    if (f == null || f.reduceMotion) return;
    final now = f.time.value;
    if (_knocks.isNotEmpty && now - _knocks.last < 0.6) return;
    _knocks.add(now);
    if (_knocks.length > 6) _knocks.removeAt(0);
  }

  void _onKnockSignal() {
    if (widget.knockWhen?.call() ?? true) _snowKnock();
  }

  void _useField(SnowField? field) {
    if (identical(field, _field)) return;
    _field?.pieces.remove(this);
    _field = field;
    field?.pieces.add(this);
  }

  @override
  void didUpdateWidget(InkWeatherPiece oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.knockOn != widget.knockOn) {
      oldWidget.knockOn?.removeListener(_onKnockSignal);
      widget.knockOn?.addListener(_onKnockSignal);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.knockOn?.addListener(_onKnockSignal);
  }

  /// The level of this piece now (0 to 1): what the tests read.
  double get level {
    final c = _clock;
    if (c == null || !c.active) return 0;
    if (c.reduceMotion) return inkMediumLevel;
    return _inkLevelAfter(c.seconds.value - _baseline, c.fall);
  }

  /// Whether a knock is under way.
  bool get knocking => _knock != null;

  void _knocked() {
    final c = _clock;
    if (c == null || !c.active || c.reduceMotion || _knock != null) return;
    if (level < 0.05) return;
    final puff = level;
    _knockLevel = puff;
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _knock = ctrl;
    ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        // It builds again from nothing, at the clock's time of the knock.
        _baseline = c.seconds.value;
        ctrl.dispose();
        if (mounted) setState(() => _knock = null);
        _knock = null;
      }
    });
    setState(() {});
    ctrl.forward();
  }

  double _knockLevel = 0.8;

  @override
  void dispose() {
    widget.knockOn?.removeListener(_onKnockSignal);
    _useField(null);
    _useOccluder(null);
    _knock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = _InkWeather.maybeOf(context);
    _clock = clock;
    _route = ModalRoute.of(context);
    _useField(clock?.snow);
    _useOccluder(clock);
    final body = _weatherBody(context, clock);
    final season = clock?.season;
    // A season settles on the piece: leaves and petals on its top edge, frost
    // at its corners (ink_season_settle.dart).
    final settled = clock == null ||
            season == null ||
            !inkSeasonSettles(season) ||
            (season != TowerSeason.winter && !towerSeasonLeavesOn)
        ? body
        : InkSeasonSettle(
            clock: clock,
            season: season,
            seed: widget.seed,
            child: body,
          );
    // The piece's box, for the snow's edge, what can be seen of it and what
    // the season falls behind.
    return KeyedSubtree(key: _boxKey, child: settled);
  }

  Widget _weatherBody(BuildContext context, InkWeatherClock? clock) {
    if (clock == null || !clock.active) return widget.child;
    // Snow: the piece only registers its edge and takes a tap as a knock; the
    // scope draws the drift and the flakes.
    if (clock.snow != null) {
      return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _snowKnock(),
        child: widget.child,
      );
    }
    final kind = clock.kind;
    // Fog is a mist behind the content (ink_mist.dart): a piece, a button
    // above all, wears no veil of it.
    if (kind == WeatherKind.fog) return widget.child;
    Widget body = widget.child;
    if (kind == WeatherKind.rain) {
      body = ValueListenableBuilder<double>(
        valueListenable: clock.seconds,
        builder: (context, _, child) => ColorFiltered(
          colorFilter: ColorFilter.mode(
            inkBlack.withValues(alpha: 0.16 * _wet),
            BlendMode.srcATop,
          ),
          child: child,
        ),
        child: body,
      );
    }
    final painter = InkSkyPainter(
      kind: kind,
      fall: clock.fall,
      seed: widget.seed,
      level: () => level,
      wet: () => _wet,
      knock: () => _knock?.value ?? 0,
      knockLevel: () => _knockLevel,
      repaint: Listenable.merge([clock.seconds, if (_knock != null) _knock!]),
    );
    // A storm's gusts lean the piece a pixel or two (ink_storm.dart).
    if (kind == WeatherKind.rain || kind == WeatherKind.dust) {
      body = ValueListenableBuilder<double>(
        valueListenable: towerGust,
        builder: (context, gust, child) => Transform.translate(
          offset: Offset(math.max(0.0, gust - 0.45) * 3.5, 0),
          child: child,
        ),
        child: body,
      );
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _knocked(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          body,
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: painter)),
          ),
        ],
      ),
    );
  }

  /// How wet it is (rain): 0 to 1 over about 8 s at full fall.
  double get _wet {
    final c = _clock;
    if (c == null) return 0;
    if (c.reduceMotion) return 0.8;
    return ((c.seconds.value - _baseline) / (8 / c.fall.clamp(0.3, 1.0))).clamp(
      0.0,
      1.0,
    );
  }
}

// ---- the drawing ------------------------------------------------------------

/// The profile of a drift along its length (0 to 1): thin at the ends, thickest
/// toward the windward side, lumpy but smooth, never a repeating scallop.
double _inkDriftProfile(double x, int seed, double wind) {
  final peak = 0.5 + wind * 0.18;
  final base = math
      .pow(math.sin(math.pi * math.pow(x, math.log(0.5) / math.log(peak))), 0.8)
      .toDouble();
  final lump = 0.78 +
      0.22 * math.sin(x * 5.3 + seed * 1.7) * math.cos(x * 2.1 + seed) +
      0.12 * math.sin(x * 11.0 + seed * 0.6);
  return (base * lump).clamp(0.0, 1.2);
}

class InkSkyPainter extends CustomPainter {
  InkSkyPainter({
    required this.kind,
    required this.fall,
    required this.seed,
    required this.level,
    required this.wet,
    required this.knock,
    required this.knockLevel,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final WeatherKind kind;
  final double fall;
  final InkSeed seed;
  final double Function() level;
  final double Function() wet;
  final double Function() knock;
  final double Function() knockLevel;

  /// Where a cap of [level] lies on a piece [size] big: above the top edge
  /// (flakes a little higher). A label inside the box never meets it.
  static Rect capBounds(Size size, double level) {
    final h = inkCapMaxHeight * level;
    return Rect.fromLTRB(0, -h - 6, size.width, 2);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final r = math.Random(seed.n * 97 + 3);
    final wind = (seed.n % 3 - 1) * 0.8;
    switch (kind) {
      case WeatherKind.snow:
        _drift(canvas, s, r, wind, inkPaper, const Color(0xFFC9D2D6));
      case WeatherKind.dust:
        _drift(
          canvas,
          s,
          r,
          wind,
          inkSand,
          const Color(0xFF9C8660),
          ripples: true,
        );
      case WeatherKind.ash:
        _drift(
          canvas,
          s,
          r,
          wind,
          const Color(0xFF4A4A4E),
          const Color(0xFF2A2A2E),
          height: 0.55,
        );
        final l = level();
        if (l > 0.2 && knock() == 0) {
          for (var i = 0; i < 2 + (l * 6).round(); i++) {
            canvas.drawCircle(
              Offset(r.nextDouble() * s.width, -2 - r.nextDouble() * 5 * l),
              0.9,
              Paint()..color = const Color(0xFFD06A1E),
            );
          }
        }
      case WeatherKind.rain:
        _rain(canvas, s, r);
      case WeatherKind.fog:
        canvas.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), [
              inkGrey.withValues(alpha: 0.05),
              inkGrey.withValues(alpha: 0.2 + 0.2 * fall),
            ]),
        );
      default:
        break;
    }
  }

  void _drift(
    Canvas canvas,
    Size s,
    math.Random r,
    double wind,
    Color top,
    Color shade, {
    bool ripples = false,
    double height = 1,
  }) {
    final k = knock();
    final lift = k * 20;
    final fade = (1 - k).clamp(0.0, 1.0);
    final lv = level();
    final h = inkCapMaxHeight * lv * height;
    if (h > 0.4 && fade > 0) {
      final pts = <Offset>[];
      for (var x = 0.0; x <= 1.0001; x += 1 / math.max(8, s.width / 2.5)) {
        pts.add(
          Offset(x * s.width, 1 + lift - _inkDriftProfile(x, seed.n, wind) * h),
        );
      }
      final path = Path()
        ..moveTo(-1, 2 + lift)
        ..lineTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length - 1; i++) {
        final mid = Offset(
          (pts[i].dx + pts[i + 1].dx) / 2,
          (pts[i].dy + pts[i + 1].dy) / 2,
        );
        path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
      }
      path
        ..lineTo(s.width + 1, 2 + lift)
        ..close();
      canvas.drawPath(path, Paint()..color = shade.withValues(alpha: fade));
      canvas.save();
      canvas.translate(0, -1.2);
      canvas.drawPath(path, Paint()..color = top.withValues(alpha: fade));
      canvas.restore();
      if (ripples) {
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(s.width * (0.2 + 0.15 * i), -h * 0.35 + lift),
            Offset(s.width * (0.35 + 0.15 * i), -h * 0.45 + lift),
            Paint()
              ..color = shade.withValues(alpha: 0.6 * fade)
              ..strokeWidth = 0.8,
          );
        }
      }
      for (var i = 0; i < (lv * 7).round(); i++) {
        final x = r.nextDouble() * s.width;
        canvas.drawCircle(
          Offset(
            x,
            1 +
                lift -
                _inkDriftProfile(x / s.width, seed.n, wind) * h -
                1.5 -
                r.nextDouble() * 4,
          ),
          0.7 + r.nextDouble() * 1.1,
          Paint()..color = top.withValues(alpha: 0.9 * fade),
        );
      }
    }
    // The knock: a puff of flakes thrown off, the size of the cap it was.
    if (k > 0 && k < 1) {
      final n = (knockLevel() * 14).round();
      for (var i = 0; i < n; i++) {
        final a = r.nextDouble() * math.pi * 2;
        final d = k * (8 + r.nextDouble() * 26);
        canvas.drawCircle(
          Offset(
            r.nextDouble() * s.width + math.cos(a) * d * 0.6,
            -2 + math.sin(a).abs() * d,
          ),
          1.0 + r.nextDouble() * 1.8,
          Paint()..color = top.withValues(alpha: (1 - k) * 0.95),
        );
      }
    }
  }

  void _rain(Canvas canvas, Size s, math.Random r) {
    final w = wet();
    // No streak across the piece: it lay over the controls (QA's weather guard);
    // the wet shows in the drips below.
    // The drips start once the piece is wet through.
    final drip = ((w - 0.6) / 0.4).clamp(0.0, 1.0);
    for (var i = 0; i < 4; i++) {
      final x = 8 + r.nextDouble() * (s.width - 16);
      final len = (3 + r.nextDouble() * 11) * drip;
      if (len < 1) continue;
      canvas.drawLine(
        Offset(x, s.height),
        Offset(x, s.height + len),
        Paint()
          ..color = inkSlate
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(
        Offset(x, s.height + len),
        1.8,
        Paint()..color = inkGrey,
      );
    }
  }

  @override
  bool shouldRepaint(InkSkyPainter old) =>
      old.kind != kind || old.fall != fall || old.seed != seed;
}
