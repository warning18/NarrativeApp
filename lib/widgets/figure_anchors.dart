// Named anchors on a fighter's drawn figure, so an effect asks "where is the
// head of that foe" and never works a position out of the screen's layout.
//
// Every figure in the fight (the hero, a companion, each foe) wears a
// [FigureAnchorMark] round its sprite box, keyed by the figure's own
// GlobalKey (the one the fight already hands to the aim line and the targeting
// marks). [FigureAnchors] reads the mark's laid-out box, so the anchors follow
// the sprite whatever the set-up: a rival's two tall panels, a boss's big
// figure, an ambush, one to three foes, a small or a large phone, a mirrored
// panel.
import 'package:flutter/widgets.dart';

/// The places an effect can ask for on a figure.
enum FigureAnchor {
  /// The middle of the body: where a blow lands, a shield is raised.
  centre,

  /// Above the shoulders: a stun, a shout, a floating number.
  head,

  /// Where it stands: a shadow, a crack in the ground, a pillar's base.
  feet,

  /// The hand that holds the weapon (the side the figure faces).
  hand,
}

/// Where each anchor sits in the sprite box, as fractions of its width and
/// height (x from the left, y from the top); [hand] is for a figure facing
/// right, mirrored for one facing left.
const Map<FigureAnchor, Offset> figureAnchorFractions = {
  FigureAnchor.centre: Offset(0.5, 0.55),
  FigureAnchor.head: Offset(0.5, 0.2),
  FigureAnchor.feet: Offset(0.5, 0.97),
  FigureAnchor.hand: Offset(0.78, 0.55),
};

/// The registry of the figures on screen, by their GlobalKey.
class FigureAnchors {
  FigureAnchors._();

  static final Map<GlobalKey, BuildContext> _marks = {};

  /// Called by [FigureAnchorMark].
  static void register(GlobalKey figure, BuildContext mark) =>
      _marks[figure] = mark;

  static void unregister(GlobalKey figure, BuildContext mark) {
    if (_marks[figure] == mark) _marks.remove(figure);
  }

  /// Every figure key now registered (the debug picture, the guards).
  static Iterable<GlobalKey> get figures => List.of(_marks.keys);

  static RenderBox? _boxOf(GlobalKey figure) {
    final mark = _marks[figure];
    if (mark == null || !mark.mounted) return null;
    final box = mark.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  /// Whether [figure] wears a mark (a panel too narrow to draw the figure
  /// has none, and its card is the target).
  static bool has(GlobalKey figure) => _boxOf(figure) != null;

  /// The drawn sprite's box in global coordinates, or null.
  static Rect? boxOf(GlobalKey figure) {
    final box = _boxOf(figure);
    if (box == null) return null;
    return MatrixUtils.transformRect(
        box.getTransformTo(null), Offset.zero & box.size);
  }

  /// Whether the figure faces left on screen (a foe as drawn, an ally of a
  /// mirrored panel).
  static bool _facesLeft(GlobalKey figure) {
    final box = _boxOf(figure);
    final mark = _marks[figure];
    final facesRight =
        mark is! Element || (mark.widget as FigureAnchorMark).ally;
    if (box == null) return !facesRight;
    final flipped = box.getTransformTo(null).getRow(0).x < 0;
    return facesRight == flipped;
  }

  /// [anchor] of [figure] in global coordinates, or null when it is not on
  /// screen.
  static Offset? pointOf(GlobalKey figure, FigureAnchor anchor) {
    final box = boxOf(figure);
    if (box == null) return null;
    var f = figureAnchorFractions[anchor]!;
    if (anchor == FigureAnchor.hand && _facesLeft(figure)) {
      f = Offset(1 - f.dx, f.dy);
    }
    return Offset(box.left + box.width * f.dx, box.top + box.height * f.dy);
  }

  /// The body as a rect centred on the [FigureAnchor.centre] anchor, head to
  /// feet: what an effect that fits itself to its target (a shield, an aura)
  /// is sized from. Null when [figure] wears no mark.
  static Rect? bodyOf(GlobalKey figure) {
    final box = boxOf(figure);
    final centre = pointOf(figure, FigureAnchor.centre);
    if (box == null || centre == null) return null;
    return Rect.fromCenter(
        center: centre, width: box.width * 0.7, height: box.height * 0.85);
  }
}

/// Marks the sprite box of a figure for [FigureAnchors]: wraps the drawn
/// sprite, adds nothing to the picture.
class FigureAnchorMark extends StatefulWidget {
  const FigureAnchorMark({
    super.key,
    required this.figure,
    required this.ally,
    required this.child,
  });

  /// The figure's own key (null: no one asks for this figure's anchors).
  final GlobalKey? figure;

  /// Whether it is on the party's side: it faces right as drawn.
  final bool ally;
  final Widget child;

  @override
  State<FigureAnchorMark> createState() => _FigureAnchorMarkState();
}

class _FigureAnchorMarkState extends State<FigureAnchorMark> {
  GlobalKey? _registered;

  void _sync() {
    final now = widget.figure;
    if (_registered != null && _registered != now) {
      FigureAnchors.unregister(_registered!, context);
    }
    if (now != null) FigureAnchors.register(now, context);
    _registered = now;
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(FigureAnchorMark old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    if (_registered != null) FigureAnchors.unregister(_registered!, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
