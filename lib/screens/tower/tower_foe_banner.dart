// The next foe's banner by the bonfire (v2.10.265, the user's idea: "instead of
// the enemy announcements, a clickable banner on the right of the bonfire: only
// the shadow of the enemy's sprite, smaller"). A thin tall pennant on a pole
// standing on the floor, the foe a dark shadow on the cloth (a pack: its count
// under it). Nothing shows on arrival; one tap selects it (its name, "tap
// again to fight"), a second tap (or a double tap) enters the fight, a tap
// anywhere else puts the plate away (v2.10.391, the user's note of 19
// December); a long-press reads it when the hero's Perception can (the foe's
// words and what it can do), else says it cannot.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_strings.dart';
import '../../theme/icon_sizes.dart';
import 'ink/ink_palette.dart';
import '../../widgets/hero_anim.dart' show heroAnimOn;
import 'tower_banner_family.dart';
import 'tower_content_foot.dart';
import 'tower_vica.dart' show TowerVicaTarget, towerVicaFlagWordsId;
import 'tower_bonfire.dart' show towerBonfireNext;

/// The banner's size, in logical pixels: Art's 64 x 96 cloth drawn 1.35 times
/// (v2.10.290; the code cloth before it was 46 x 132).
const double towerFoeBannerWidth = 86;
const double towerFoeBannerHeight = 130;
const double _bannerK = 1.35;

/// One icon at the foot of the banner's cloth: [id] names it for the tests,
/// [label] for a screen reader.
class TowerBannerMark {
  const TowerBannerMark(this.id, this.icon, this.label);
  final String id;
  final IconData icon;
  final String label;
}

/// What the long-press shows of one foe: its name, its words, and what it can
/// do (null when it has nothing to say).
class TowerFoeInfo {
  const TowerFoeInfo(this.id, this.name, {this.words = '', this.windUp});
  final String id;
  final String name;
  final String words;
  final String? windUp;
}

class TowerFoeBanner extends ConsumerStatefulWidget {
  const TowerFoeBanner({
    super.key,
    required this.foes,
    required this.readable,
    required this.onEnter,
    this.enabled = true,
    this.climb = false,
    this.edgeRoom = double.infinity,
    this.marks = const [],
    this.guardian = false,
    this.after,
    this.afterDetail,
    this.elite = false,
    this.traits = '',
    this.roomFree = false,
  });

  /// Nothing of the page above the flag (the bare fire, 2.10.523): its words
  /// always show (the content's foot measured on the page before hid them
  /// when the climb arrived, QA's replay).
  final bool roomFree;

  /// An Elite's fight: its word in gold under "Fight", as a guardian's.
  final bool elite;

  /// The Elite's traits (Venomous, Armoured...), told in the long press's
  /// plate; empty: none.
  final String traits;

  /// The floor's setback, told before its fight (2.10.523, Core's
  /// towerSetbackOnBanner): one short line under "Fight" ("After the fight:
  /// DEX 65 %"); the long press's plate says [afterDetail] (where a fail
  /// lands, what a pass gives). The check is still rolled after the win.
  final String? after;
  final String? afterDetail;

  /// The floor's fight as small icons in a row at the cloth's foot (2.10.522:
  /// an Elite, foes that strike first, a guardian, a storm); the pack's
  /// count stays under the foe's shadow.
  final List<TowerBannerMark> marks;

  /// A guardian's floor: its word in gold under "Fight".
  final bool guardian;

  /// The room between the banner's right side and the screen's edge: its
  /// words stay 10 dp inside the edge.
  final double edgeRoom;

  /// The banner leads up to the next floor (a cleared floor with nothing
  /// left to choose): its word is "Go up", not "Fight".
  final bool climb;

  final List<TowerFoeInfo> foes;

  /// Whether the hero's Perception reads the foes (see towerDiceUnreadable).
  final bool readable;
  final VoidCallback onEnter;
  final bool enabled;

  @override
  ConsumerState<TowerFoeBanner> createState() => _TowerFoeBannerState();
}

class _TowerFoeBannerState extends ConsumerState<TowerFoeBanner> {
  bool _selected = false;
  bool _info = false;

  /// The room between the floor content's foot ([foot], global) and the
  /// top of the banner's words (4 dp above the banner), unbounded when the
  /// content is not measured.
  double _roomAbove(double? foot) {
    if (foot == null) return double.infinity;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return double.infinity;
    final top = box.localToGlobal(Offset.zero).dy - 4;
    return top - foot - 2;
  }

  double? _sceneTop;

  /// Tells the step area where the banner stands (tower_content_foot.dart).
  void _report(Duration _) {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    _sceneTop = top;
    if (towerSceneTop.value != top) towerSceneTop.value = top;
  }

  @override
  void dispose() {
    final mine = _sceneTop;
    Future.microtask(() {
      if (towerSceneTop.value == mine) towerSceneTop.value = null;
    });
    super.dispose();
  }

  /// One tap enters (2.10.523, the user: the first tap only repeated what
  /// the flag says); Back before the first roll covers a mistaken tap. The
  /// long press opens the plate (the foes' words, what they can do).
  void _tap() {
    if (!widget.enabled) return;
    widget.onEnter();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foes = widget.foes;
    if (foes.isEmpty) return const SizedBox.shrink();
    // A pack of one foe says its name once: the flag says how many.
    final names = {for (final f in foes) f.name}.toList();
    WidgetsBinding.instance.addPostFrameCallback(_report);
    final plate = Container(
      key: const Key('tower_foe_banner_caption'),
      constraints: const BoxConstraints(maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: inkBlack.withValues(alpha: 0.88),
        border: Border.all(color: inkGold, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            towerBonfireNext(ref, names),
            key: const Key('tower_foe_banner_name'),
            style: theme.textTheme.labelMedium?.copyWith(color: inkPaper),
          ),
          if (_info && widget.readable)
            for (final (i, f) in foes.indexed) ...[
              const SizedBox(height: 3),
              Text(
                [
                  if (foes.length > 1) f.name,
                  if (f.words.isNotEmpty) f.words,
                  if (f.windUp != null) f.windUp!,
                ].join(' · '),
                // One key each (a pack's lines).
                key: Key(
                  i == 0 ? 'tower_foe_banner_info' : 'tower_foe_banner_info_$i',
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: inkPaper),
              ),
            ]
          else
            Text(
              tr(ref, 'tower_banner_unread'),
              key: const Key('tower_foe_banner_unread'),
              style: theme.textTheme.bodySmall?.copyWith(color: inkSand),
            ),
          if (widget.traits.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              widget.traits,
              key: const Key('tower_foe_banner_traits'),
              style: theme.textTheme.bodySmall?.copyWith(color: inkSand),
            ),
          ],
          if (widget.afterDetail case final d? when !widget.climb) ...[
            const SizedBox(height: 3),
            Text(
              d,
              key: const Key('tower_foe_banner_after_detail'),
              style: theme.textTheme.bodySmall?.copyWith(color: inkGold),
            ),
          ],
        ],
      ),
    );
    // A tap anywhere off the banner puts its plate away.
    return TapRegion(
      onTapOutside: (_) {
        if (_selected) {
          setState(() {
            _selected = false;
            _info = false;
          });
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            key: const Key('tower_foe_banner'),
            behavior: HitTestBehavior.opaque,
            onTap: _tap,
            // The long press opens the plate, and puts it away again.
            onLongPress: () => setState(() {
              _selected = !_selected;
              _info = _selected;
            }),
            child: SizedBox(
              width: towerFoeBannerWidth,
              height: towerFoeBannerHeight,
              child: Stack(
                children: [
                  // Art's cloth, swaying in the draught by the fire.
                  Positioned.fill(
                    // The swaying cloth on its own layer.
                    child: RepaintBoundary(
                      child: _BannerCloth(
                        family: towerFoeBannerFamily(foes.first.id),
                      ),
                    ),
                  ),
                  // The shadow of the coming foe on the plain middle of the cloth.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _flag(foes.first.id) ? 18 : 40,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _flag(foes.first.id) ? 20 : 0,
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 34,
                            height: 34,
                            child: ColorFiltered(
                              // Black on the cloth; the void's own is black too and
                              // the constructs' a dark blue, so their shadow is a
                              // pale grey that shows on it.
                              colorFilter: ColorFilter.mode(
                                const {'void', 'construct'}.contains(
                                  towerFoeBannerFamily(foes.first.id),
                                )
                                    ? const Color(0xFF8A8FA0)
                                    : inkBlack,
                                BlendMode.srcATop,
                              ),
                              child: Image.asset(
                                'assets/icons/enemies/${foes.first.id}.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.none,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text(
                                    '?',
                                    style: TextStyle(
                                      color: inkBlack,
                                      fontSize: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (foes.length > 1)
                            Text(
                              '×${foes.length}',
                              key: const Key('tower_foe_banner_count'),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: inkPaper,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.marks.isNotEmpty)
                    Positioned(
                      left: _flag(foes.first.id) ? 20 : 0,
                      right: 0,
                      bottom: 8,
                      child: Center(
                        child: Container(
                          key: const Key('tower_foe_banner_marks'),
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: inkBlack.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final m in widget.marks)
                                Semantics(
                                  label: m.label,
                                  child: Icon(
                                    m.icon,
                                    key: Key('tower_banner_mark_${m.id}'),
                                    size: IconSize.s16,
                                    color: inkGold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // What the banner does and whom it leads to, small, just above
          // it (QA's L3 of 2.10.498, finding 6): "Fight" (or "Go up"), the
          // foes' names under the word. The taps stay the same; the plate a
          // tap shows takes its place.
          if (!_selected)
            Positioned(
              // Centred over the banner, shifted left to keep 10 dp from the
              // screen's edge.
              left: (towerFoeBannerWidth - _captionWidth) / 2 +
                  math.min(
                    0.0,
                    widget.edgeRoom -
                        10 -
                        (_captionWidth - towerFoeBannerWidth) / 2,
                  ),
              bottom: towerFoeBannerHeight + 4,
              // Vica's tip never lies on it (towerVicaFlagWordsId).
              child: TowerVicaTarget(
                id: towerVicaFlagWordsId,
                child: IgnorePointer(
                  // Only what fits between the floor's content and the banner:
                  // the word and the names, the word alone, or nothing (it
                  // never lies on the content).
                  child: ValueListenableBuilder<double?>(
                    valueListenable: towerContentFoot,
                    builder: (context, foot, _) {
                      final wordStyle = theme.textTheme.labelMedium?.copyWith(
                        color: inkPaper,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        shadows: _halo,
                      );
                      final namesStyle = theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        color: inkPaper,
                        shadows: _halo,
                      );
                      final word = tr(
                        ref,
                        widget.climb
                            ? 'tower_banner_climb'
                            : 'tower_banner_fight',
                      );
                      final room =
                          widget.roomFree ? double.infinity : _roomAbove(foot);
                      final dir = Directionality.of(context);
                      final scale = MediaQuery.textScalerOf(context);
                      double tall(String text, TextStyle? style, int lines) =>
                          (TextPainter(
                            text: TextSpan(text: text, style: style),
                            textDirection: dir,
                            textScaler: scale,
                            maxLines: lines,
                          )..layout(maxWidth: _captionWidth))
                              .height;
                      final wordH = tall(word, wordStyle, 1);
                      final namesH = tall(names.join(', '), namesStyle, 2);
                      final showWord = room >= wordH;
                      final showNames = room >= wordH + namesH;
                      if (!showWord) return const SizedBox.shrink();
                      return SizedBox(
                        width: _captionWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              word,
                              key: const Key('tower_foe_banner_word'),
                              style: wordStyle,
                            ),
                            if (widget.after case final a? when !widget.climb)
                              Padding(
                                key: const Key('tower_foe_banner_after'),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.casino_outlined,
                                      size: IconSize.s16,
                                      color: inkGold,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      a,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: wordStyle?.copyWith(
                                        color: inkGold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (widget.elite && !widget.climb)
                              Text(
                                tr(ref, 'tower_floor_elite'),
                                key: const Key('tower_foe_banner_elite'),
                                style: wordStyle?.copyWith(
                                  color: inkGold,
                                  fontSize: 11,
                                ),
                              ),
                            if (widget.guardian && !widget.climb)
                              // Only a warden's flag says it (a boss has
                              // its own page): Gardien, 2.10.541.
                              Text(
                                tr(ref, 'tower_banner_warden'),
                                key: const Key('tower_foe_banner_guardian'),
                                style: wordStyle?.copyWith(
                                  color: inkGold,
                                  fontSize: 11,
                                ),
                              ),
                            if (showNames)
                              Text(
                                names.join(', '),
                                key: const Key('tower_foe_banner_names'),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: namesStyle,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          if (_selected)
            Positioned(
              right: 0,
              bottom: towerFoeBannerHeight + 6,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tap,
                child: plate,
              ),
            ),
        ],
      ),
    );
  }
}

/// A dark halo behind the words that stand on the plate itself.
const List<Shadow> _halo = [
  Shadow(color: inkBlack, blurRadius: 2),
  Shadow(color: inkBlack, blurRadius: 4),
  Shadow(color: inkBlack, blurRadius: 8),
];

/// The width of the words above the banner (long names wrap inside it).
const double _captionWidth = 150;

/// The banners that are a flag on a pole (outlaw, cultist): the shadow sits
/// high on the cloth, to the pole's right.
bool _flag(String foeId) {
  final f = towerFoeBannerFamily(foeId);
  return f == 'outlaw' || f == 'cultist';
}

/// One family's banner: Art's 9 frames of 64 x 96, a ping-pong 0..8..1 at
/// 130 ms a frame (about 2 s); still where animations are off (Reduce Motion,
/// the tests). A tap shows the name plate; the cloth carries no frame.
class _BannerCloth extends StatefulWidget {
  const _BannerCloth({required this.family});
  final String family;

  @override
  State<_BannerCloth> createState() => _BannerClothState();
}

class _BannerClothState extends State<_BannerCloth>
    with SingleTickerProviderStateMixin {
  static const int _frames = 9;
  static const Duration _loop = Duration(milliseconds: 130 * 16);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _loop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!heroAnimOn || still) {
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

  /// 0..8 and back to 1 over the 16 steps of the loop.
  int get _frame {
    if (!_c.isAnimating) return 0;
    final step = (_c.value * 16).floor() % 16;
    return step <= 8 ? step : 16 - step;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            maxWidth: 64 * _bannerK * _frames,
            child: Transform.translate(
              offset: Offset(-64 * _bannerK * _frame, 0),
              child: Image.asset(
                'assets/visuals/tower_banners/banner_${widget.family}.png',
                height: 96 * _bannerK,
                fit: BoxFit.fitHeight,
                filterQuality: FilterQuality.none,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
}
