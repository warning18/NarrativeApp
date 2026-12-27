// The foes' own dice, thrown as the player's are (the user's Option B of
// 5 December 2026: "each foe throws its own plated die, one after another").
// The same Die3D, the same throw plan, shadows and dust (dice_throw.dart,
// dice_ground.dart) and the Tower's smaller cube; each foe's die is dropped
// in from the foes' side after the one before, in a violet halo, under the
// "Foe's turn" banner; once it lands, what the party reads of the move sits
// under it ("?" below category, the kind at category, the move at full).
// Looks only: the die, the face and the move are Core's
// (combat/foe_real_dice.dart). Reduced motion keeps the quiet tray.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/combat_engine.dart' show TelegraphTier;
import '../combat/foe_die.dart';
import '../combat/foe_real_dice.dart';
import '../l10n/app_strings.dart';
import '../screens/tower/ink/ink_dice.dart' show inkDieSkin;
import '../screens/tower/ink/ink_palette.dart';
import '../utils/face_style.dart';
import '../theme/icon_sizes.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../utils/pixel_icons/game_pixel_icons.dart' show SkillPixelIcon;
import 'dice_ground.dart';
import 'dice_throw.dart';
import 'die_3d.dart';
import 'die_skins.dart';
import 'foe_die.dart';
import 'foe_die_throw.dart' show FoeAmbushTag;

/// How long the next foe's die waits for the one before it (at x1).
const int foeRealStaggerMs = 420;

/// The label's rule, one line to switch: false reads the party's tier ("?"
/// below category, the kind at category, the move at full); true always names
/// the move the die landed on in full ("Strike −4"), whatever the party reads.
const bool foeRealAlwaysLabel = true;

/// The Tower's cube (the player's 80, times its 0.75).
const double foeRealCube = 60;

class FoeRealDieThrow extends ConsumerStatefulWidget {
  const FoeRealDieThrow({
    super.key,
    required this.views,
    required this.throws,
    this.fullFaces = const {},
    this.trayKeys = const {},
    this.lead = const Duration(milliseconds: 400),
    this.tumble = const Duration(milliseconds: 950),
    this.stagger = const Duration(milliseconds: foeRealStaggerMs),
    this.seed = 0,
    this.ambush = false,
  });

  final List<FoeDieView> views;

  /// Each foe's real throw (its die, its face), by foe key.
  final Map<String, FoeDieThrowView> throws;

  /// Each foe's move as the die landed it, in full (by foe key).
  final Map<String, FoeDieFaceView> fullFaces;
  final Map<String, GlobalKey> trayKeys;
  final Duration lead, tumble, stagger;
  final int seed;
  final bool ambush;

  @override
  ConsumerState<FoeRealDieThrow> createState() => _FoeRealDieThrowState();
}

class _FoeRealDieThrowState extends ConsumerState<FoeRealDieThrow>
    with SingleTickerProviderStateMixin {
  late final int _n = widget.views.where((v) => !v.locked && !v.gone).length;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration:
        widget.lead + widget.tumble + widget.stagger * (_n > 1 ? _n - 1 : 0),
  )..forward();
  final Map<int, DiceThrowPlan> _plans = {};
  Size? _planSize;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// One plan a die (its own seat across the foes' side), so that each is
  /// thrown at its own time.
  DiceThrowPlan _planFor(Size board, int k, int n) {
    if (_planSize != board) {
      _plans.clear();
      _planSize = board;
    }
    return _plans.putIfAbsent(k, () {
      final seat = DiceThrowSeat(
        Offset(board.width * (k + 1) / (n + 1), board.height * .38),
        foeRealCube / 2,
      );
      return DiceThrowPlan.build(
        seats: [seat],
        board: board,
        seed: widget.seed * 7 + k,
        kinds: const [DiceThrowKind.dropRoll],
      );
    });
  }

  /// A Skill (or Mana) side: the move's own pixel icon on a pale plaque ringed
  /// in the foes' violet when it is the landed one, a star on the plaque
  /// otherwise; never the bolt, which is the plain blow (v2.10.400).
  Widget _skillGlyph(String? skillId) => Container(
        key: const ValueKey('foe_die_skill_face'),
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.amber88.withValues(alpha: 0.92),
          border: Border.all(color: foeDieColor, width: 2),
        ),
        child: skillId == null || skillId.isEmpty
            ? const Icon(Icons.auto_awesome,
                size: IconSize.s16, color: foeDieColor)
            : SkillPixelIcon(skillId, size: IconSize.s32),
      );

  List<DieCubeFace> _facesOf(
    String dieId,
    int landed,
    bool hidden, {
    String? skillId,
    int? count,
  }) {
    final types = foeDieFaces[dieId];
    final plated = diePlateOf(dieId) != null;
    Widget glyph(String type, bool front) => type == 'Skill' || type == 'Mana'
        ? _skillGlyph(front ? skillId : null)
        : Icon(
            faceKind(type).icon,
            size: IconSize.s32,
            color: plated ? diePlateGlyphColor : inkPaper,
            shadows: plated ? diePlateGlyphShadows : null,
          );
    final n = types?.length ?? 6;
    final total = count ?? 6;
    return [
      for (var slot = 0; slot < total; slot++)
        DieCubeFace(
          glyph: types == null || (slot == 0 && hidden)
              ? dieUnrolledMark()
              : glyph(types[(landed + slot) % n].$1, slot == 0),
          color: foeDieColor,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final throwing = [
      for (final v in widget.views)
        if (!v.locked && !v.gone) v,
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final board = Size(box.maxWidth, box.maxHeight);
        if (throwing.isEmpty || board.isEmpty) return const SizedBox.shrink();
        final total = _c.duration!.inMicroseconds;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final elapsed = _c.value * total;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ColoredBox(color: inkBlack.withValues(alpha: .35)),
                ),
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      key: const Key('foe_turn_banner'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: inkBlack,
                        border: Border.all(color: foeDieColor, width: 2),
                      ),
                      child: Text(
                        tr(ref, 'foe_turn_banner'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: inkPaper,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.ambush)
                  const Positioned(
                    top: 52,
                    left: 0,
                    right: 0,
                    child: FoeAmbushTag(),
                  ),
                for (final (k, v) in throwing.indexed)
                  _die(context, v, k, throwing.length, board, elapsed),
                if (throwing.any(
                  (v) => v.tier == TelegraphTier.none && !v.live,
                ))
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 8,
                    child: Text(
                      tr(ref, 'tower_perception_dice_hint'),
                      key: const Key('foe_perception_hint'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: inkGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _die(
    BuildContext context,
    FoeDieView v,
    int k,
    int n,
    Size board,
    double elapsedUs,
  ) {
    final plan = _planFor(board, k, n);
    final startUs = (widget.lead + widget.stagger * k).inMicroseconds;
    final u = ((elapsedUs - startUs) / widget.tumble.inMicroseconds).clamp(
      0.0,
      1.0,
    );
    final thrown = elapsedUs >= startUs;
    final landed = u >= 1;
    final real = widget.throws[v.enemyKey];
    final hidden =
        !(foeRealAlwaysLabel && widget.fullFaces[v.enemyKey] != null) &&
            (v.tier == TelegraphTier.none ||
                v.tier == TelegraphTier.target ||
                v.live);
    final lift = plan.lift(0, u);
    final pos = plan.position(0, u) - Offset(0, lift);
    const tileW = foeRealCube + 24;
    final face = landed && !hidden ? foeLandedFaceOf(v) : null;
    final label = landed
        ? (foeRealAlwaysLabel && widget.fullFaces[v.enemyKey] != null
            ? foeFaceLabel(ref, widget.fullFaces[v.enemyKey])
            : v.tier == TelegraphTier.full && face != null
                ? foeFaceLabel(ref, face)
                : v.tier == TelegraphTier.category && face != null
                    ? foeFaceLabel(ref, face)
                    : '?')
        : '';
    final dieId = real?.dieId;
    final cube = Die3D(
      key: ValueKey('foe_cube_${v.enemyKey}'),
      faces: _facesOf(
        dieId ?? '',
        real?.face ?? 0,
        hidden,
        skillId: widget.fullFaces[v.enemyKey]?.skillId,
      ),
      facets: null,
      accent: foeDieColor,
      size: foeRealCube,
      roll: AlwaysStoppedAnimation(u),
      rolling: thrown && !landed,
      tumbleAt: (t) => plan.angles(0, t),
      squashAt: (t) => plan.squash(0, t),
      glowScale: widget.tumble.inMilliseconds / 950,
      compactBurst: true,
      still: MediaQuery.of(context).disableAnimations,
      skin: inkDieSkin.withPlate(diePlateOf(dieId)),
      shape: DieShape.d6,
      artId: dieId,
      dim: false,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (thrown)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: DiceGroundPainter(plan, u)),
            ),
          ),
        Positioned(
          left: pos.dx - tileW / 2,
          top: pos.dy - foeRealCube / 2 - 6,
          width: tileW,
          child: Opacity(
            opacity: thrown ? 1 : 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The violet halo: the foes' colour, as the player's is red.
                Container(
                  key: widget.trayKeys[v.enemyKey],
                  width: foeRealCube + 12,
                  height: foeRealCube + 12,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: foeDieColor.withValues(
                          alpha: landed ? .55 : .25,
                        ),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: cube,
                ),
                SizedBox(
                  height: 20,
                  child: OverflowBox(
                    maxWidth: 120,
                    maxHeight: 20,
                    child: AnimatedOpacity(
                      duration: Motion.fast,
                      opacity: landed ? 1 : 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: inkBlack.withValues(alpha: .8),
                          border: Border.all(color: foeDieColor),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            label,
                            key: ValueKey('foe_die_label_${v.enemyKey}'),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: inkPaper,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
