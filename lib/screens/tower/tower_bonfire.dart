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
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart' show TowerFloorKind;
import '../../l10n/app_strings.dart';
import 'ink/ink_kit.dart' show InkBar;
import 'ink/ink_palette.dart';

/// Whether an ordinary floor shows the bonfire. The tests turn it off (the
/// foes' preview, as before); test/ux_tower_bonfire_test.dart plays it.
bool towerBonfireOn = true;

/// Whether [run]'s floor is an ordinary one (no elite, warden or boss, no
/// descent): the floor that gets the bonfire. A floor with a mark such as
/// Armoured is still ordinary: its chip stays under the words.
bool towerBonfireFloor(TowerRun run, TowerData data) {
  if (!towerBonfireOn || run.isDescent) return false;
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
        const SizedBox(height: 6),
        Text(towerBonfireNext(ref, foes),
            key: const Key('tower_bonfire_next'),
            style: theme.textTheme.titleSmall
                ?.copyWith(color: inkPaper, shadows: _shade)),
      ],
    );
  }
}

const int _cell = 64;
const double _k = 2;

/// A sprite sheet of 64 px frames, and where its figure stands in a frame
/// (the lowest row and the middle column of what is drawn), read once.
class _Sheet {
  _Sheet(this.image, this.baseRow, this.midCol);

  final ui.Image image;
  final double baseRow, midCol;
}

final Map<String, Future<_Sheet?>> _sheets = {};

Future<_Sheet?> _loadSheet(String asset, int boxFrame) =>
    _sheets.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final image = (await codec.getNextFrame()).image;
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        var minX = _cell, maxX = -1, maxY = -1;
        for (var y = 0; y < _cell; y++) {
          for (var x = 0; x < _cell; x++) {
            final i = (y * image.width + boxFrame * _cell + x) * 4 + 3;
            if (bytes.getUint8(i) != 0) {
              if (x < minX) minX = x;
              if (x > maxX) maxX = x;
              if (y > maxY) maxY = y;
            }
          }
        }
        if (maxY < 0) return null;
        return _Sheet(image, maxY + 1.0, (minX + maxX + 1) / 2);
      } catch (_) {
        return null;
      }
    });

/// The stage: the fire and the sitting hero on the plate's floor, with the
/// glow pool, the contact shadows and the warm wall. It fills the backdrop
/// (TowerBackdrop.stage) and uses the same cover transform as the plate.
class TowerBonfireStage extends StatefulWidget {
  const TowerBonfireStage(
      {super.key,
      required this.band,
      required this.raceId,
      required this.professionId});

  final int band;
  final String raceId, professionId;

  @override
  State<TowerBonfireStage> createState() => _TowerBonfireStageState();
}

class _TowerBonfireStageState extends State<TowerBonfireStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));
  late final DateTime _start = DateTime.now();
  _Sheet? _fire, _hero;

  /// The frame of the flame: 8 frames, 150 ms each.
  static const _fireFrames = 8;

  /// The hero sits down over frames 0..8 (110 ms each) after a short pause.
  static const _sitFrames = 9;

  @override
  void initState() {
    super.initState();
    _loadSheet('assets/visuals/tower_bonfire/bonfire_loop.png', 0)
        .then((s) => mounted ? setState(() => _fire = s) : null);
    _loadSheet(
            'assets/visuals/tower_bonfire/${widget.raceId}_${widget.professionId}_sit_east.png',
            _sitFrames - 1)
        .then((s) => mounted ? setState(() => _hero = s) : null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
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
      final gy = dy + ground.dy * 640 * s;
      return IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final ms =
                still ? 0 : DateTime.now().difference(_start).inMilliseconds;
            final fireFrame = still ? 0 : (ms ~/ 150) % _fireFrames;
            final sat = still
                ? _sitFrames - 1
                : ((ms - 350) ~/ 110).clamp(0, _sitFrames - 1);
            final bob = still || sat < _sitFrames - 1
                ? 0.0
                : [0.0, 0.0, -1.0, -1.0][((ms ~/ 500) % 4)];
            return CustomPaint(
              key: const Key('tower_bonfire'),
              size: Size(w, h),
              painter: _StagePainter(
                fire: _fire,
                hero: _hero,
                fireX: dx + (ground.dx + 0.13) * 360 * s,
                heroX: dx + (ground.dx - 0.17) * 360 * s,
                groundY: gy,
                fireFrame: fireFrame,
                heroFrame: sat,
                bob: bob,
                flicker: still ? 1.0 : _flicker[fireFrame],
              ),
            );
          },
        ),
      );
    });
  }
}

const List<double> _flicker = [1.0, 0.85, 0.95, 0.8, 1.0, 0.9, 0.85, 0.95];

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.fire,
    required this.hero,
    required this.fireX,
    required this.heroX,
    required this.groundY,
    required this.fireFrame,
    required this.heroFrame,
    required this.bob,
    required this.flicker,
  });

  final _Sheet? fire, hero;
  final double fireX, heroX, groundY, bob, flicker;
  final int fireFrame, heroFrame;

  @override
  void paint(Canvas canvas, Size size) {
    // The warm tint on the wall above the fire, and the glow pool on the tiles.
    void blob(Offset c, double rx, double ry, Color color) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(rx, ry);
      canvas.drawCircle(
          Offset.zero,
          1,
          Paint()
            ..shader = RadialGradient(
                    colors: [color, color.withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: Offset.zero, radius: 1)));
      canvas.restore();
    }

    blob(Offset(fireX, groundY - 150), 90, 80,
        const Color(0xFFFF9A32).withValues(alpha: 0.12 * flicker));
    blob(Offset((fireX + heroX) / 2, groundY - 8), 170, 38,
        const Color(0xFFFF9A32).withValues(alpha: 0.34 * flicker));
    // Contact shadows under the fire and the hero.
    final shade = Paint()
      ..color = inkBlack.withValues(alpha: 0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(fireX, groundY), width: 118, height: 12),
        shade);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(heroX, groundY), width: 78, height: 11),
        shade);
    void draw(_Sheet sheet, int frame, double cx, double dy) {
      final src = Rect.fromLTWH(
          frame * _cell.toDouble(), 0, _cell.toDouble(), _cell.toDouble());
      final dst = Rect.fromLTWH(cx - sheet.midCol * _k,
          groundY - sheet.baseRow * _k + dy, _cell * _k, _cell * _k);
      canvas.drawImageRect(
          sheet.image,
          src,
          dst,
          Paint()
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false);
    }

    final f = fire, hr = hero;
    if (f != null) draw(f, fireFrame, fireX, 0);
    if (hr != null) draw(hr, heroFrame, heroX, bob * _k * 0.5);
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.fireFrame != fireFrame ||
      old.heroFrame != heroFrame ||
      old.bob != bob ||
      old.fire != fire ||
      old.hero != hero ||
      old.groundY != groundY ||
      old.fireX != fireX ||
      old.heroX != heroX;
}
