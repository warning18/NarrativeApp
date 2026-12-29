// The Tower bosses and wardens move (Art's south strips, 17 December): the
// boss of the boss scene breathes in a loop (idle) and swings once on its
// blow (attack), then breathes again. Art's strips are 8 frames side by side
// (`assets/visuals/boss_south/<id>_idle_8f.png`, `<id>_attack_8f.png`), frame
// 0 the still itself, the feet on the same row in every frame; they go
// through the same ink recolour as the still. A boss with no strips, a missing
// file, or a player who asked for less motion sees the still, as before.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../widgets/foe_crumble.dart';
import '../tower/ink/ink_sprites.dart';
import 'fight_boss_scene.dart';

/// The bosses and wardens with strips (Art's all 20); drop an id to give a
/// weak clip back to its still.
const Set<String> bossAnimIds = {
  'rat_matriarch',
  'dock_overseer',
  'smuggler_captain',
  'plague_hound',
  'kroll_the_branded',
  'brine_jack',
  'inquisition_legate',
  'hollow_court_zealot',
  'hollow_court_inquisitor',
  'knell_keeper',
  'horn_taker',
  'purifier_vell',
  'claimant_morrow',
  'strand_colossus',
  'glass_shepherd',
  'white_admiral',
  'tear_spawn',
  'void_manifestation',
  'inquisition_penitent',
  'void_sovereign',
  // The Green Descent's guardians (Art's hand-off for QA #1728, 2.10.438),
  // drawn facing the left where the hero stands: never flipped in code.
  'descent_moss_warden',
  'descent_stone_sentinel',
  'descent_bone_keeper',
  'descent_waking_finger',
  'descent_gardener',
};

/// Frames per strip, and the speed of each clip (Art's json).
const int bossAnimFrames = 8;
// Half the first 6 fps (the user on 2.10.548: "idle animation is too
// quick"); the attack keeps its pace.
const int bossIdleFps = 3;
const int bossAttackFps = 10;

/// The strip of [clip] ('idle' or 'attack') of [enemyId], or null.
String? bossAnimAsset(String enemyId, String clip) =>
    bossAnimIds.contains(enemyId)
        ? 'assets/visuals/boss_south/${enemyId}_${clip}_${bossAnimFrames}f.png'
        : null;

/// The idle frames in order: 0..7 then 6..1, a ping-pong breath.
const List<int> bossIdleOrder = [0, 1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 1];

/// The frame of the idle loop [elapsed] after it began.
int bossIdleFrameAt(Duration elapsed) {
  final step = elapsed.inMilliseconds * bossIdleFps ~/ 1000;
  return bossIdleOrder[step % bossIdleOrder.length];
}

/// The frame of the attack [elapsed] after it began, or null once it is over
/// (back to the idle).
int? bossAttackFrameAt(Duration elapsed) {
  final step = elapsed.inMilliseconds * bossAttackFps ~/ 1000;
  return step < bossAnimFrames ? step : null;
}

/// The boss figure of the boss scene, animated when Art drew it: the idle
/// loops, the attack plays once each time [attacking] turns true. [height],
/// [asset] (the still) and the box are as [BossSceneFigure]'s: the still's
/// size sets the scale, the frames that swing past it are drawn over it.
class BossAnimFigure extends StatefulWidget {
  const BossAnimFigure({
    super.key,
    required this.asset,
    required this.enemyId,
    required this.height,
    this.attacking = false,
    this.felled = false,
    this.still = false,
  });

  /// The boss beaten: the figure comes apart (foe_crumble.dart); [still]
  /// (FAST) shows only the last frame, nothing.
  final bool felled;
  final bool still;

  final String asset;
  final String enemyId;
  final double height;

  /// True while the boss's blow is being played (the foe's turn on it).
  final bool attacking;

  @override
  State<BossAnimFigure> createState() => _BossAnimFigureState();
}

class _Strips {
  _Strips(this.still, this.idle, this.attack, this.union);

  final BossFrame still;
  final ui.Image idle, attack;

  /// The rectangle of one frame (in frame coordinates) that holds the figure
  /// in every frame of both strips.
  final Rect union;
}

Future<_Strips?> _load(String enemyId, String stillAsset) async {
  final idleAsset = bossAnimAsset(enemyId, 'idle');
  final attackAsset = bossAnimAsset(enemyId, 'attack');
  if (idleAsset == null || attackAsset == null) return null;
  try {
    final still = await bossFrameOf(stillAsset);
    final idle = await InkSprites.strip(idleAsset, bossAnimFrames);
    final attack = await InkSprites.strip(attackAsset, bossAnimFrames);
    var union = still.box;
    for (final strip in [idle, attack]) {
      final data = (await strip.toByteData())!.buffer.asUint8List();
      final fw = strip.width ~/ bossAnimFrames;
      var minX = fw, minY = strip.height, maxX = -1, maxY = -1;
      for (var f = 0; f < bossAnimFrames; f++) {
        for (var y = 0; y < strip.height; y++) {
          for (var x = 0; x < fw; x++) {
            if (data[(y * strip.width + f * fw + x) * 4 + 3] > 8) {
              if (x < minX) minX = x;
              if (x > maxX) maxX = x;
              if (y < minY) minY = y;
              if (y > maxY) maxY = y;
            }
          }
        }
      }
      if (maxX >= 0) {
        union = union.expandToInclude(
          Rect.fromLTRB(
            minX.toDouble(),
            minY.toDouble(),
            maxX + 1.0,
            maxY + 1.0,
          ),
        );
      }
    }
    return _Strips(still, idle, attack, union);
  } catch (_) {
    return null;
  }
}

class _BossAnimFigureState extends State<BossAnimFigure>
    with SingleTickerProviderStateMixin {
  _Strips? _strips;
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<_Pose> _pose = ValueNotifier(const _Pose(false, 0));
  Duration _attackFrom = Duration.zero;
  bool _attackOn = false;
  Duration _now = Duration.zero;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  Future<void> _begin() async {
    final strips = await _load(widget.enemyId, widget.asset);
    if (!mounted) return;
    setState(() {
      _strips = strips;
    });
    if (strips != null && !_still) {
      _ticker.start();
      if (widget.attacking) _startAttack();
    }
  }

  bool get _still => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  void _startAttack() {
    _attackOn = true;
    _attackFrom = _now;
  }

  @override
  void didUpdateWidget(BossAnimFigure old) {
    super.didUpdateWidget(old);
    if (widget.attacking && !old.attacking && _strips != null) _startAttack();
  }

  void _tick(Duration elapsed) {
    _now = elapsed;
    if (_attackOn) {
      final f = bossAttackFrameAt(elapsed - _attackFrom);
      if (f == null) {
        _attackOn = false;
      } else {
        _pose.value = _Pose(true, f);
        return;
      }
    }
    _pose.value = _Pose(false, bossIdleFrameAt(elapsed));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.felled) {
      return IgnorePointer(
        child: FutureBuilder<BossFrame>(
          future: bossFrameOf(widget.asset),
          builder: (context, snap) {
            final f = snap.data;
            if (f == null) return SizedBox(height: widget.height);
            return FoeCrumble(
              image: f.image,
              src: f.box,
              size: Size(
                widget.height * f.box.width / f.box.height,
                widget.height,
              ),
              still: widget.still || _still,
            );
          },
        ),
      );
    }
    final strips = _strips;
    if (strips == null || _still) {
      // No strips (yet, or at all) or less motion: the still.
      return BossSceneFigure(asset: widget.asset, height: widget.height);
    }
    final still = strips.still.box;
    final scale = widget.height / still.height;
    final w = still.width * scale;
    return IgnorePointer(
      child: SizedBox(
        key: const Key('boss_anim_figure'),
        width: w,
        height: widget.height,
        // A swing may reach sideways and down past the still's outline, never
        // up over the nameplate.
        child: ClipRect(
          clipper: const _NoUpClip(),
          child: CustomPaint(painter: _AnimPainter(strips, _pose, scale)),
        ),
      ),
    );
  }
}

class _NoUpClip extends CustomClipper<Rect> {
  const _NoUpClip();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-4000, 0, 4000, size.height + 4000);

  @override
  bool shouldReclip(_NoUpClip old) => false;
}

@immutable
class _Pose {
  const _Pose(this.attack, this.frame);

  final bool attack;
  final int frame;

  @override
  bool operator ==(Object other) =>
      other is _Pose && other.attack == attack && other.frame == frame;

  @override
  int get hashCode => Object.hash(attack, frame);
}

class _AnimPainter extends CustomPainter {
  _AnimPainter(this.strips, this.pose, this.scale) : super(repaint: pose);

  final _Strips strips;
  final ValueNotifier<_Pose> pose;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final p = pose.value;
    final strip = p.attack ? strips.attack : strips.idle;
    final fw = strip.width / bossAnimFrames;
    final u = strips.union;
    final src = Rect.fromLTRB(
      p.frame * fw + u.left,
      u.top,
      p.frame * fw + u.right,
      u.bottom,
    );
    // The still's box sits on this widget's box; the union may reach past it.
    final still = strips.still.box;
    final dst = Rect.fromLTWH(
      (u.left - still.left) * scale,
      (u.top - still.top) * scale,
      u.width * scale,
      u.height * scale,
    );
    canvas.drawImageRect(
      strip,
      src,
      dst,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_AnimPainter old) => old.strips != strips;
}
