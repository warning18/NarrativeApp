// The fighters standing on the fight board (v1.911): the hero and the allies
// on the left facing east, the foes on the right facing west, along the top
// edge of the dice stage, drawn from the same sprites the Journey scenes use
// (fight_sprites.dart). They are a picture: no touch, no animation, and the
// dice are drawn over them. A fighter with no sprite is left out (its card is
// still there). Sized by [height] (the tallest standing figure), scaled down
// together when the row would be wider than the board.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../screens/tower/ink/ink_palette.dart' show inkGold, inkPaper, inkRed;
import '../screens/tower/ink/ink_sprites.dart';
import '../screens/tower/tower_look.dart' show TowerPanelStyle;
import 'fight_sprites.dart';
import 'figure_anchors.dart';
import 'foe_breath.dart';
import 'hero_anim.dart';
import 'foe_crumble.dart';
import 'hero_sprite.dart';

/// The height of the figure row for a board [width] in logical pixels: 62 on a
/// phone of 412, 54 at 360, 46 at 320 and below.
double fightFigureHeight(double width) => width < 340
    ? 46
    : width < 380
        ? 54
        : 62;

/// Whether foe [id] has a fight sprite (the figure that stands on the floor).
bool foeHasFightFigure(String id) => _fightFigureSet(id, ally: false) != null;

/// One foe's standing figure alone, [height] tall (the pre-fight niche's):
/// the same sprite, ink and breath as on the floor of the fight.
class FoeFigureThumb extends StatelessWidget {
  const FoeFigureThumb({super.key, required this.id, required this.height});

  final String id;
  final double height;

  @override
  Widget build(BuildContext context) {
    final set = _fightFigureSet(id, ally: false);
    if (set == null) return const SizedBox.shrink();
    FightSpriteImages.load(set);
    return ValueListenableBuilder<int>(
      valueListenable: FightSpriteImages.loaded,
      builder: (context, _, __) {
        final image = FightSpriteImages.idleOf(set);
        final use = FightSpriteImages.effective(set);
        final k = height / 48 * use.drawScale;
        final w = use.frameWidth * k, h = use.frameHeight * k;
        if (TowerPanelStyle.of(context)) {
          return SizedBox(
            width: w,
            height: h,
            child: FutureBuilder<ui.Image>(
              future: InkSprites.of(use.idleAsset),
              builder: (context, snap) => snap.data == null
                  ? const SizedBox.shrink()
                  : FoeBreath(
                      image: snap.data!,
                      phase: 0,
                      src: Rect.fromLTWH(
                        0,
                        0,
                        use.frameWidth + 2.0,
                        use.frameHeight + 2.0,
                      ),
                      dst: (s) => Rect.fromLTWH(
                        -k,
                        -k,
                        s.width + 2 * k,
                        s.height + 2 * k,
                      ),
                    ),
            ),
          );
        }
        if (image == null) return const SizedBox.shrink();
        return SizedBox(
          width: w,
          height: h,
          child: FoeBreath(
            image: image,
            phase: 0,
            src: Rect.fromLTWH(
              0,
              0,
              use.frameWidth.toDouble(),
              use.frameHeight.toDouble(),
            ),
            dst: (s) => Offset.zero & s,
          ),
        );
      },
    );
  }
}

/// The sprite of a fighter: `hero` is the player's hero ([hero], the ronin
/// by default); [ally] fighters are companions (drawn mirrored, their art
/// faces west), the rest enemies.
FightSpriteSet? _fightFigureSet(
  String id, {
  required bool ally,
  FightSpriteSet? hero,
}) =>
    id == 'hero'
        ? hero ?? roninSprite
        : ally
            ? companionFightSprite(id)
            : enemyFightSprite(id);

class FightFigures extends StatefulWidget {
  const FightFigures({
    super.key,
    required this.allies,
    required this.foes,
    required this.height,
    this.allyKeys,
    this.foeKeys,
    this.aimedAlly,
    this.aimedFoe,
    this.hitAllies = const {},
    this.onTap,
    this.canDrop,
    this.onDrop,
    this.dragging = false,
    this.heroFast = false,
    this.felled = const {},
    this.allyFlex = 1,
    this.foeFlex = 1,
  });

  /// The foes (by position) a beaten boss: their figure comes apart in the
  /// Tower's ink, once (foe_crumble.dart).
  final Set<int> felled;

  /// How much of the width each side takes (the simple page gives a pack
  /// more room than the lone hero).
  final int allyFlex, foeFlex;

  /// The Tower's fast rounds play: the hero breathes but does not walk in.
  final bool heroFast;

  /// A die dragged over a figure ([foe], its position): whether it may be
  /// dropped there, and what the drop does. A drag in progress ([dragging])
  /// lights the figures that take it.
  final bool Function(bool foe, int index)? canDrop;
  final void Function(bool foe, int index, String dieId)? onDrop;
  final bool dragging;

  /// Where each figure stands, by position (the aim line ends on one, a drag
  /// is dropped on one).
  final List<GlobalKey>? allyKeys, foeKeys;

  /// The figure a picked die is aimed at (the Tower's targeting): gold
  /// brackets, a chevron and a soft glow.
  final int? aimedAlly, aimedFoe;

  /// The allies a blow is on its way to (tinted red), by position.
  final Set<int> hitAllies;

  /// A tap on a figure ([foe], its position): aims the picked die at it. Null:
  /// the figures are a picture and take no touch.
  final void Function(bool foe, int index)? onTap;

  /// `hero` or a companion's id, in party order.
  final List<String> allies;

  /// The enemies' ids, in pack order.
  final List<String> foes;
  final double height;

  @override
  State<FightFigures> createState() => _FightFiguresState();
}

class _FightFiguresState extends State<FightFigures> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(FightFigures old) {
    super.didUpdateWidget(old);
    _load();
  }

  void _load() {
    for (final id in widget.allies) {
      final s = _fightFigureSet(id, ally: true, hero: heroSpriteOf(context));
      if (s != null) FightSpriteImages.load(s);
    }
    for (final id in widget.foes) {
      final s = _fightFigureSet(id, ally: false);
      if (s != null) FightSpriteImages.load(s);
    }
  }

  GlobalKey? _keyOf(bool ally, int index) {
    final keys = ally ? widget.allyKeys : widget.foeKeys;
    return keys != null && index < keys.length ? keys[index] : null;
  }

  Widget _figure(String id, {required bool ally, int index = 0}) {
    final set = _fightFigureSet(id, ally: ally, hero: heroSpriteOf(context));
    if (set == null) return const SizedBox.shrink();
    return ValueListenableBuilder<int>(
      valueListenable: FightSpriteImages.loaded,
      builder: (context, _, __) {
        final inked = TowerPanelStyle.of(context);
        final image = FightSpriteImages.idleOf(set);
        final use = FightSpriteImages.effective(set);
        final k = widget.height / 48 * use.drawScale;
        final w = use.frameWidth * k;
        final h = use.frameHeight * k;
        final ids = heroIdsOf(context);
        if (!ally && inked && widget.felled.contains(index)) {
          final stillFrame = widget.heroFast ||
              (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
          return SizedBox(
            key: Key('fight_figure_$id'),
            width: w,
            height: widget.height,
            child: FutureBuilder<ui.Image>(
              future: InkSprites.of(use.idleAsset),
              builder: (context, snap) => snap.data == null
                  ? const SizedBox.shrink()
                  : _stand(
                      w,
                      h,
                      use,
                      ally,
                      null,
                      index: index,
                      child: FoeCrumble(
                        image: snap.data!,
                        src: Rect.fromLTWH(
                          0,
                          0,
                          use.frameWidth.toDouble(),
                          use.frameHeight.toDouble(),
                        ),
                        size: Size(w, h),
                        still: stillFrame,
                      ),
                    ),
            ),
          );
        }
        final still = inked
            // The Tower's ink (v1.1006): the sprite recoloured, cached.
            ? FutureBuilder<ui.Image>(
                future: InkSprites.of(use.idleAsset),
                builder: (context, snap) => snap.data == null
                    ? const SizedBox.shrink()
                    : ally
                        ? _stand(
                            w,
                            h,
                            use,
                            ally,
                            _InkFigurePainter(snap.data!, use, k),
                            index: index,
                          )
                        // A foe breathes (foe_breath.dart).
                        : _stand(
                            w,
                            h,
                            use,
                            ally,
                            null,
                            index: index,
                            child: FoeBreath(
                              image: snap.data!,
                              phase: index,
                              painted: paintedIdleSheetOf(use.idleAsset) == null
                                  ? null
                                  : InkSprites.of(
                                      paintedIdleSheetOf(use.idleAsset)!,
                                    ),
                              src: Rect.fromLTWH(
                                0,
                                0,
                                use.frameWidth + 2.0,
                                use.frameHeight + 2.0,
                              ),
                              dst: (s) => Rect.fromLTWH(
                                -k,
                                -k,
                                s.width + 2 * k,
                                s.height + 2 * k,
                              ),
                            ),
                          ),
              )
            : image == null
                ? null
                : ally
                    ? _stand(w, h, use, ally, _FigurePainter(image, use),
                        index: index)
                    : _stand(
                        w,
                        h,
                        use,
                        ally,
                        null,
                        index: index,
                        child: FoeBreath(
                          image: image,
                          phase: index,
                          painted: paintedIdleSheetOf(use.idleAsset) == null
                              ? null
                              : loadPaintedIdle(
                                  paintedIdleSheetOf(use.idleAsset)!),
                          src: Rect.fromLTWH(
                            0,
                            0,
                            use.frameWidth.toDouble(),
                            use.frameHeight.toDouble(),
                          ),
                          dst: (s) => Offset.zero & s,
                        ),
                      );
        return SizedBox(
          key: Key('fight_figure_$id'),
          width: w,
          height: widget.height,
          // The hero breathes, and walks in once (hero_anim.dart); the still
          // is what shows with no strips, Reduce Motion or the setting off.
          child: id == 'hero' && ids.race.isNotEmpty
              ? _stand(
                  w,
                  h,
                  use,
                  ally,
                  null,
                  index: index,
                  child: HeroAnim(
                    key: const Key('fight_hero_anim'),
                    raceId: ids.race,
                    professionId: ids.calling,
                    size: h,
                    ink: inked,
                    walkIn: true,
                    walkInMs: 600,
                    fast: widget.heroFast,
                    still: still ?? const SizedBox.shrink(),
                  ),
                )
              : still,
        );
      },
    );
  }

  Widget _stand(
    double w,
    double h,
    FightSpriteSet use,
    bool ally,
    CustomPainter? p, {
    Widget? child,
    int index = 0,
  }) =>
      OverflowBox(
        alignment: Alignment.bottomCenter,
        minWidth: w,
        maxWidth: w,
        minHeight: h,
        maxHeight: h,
        child: Transform.translate(
          offset: Offset(0, use.footInset * (h / use.frameHeight)),
          // The anchors (figure_anchors.dart) read this box: the drawn sprite.
          child: FigureAnchorMark(
            figure: _keyOf(ally, index),
            ally: ally,
            child: Transform.scale(
              scaleX: (ally && !use.facesEast) ? -1 : 1,
              child: child ?? CustomPaint(size: Size(w, h), painter: p),
            ),
          ),
        ),
      );

  /// [child] (the figure at [index] of its side) marked as the targeting
  /// asks: tinted red under a blow, gold brackets and a glow when aimed at, a
  /// tap or a drop taken when the figures take them. The figure's own widgets
  /// stay where they are whatever the marks (a figure rebuilt under a drag
  /// would flicker while its picture loads again); the marks are drawn over
  /// it, and while a die is dragged the figures not under it dim a little.
  Widget _marked(Widget child, bool ally, int index) {
    final keys = ally ? widget.allyKeys : widget.foeKeys;
    final side = ally ? 'ally' : 'foe';
    final aimed = (ally ? widget.aimedAlly : widget.aimedFoe) == index;
    final hit = ally && widget.hitAllies.contains(index);
    final takes =
        widget.dragging && (widget.canDrop?.call(!ally, index) ?? false);

    Widget body(bool over) {
      final mark = over
          ? 'over'
          : takes
              ? 'takes'
              : (aimed && !widget.dragging)
                  ? 'aimed'
                  : null;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.all(5),
            child: Opacity(
              opacity: widget.dragging && !over ? 0.7 : 1,
              child: ColorFiltered(
                colorFilter: hit
                    ? ColorFilter.mode(
                        inkRed.withValues(alpha: 0.45),
                        BlendMode.srcATop,
                      )
                    : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                child: child,
              ),
            ),
          ),
          if (hit)
            Positioned(
              left: 0,
              top: 0,
              child: SizedBox.shrink(key: Key('figure_hit_$index')),
            ),
          if (mark != null)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: Key('figure_${mark}_${side}_$index'),
                  painter: _AimBracketsPainter(
                    color: mark == 'takes' ? inkPaper : inkGold,
                    chevron: mark != 'takes',
                  ),
                ),
              ),
            ),
        ],
      );
    }

    Widget out;
    if (widget.onDrop != null) {
      out = DragTarget<String>(
        key: Key('figure_drop_${side}_$index'),
        onWillAcceptWithDetails: (d) =>
            widget.canDrop?.call(!ally, index) ?? false,
        onAcceptWithDetails: (d) => widget.onDrop!(!ally, index, d.data),
        builder: (context, over, _) => body(over.isNotEmpty),
      );
    } else {
      out = body(false);
    }
    if (widget.onTap != null) {
      out = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap!(!ally, index),
        child: out,
      );
    }
    if (keys != null && index < keys.length) {
      out = KeyedSubtree(key: keys[index], child: out);
    }
    return out;
  }

  Widget _side(List<String> ids, {required bool ally}) => Expanded(
        flex: ally ? widget.allyFlex : widget.foeFlex,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < ids.length; i++)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomCenter,
                  child:
                      _marked(_figure(ids[i], ally: ally, index: i), ally, i),
                ),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        key: const Key('fight_figures'),
        height: widget.height,
        child: Row(
          children: [
            _side(widget.allies, ally: true),
            const SizedBox(width: 8),
            _side(widget.foes, ally: false),
          ],
        ),
      );
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.image, this.set);

  final ui.Image image;
  final FightSpriteSet set;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        image,
        Rect.fromLTWH(
            0, 0, set.frameWidth.toDouble(), set.frameHeight.toDouble()),
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      );

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.image != image || old.set != set;
}

/// The recoloured sprite (one pixel of ink round it, see ink_sprites.dart),
/// drawn so the figure keeps its size: the ink ring spills over by one pixel.
class _InkFigurePainter extends CustomPainter {
  _InkFigurePainter(this.image, this.set, this.k);

  final ui.Image image;
  final FightSpriteSet set;
  final double k;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, set.frameWidth + 2.0, set.frameHeight + 2.0),
        Rect.fromLTWH(-k, -k, size.width + 2 * k, size.height + 2 * k),
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      );

  @override
  bool shouldRepaint(_InkFigurePainter old) =>
      old.image != image || old.set != set;
}

/// The targeting's mark on the figure aimed at: gold corner brackets, a gold
/// chevron over its head and a soft glow behind.
class _AimBracketsPainter extends CustomPainter {
  const _AimBracketsPainter({this.color = inkGold, this.chevron = true});

  /// Gold for the figure aimed at; paper for one that would take the drop.
  final Color color;
  final bool chevron;

  @override
  void paint(Canvas canvas, Size size) {
    // A sprite's frame is wider than the fighter in it: the brackets stand
    // round a figure about as wide as it is tall by a half.
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: math.min(size.width, size.height * 0.62),
      height: size.height - 4,
    );
    canvas.drawOval(
      box.inflate(4),
      Paint()
        ..color = inkPaper.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    const l = 9.0;
    for (final (x, y, sx, sy) in [
      (box.left, box.top, 1.0, 1.0),
      (box.right, box.top, -1.0, 1.0),
      (box.left, box.bottom, 1.0, -1.0),
      (box.right, box.bottom, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + sx * l, y)
          ..lineTo(x, y)
          ..lineTo(x, y + sy * l),
        line,
      );
    }
    if (!chevron) return;
    canvas.drawPath(
      Path()
        ..moveTo(box.center.dx - 5, box.top - 9)
        ..lineTo(box.center.dx + 5, box.top - 9)
        ..lineTo(box.center.dx, box.top - 2)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_AimBracketsPainter old) =>
      old.color != color || old.chevron != chevron;
}
