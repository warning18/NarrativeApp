import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../combat/skill_vfx.dart';
import '../theme/stitched_ink.dart' show InkFonts;
import 'figure_anchors.dart';
import 'painted_fx.dart';
import 'pixel_portrait.dart';
import 'pixel_vfx.dart';

part 'combat_vfx/vfx_fx.dart';
part 'combat_vfx/vfx_blocks.dart';
part 'combat_vfx/vfx_tiers.dart';
part 'combat_vfx/vfx_moves.dart';

/// Whether the vector effects (every style drawn by code in vfx_blocks.dart,
/// vfx_tiers.dart) play while a strip or its tint is not in yet. Off: a hit
/// shows its pixel strips, or its number alone (v2.10.192). Tests that draw
/// the vector effects turn it on.
bool vfxVectorFallback = false;

/// What a floating number says, which sets its color.
enum VfxTextKind { damage, hurt, heal, block, mana, crit, info }

/// One effect in flight: a [VfxStyle] played on [target] (and, for the
/// travelling styles, from [source]), with an optional floating [text],
/// at a [power] (see [vfxPowerFor]) that sets its size, its particles, its
/// length and the details its [tier] adds. Anchors are the widgets'
/// [GlobalKey]s, resolved at every frame so an effect follows its card;
/// the rects captured when it was played stand in if a card is gone.
class VfxBurst {
  VfxBurst({
    required this.style,
    required this.palette,
    required this.target,
    this.source,
    this.targetFallback,
    this.sourceFallback,
    this.delay = Duration.zero,
    this.text,
    this.textKind = VfxTextKind.info,
    this.textColor,
    this.landed = false,
    this.big = false,
    this.power = 1.0,
    this.hit = true,
    this.accent = VfxAccent.none,
    this.timeScale = 1,
    this.painted,
    this.scale = 1,
    required this.seed,
  })  : tier = vfxTierFor(power),
        durationMs = painted != null
            ? (painted.plan.ms * vfxPace * timeScale).round()
            : (vfxDurationMs(style) *
                    vfxDurationFactor(vfxTierFor(power)) *
                    timeScale)
                .round(),
        particles = _makeParticles(seed);

  final VfxStyle style;
  final VfxPalette palette;
  final GlobalKey target;
  final GlobalKey? source;
  final Rect? targetFallback;
  final Rect? sourceFallback;
  final Duration delay;
  final String? text;
  final VfxTextKind textKind;

  /// A colour of its own for the number (a class bar's payoff: the bar's
  /// colour), and whether it lands where it is instead of rising off the
  /// card.
  final Color? textColor;
  final bool landed;
  final bool big;

  /// How strongly it plays (see [vfxPowerFor]): its size, and through its
  /// [tier] its particles, length and extra details.
  final double power;

  /// A blow landing (as against a heal, a shield, mana): the strong tiers
  /// give a blow a shockwave, embers and a flash, and the rest a rising
  /// aura.
  final bool hit;

  /// The clan card's own particles over the style (see [VfxAccent]).
  final VfxAccent accent;

  /// How big the effect is drawn beside its usual size (1): a blow's
  /// neighbours take the skill's own effect smaller, a showpiece taller
  /// than its target is brought down to it.
  final double scale;

  /// How much shorter than at x1 the fight plays (the FAST pill, the Dice
  /// speed): every timing of the effect, its number's too, is multiplied by
  /// it.
  final double timeScale;

  /// The skill's painted effect (see painted_fx.dart), drawn in place of the
  /// style's strips; null for an enemy's skill, a status, a heal of the fight.
  final PaintedFx? painted;
  final VfxTier tier;
  final int seed;
  final int durationMs;
  final List<VfxParticle> particles;

  /// Set when the layer takes the burst: the layer clock's time it starts.
  Duration? startAt;

  /// The row its number floats on (0, 1, 2...): a number landing on a card
  /// while another one is still floating off it starts a row lower, so two
  /// never print over each other ("-6" and "-4" read as "-646").
  int textSlot = 0;

  /// Set once the layer has reported the moment it lands (see
  /// [VfxImpact]).
  bool impacted = false;

  /// When, on the layer's clock, the blow lands (see [vfxImpactAt]).
  Duration get impactAt =>
      startAt! +
      Duration(
        milliseconds: painted != null
            ? (painted!.plan.impactMs * vfxPace * timeScale).round()
            : (vfxImpactAt(style) * durationMs).round(),
      );

  /// How long a blow's number waits before it shows: until the blow lands
  /// (the user's skill sweep, 24 Dec: a fireball's "-5" sat on the foe while
  /// the ball was still in the hero's hand). A heal, a shield or a number
  /// that lands where it is shows at once.
  int get textDelayMs {
    if (text == null || landed || !hit) return 0;
    return painted != null
        ? (painted!.plan.impactMs * vfxPace * timeScale).round()
        : (vfxImpactAt(style) * durationMs).round();
  }

  /// How long the burst stays on screen: its style, then its number.
  int get lifeMs =>
      durationMs +
      (text == null ? 0 : (_textExtraMs * vfxPace * timeScale).round());

  static const int _textExtraMs = 350;
}

/// One particle's fixed traits, drawn when a burst is made.
class VfxParticle {
  const VfxParticle(
    this.angle,
    this.speed,
    this.size,
    this.delay,
    this.spin,
    this.dx,
  );
  final double angle;
  final double speed;
  final double size;
  final double delay;
  final double spin;
  final double dx;
}

/// Enough particles for the busiest style at the mightiest tier.
const int _vfxParticleCount = 64;

List<VfxParticle> _makeParticles(int seed) {
  final random = Random(seed);
  return [
    for (var i = 0; i < _vfxParticleCount; i++)
      VfxParticle(
        random.nextDouble() * pi * 2,
        0.45 + random.nextDouble() * 0.55,
        0.5 + random.nextDouble() * 0.5,
        random.nextDouble() * 0.2,
        random.nextDouble() * 2 - 1,
        random.nextDouble() * 2 - 1,
      ),
  ];
}

/// A cue for a portrait: do [cue] after [delay].
class VfxCue {
  const VfxCue(
    this.target,
    this.cue, {
    this.delay = Duration.zero,
    this.dir = const Offset(-1, 0),
  });

  final GlobalKey target;
  final PortraitCue cue;
  final Duration delay;
  final Offset dir;
}

/// The moment a strong or mighty effect lands on [target], as the layer
/// plays it: a card recoils (see [VfxRecoil]), a mighty blow shakes the
/// screen.
class VfxImpact {
  const VfxImpact({
    required this.target,
    required this.tier,
    required this.hit,
    required this.palette,
    this.dir = Offset.zero,
    this.knock = 0,
    this.shake = 0,
  });

  /// A blow with moves (see [vfxHasMoves]): the way it pushes the target
  /// (from the caster, a unit vector; none when unknown), how far, and how
  /// hard it shakes it; all 0 for any other.
  final Offset dir;
  final double knock;
  final double shake;

  final GlobalKey target;
  final VfxTier tier;

  /// A blow (see [VfxBurst.hit]), not a heal or a shield.
  final bool hit;
  final VfxPalette palette;
}

/// Queues effects for a [CombatVfxLayer] to play.
class CombatVfxController extends ChangeNotifier {
  final List<VfxBurst> _queue = [];
  final List<void Function(VfxImpact)> _impactListeners = [];
  int _seed = 1;

  /// A factor on every effect's power (its size and its particles): 1 for the
  /// fights as they are; the colossus page sets a bigger one, a giant being
  /// the target (a blow on a figure 300 px tall).
  double powerScale = 1;

  /// Calls [listener] each time a strong or mighty effect lands.
  void addImpactListener(void Function(VfxImpact) listener) =>
      _impactListeners.add(listener);

  void removeImpactListener(void Function(VfxImpact) listener) =>
      _impactListeners.remove(listener);

  final List<void Function(VfxCue)> _cueListeners = [];

  /// Calls [listener] for every cue to a pixel portrait (see
  /// pixel_portrait.dart): a blow landing, a strike, a fall.
  void addCueListener(void Function(VfxCue) listener) =>
      _cueListeners.add(listener);

  void removeCueListener(void Function(VfxCue) listener) =>
      _cueListeners.remove(listener);

  /// Cues the portrait on [target] to [cue] after [delayMs] ([dir] points
  /// to whom a lunge strikes).
  void cue(
    GlobalKey target,
    PortraitCue cue, {
    int delayMs = 0,
    Offset dir = const Offset(-1, 0),
  }) {
    _emitCue(
      VfxCue(
        target,
        cue,
        delay: Duration(milliseconds: max(0, delayMs)),
        dir: dir,
      ),
    );
  }

  void _emitCue(VfxCue cue) {
    for (final listener in List.of(_cueListeners)) {
      listener(cue);
    }
  }

  void _reportImpact(VfxImpact impact) {
    for (final listener in List.of(_impactListeners)) {
      listener(impact);
    }
  }

  /// Plays [style] on [target] after [delayMs], in [element]'s colors, at
  /// [power] (see [vfxPowerFor]; a [big] one with none given plays at
  /// 1.35). [hit] says whether it is a blow landing; left out, a heal, a
  /// shield or mana number says it isn't, and the style decides otherwise.
  void play({
    required VfxStyle style,
    required GlobalKey target,
    GlobalKey? source,
    String element = 'None',
    int delayMs = 0,
    String? text,
    VfxTextKind textKind = VfxTextKind.info,
    Color? textColor,
    bool landed = false,
    bool big = false,
    double? power,
    bool? hit,
    VfxAccent accent = VfxAccent.none,
    double timeScale = 1,
    PaintedFx? painted,
    double scale = 1,
  }) {
    final palette =
        painted != null ? paintedPalette(painted) : paletteFor(style, element);
    if (painted != null) {
      PixelVfxTints.requestAssets(paintedAssetsFor(painted), palette);
    } else {
      PixelVfxTints.request(style, palette);
    }
    _queue.add(
      VfxBurst(
        style: style,
        palette: palette,
        target: target,
        source: source,
        targetFallback: globalRectOf(target),
        sourceFallback: source == null ? null : globalRectOf(source),
        delay: Duration(milliseconds: max(0, delayMs)),
        text: text,
        textKind: textKind,
        textColor: textColor,
        landed: landed,
        big: big,
        power: (power ?? (big ? 1.35 : 1.0)) * powerScale,
        hit: hit ?? _isBlow(style, textKind),
        accent: accent,
        timeScale: timeScale,
        painted: painted,
        scale: scale,
        seed: _seed++ * 7919,
      ),
    );
    notifyListeners();
  }

  /// Bursts the layer has taken and not yet finished (FightBeatQueue).
  int _live = 0;

  /// Counts the skips asked ([skipToImpact]); the layer answers each once.
  int _skips = 0;

  /// Lands every effect waiting or playing now (a tap in a Tower fight that
  /// skips the hero's blow to its number): each one not yet landed jumps to
  /// the moment it lands, and plays on from there (its number, its fade).
  /// Nothing else changes: the same numbers, on the same targets.
  void skipToImpact() {
    _skips++;
    notifyListeners();
  }

  /// Whether an effect (or its number) is waiting or still playing.
  bool get busy => _queue.isNotEmpty || _live > 0;

  void _finished(int n) {
    _live = max(0, _live - n);
    if (_live == 0) notifyListeners();
  }

  /// Hands the queued bursts to the layer.
  List<VfxBurst> takeQueued() {
    final queued = List<VfxBurst>.of(_queue);
    _queue.clear();
    return queued;
  }
}

/// Whether an effect is a blow landing: a damage number says it is, a heal,
/// shield or mana number that it isn't; with no number, the style decides.
bool _isBlow(VfxStyle style, VfxTextKind kind) {
  switch (kind) {
    case VfxTextKind.damage:
    case VfxTextKind.hurt:
    case VfxTextKind.crit:
      return true;
    case VfxTextKind.heal:
    case VfxTextKind.block:
    case VfxTextKind.mana:
      return false;
    case VfxTextKind.info:
      return !supportVfxStyles.contains(style);
  }
}

/// [key]'s widget rect in global coordinates, or null when it is not laid
/// out.
Rect? globalRectOf(GlobalKey key) {
  // A fighter's figure: the drawn sprite's body, not the box round it
  // (figure_anchors.dart).
  final body = FigureAnchors.bodyOf(key);
  if (body != null) return body;
  final box = key.currentContext?.findRenderObject();
  if (box is RenderBox && box.attached && box.hasSize) {
    return box.localToGlobal(Offset.zero) & box.size;
  }
  return null;
}

/// Wraps a fighter's card so it answers a strong or mighty effect landing
/// on [anchor] (see [VfxImpact]): a blow knocks it aside and flashes it
/// in the effect's color, a mighty one harder; a strong heal or shield
/// lifts it a little. Still when animations are off.
class VfxRecoil extends StatefulWidget {
  const VfxRecoil({
    super.key,
    required this.controller,
    required this.anchor,
    required this.child,
    this.flash = true,
  });

  final CombatVfxController controller;
  final GlobalKey anchor;
  final Widget child;

  /// Whether the card is washed in the effect's colour (a card with a
  /// pixel portrait flashes that instead).
  final bool flash;

  @override
  State<VfxRecoil> createState() => _VfxRecoilState();
}

class _VfxRecoilState extends State<VfxRecoil>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  VfxImpact? _impact;

  @override
  void initState() {
    super.initState();
    widget.controller.addImpactListener(_onImpact);
  }

  @override
  void didUpdateWidget(VfxRecoil oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeImpactListener(_onImpact);
      widget.controller.addImpactListener(_onImpact);
    }
  }

  @override
  void dispose() {
    widget.controller.removeImpactListener(_onImpact);
    _anim.dispose();
    super.dispose();
  }

  void _onImpact(VfxImpact impact) {
    if (!mounted || impact.target != widget.anchor) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    _impact = impact;
    // A blow with moves lasts a little longer: its push, then its settle.
    _anim.duration = Duration(milliseconds: impact.knock > 0 ? 400 : 320);
    _anim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      child: widget.child,
      builder: (context, child) {
        final impact = _impact;
        final t = _anim.value;
        final live = impact != null && _anim.isAnimating;
        final mighty = impact?.tier == VfxTier.mighty;
        final fade = live ? 1 - t : 0.0;
        // A blow: a damped shove sideways. A heal or shield: a lift.
        final swing = sin(t * pi * 3) * fade * (mighty ? 8 : 4);
        // A blow with moves (a slash, a bolt, a fireball): pushed away from
        // the caster and back, shaken a few pixels over its first 4 frames,
        // washed cream for 2 frames.
        final moves = impact != null && live && impact.hit && impact.knock > 0;
        final dir = impact?.dir ?? Offset.zero;
        final away = dir == Offset.zero ? const Offset(1, 0) : dir;
        final push =
            t < 0.3 ? _easeOut(t / 0.3) : 1 - _easeInOut((t - 0.3) / 0.7);
        final jolt = t < 0.3
            ? (sin(t * pi * 24) > 0 ? 1.0 : -1.0) * (impact?.shake ?? 0)
            : 0.0;
        final offset = !live
            ? Offset.zero
            : moves
                ? away * impact.knock * push + Offset(jolt, 0)
                : impact.hit
                    ? Offset(swing, 0)
                    : Offset(0, -sin(t * pi) * 3);
        final flash = live && widget.flash
            ? moves
                ? Colors.white.withValues(alpha: t < 0.25 ? 0.4 : 0.0)
                : Color(
                    impact.palette.primary,
                  ).withValues(alpha: (impact.hit ? 0.35 : 0.2) * fade * fade)
            : Colors.transparent;
        return Transform.translate(
          offset: offset,
          child: Stack(
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: flash,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The overlay that draws the bursts: sits over the battle, ignores
/// touches, and ticks only while something is playing. With
/// [reducedMotion] it draws the numbers alone, where they land, without
/// particles or motion.
class CombatVfxLayer extends StatefulWidget {
  const CombatVfxLayer({
    super.key,
    required this.controller,
    this.reducedMotion = false,
  });

  final CombatVfxController controller;
  final bool reducedMotion;

  @override
  State<CombatVfxLayer> createState() => _CombatVfxLayerState();
}

class _CombatVfxLayerState extends State<CombatVfxLayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<Duration> _clock = ValueNotifier(Duration.zero);
  final List<VfxBurst> _active = [];
  final GlobalKey _boxKey = GlobalKey();
  Duration _base = Duration.zero;

  /// Hit-stop: the ticker time the layer's clock is held until, and how
  /// much held time the clock has given up since the ticker started.
  Duration? _heldUntil;
  Duration _held = Duration.zero;

  /// No new hit-stop before this ticker time: blows landing together share
  /// one pause instead of chaining theirs.
  Duration _nextHoldAt = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    widget.controller.addListener(_onQueued);
  }

  @override
  void didUpdateWidget(CombatVfxLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onQueued);
      widget.controller.addListener(_onQueued);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onQueued);
    widget.controller._live = 0;
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  /// The last [CombatVfxController.skipToImpact] answered.
  int _skipsSeen = 0;

  void _onQueued() {
    final queued = widget.controller.takeQueued();
    _takeQueued(queued);
    if (_skipsSeen != widget.controller._skips) {
      _skipsSeen = widget.controller._skips;
      final now = _clock.value;
      for (final burst in _active) {
        if (burst.impacted) continue;
        final early = burst.impactAt - now;
        if (early > Duration.zero) burst.startAt = burst.startAt! - early;
      }
    }
  }

  void _takeQueued(List<VfxBurst> queued) {
    if (queued.isEmpty) return;
    widget.controller._live += queued.length;
    for (final burst in queued) {
      burst.startAt = _clock.value + burst.delay;
      burst.textSlot = vfxTextSlotFor(burst, _active);
      _active.add(burst);
    }
    if (!_ticker.isActive) {
      _base = _clock.value;
      _held = Duration.zero;
      _heldUntil = null;
      _nextHoldAt = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final raw = _base + elapsed;
    final heldUntil = _heldUntil;
    if (heldUntil != null) {
      // A mighty blow just landed: every effect holds still a moment.
      if (raw < heldUntil) return;
      _held += vfxHitStop;
      _heldUntil = null;
    }
    final now = raw - _held;
    for (final burst in _active) {
      if (burst.impacted || now < burst.impactAt) continue;
      burst.impacted = true;
      // Any blow landing flashes a pixel portrait, light or mighty.
      if (burst.hit && !systemVfxStyles.contains(burst.style)) {
        widget.controller._emitCue(VfxCue(burst.target, PortraitCue.hit));
      }
      final moves = burst.hit && vfxHasMoves(burst.style);
      // A showpiece that lands hard (the giant's foot) shakes the screen.
      final hard = burst.hit && (burst.painted?.plan.hard ?? false);
      if (!moves &&
          !hard &&
          (burst.tier.index < VfxTier.strong.index ||
              systemVfxStyles.contains(burst.style))) {
        continue;
      }
      final knock = moves ? vfxKnockOf(burst.style) : (knock: 0.0, shake: 0.0);
      final from = globalRectOf(burst.source ?? burst.target)?.center;
      final to = globalRectOf(burst.target)?.center;
      final away = from == null || to == null ? Offset.zero : to - from;
      widget.controller._reportImpact(
        VfxImpact(
          target: burst.target,
          tier: hard ? VfxTier.mighty : burst.tier,
          hit: burst.hit,
          palette: burst.palette,
          dir: (burst.painted?.plan.nudgeDown ?? false)
              ? const Offset(0, 1)
              : away.distance == 0
                  ? Offset.zero
                  : away / away.distance,
          knock: knock.knock,
          shake: knock.shake,
        ),
      );
      if ((burst.tier == VfxTier.mighty || hard) &&
          burst.hit &&
          !widget.reducedMotion &&
          _heldUntil == null &&
          raw >= _nextHoldAt) {
        _heldUntil = raw + vfxHitStop;
        _nextHoldAt = raw + vfxHitStop + vfxHitStopCooldown;
      }
    }
    final before = _active.length;
    _active.removeWhere(
      (b) => now > b.startAt! + Duration(milliseconds: b.lifeMs),
    );
    if (_active.length < before) {
      widget.controller._finished(before - _active.length);
    }
    _clock.value = now;
    if (_active.isEmpty) _ticker.stop();
  }

  Rect? _localRect(GlobalKey key, Rect? fallbackGlobal) {
    final layer = _boxKey.currentContext?.findRenderObject();
    if (layer is! RenderBox || !layer.attached || !layer.hasSize) return null;
    final global = globalRectOf(key) ?? fallbackGlobal;
    if (global == null) return null;
    final topLeft = layer.globalToLocal(global.topLeft);
    return topLeft & global.size;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      key: _boxKey,
      child: CustomPaint(
        painter: _VfxPainter(
          bursts: _active,
          clock: _clock,
          resolve: _localRect,
          reducedMotion: widget.reducedMotion,
        ),
      ),
    );
  }
}

typedef _Resolve = Rect? Function(GlobalKey key, Rect? fallbackGlobal);

class _VfxPainter extends CustomPainter {
  _VfxPainter({
    required this.bursts,
    required this.clock,
    required this.resolve,
    required this.reducedMotion,
  }) : super(repaint: clock);

  final List<VfxBurst> bursts;
  final ValueNotifier<Duration> clock;
  final _Resolve resolve;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clock.value;
    // Many effects at once (a pack fight's dice and a spell landing
    // together): the extra details are thinned so the frame holds, and the
    // screen flashes once.
    var live = 0;
    for (final burst in bursts) {
      final start = burst.startAt;
      if (start == null || now < start) continue;
      if ((now - start).inMilliseconds <= burst.durationMs) live++;
    }
    final frame = _Frame(crowded: live > vfxCrowdedBursts);
    // The numbers are drawn after every effect, so that none hides a digit
    // (a status strip that starts later used to cover the "1" of "-12").
    final texts = <(VfxBurst, Rect, double)>[];
    for (final burst in bursts) {
      final start = burst.startAt;
      if (start == null || now < start) continue;
      final elapsedMs = (now - start).inMicroseconds / 1000.0;
      final target = resolve(burst.target, burst.targetFallback);
      if (target == null) continue;
      final source = burst.source == null
          ? null
          : resolve(burst.source!, burst.sourceFallback);
      final t = elapsedMs / burst.durationMs;
      // Reduce Motion: no flight, no push; the blow shows as a 150 ms flash on
      // its target, then its number.
      final painted = burst.painted;
      if (reducedMotion && painted != null) {
        paintPaintedStill(
          canvas,
          fx: painted,
          palette: burst.palette,
          rect: target,
          sourceRect: source,
          sinceBlowMs:
              elapsedMs - painted.plan.impactMs * vfxPace * burst.timeScale,
          s: min(target.width, target.height).clamp(40.0, 110.0) * burst.scale,
        );
      } else if (reducedMotion && burst.hit && vfxHasMoves(burst.style)) {
        final at = vfxImpactAt(burst.style) * burst.durationMs;
        final since = elapsedMs - at;
        if (since >= 0 && since < 150) {
          canvas.drawRect(
            target,
            Paint()
              ..color = Colors.white.withValues(
                alpha: 0.35 * (1 - since / 150),
              ),
          );
        }
      }
      if (!reducedMotion && t <= 1 && !burst.landed) {
        _Fx(
          canvas,
          size,
          burst,
          target,
          source,
          t.clamp(0.0, 1.0),
          frame,
        ).paint();
      }
      // The number shows as the blow lands, and leaves when it always did.
      final textSince = elapsedMs - burst.textDelayMs;
      if (burst.text != null && textSince >= 0) {
        texts.add((
          burst,
          target,
          (textSince / max(1, burst.lifeMs - burst.textDelayMs)).clamp(
            0.0,
            1.0,
          ),
        ));
      }
    }
    for (final (burst, target, t) in texts) {
      _paintText(canvas, burst, target, t);
    }
  }

  void _paintText(Canvas canvas, VfxBurst burst, Rect target, double t) {
    final color = burst.textColor ?? Color(_textColor(burst.textKind));
    final opacity = t < 0.7 ? 1.0 : max(0.0, 1 - (t - 0.7) / 0.3);
    final size = _textSize(burst) * _textPop(burst, t);
    // The app's own pixel font: with no family the number fell back to the
    // platform's, and where that is not loaded it drew as a solid block
    // (QA's pale and red rectangles by the cards, v1.915).
    TextPainter layout(TextStyle style) => TextPainter(
          text: TextSpan(
            text: burst.text,
            style: style.copyWith(
              fontFamily: InkFonts.system,
              fontSize: size,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
    // A dark outline under the number: a pale "-2" on a pale foe kept its
    // minus only by luck.
    final outline = layout(
      TextStyle(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(2.5, size * 0.16)
          ..strokeJoin = StrokeJoin.round
          ..color = vfxTextOutline.withValues(alpha: opacity),
      ),
    );
    final painter = layout(TextStyle(color: color.withValues(alpha: opacity)));
    final at = vfxTextOffset(
      burst,
      target,
      Size(painter.width, painter.height),
      t,
      reducedMotion: reducedMotion,
    );
    outline.paint(canvas, at);
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _VfxPainter oldDelegate) => true;
}

/// The dark line round a floating number.
const Color vfxTextOutline = Color(0xFF14101A);

/// Where a floating number is drawn: over its card, rising as it goes, a row
/// lower for each number still floating off the same card before it
/// ([VfxBurst.textSlot]). On a figure of the scene it goes by the head and
/// never on the face: see [_figureTextOffset].
Offset vfxTextOffset(
  VfxBurst burst,
  Rect target,
  Size text,
  double t, {
  bool reducedMotion = false,
}) {
  final jitter = burst.particles.first.dx * 14;
  if (!burst.landed && _standsOnScene(burst.target)) {
    final at = _figureTextOffset(burst, text, t, jitter, reducedMotion);
    if (at != null) return at;
  }
  final rise = reducedMotion || burst.landed ? 0.0 : 34 * _easeOut(t);
  return Offset(
    target.center.dx - text.width / 2 + jitter,
    target.top +
        target.height * 0.3 -
        text.height / 2 -
        rise +
        burst.textSlot * text.height * 0.95,
  );
}

/// Whether [figure] is drawn on the scene with its plate apart (the new
/// fight page and the giants'): its card is the sprite itself. On today's
/// panels the card is the plate round the figure, and the number stays where
/// it was.
bool _standsOnScene(GlobalKey figure) {
  if (!FigureAnchors.hasSprite(figure)) return false;
  final box = FigureAnchors.boxOf(figure);
  final card = FigureAnchors.panelOf(figure);
  if (box == null || card == null) return false;
  final shared = box.intersect(card);
  if (shared.width <= 0 || shared.height <= 0) return false;
  final area = box.width * box.height;
  return shared.width * shared.height >= area * 0.8 &&
      card.width * card.height <= area * 1.5;
}

/// A number on a figure of the scene: beside the head, never on the face. A
/// foe's goes right then left then a row lower (its plate is above the head,
/// the next foe a gap away): several blows in one spread sideways and stay on
/// the foe. The hero's and an ally's goes behind the head (its plate stands
/// in front of it, or over it on the giants' page), in front at the screen's
/// edge, a row lower each. It rises a little: a long rise would run into a
/// plate.
Offset? _figureTextOffset(
  VfxBurst burst,
  Size text,
  double t,
  double jitter,
  bool reducedMotion,
) {
  final box = FigureAnchors.boxOf(burst.target);
  final head = FigureAnchors.pointOf(burst.target, FigureAnchor.head);
  final hand = FigureAnchors.pointOf(burst.target, FigureAnchor.hand);
  if (box == null || head == null || hand == null) return null;
  final rise = reducedMotion ? 0.0 : 12 * _easeOut(t);
  final slot = burst.textSlot;
  final half = box.width * 0.28;
  Offset beside(bool right, int row) => Offset(
        right
            ? head.dx + half + jitter.abs() * 0.3
            : head.dx - half - text.width - jitter.abs() * 0.3,
        head.dy - text.height / 2 + row * text.height - rise,
      );
  // The hand is on the side a figure faces: a foe faces left.
  final foe = hand.dx < box.center.dx;
  if (foe) return beside(slot.isEven, slot ~/ 2);
  final behind = beside(false, slot);
  return behind.dx >= 2 ? behind : beside(true, slot);
}

/// The row for [burst]'s number: the first (0, 1, 2...) that no number on
/// the same card, still floating while this one does, holds already.
int vfxTextSlotFor(VfxBurst burst, Iterable<VfxBurst> others) {
  final start = burst.startAt;
  if (burst.text == null || start == null) return 0;
  final end = start + Duration(milliseconds: burst.lifeMs);
  final taken = <int>{};
  for (final other in others) {
    final os = other.startAt;
    if (identical(other, burst) ||
        other.text == null ||
        os == null ||
        !identical(other.target, burst.target)) {
      continue;
    }
    final oe = os + Duration(milliseconds: other.lifeMs);
    if (os < end && start < oe) taken.add(other.textSlot);
  }
  var slot = 0;
  while (taken.contains(slot)) {
    slot++;
  }
  return slot;
}

/// A floating number's size: by the burst's tier, a critical or a big one
/// never below 22.
double _textSize(VfxBurst burst) {
  final size = vfxTextSize(burst.tier);
  // A page that plays the blows big (the giants', version C) reads its hit
  // numbers at 22 dp or more.
  if ((burst.hit || burst.textKind == VfxTextKind.damage) &&
      burst.power >= 2.5 &&
      !burst.landed) {
    return max(size, 22);
  }
  if (burst.landed) return max(size, 30);
  return burst.big || burst.textKind == VfxTextKind.crit ? max(size, 22) : size;
}

/// A strong or mighty number lands big and settles.
double _textPop(VfxBurst burst, double t) {
  final moves = burst.hit && vfxHasMoves(burst.style);
  if ((burst.tier.index < VfxTier.strong.index && !moves) || t >= 0.15) {
    return 1;
  }
  final k = burst.tier == VfxTier.mighty || moves ? 0.45 : 0.25;
  return 1 + k * (1 - t / 0.15);
}

/// What the bursts drawn in one frame share.
class _Frame {
  _Frame({required this.crowded});

  /// More than [vfxCrowdedBursts] effects in flight.
  final bool crowded;

  /// A burst has already flashed the screen this frame.
  bool flashed = false;
}

int _textColor(VfxTextKind kind) {
  switch (kind) {
    case VfxTextKind.damage:
      return 0xFFFFF3E0;
    case VfxTextKind.hurt:
      return 0xFFFF5252;
    case VfxTextKind.heal:
      return 0xFF69F0AE;
    case VfxTextKind.block:
      return 0xFF82B1FF;
    case VfxTextKind.mana:
      return 0xFFB388FF;
    case VfxTextKind.crit:
      return 0xFFFFD740;
    case VfxTextKind.info:
      return 0xFFE0E0E0;
  }
}

double _easeOut(double t) => 1 - pow(1 - t.clamp(0.0, 1.0), 3).toDouble();
double _easeInOut(double t) {
  final x = t.clamp(0.0, 1.0);
  return x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2;
}

/// Opacity that fades in over [fadeIn] and out from [fadeOutStart].
double _fade(double t, [double fadeIn = 0.1, double fadeOutStart = 0.55]) {
  if (t <= 0 || t >= 1) return 0;
  if (t < fadeIn) return t / fadeIn;
  if (t > fadeOutStart) {
    return max(0, 1 - (t - fadeOutStart) / (1 - fadeOutStart));
  }
  return 1;
}

/// Progress of the window [t0, t0 + span] at [t], or null outside it.
double? _window(double t, double t0, double span) {
  if (t < t0 || t > t0 + span) return null;
  return (t - t0) / span;
}
