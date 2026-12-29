// The city chart as a page the player moves in (see city_chart.dart): it
// opens on the whole city, pinches and wheels in and out, and a tap on a
// district zooms to it -- its houses grow roofs, its buildings their names
// and its ways their pins. Districts the party has not found lie under fog.
// No separate hub: the whole city is the zoomed-out view, and "Whole city"
// is the way back to it.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/city_camera.dart';
import '../../data/journey_rules.dart' show DayPhase;
import '../../data/map_charts.dart';
import '../../data/world_map.dart' show MapLook;
import '../journey_banner_pin.dart' show PinBanner;
import 'city_chart.dart';
import 'city_chart_painter.dart';
import '../motion.dart';
import '../../theme/motion.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/pixel_chip.dart';

/// The words the view says, in the player's language (the host passes them).
class CityChartText {
  const CityChartText({
    this.wholeCity = 'Whole city',
    this.unexplored = 'Not explored yet',
    this.go = 'Go',
    this.walk = 'Walk here',
    this.here = 'You are here',
    this.zoomIn = 'Zoom in',
    this.zoomOut = 'Zoom out',
    this.waysOne = '1 way',
    this.waysMany = '{n} ways',
    this.kinds = const {
      CityWayKind.quest: 'Quest',
      CityWayKind.fight: 'Fight',
      CityWayKind.check: 'Check',
      CityWayKind.shop: 'Shop',
      CityWayKind.road: 'Road',
    },
  });

  final String wholeCity;
  final String unexplored;
  final String go;
  final String walk;
  final String here;
  final String zoomIn;
  final String zoomOut;
  final String waysOne;

  /// With {n} for the count.
  final String waysMany;
  final Map<CityWayKind, String> kinds;

  String ways(int n) => n == 1 ? waysOne : waysMany.replaceAll('{n}', '$n');
}

class CityChartView extends StatefulWidget {
  const CityChartView({
    super.key,
    required this.chart,
    required this.look,
    this.explored,
    this.hereDistrict,
    this.hereWayId,
    this.partyAt,
    this.goalWayId,
    this.text = const CityChartText(),
    this.onWay,
    this.onWalk,
    this.animate = true,
    this.focus,
    this.focusToken = 0,
    this.onFocus,
    this.onPick,
    this.onPickFog,
    this.services = const [],
    this.onService,
    this.rulers = const {},
    this.locked = const {},
    this.holds = const {},
    this.controls = true,
    this.controlsAtFoot = false,
    this.cards = true,
    this.numbers = const {},
    this.banners = const {},
    this.bannersDark = true,
    this.phase = DayPhase.day,
    this.camera,
    this.buildingNames = true,
  });

  /// The Journey's hold on the view (v1.580, city_camera.dart): a shot it
  /// asks for moves the view, and the view reports its zoom back.
  final CityChartCamera? camera;

  /// Whether the story's buildings are named on the plan.
  final bool buildingNames;

  /// A number on each pin by way id (the host's list rows carry the same).
  final Map<String, int> numbers;

  /// Ways that hang as a banner (by way id) rather than a round pin.
  final Map<String, PinBanner> banners;
  final bool bannersDark;

  /// The part of the day the town is drawn at (the world clock's).
  final DayPhase phase;

  /// A district to open on (and to frame again whenever [focus] or
  /// [focusToken] changes); null shows the whole city. The Journey hosts the
  /// chart this way: its District and Town levels set it.
  final String? focus;
  final int focusToken;

  /// Told when the district in view changes (null: the whole city), by a
  /// tap, a pinch or the host.
  final void Function(String? districtId)? onFocus;

  /// Told when a way's pin is tapped (a host with its own sheet), and when
  /// a district not yet found is.
  final void Function(CityChartWay way)? onPick;
  final void Function(CityChartDistrict district)? onPickFog;

  /// The town's service pins, and told when one is tapped.
  final List<CityChartService> services;

  /// The ruling clan's colours by district id.
  final Map<String, CityChartRuler> rulers;

  /// The districts a side quest keeps shut (wave 18): shuttered on the plan.
  final Set<String> locked;

  /// Who holds a district and how firmly, by district id: its crest.
  final Map<String, CityChartHold> holds;
  final void Function(CityChartService service)? onService;

  /// The "Whole city" chip and the zoom buttons, and the card at the foot:
  /// off when a host has its own.
  final bool controls;

  /// The zoom buttons at the foot on the right, where the Journey's map
  /// has them, in place of the top (the city plan page).
  final bool controlsAtFoot;
  final bool cards;

  final CityChart chart;
  final MapLook look;

  /// The ids of the districts the party has found; null for all of them.
  final Set<String>? explored;
  final String? hereDistrict;
  final String? hereWayId;

  /// Where the party's mark is while the host walks it to a way.
  final Offset? partyAt;

  /// The goal the player set, if any (nothing is marked on its own).
  final String? goalWayId;
  final CityChartText text;

  /// A way picked from its card.
  final void Function(CityChartWay way)? onWay;

  /// Walking to a district (free, no road): offered on the district card
  /// when the party is not in it.
  final void Function(CityChartDistrict district)? onWalk;
  final bool animate;

  @override
  State<CityChartView> createState() => _CityChartViewState();
}

class _CityChartViewState extends State<CityChartView>
    with TickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// The party's ring breathing: 0 to 1 over two seconds, again and again,
  /// in [breathSteps] steps. A clock of its own, 20 beats a second, not a
  /// ticker: a ticker asks for a frame at every refresh of the screen for
  /// as long as it runs, and the ring is the only thing moving on a town
  /// left alone. The eye does not tell the two apart on so slow a move.
  final ValueNotifier<double> _breath = ValueNotifier<double>(0);
  Timer? _breathClock;
  int _breathStep = 0;

  /// How many times a second the ring is redrawn, and its steps in a breath.
  static const int breathsPerSecond = 20;
  static const int breathSteps = 2 * breathsPerSecond;

  void _breathe(bool on) {
    if (!on) {
      _breathClock?.cancel();
      _breathClock = null;
      return;
    }
    _breathClock ??= Timer.periodic(
      const Duration(milliseconds: 1000 ~/ breathsPerSecond),
      (_) {
        _breathStep = (_breathStep + 1) % breathSteps;
        _breath.value = _breathStep / breathSteps;
      },
    );
  }

  // The view: canvas = _offset + plan point * _scale.
  double _scale = 1;
  Offset _offset = Offset.zero;
  Size _size = Size.zero;
  double _fitted = 1;
  bool _placed = false;

  // A zoom under way.
  double _fromScale = 1, _toScale = 1;
  Offset _fromOffset = Offset.zero, _toOffset = Offset.zero;

  // A pinch under way.
  double _startScale = 1;
  Offset _startFocal = Offset.zero;
  Offset _startOffset = Offset.zero;

  (DateTime, Offset)? _lastTap;
  String? _focus;
  CityChartWay? _pickedWay;
  CityChartService? _pickedService;
  CityChartDistrict? _pickedFog;
  String? _reportedFocus;

  @override
  void didUpdateWidget(covariant CityChartView old) {
    super.didUpdateWidget(old);
    if (old.camera != widget.camera) {
      old.camera?.removeListener(_onCamera);
      widget.camera?.addListener(_onCamera);
    }
    if (old.focus != widget.focus || old.focusToken != widget.focusToken) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_placed) return;
        final d = widget.focus == null
            ? null
            : widget.chart.districtById(widget.focus!);
        if (d == null) {
          _showWhole();
        } else {
          _showDistrict(d);
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    widget.camera?.addListener(_onCamera);
    _move.addListener(_tick);
  }

  /// Moves and breathes, unless the caller or the platform says no.
  bool get _animate => widget.animate && !stillMotion(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Not under another page either (a ticker is muted there by itself;
    // this clock has to be told).
    _breathe(_animate && TickerMode.valuesOf(context).enabled);
  }

  @override
  void dispose() {
    widget.camera?.removeListener(_onCamera);
    _move.dispose();
    _breathe(false);
    _breath.dispose();
    _redrawn.dispose();
    super.dispose();
  }

  /// Says the view changed (its camera, what is picked): see [build].
  final ValueNotifier<int> _redrawn = ValueNotifier<int>(0);

  /// This view's setState: [fn], then the view's content is rebuilt.
  void _redraw(VoidCallback fn) {
    if (!mounted) return;
    fn();
    _redrawn.value++;
  }

  void _tick() {
    final t = Curves.easeInOutCubic.transform(_move.value);
    _redraw(() {
      _scale = _fromScale + (_toScale - _fromScale) * t;
      _offset = Offset.lerp(_fromOffset, _toOffset, t)!;
    });
  }

  /// The camera's shot (city_camera.dart), taken once the view has its
  /// size: the district's frame (the city's when none) times the shot's
  /// zoom, or the closest zoom for a full shot, on its centre.
  void _onCamera() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _takeShot());
    } else {
      _takeShot();
    }
  }

  void _takeShot() {
    final shot = widget.camera?.shot;
    if (!mounted || !_placed || shot == null) return;
    widget.camera!.taken();
    final d = shot.districtId == null
        ? null
        : widget.chart.districtById(shot.districtId!);
    final box = d?.box ?? widget.chart.bounds;
    // A district is framed with room for its banners and names.
    final framed = d == null ? null : _framed(box, _size);
    final frame = framed?.$1 ??
        math.min(_size.width / box.width, _size.height / box.height);
    final scale = shot.full ? _maxScale : frame * shot.zoom;
    final centre = shot.centre ?? box.center;
    final offset =
        framed != null && shot.centre == null && shot.zoom == 1 && !shot.full
            ? framed.$2
            : Offset(_size.width / 2, _size.height / 2) - centre * scale;
    if (shot.jump || !_animate) {
      final s = scale.clamp(_minScale, _maxScale);
      _redraw(() {
        _scale = s;
        _offset = _clamped(offset, s);
      });
    } else {
      _move.duration = shot.duration;
      _animateTo(scale, offset);
      _move
        ..removeStatusListener(_restoreMove)
        ..addStatusListener(_restoreMove);
    }
    if (d != null) _redraw(() => _focus = d.id);
  }

  void _restoreMove(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _move.removeStatusListener(_restoreMove);
    _move.duration = const Duration(milliseconds: 420);
  }

  double? _reportedZoom;

  /// Tells the camera the view's zoom once it changed.
  void _reportZoom() {
    final camera = widget.camera;
    if (camera == null || !_placed || _scale == _reportedZoom) return;
    _reportedZoom = _scale;
    final zoom = _scale / _fitted;
    final full = _scale >= _maxScale * fullZoomShare;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) camera.report(zoom: zoom, full: full);
    });
  }

  double get _minScale => _fitted * 0.85;
  double get _maxScale => _fitted * 9;

  /// The scale and offset that frame [box] in [size] with room for what
  /// hangs over it: the banners above their buildings (38 px) and the
  /// names under them.
  (double, Offset) _framed(
    Rect box,
    Size size, {
    double top = 48,
    double bottom = 30,
    double side = 16,
    double usable = 1,
  }) {
    // [usable]: the share of the height above whatever covers the foot (a
    // district's card sits below the frame, from 0.42 of the height down
    // to the middle).
    final height = size.height * usable;
    final s = math.min(
      (size.width - 2 * side) / box.width,
      (height - top - bottom) / box.height,
    );
    final centre = Offset(size.width / 2, top + (height - top - bottom) / 2);
    return (s, centre - box.center * s);
  }

  void _fit(Size size) {
    _size = size;
    final b = widget.chart.bounds;
    _fitted = math.min(size.width / b.width, size.height / b.height);
    if (!_placed) {
      _placed = true;
      // A shot asked for before the view had its size.
      if (widget.camera?.pending ?? false) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _takeShot());
      }
      _scale = _fitted;
      _offset = Offset(
        (size.width - b.width * _fitted) / 2,
        (size.height - b.height * _fitted) / 2,
      );
      final d = widget.focus == null
          ? null
          : widget.chart.districtById(widget.focus!);
      if (d != null) {
        final (scale, offset) = _framed(d.box, size);
        _scale = scale.clamp(_minScale, _maxScale);
        _offset = _clamped(offset, _scale);
        _focus = d.id;
      }
    }
  }

  /// Keeps the city from being dragged out of the view altogether.
  Offset _clamped(Offset o, double scale) {
    final b = widget.chart.bounds;
    final w = b.width * scale, h = b.height * scale;
    double axis(double v, double size, double content) {
      if (content <= size) return (size - content) / 2;
      return v.clamp(size - content - size * 0.25, size * 0.25);
    }

    return Offset(axis(o.dx, _size.width, w), axis(o.dy, _size.height, h));
  }

  void _animateTo(double scale, Offset offset) {
    scale = scale.clamp(_minScale, _maxScale);
    offset = _clamped(offset, scale);
    if (!_animate) {
      _redraw(() {
        _scale = scale;
        _offset = offset;
      });
      return;
    }
    _fromScale = _scale;
    _toScale = scale;
    _fromOffset = _offset;
    _toOffset = offset;
    _move.forward(from: 0);
  }

  /// The + button: closer, on the party when it is on the plan (its place
  /// comes to the middle), else about the middle of the view.
  void _zoomInOnParty() {
    final party = _painter().partyPoint;
    final centre = _size.center(Offset.zero);
    if (party == null) {
      _zoomAbout(centre, 1.6);
      return;
    }
    final scale = (_scale * 1.6).clamp(_minScale, _maxScale);
    _animateTo(scale, _clamped(centre - party * scale, scale));
    _redraw(
      () => _focus = scale / _fitted >= cityChartDetailZoom ? _focus : null,
    );
  }

  /// Zooms about the screen point [focal] by [factor].
  void _zoomAbout(Offset focal, double factor) {
    final scale = (_scale * factor).clamp(_minScale, _maxScale);
    final plan = (focal - _offset) / _scale;
    _animateTo(scale, focal - plan * scale);
    _redraw(
      () => _focus = scale / _fitted >= cityChartDetailZoom ? _focus : null,
    );
  }

  void _showWhole() {
    final b = widget.chart.bounds;
    _animateTo(
      _fitted,
      Offset(
        (_size.width - b.width * _fitted) / 2,
        (_size.height - b.height * _fitted) / 2,
      ),
    );
    _redraw(() {
      _focus = null;
      _pickedWay = null;
      _pickedFog = null;
    });
  }

  void _showDistrict(CityChartDistrict d) {
    // Framed with room for its banners and names.
    final (scale, offset) = _framed(d.box, _size, usable: 0.84);
    _animateTo(scale, offset);
    _redraw(() {
      _focus = d.id;
      _pickedWay = null;
      _pickedFog = null;
    });
  }

  bool _known(String id) =>
      widget.explored == null || widget.explored!.contains(id);

  CityChartPainter _painter({
    double pulse = 0,
    ValueListenable<double>? beat,
    CityChartLayer layer = CityChartLayer.all,
  }) =>
      CityChartPainter(
        layer: layer,
        chart: widget.chart,
        palette: ChartPalette.of(widget.look),
        scale: _scale,
        offset: _offset,
        fitted: _fitted,
        explored: widget.explored,
        hereDistrict: widget.hereDistrict,
        hereWayId: widget.hereWayId,
        partyAt: widget.partyAt,
        goalWayId: widget.goalWayId,
        selectedWayId: _pickedWay?.id,
        services: widget.services,
        rulers: widget.rulers,
        locked: widget.locked,
        holds: widget.holds,
        selectedServiceId: _pickedService?.id,
        focusDistrict: _focus,
        numbers: widget.numbers,
        banners: widget.banners,
        bannersDark: widget.bannersDark,
        pulse: pulse,
        beat: beat,
        phase: widget.phase,
        buildingNames: widget.buildingNames,
      );

  /// Where the pin of way [wayId] is, in this widget's own coordinates, and
  /// whether a tap there reaches it (the district shown, the pins drawn):
  /// The building names on the screen: the box of each (in pixels, in the
  /// view's own space) and its text. For tests that look for names over
  /// each other.
  @visibleForTesting
  List<(Rect, String)> debugNames() {
    final painter = _painter();
    return [
      for (final n in painter.nameSpots(size: _size))
        (
          Rect.fromLTWH(
            _offset.dx + n.box.left * _scale,
            _offset.dy + n.box.top * _scale,
            n.box.width * _scale,
            n.box.height * _scale,
          ),
          n.building.name,
        ),
    ];
  }

  /// The banner of way [wayId] on the screen (pixels, the view's space), or
  /// null when it is not showing.
  @visibleForTesting
  Rect? debugBanner(String wayId) {
    final c = debugPinCentre(wayId);
    // A banner's cloth: 26 x 38 px, its hem on the building, 16 px above.
    return c == null ? null : Rect.fromLTWH(c.dx - 13, c.dy - 19, 26, 38);
  }

  /// null when it is not showing. For tests that tap a pin's centre.
  @visibleForTesting
  Offset? debugPinCentre(String wayId) {
    final chart = widget.chart;
    final painter = _painter();
    if (!painter.detailed) return null;
    for (final w in chart.ways) {
      if (w.id != wayId) continue;
      final d = chart.districts[w.district];
      if (_focus != null && d.id != _focus) return null;
      if (!_known(d.id)) return null;
      return _offset + painter.pinAt(w) * _scale + const Offset(0, -16);
    }
    return null;
  }

  void _tap(Offset at) {
    final chart = widget.chart;
    final plan = (at - _offset) / _scale;
    final painter = _painter();
    // Services, when they are showing: a sign on a square or a lot.
    for (final s in widget.services) {
      if (!painter.serviceShown(s)) continue;
      final pin = _offset + s.at * _scale;
      if ((pin - at).distance <= CityChartPainter.serviceRadius + 8) {
        _redraw(() {
          _pickedService = s;
          _pickedWay = null;
          _pickedFog = null;
        });
        widget.onService?.call(s);
        return;
      }
    }
    _pickedService = null;
    // Pins first, when they are showing.
    if (painter.detailed) {
      // The pin nearest the tap, within reach: two pins can be closer than
      // the reach (the busy wharf's), and the first in the list would take
      // a tap meant for the next.
      CityChartWay? nearest;
      var nearestAt = CityChartPainter.pinRadius + 10;
      for (final w in chart.ways) {
        final d = chart.districts[w.district];
        if (_focus != null && d.id != _focus) continue;
        if (!_known(d.id)) continue;
        final pin = _offset + painter.pinAt(w) * _scale + const Offset(0, -16);
        final away = (pin - at).distance;
        if (away <= nearestAt) {
          nearest = w;
          nearestAt = away;
        }
      }
      if (nearest != null) {
        _redraw(() {
          _pickedWay = nearest;
          _pickedFog = null;
        });
        widget.onPick?.call(nearest);
        return;
      }
    }
    // A district: the one whose blocks the tap is in, else the nearest.
    CityChartDistrict? hit;
    for (final d in chart.districts) {
      if (d.blocks.contains(plan)) hit = d;
    }
    if (hit == null) {
      var best = 70 / _scale;
      for (final d in chart.districts) {
        final dist = (d.centre - plan).distance;
        if (dist < best) {
          best = dist;
          hit = d;
        }
      }
    }
    if (hit == null) {
      _redraw(() {
        _pickedWay = null;
        _pickedFog = null;
      });
      return;
    }
    if (!_known(hit.id)) {
      _redraw(() {
        _pickedFog = hit;
        _pickedWay = null;
      });
      widget.onPickFog?.call(hit);
      return;
    }
    if (_focus == hit.id) {
      _redraw(() => _pickedWay = null);
      return;
    }
    _showDistrict(hit);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChartPalette.of(widget.look);
    final text = widget.text;
    // On its own layer, and redrawn from inside it. A widget rebuilt under
    // a LayoutBuilder makes that LayoutBuilder lay out again and repaint
    // its layer. So what a pan, a zoom or a pick rebuilds is the builder
    // below ([_redraw]), inside this view's own LayoutBuilder and paint
    // boundary: the plan's layer is repainted, not the screen round it
    // (a setState here would count under the page's LayoutBuilder).
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, box) {
          return ListenableBuilder(
            listenable: _redrawn,
            builder: (context, _) => _content(context, box, palette, text),
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    BoxConstraints box,
    ChartPalette palette,
    CityChartText text,
  ) {
    {
      _fit(Size(box.maxWidth, box.maxHeight));
      _reportZoom();
      final focus = _focus == null ? null : widget.chart.districtById(_focus!);
      final zoomed = _scale / _fitted > 1.05;
      if (_focus != _reportedFocus) {
        _reportedFocus = _focus;
        final now = _focus;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onFocus?.call(now);
        });
      }
      return Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerSignal: (e) {
                if (e is PointerScrollEvent) {
                  _zoomAbout(
                    e.localPosition,
                    e.scrollDelta.dy < 0 ? 1.25 : 0.8,
                  );
                }
              },
              child: GestureDetector(
                key: const Key('city_chart'),
                behavior: HitTestBehavior.opaque,
                onScaleStart: (d) {
                  _move.stop();
                  _startScale = _scale;
                  _startFocal = d.localFocalPoint;
                  _startOffset = _offset;
                },
                onScaleUpdate: (d) {
                  final scale = (_startScale * d.scale).clamp(
                    _minScale,
                    _maxScale,
                  );
                  final plan = (_startFocal - _startOffset) / _startScale;
                  _redraw(() {
                    _scale = scale;
                    _offset = _clamped(d.localFocalPoint - plan * scale, scale);
                    if (scale / _fitted < cityChartDetailZoom) _focus = null;
                  });
                },
                onTapUp: (d) {
                  // A second tap close by, soon after, zooms in further.
                  final now = DateTime.now();
                  final last = _lastTap;
                  if (last != null &&
                      now.difference(last.$1).inMilliseconds < 300 &&
                      (last.$2 - d.localPosition).distance < 40) {
                    _lastTap = null;
                    _zoomAbout(d.localPosition, 2.0);
                    return;
                  }
                  _lastTap = (now, d.localPosition);
                  _tap(d.localPosition);
                },
                // The plan is drawn once and kept; only the party's ring is
                // redrawn as it breathes.
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        key: const Key('city_chart_plan'),
                        painter: _painter(layer: CityChartLayer.base),
                        size: Size.infinite,
                      ),
                    ),
                    RepaintBoundary(
                      // The painter follows the breath itself: no widget
                      // is rebuilt on a beat.
                      child: CustomPaint(
                        key: const Key('city_chart_party'),
                        painter: _painter(
                          beat: _breath,
                          layer: CityChartLayer.party,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // The way back to the whole city, and the zoom buttons.
          if (widget.controls)
            Positioned(
              left: 12,
              top: 12,
              child: AnimatedOpacity(
                duration: Motion.base,
                opacity: zoomed ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !zoomed,
                  child: _chip(
                    key: const Key('city_chart_whole'),
                    palette: palette,
                    icon: Icons.zoom_out_map,
                    label: text.wholeCity,
                    onTap: _showWhole,
                  ),
                ),
              ),
            ),
          if (widget.controls)
            Positioned(
              right: 12,
              top: widget.controlsAtFoot ? null : 12,
              bottom: widget.controlsAtFoot ? 12 : null,
              child: Column(
                children: [
                  _round(
                    key: const Key('city_chart_zoom_in'),
                    palette: palette,
                    icon: Icons.add,
                    tooltip: text.zoomIn,
                    onTap: _zoomInOnParty,
                  ),
                  const SizedBox(height: 8),
                  _round(
                    key: const Key('city_chart_zoom_out'),
                    palette: palette,
                    icon: Icons.remove,
                    tooltip: text.zoomOut,
                    onTap: () => _zoomAbout(_size.center(Offset.zero), 0.625),
                  ),
                ],
              ),
            ),
          if (widget.cards &&
              (_pickedWay != null || _pickedFog != null || focus != null))
            Positioned(
              left: 12,
              // Clear of the buttons when they sit at the foot.
              right: widget.controls && widget.controlsAtFoot ? 68 : 12,
              bottom: 12,
              child: _card(palette, text, focus),
            ),
        ],
      );
    }
  }

  Widget _card(
    ChartPalette palette,
    CityChartText text,
    CityChartDistrict? focus,
  ) {
    final way = _pickedWay;
    final fog = _pickedFog;
    final chart = widget.chart;
    final d = way != null ? chart.districts[way.district] : fog ?? focus!;
    final here = way != null && way.id == widget.hereWayId;
    return Container(
      key: Key(
        way != null
            ? 'city_chart_way_card'
            : fog != null
                ? 'city_chart_fog_card'
                : 'city_chart_district_card',
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.fog.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: d.colour, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  way != null ? way.name : (fog != null ? '?' : d.name),
                  style: TextStyle(
                    color: palette.place,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  way != null
                      ? '${d.name} · ${text.kinds[way.kind]}${here ? ' · ${text.here}' : ''}'
                      : fog != null
                          ? text.unexplored
                          : text.ways(chart.waysIn(d.id).length),
                  style: TextStyle(color: palette.label, fontSize: 12.5),
                ),
              ],
            ),
          ),
          if (way == null &&
              fog == null &&
              widget.onWalk != null &&
              d.id != widget.hereDistrict)
            FilledButton(
              key: const Key('city_chart_walk'),
              style: FilledButton.styleFrom(
                backgroundColor: d.colour,
                foregroundColor: palette.fog,
              ),
              onPressed: () => widget.onWalk!(d),
              child: Text(text.walk),
            ),
          if (way != null && widget.onWay != null && !here)
            FilledButton(
              key: const Key('city_chart_go'),
              style: FilledButton.styleFrom(
                backgroundColor: d.colour,
                foregroundColor: palette.fog,
              ),
              onPressed: () => widget.onWay!(way),
              child: Text(text.go),
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required Key key,
    required ChartPalette palette,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      Material(
        color: palette.fog.withValues(alpha: 0.92),
        shape: PixelChipBorder(side: BorderSide(color: palette.coast)),
        child: InkWell(
          key: key,
          customBorder: const PixelChipBorder(),
          onTap: onTap,
          child: Padding(
            // 44 px high: a thumb's size.
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: IconSize.s16, color: palette.place),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(color: palette.place, fontSize: 12.5)),
              ],
            ),
          ),
        ),
      );

  Widget _round({
    required Key key,
    required ChartPalette palette,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) =>
      Tooltip(
        message: tooltip,
        child: Material(
          // The same button as on the Journey's maps: square, a thumb wide.
          color: palette.land.withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: palette.coast, width: 2),
          ),
          child: InkWell(
            key: key,
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: IconSize.s16, color: palette.place),
            ),
          ),
        ),
      );
}
