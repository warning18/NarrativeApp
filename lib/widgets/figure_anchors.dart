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

  /// The card each fighter's figure falls back to when it has no sprite (a
  /// foe with no fight art, a panel too narrow to draw it).
  static final Map<GlobalKey, GlobalKey> _cards = {};

  /// Says that [figure]'s fighter has [card] (its nameplate) to stand in for
  /// a sprite it does not have: the anchors then sit on the card, so every
  /// fighter answers to all four whatever the art.
  static void setCard(GlobalKey figure, GlobalKey card) =>
      _cards[figure] = card;

  /// Called by [FigureAnchorMark].
  static void register(GlobalKey figure, BuildContext mark) =>
      _marks[figure] = mark;

  static void unregister(GlobalKey figure, BuildContext mark) {
    if (_marks[figure] == mark) _marks.remove(figure);
  }

  /// Every fighter that now answers to anchors: those with a sprite and those
  /// on their card (the debug picture, the guards).
  static Iterable<GlobalKey> get figures =>
      {..._marks.keys, ..._cards.keys}.where(has).toList();

  /// Whether [figure] is on its sprite (false: on its card, or nowhere).
  static bool hasSprite(GlobalKey figure) => _boxOf(figure) != null;

  /// [context]'s render object, or null when it is not in the tree: an
  /// element a rebuild has just deactivated is still `mounted` and would
  /// throw (the fight page rebuilds in its LayoutBuilder).
  static RenderObject? _renderOf(BuildContext? context) {
    if (context == null) return null;
    try {
      return context.findRenderObject();
    } on FlutterError {
      return null;
    }
  }

  static Rect? _cardBox(GlobalKey figure) {
    final card = _cards[figure];
    final box = _renderOf(card?.currentContext);
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  static RenderBox? _boxOf(GlobalKey figure) {
    final mark = _marks[figure];
    if (mark == null || !mark.mounted) return null;
    final box = _renderOf(mark);
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  /// The fighter's whole panel (its card) in global coordinates, or null:
  /// what an effect that covers the fighter, not just the sprite, spans.
  static Rect? panelOf(GlobalKey figure) => _cardBox(figure);

  /// Whether [figure] answers to anchors: its sprite, else its card.
  static bool has(GlobalKey figure) =>
      _boxOf(figure) != null || _cardBox(figure) != null;

  /// The drawn sprite's box in global coordinates (its card's when it has no
  /// sprite), or null.
  static Rect? boxOf(GlobalKey figure) {
    final box = _boxOf(figure);
    if (box == null) return _cardBox(figure);
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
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
    if (_boxOf(figure) == null) return box;
    return Rect.fromCenter(
      center: centre,
      width: box.width * 0.7,
      height: box.height * 0.85,
    );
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
