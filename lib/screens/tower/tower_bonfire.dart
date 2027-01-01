// The calm floor (the user's idea, "show the user waiting next to a bonfire in
// place of the fight preview"): on an ordinary floor the foes' plate and the
// hero's plate give way to the hero sitting by Art's painted bonfire, drawn on
// the floor's own background (the stage, in the backdrop layer, anchored to
// where each plate's floor is), with a warm glow pool on the tiles, contact
// shadows and a warm tint on the wall that flicker with the flame. The words
// (health, "Next: <foe>", or "Next: 3 foes: ...") stand at the top with the
// Ambush chip, the weather tag and Fight. Elite, warden and boss floors, and a
// descent, keep the foe preview. The hero sits down once, then holds with a
// 1 px bob; Reduce Motion: the fire and the seated hero stand still. Looks
// only.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show TowerFloorKind;
import '../../l10n/app_strings.dart';
import '../../widgets/native_figure.dart';
import 'ink/ink_kit.dart' show InkBar;
import 'ink/ink_palette.dart';

/// Whether an ordinary floor shows the bonfire. The tests turn it off (the
/// foes' preview, as before); test/ux_tower_bonfire_test.dart plays it.
bool towerBonfireOn = true;

/// Whether [run]'s floor is an ordinary one (no elite, warden or boss, no
/// descent): the floor that gets the bonfire. A floor with a mark such as
/// Armoured is still ordinary: its chip stays under the words.
bool towerBonfireFloor(TowerRun run, TowerData data) {
  if (!towerBonfireOn) return false;
  final floor = towerFloorOf(run, data);
  return floor.kind == TowerFloorKind.fight && !floor.elite && !floor.elitePack;
}

/// Where each plate's floor is, in the plate's own units (a share of its
/// 360 x 640 pixels): the x the scene is centred on and the y of the ground
/// the fire and the hero stand on. Lower Stairs: the lit tiles; Middle Halls:
/// the flagstones below the arch; the Crown: a wide step of the castle stair.
const Map<int, Offset> towerBandGround = {
  1: Offset(0.55, 0.94),
  2: Offset(0.5, 0.94),
  3: Offset(0.5, 0.93),
};

/// Where the next foe's banner stands in a [box] the plate covers: to the right
/// of the fire, its foot on the plate's floor (left, top).
Offset towerBannerPos(Size box, int band) {
  final ground = towerBandGround[band] ?? towerBandGround[1]!;
  final w = box.width, h = box.height;
  final s = w / 360 > h / 640 ? w / 360 : h / 640;
  final dx = (w - 360 * s) / 2, dy = (h - 640 * s) / 2;
  final fireX = dx + (ground.dx + 0.13) * 360 * s;
  return Offset((fireX + 50).clamp(0.0, w - 86),
      towerStageGroundY(ground, dy, s, h) - 130);
}

/// How long the hero takes to stand and leave when the fight starts, before
/// the fight opens (ms).
const int towerBonfireLeaveMs = 1100;

/// What is under the health: "Next: Name", or "Next: 3 foes: a, b, c".
String towerBonfireNext(WidgetRef ref, List<String> foes) => foes.length <= 1
    ? tr(ref, 'tower_bonfire_next')
        .replaceAll('{name}', foes.isEmpty ? '?' : foes.first)
    : tr(ref, 'tower_bonfire_next_many')
        .replaceAll('{n}', '${foes.length}')
        .replaceAll('{names}', foes.join(', '));

/// A dark halo behind text that sits straight on the background.
const List<Shadow> _shade = [
  Shadow(color: inkBlack, blurRadius: 3),
  Shadow(color: inkBlack, blurRadius: 8),
];

/// The words of the calm floor: health, then the next foe.
class TowerBonfireInfo extends ConsumerWidget {
  const TowerBonfireInfo({
    super.key,
    required this.health,
    required this.healthText,
    required this.healthKey,
    required this.foes,
  });

  final double health;
  final String healthText;
  final Key healthKey;
  final List<String> foes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      key: const Key('tower_bonfire_info'),
      children: [
        Row(children: [
          Text(tr(ref, 'tower_your_health'),
              style: theme.textTheme.labelSmall?.copyWith(
                  color: inkPaper, letterSpacing: 1, shadows: _shade)),
          const SizedBox(width: 8),
          Expanded(child: InkBar(value: health, height: 6)),
          const SizedBox(width: 8),
          Text(healthText,
              key: healthKey,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: inkPaper, shadows: _shade)),
        ]),
      ],
    );
  }
}

const int _cell = 64;
const double _k = 2;

/// The fire's own scale (v2.10.391, the user: "a bit smaller"), how far below
/// the hero's ground its foot sits ("slightly lower"), and how far right of
/// the plate's centre line it stands, a share of the plate's width ("more
/// toward the centre"; the hero's seat and the flag stay where they were).
const double _fireK = 1.6;
const double _fireDrop = 6;

/// The room the fire scene keeps under its ground line, inside its box: the
/// fire and the shadows stay whole (the lit ellipse round the fire's foot is
/// clipped at the box's foot), the scene as low as it can stand, clear of
/// the floor's content above it.
const double towerStageFoot = 14;

/// The ground line of the fire scene on a box of height [h], the plate
/// covering it with scale [s] from top [dy]: the plate's own floor, but never
/// so low that the scene leaves its box (a short page, the phone's bars:
/// QA's L3 of 2.10.498, the hero on the navigation bar at 360 x 640).
double towerStageGroundY(Offset ground, double dy, double s, double h) =>
    math.min(dy + ground.dy * 640 * s, h - towerStageFoot);
const double _fireRight = 0.06;

/// Where the merchants of a Market sit, in a [box] the plate covers. The
/// Market's fire is in the middle of the stage, the hero seated to its left, the
/// merchants to its right, nearer the camera than the fire's foot by
/// [towerMerchantDrop], facing it (the user, 9-10 December: the fire in the
/// centre, the merchants sit by it, an even spacing). Returns the feet.
const double towerMerchantDrop = 8;
List<Offset> towerMerchantSpots(Size box, int band, int count) {
  final ground = towerBandGround[band] ?? towerBandGround[1]!;
  final w = box.width, h = box.height;
  final s = w / 360 > h / 640 ? w / 360 : h / 640;
  final dy = (h - 640 * s) / 2;
  final y = towerStageGroundY(ground, dy, s, h) + towerMerchantDrop;
  final fireX = w / 2;
  final spots = switch (count) {
    1 => [Offset(fireX + 88, y)],
    _ => [Offset(fireX + 80, y), Offset(fireX + 144, y)],
  };
  // The last merchant's name (92 dp wide, centred on him) stays inside the
  // page: on a narrow phone (320) the pair sits a little nearer the fire
  // (#1842: "Forgeron" ran off the edge).
  final over = spots.last.dx + towerMerchantLabelHalf + 4 - w;
  return over <= 0 ? spots : [for (final o in spots) Offset(o.dx - over, y)];
}

/// Half the width of a merchant's label (tower_market_screen.dart).
const double towerMerchantLabelHalf = 46;

/// A sprite sheet of frames side by side, and where its figure stands in a
/// frame (the lowest row and the middle column of what is drawn), read once.
class _Sheet {
  _Sheet(this.image, this.baseRow, this.midCol, this.cell);

  final ui.Image image;
  final double baseRow, midCol;

  /// The frame's width, in pixels: 64 for the fire and the seated hero, 48 for
  /// the walk. Its height is the sheet's (one row of frames): square for
  /// those, taller for a figure holding a pole (64 x 84, v2.10.405).
  final int cell;
  int get rows => image.height;

  /// How many frames the sheet holds.
  int get frames => image.width ~/ cell;
}

final Map<String, Future<_Sheet?>> _sheets = {};

Future<_Sheet?> _loadSheet(String asset, int boxFrame, [int cell = _cell]) =>
    _sheets.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final image = (await codec.getNextFrame()).image;
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        var minX = cell, maxX = -1, maxY = -1;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < cell; x++) {
            final i = (y * image.width + boxFrame * cell + x) * 4 + 3;
            if (bytes.getUint8(i) != 0) {
              if (x < minX) minX = x;
              if (x > maxX) maxX = x;
              if (y > maxY) maxY = y;
            }
          }
        }
        if (maxY < 0) return null;
        return _Sheet(image, maxY + 1.0, (minX + maxX + 1) / 2, cell);
      } catch (_) {
        return null;
      }
    });

/// Where the seated hero sits on a stage of [size] (the floor screen lays its
/// double-tap target there, over the floor's own pieces: the inventory,
/// v2.10.293).
Rect towerHeroSeatRect(Size size, int band, {bool centred = false}) {
  final ground = towerBandGround[band] ?? towerBandGround[1]!;
  final w = size.width, h = size.height;
  final s = w / 360 > h / 640 ? w / 360 : h / 640;
  final dx = (w - 360 * s) / 2, dy = (h - 640 * s) / 2;
  final gy = towerStageGroundY(ground, dy, s, h);
  final x = centred ? w / 2 - 88 : dx + (ground.dx - 0.17) * 360 * s;
  return Rect.fromLTWH(x - 32 * _k, gy - 60 * _k, 64 * _k, 64 * _k);
}

/// How far right of the fire the merchant of a merchant's landing sits (the
/// fire in the middle, the hero to its left; v2.10.406), clear of the flag
/// at 360 px.
const double _guestRight = 76;

/// Where the merchant of a merchant's landing sits on a stage of [size] (the
/// floor screen lays its tap there).
Rect towerGuestSeatRect(Size size, int band, {bool stands = false}) {
  final ground = towerBandGround[band] ?? towerBandGround[1]!;
  final w = size.width, h = size.height;
  final s = w / 360 > h / 640 ? w / 360 : h / 640;
  final dy = (h - 640 * s) / 2;
  final gy = towerStageGroundY(ground, dy, s, h);
  final x = w / 2 + _guestRight;
  // Standing with his banner raised he is taller (84 px).
  final tall = stands ? 84.0 : 56.0;
  return Rect.fromLTWH(x - 28 * _k, gy - tall * _k, 56 * _k, (tall + 2) * _k);
}

/// When the merchant walking in to a merchant's landing on a stage of [size]
/// stands at his place (ms after the stage opens): the hero's walk in and sit,
/// a breath, then his own walk (the timings of TowerBonfireStage). The floor
/// screen holds the "tap the merchant" plate until then.
/// A tap anywhere on the floor while the hero walks in to the fire: he is
/// there at once (the player never waits on the walk).
final ValueNotifier<int> towerBonfireSkipWalk = ValueNotifier(0);

/// The longest a native hero's walk in lasts: he starts closer when his
/// pace would take longer.
const int towerNativeWalkInMaxMs = 1500;

/// The hero's walking pace by the fire (pixels a second): a native walk's
/// own (its feet's pace at the fire's scale), else the old 120.
double towerBonfireHeroSpeed(NativeHeroFigure? native) =>
    native?.walkEast?.speedAt(_k * native.scale) ?? _heroWalkSpeed;

/// The old heroes' walk in, pixels a second.
const double _heroWalkSpeed = 120;

int towerGuestArrivalMs(Size size, {double heroSpeed = _heroWalkSpeed}) {
  final heroHome = size.width / 2 - 88;
  var walkMs = (heroHome + 36) / heroSpeed * 1000;
  if (heroSpeed != _heroWalkSpeed) {
    walkMs = math.min(walkMs, towerNativeWalkInMaxMs.toDouble());
  }
  return (walkMs + 150 + 9 * 110 + 500 + 1600).round();
}

/// The stage: the fire and the sitting hero on the plate's floor, with the
/// glow pool, the contact shadows and the warm wall. It fills the backdrop
/// (TowerBackdrop.stage) and uses the same cover transform as the plate.
class TowerBonfireStage extends StatefulWidget {
  const TowerBonfireStage(
      {super.key,
      required this.band,
      required this.raceId,
      required this.professionId,
      this.leaving = false,
      this.keeperSheet,
      this.stall = false,
      this.merchants = const [],
      this.guest,
      this.guestWalksIn = false,
      this.guestWalk,
      this.guestWalkCell = 48,
      this.guestStands = false,
      this.dog = false});

  final int band;
  final String raceId, professionId;

  /// A merchant's floor (v2.10.271): the keeper sits by the fire in the hero's
  /// place (this sheet, towerKeeperSheet) and the stall stands on the other
  /// side of it; the hero does not walk in.
  final String? keeperSheet;
  final bool stall;

  /// A Market's merchants (their sitting sheets, towerKeeperSheet): they sit in
  /// front of the fire (towerMerchantSpots), the hero in his seat.
  final List<String> merchants;

  /// A merchant's landing (v2.10.406, the user's note of 20 December): the
  /// hero sits by the fire as on any rest and the merchant (this sitting
  /// sheet, towerKeeperSheet) sits across it, facing him; tapped, it opens
  /// the store. [guestWalksIn]: it walks in and sits once the hero is seated,
  /// else it is there from the start.
  final String? guest;
  final bool guestWalksIn;

  /// His walk (frames of [guestWalkCell] px wide), and whether he stands by
  /// the fire breathing ([guest] then a standing loop, 6 frames at 6 fps)
  /// instead of sitting down (v2.10.405, the caped keeper).
  final String? guestWalk;
  final int guestWalkCell;
  final bool guestStands;

  /// Vica sits beside the hero, silent (a Descent rest or trader's stop,
  /// v2.10.452; on a fight floor the floor screen draws her with her hints).
  final bool dog;

  /// A Market's stage keeps the fire in the middle (towerMerchantSpots), a
  /// merchant's landing too.
  bool get centred => merchants.isNotEmpty || guest != null;

  /// The fight is starting: the hero stands and walks off to the right.
  final bool leaving;

  @override
  State<TowerBonfireStage> createState() => _TowerBonfireStageState();
}

/// The idle paces at the fire, half the first ones (the user on 2.10.548:
/// "idle animation is too quick"): the seated hero's breath (a step each
/// [_bobMs]) and a standing guest's loop (a frame each [_guestIdleMs]).
const int _bobMs = 1000;
const int _guestIdleMs = 332;

class _TowerBonfireStageState extends State<TowerBonfireStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));
  DateTime _start = DateTime.now();
  _Sheet? _fire, _hero, _walk, _guest, _guestWalk, _dog;

  /// The hero drawn from its native figure (native_figure.dart): seated
  /// (or standing) from its own still, sliding in on its side view; no old
  /// people's sheet.
  NativeHeroFigure? _native;
  _Sheet? _nativeStand, _nativeSitDown, _nativeSeated;

  /// A native hero's sitting down, in ms (0: it stands by the fire).
  int get _nativeSitMs {
    final sit = _native?.sitDownEast;
    if (sit == null || _native?.seatedEast == null) return 0;
    return sit.frames * sit.times.first;
  }

  bool _heroAsked = false;

  /// Tests: the figures whose pictures are loaded and drawn (fire, hero,
  /// guest, dog).
  @visibleForTesting
  Set<String> get drawn => {
        if (_fire != null) 'fire',
        if (_hero != null) 'hero',
        if (_guest != null) 'guest',
        if (_dog != null) 'dog',
      };
  ui.Image? _stall;
  final List<_Sheet?> _merchants = [];

  /// When the hero began to leave (the fight starting), null before.
  DateTime? _leaveAt;

  /// The stage is built again only when what it draws changes (QA's audit,
  /// v2.10.398): a new frame of the fire (150 ms), of the hero sitting down
  /// (110 ms), of his bob (500 ms), or every tick while he walks. The ticker
  /// still runs; it only counts.
  final ValueNotifier<int> _tick = ValueNotifier(0);
  (int, int, int)? _shown;

  /// When the walk in ends (ms from [_start]), known once the stage is laid
  /// out; until then every tick draws.
  double _walkMs = double.infinity;

  /// When the merchant walking in is seated (ms from [_start]), or 0.
  double _guestDoneMs(double walkMs) =>
      widget.guest == null || !widget.guestWalksIn || walkMs == double.infinity
          ? 0
          : _guestAtMs(walkMs) + _guestWalkMs + _sitFrames * 110;

  /// When the merchant starts walking in: the hero seated, a breath after.
  double _guestAtMs(double walkMs) => walkMs + 150 + _sitFrames * 110 + 500;

  /// How long the merchant's walk in from the right edge takes.
  static const double _guestWalkMs = 1600;

  void _onTick() {
    final ms = DateTime.now().difference(_start).inMilliseconds;
    final moving =
        _leaveAt != null || ms <= _walkMs || ms <= _guestDoneMs(_walkMs);
    final seated = ms >= _walkMs + 150 + _sitFrames * 110;
    final key = moving
        ? (-1, ms, 0)
        : (
            ms ~/ 150,
            ms ~/ _bobMs,
            !seated
                ? ms ~/ 110
                : widget.guestStands
                    ? ms ~/ _guestIdleMs
                    : -1
          );
    if (key == _shown) return;
    _shown = key;
    _tick.value++;
  }

  /// The hero walks in from the left at [_heroWalkSpeed] pixels a second, stands
  /// again at [_standMs] a frame, and leaves right at [_exitSpeed]. The walk
  /// frames are drawn a sixth larger: the seated sheet is drawn on a bigger
  /// canvas.
  static const double _exitSpeed = 150;
  static const int _standMs = 70;
  static const double _walkK = _k * 46 / 40;

  /// The frame of the flame: 8 frames, 150 ms each.
  static const _fireFrames = 8;

  /// The hero sits down over frames 0..8 (110 ms each) after a short pause.
  static const _sitFrames = 9;

  /// A tap on the floor during the walk in: the hero is at the fire.
  void _skipWalk() {
    final ms = DateTime.now().difference(_start).inMilliseconds;
    // A native hero goes straight to seated (his sitting down skipped too).
    final at = _walkMs + _nativeSitMs;
    if (_leaveAt == null && ms < at && _walkMs.isFinite) {
      setState(() =>
          _start = DateTime.now().subtract(Duration(milliseconds: at.ceil())));
    }
  }

  @override
  void initState() {
    super.initState();
    towerBonfireSkipWalk.addListener(_skipWalk);
    _c.addListener(_onTick);
    _loadSheet('assets/visuals/tower_bonfire/bonfire_loop.png', 0)
        .then((s) => mounted ? setState(() => _fire = s) : null);

    if (widget.stall) {
      rootBundle
          .load('assets/visuals/tower_bonfire/merchant_stall.png')
          .then((d) => ui.instantiateImageCodec(d.buffer.asUint8List()))
          .then((c) => c.getNextFrame())
          .then((f) => mounted ? setState(() => _stall = f.image) : null,
              onError: (_) {});
    }
    for (final (i, path) in widget.merchants.indexed) {
      _merchants.add(null);
      _loadSheet(path, _sitFrames - 1).then((sh) {
        if (mounted && i < _merchants.length) {
          setState(() => _merchants[i] = sh);
        }
      });
    }
    if (widget.dog) {
      _loadSheet(
              'assets/visuals/companion/dog_companion_animations/Sitting_down/rotations/south.png',
              0)
          .then((sh) => mounted ? setState(() => _dog = sh) : null);
    }
    final guest = widget.guest;
    if (guest != null) {
      _loadSheet(guest, widget.guestStands ? 0 : _sitFrames - 1)
          .then((s) async {
        s ??= await _loadSheet(
            'assets/visuals/tower_bonfire/merchant_bearded_sit_east.png',
            _sitFrames - 1);
        if (mounted) setState(() => _guest = s);
      });
      // His walk in (Art's 6 frames), when he walks.
      final walk = widget.guestWalk;
      if (widget.guestWalksIn && walk != null) {
        _loadSheet(walk, 0, widget.guestWalkCell)
            .then((s) => mounted ? setState(() => _guestWalk = s) : null);
      }
    }
  }

  /// The hero's sheets, once the scope above says whether he is drawn from
  /// a native figure.
  void _askHero() {
    if (_heroAsked) return;
    _heroAsked = true;
    final native =
        widget.keeperSheet == null ? NativeHeroScope.of(context) : null;
    _native = native;
    if (native != null) {
      final stand = native.asset('east');
      _loadSheet(native.sitEast ?? stand, 0)
          .then((s) => mounted ? setState(() => _hero = s) : null);
      _loadSheet(stand, 0)
          .then((s) => mounted ? setState(() => _nativeStand = s) : null);
      for (final (strip, seated) in [
        (native.sitDownEast, false),
        (native.seatedEast, true),
      ]) {
        if (strip == null) continue;
        _loadSheet(strip.asset, seated ? 0 : strip.frames - 1,
                strip.width ?? native.width)
            .then((s) => mounted
                ? setState(
                    () => seated ? _nativeSeated = s : _nativeSitDown = s)
                : null);
      }
      if (native.walkEast case final walk?) {
        _loadSheet(walk.asset, 0, walk.width ?? native.width)
            .then((s) => mounted ? setState(() => _walk = s) : null);
      }
      return;
    }
    _loadSheet(
            widget.keeperSheet ??
                'assets/visuals/tower_bonfire/${widget.raceId}_${widget.professionId}_sit_east.png',
            _sitFrames - 1)
        .then((s) async {
      if (s == null && widget.keeperSheet != null) {
        s = await _loadSheet(
            'assets/visuals/tower_bonfire/merchant_bearded_sit_east.png',
            _sitFrames - 1);
      }
      if (mounted) setState(() => _hero = s);
    });
    if (widget.keeperSheet == null) {
      _loadSheet(
              'assets/visuals/heroes/anim/${widget.raceId}_${widget.professionId}_walk_east.png',
              0,
              48)
          .then((s) => mounted ? setState(() => _walk = s) : null);
    }
  }

  @override
  void didUpdateWidget(TowerBonfireStage old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) _leaveAt = DateTime.now();
    // The fight was not fought (Back before the first roll): he comes in again.
    if (!widget.leaving && old.leaving) {
      _leaveAt = null;
      _start = DateTime.now();
      _walkMs = double.infinity;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _askHero();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    towerBonfireSkipWalk.removeListener(_skipWalk);
    _c.dispose();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    final ground = towerBandGround[widget.band] ?? towerBandGround[1]!;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      // The plate's cover transform (360 x 640, centred).
      final s = w / 360 > h / 640 ? w / 360 : h / 640;
      final dx = (w - 360 * s) / 2, dy = (h - 640 * s) / 2;
      final gy = towerStageGroundY(ground, dy, s, h);
      return Stack(children: [
        Positioned.fill(
            child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _tick,
            builder: (context, _) {
              final ms =
                  still ? 0 : DateTime.now().difference(_start).inMilliseconds;
              final fireFrame = still ? 0 : (ms ~/ 150) % _fireFrames;
              // The hero: walking in from the left, sitting down, then standing
              // and walking off to the right when the fight starts. Reduce
              // Motion: seated at once, and he does not leave.
              final fireAt = widget.centred
                  ? w / 2
                  : dx + (ground.dx + _fireRight) * 360 * s;
              final heroHome = widget.centred
                  ? fireAt - 88
                  : dx + (ground.dx - 0.17) * 360 * s;
              // A native walk starts closer when its pace would take longer
              // than towerNativeWalkInMaxMs.
              final startX = math.max(
                  -36.0,
                  _native?.walkEast == null
                      ? -36.0
                      : heroHome -
                          towerBonfireHeroSpeed(_native) *
                              towerNativeWalkInMaxMs /
                              1000);
              // A native walk slides at its own feet's pace.
              final nativeWalk = _native?.walkEast;
              final walkSpeed = towerBonfireHeroSpeed(_native);
              final exitSpeed = nativeWalk != null ? walkSpeed : _exitSpeed;
              final walkMs = widget.keeperSheet != null
                  ? 0.0
                  : (heroHome - startX) / walkSpeed * 1000;
              _walkMs = walkMs;
              var heroX = heroHome;
              var sheet = _hero;
              var frame = _sitFrames - 1;
              var bob = 0.0;
              var walking = false;
              final leaveMs = _leaveAt == null || still
                  ? -1
                  : DateTime.now().difference(_leaveAt!).inMilliseconds;
              if (still) {
                frame = _sitFrames - 1;
              } else if (leaveMs >= 0) {
                const standing = _standMs * _sitFrames;
                if (leaveMs < standing) {
                  frame = (_sitFrames - 1 - leaveMs ~/ _standMs)
                      .clamp(0, _sitFrames - 1);
                } else {
                  walking = true;
                  heroX = heroHome +
                      (nativeWalk != null
                          ? nativeWalk.leftAfter(
                              (leaveMs - standing).toDouble(), exitSpeed)
                          : (leaveMs - standing) / 1000 * exitSpeed);
                  frame = nativeWalk != null
                      ? nativeWalk.frameAt(leaveMs - standing)
                      : ((leaveMs - standing) ~/ 130) % 6;
                }
              } else if (ms < walkMs) {
                walking = true;
                heroX = nativeWalk != null
                    ? startX +
                        (heroHome - startX) * nativeWalk.along(ms / walkMs)
                    : startX + ms / 1000 * walkSpeed;
                frame = nativeWalk != null
                    ? nativeWalk.frameAt(ms)
                    : (ms ~/ 130) % 6;
              } else {
                frame = ((ms - walkMs - 150) ~/ 110).clamp(0, _sitFrames - 1);
                if (frame == _sitFrames - 1) {
                  bob = [0.0, 0.0, -1.0, -1.0][((ms ~/ _bobMs) % 4)];
                }
              }
              // No walk sheet for this hero (the humans have none), or not decoded
              // yet: he is not left out, his standing frame (the sit sheet's
              // first) slides in his place, so the floor never shows his
              // shadow alone.
              var heroK = _k;
              if (_native case final native?) {
                // A native figure: its still at its display scale, its side
                // view sliding in and out.
                heroK = _k * native.scale;
                final sitDown = native.sitDownEast, seated = native.seatedEast;
                if (walking && _walk != null) {
                  sheet = _walk;
                } else if (!walking &&
                    sitDown != null &&
                    seated != null &&
                    _nativeSitDown != null &&
                    _nativeSeated != null) {
                  // By the fire: sits down once, then breathes seated;
                  // stands up again (the sitting down backwards) to leave.
                  // Reduce Motion: seated, still.
                  final t = ms - walkMs;
                  if (still) {
                    sheet = _nativeSeated;
                    frame = 0;
                  } else if (leaveMs >= 0) {
                    sheet = _nativeSitDown;
                    frame = (sitDown.frames - 1 - leaveMs ~/ _standMs)
                        .clamp(0, sitDown.frames - 1);
                  } else if (t < _nativeSitMs) {
                    sheet = _nativeSitDown;
                    frame =
                        (t ~/ sitDown.times.first).clamp(0, sitDown.frames - 1);
                  } else {
                    sheet = _nativeSeated;
                    frame = seated.frameAt((t - _nativeSitMs).round());
                  }
                } else {
                  if (_nativeStand != null) sheet = _nativeStand;
                  frame = 0;
                }
              } else if (walking) {
                if (_walk != null) {
                  sheet = _walk;
                  heroK = _walkK;
                } else {
                  frame = 0;
                }
              }
              // The merchant across the fire: seated from the start, or
              // walking in from the right once the hero sits (Art's walk,
              // about 8 frames a second; his standing frame slides while it
              // loads), then sitting down.
              final guestHome = fireAt + _guestRight;
              var guestX = guestHome;
              var guestFrame = _sitFrames - 1;
              var guestSheet = _guest;
              if (widget.guest != null && widget.guestWalksIn && !still) {
                final at = _guestAtMs(walkMs);
                if (ms < at) {
                  guestFrame = -1;
                } else if (ms < at + _guestWalkMs) {
                  final t = (ms - at) / _guestWalkMs;
                  guestX = w + 40 + (guestHome - w - 40) * t;
                  guestFrame = 0;
                  if (_guestWalk != null) {
                    guestSheet = _guestWalk;
                    guestFrame = ((ms - at) ~/ 125) % 6;
                  }
                } else if (widget.guestStands) {
                  guestFrame = ((ms - at - _guestWalkMs) ~/ _guestIdleMs) % 6;
                } else {
                  guestFrame = ((ms - at - _guestWalkMs) ~/ 110)
                      .clamp(0, _sitFrames - 1);
                }
              } else if (widget.guestStands) {
                // Standing by the fire, breathing (still: his first frame).
                guestFrame = still ? 0 : (ms ~/ _guestIdleMs) % 6;
              }
              return CustomPaint(
                key: const Key('tower_bonfire'),
                size: Size(w, h),
                painter: _StagePainter(
                  fire: _fire,
                  hero: sheet,
                  dog: widget.dog &&
                          (still || ms >= walkMs + 150 + _sitFrames * 110)
                      ? _dog
                      : null,
                  stall: _stall,
                  merchants: _merchants,
                  guest: guestSheet,
                  guestX: guestX,
                  guestFrame: guestFrame,
                  merchantSpots: widget.merchants.isEmpty
                      ? const []
                      : towerMerchantSpots(
                          Size(w, h), widget.band, widget.merchants.length),
                  stallRight:
                      math.min(w - 2, dx + (ground.dx + 0.13) * 360 * s + 150),
                  heroScale: heroK,
                  // A native walk starts on the floor: it fades in from the
                  // dark over its first 250 ms.
                  heroOpacity: _native?.walkEast != null &&
                          walking &&
                          leaveMs < 0 &&
                          ms < 250
                      ? (ms / 250).clamp(0.0, 1.0)
                      : 1,
                  heroKeepsColour: _native != null,
                  fireX: fireAt,
                  heroX: heroX,
                  groundY: gy,
                  plateBottom: dy + 640 * s,
                  fireFrame: fireFrame,
                  heroFrame: frame,
                  bob: bob,
                  flicker: still ? 1.0 : _flicker[fireFrame],
                ),
              );
            },
          ),
        )),
      ]);
    });
  }
}

const List<double> _flicker = [1.0, 0.85, 0.95, 0.8, 1.0, 0.9, 0.85, 0.95];

/// The contact shadows' paint, made once.
final Paint _contactShade = Paint()
  ..color = inkBlack.withValues(alpha: 0.6)
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.fire,
    required this.hero,
    this.dog,
    required this.stall,
    required this.merchants,
    this.guest,
    this.guestX = 0,
    this.guestFrame = -1,
    required this.merchantSpots,
    required this.stallRight,
    required this.heroScale,
    this.heroOpacity = 1,
    this.heroKeepsColour = false,
    required this.fireX,
    required this.heroX,
    required this.groundY,
    this.plateBottom = double.infinity,
    required this.fireFrame,
    required this.heroFrame,
    required this.bob,
    required this.flicker,
  });

  final _Sheet? fire, hero, dog;

  /// The merchants' sheets and where each sits (towerMerchantSpots).
  final List<_Sheet?> merchants;
  final List<Offset> merchantSpots;

  /// The merchant of a merchant's landing, where he is and his frame (-1: not
  /// in yet).
  final _Sheet? guest;
  final double guestX;
  final int guestFrame;
  final double fireX, heroX, groundY, bob, flicker, heroScale, stallRight;

  /// The hero fading in over his first steps (a native walk that starts on
  /// the floor, not at the edge).
  final double heroOpacity;

  /// A native hero keeps his own colours under the fire's light: drawn
  /// again over it, with only a warm edge on the fire's side (the light
  /// turned the troll's blue grey).
  final bool heroKeepsColour;

  /// Where the plate ends: the fire's light stops there (never on the strip
  /// under the picture).
  final double plateBottom;

  /// The merchant's stall (null off a merchant's floor): its foot on the floor,
  /// its right edge at [stallRight].
  final ui.Image? stall;
  final int fireFrame, heroFrame;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Inside the plate and inside its own box: never on the phone's bar.
    canvas.clipRect(
        Rect.fromLTRB(0, 0, size.width, math.min(plateBottom, size.height)));
    final fireY = groundY + _fireDrop;
    // A soft warm blob: [color] at the centre, nothing at its rim; added to
    // what is under it ([add]) so it lights it rather than paints over it.
    void blob(Offset c, double rx, double ry, Color color,
        {bool add = false, double mid = 0.5}) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(rx, ry);
      canvas.drawCircle(
          Offset.zero,
          1,
          Paint()
            ..blendMode = add ? BlendMode.plus : BlendMode.srcOver
            ..shader = RadialGradient(colors: [
              color,
              color.withValues(alpha: color.a * mid),
              color.withValues(alpha: 0),
            ], stops: const [
              0,
              0.35,
              1
            ]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)));
      canvas.restore();
    }

    // The fire's light (v2.10.391): a warm tint on the wall above it, and the
    // lit ellipse of the tiles round its foot, which reaches the hero.
    blob(Offset(fireX, fireY - 150), 110, 100,
        const Color(0xFFFF9A32).withValues(alpha: 0.16 * flicker),
        add: true);
    blob(Offset(fireX - 10, fireY - 2), 175, 34,
        const Color(0xFFFF8C28).withValues(alpha: 0.75 * flicker),
        add: true);
    // Contact shadows under the fire and the hero.
    final shade = _contactShade;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(fireX, fireY), width: 118 * _fireK / _k, height: 11),
        shade);
    // No shadow without a hero to cast it (never his shadow alone).
    if (hero != null) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(heroX, groundY), width: 78, height: 11),
          shade);
    }
    Rect draw(_Sheet sheet, int frame, double cx, double dy, double k,
        {double opacity = 1}) {
      final c = sheet.cell.toDouble(), r = sheet.rows.toDouble();
      final src = Rect.fromLTWH(frame * c, 0, c, r);
      final dst = Rect.fromLTWH(cx - sheet.midCol * k,
          groundY - sheet.baseRow * k + dy, c * k, r * k);
      canvas.drawImageRect(
          sheet.image,
          src,
          dst,
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, opacity)
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false);
      return dst;
    }

    final st = stall;
    if (st != null) {
      const k = 1.15;
      final w = st.width * k, h = st.height * k;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(stallRight - w / 2, groundY),
              width: w * 0.9,
              height: 12),
          shade);
      canvas.drawImageRect(
          st,
          Rect.fromLTWH(0, 0, st.width.toDouble(), st.height.toDouble()),
          Rect.fromLTWH(stallRight - w, groundY - h + 3, w, h),
          Paint()
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false);
    }
    final f = fire, hr = hero;
    if (f != null) draw(f, fireFrame, fireX, _fireDrop, _fireK);
    Rect? heroAt;
    if (hr != null) {
      heroAt = draw(hr, heroFrame, heroX, bob * _k * 0.5, heroScale,
          opacity: heroOpacity);
    }
    // Vica seated beside him, at her Tower size, silent.
    final dg = dog;
    if (dg != null) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(heroX - 50, groundY), width: 28, height: 6),
          shade);
      draw(dg, 0, heroX - 50, 0, _k * 0.5);
    }
    // The merchant of a merchant's landing, across the fire, facing it.
    final g = guest;
    if (g != null && guestFrame >= 0) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(guestX, groundY), width: 74, height: 11),
          shade);
      canvas.save();
      canvas.translate(guestX, 0);
      canvas.scale(-1, 1);
      canvas.translate(-guestX, 0);
      draw(g, guestFrame, guestX, 0, _k);
      canvas.restore();
    }
    // The merchants sit in front of the fire, over its base.
    for (var i = 0; i < merchants.length && i < merchantSpots.length; i++) {
      final m = merchants[i];
      if (m == null) continue;
      final at = merchantSpots[i];
      canvas.drawOval(
          Rect.fromCenter(center: Offset(at.dx, at.dy), width: 70, height: 11),
          shade);
      // Facing the fire (the sheets face east; they sit to its right).
      canvas.save();
      canvas.translate(at.dx, 0);
      canvas.scale(-1, 1);
      canvas.translate(-at.dx, 0);
      draw(m, 8, at.dx, at.dy - groundY, _k); // the last of the sitting frames
      canvas.restore();
    }
    // The light the fire throws, over the hero, the merchants and the walls near it: an
    // added warm round that falls off with distance and breathes with the
    // flame (still under Reduce Motion: flicker 1).
    final reach = math.min(size.width * 0.62, 260.0);
    blob(Offset(fireX, fireY - 34), reach, reach * 0.9,
        const Color(0xFFFF9430).withValues(alpha: 0.50 * flicker),
        add: true, mid: 0.35);
    if (heroKeepsColour && hr != null && heroAt != null) {
      // Over the light: the hero in his own colours, then a warm edge
      // (added) that fades from the fire's side across him.
      canvas.saveLayer(heroAt, Paint());
      draw(hr, heroFrame, heroX, bob * _k * 0.5, heroScale,
          opacity: heroOpacity);
      final toFire = fireX >= heroX ? 1.0 : -1.0;
      canvas.drawRect(
          heroAt,
          Paint()
            ..blendMode = BlendMode.srcATop
            ..shader = LinearGradient(
              begin: Alignment(toFire, 0),
              end: Alignment(-toFire, 0),
              colors: [
                const Color(0xFFFF9430).withValues(alpha: 0.30 * flicker),
                const Color(0x00FF9430),
              ],
              stops: const [0, 0.7],
            ).createShader(heroAt));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.fireFrame != fireFrame ||
      old.heroFrame != heroFrame ||
      old.bob != bob ||
      old.fire != fire ||
      old.hero != hero ||
      old.dog != dog ||
      old.stall != stall ||
      !listEquals(old.merchants, merchants) ||
      old.guest != guest ||
      old.guestX != guestX ||
      old.guestFrame != guestFrame ||
      old.heroScale != heroScale ||
      old.heroOpacity != heroOpacity ||
      old.heroKeepsColour != heroKeepsColour ||
      old.groundY != groundY ||
      old.fireX != fireX ||
      old.heroX != heroX ||
      old.flicker != flicker ||
      old.plateBottom != plateBottom;
}
