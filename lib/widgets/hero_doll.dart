// The Tower's hero doll (v2.10.145): the figure of the people or calling being
// chosen, big on a stage, with arrows and dots to change it and, once Art's
// turntable files exist for it, a drag on the figure that turns it through
// eight directions. The figure is looked up by (people, calling, direction)
// and falls back to the east idle, then to today's heroSpriteFor.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../screens/tower/ink/ink_figure.dart';
import '../screens/tower/ink/ink_palette.dart';
import '../theme/icon_sizes.dart';
import 'fight_sprites.dart';
import 'native_figure.dart';
import 'pixel_glyph.dart';

/// The eight directions, in the ring's order from the figure facing us.
const List<String> heroDollDirections = [
  'south',
  'south_east',
  'east',
  'north_east',
  'north',
  'north_west',
  'west',
  'south_west',
];

/// The calling a people wears on the doll before one is chosen.
const String heroDollStandIn = 'warrior';

const String heroDollFolder = 'assets/visuals/heroes/doll/';

/// Drag that turns the figure one step (45 degrees), in logical pixels.
const double heroDollStepPixels = 36;

/// The turntable files the build carries, as "people_calling_direction".
final heroDollFilesProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return {
      for (final key in manifest.listAssets())
        if (key.startsWith(heroDollFolder) && key.endsWith('.png'))
          key.substring(heroDollFolder.length, key.length - 4),
    };
  } catch (_) {
    return const {};
  }
});

/// What the doll draws for a hero.
class HeroDollFigure {
  const HeroDollFigure({
    this.asset,
    this.silhouette = false,
    this.turnable = false,
  });

  /// The 48 x 48 file, or null when the figure is the silhouette.
  final String? asset;

  /// No figure exists yet (an elf, a human or a voidkin before a calling):
  /// the ronin as a silhouette, carrying the people's emblem.
  final bool silhouette;

  /// All eight directions exist for this (people, calling).
  final bool turnable;
}

/// The figure of [people] with [calling] (null before one is chosen) facing
/// [direction] (an index of [heroDollDirections]); [files] are the turntable
/// files the build carries (heroDollFilesProvider).
HeroDollFigure heroDollFigureOf(String people, String? calling, int direction,
    {Set<String> files = const {}}) {
  final call = calling ?? '';
  if (call.isNotEmpty) {
    final all = [
      for (final d in heroDollDirections) '${people}_${call}_$d',
    ];
    if (all.every(files.contains)) {
      return HeroDollFigure(
          asset: '$heroDollFolder${all[direction % 8]}.png', turnable: true);
    }
  }
  final set = heroSpriteFor(people, call);
  if (set.id == roninSprite.id) return const HeroDollFigure(silhouette: true);
  return HeroDollFigure(asset: set.idleAsset);
}

const String _hintKey = 'hero_doll_turn_hint_visits';
const int heroDollHintVisits = 1;

/// The stage: a figure, an arrow each side, the dots under it. [onStep] gets
/// -1 or +1 (an arrow, or a swipe that starts in a side zone).
class HeroDollStage extends ConsumerStatefulWidget {
  const HeroDollStage({
    super.key,
    required this.id,
    required this.people,
    required this.calling,
    required this.index,
    required this.count,
    required this.onStep,
    required this.emblem,
    this.badge,
    this.accent = false,
    this.accentLabel,
    this.dots = true,
    this.accentFolded = false,
    this.native,
    this.side = 192,
  });

  /// The figure's square (192; smaller on a short screen, where the card
  /// under it must show).
  final double side;

  /// The people's native drawing (native_figure.dart), drawn in place of
  /// the 48 x 48 doll at its own scale; null: the doll as before.
  final NativeHeroFigure? native;

  /// What is shown (a people's or a calling's id): the figure changes with it.
  final String id;
  final String people;
  final String? calling;
  final int index, count;
  final void Function(int delta) onStep;

  /// The people's emblem, for the silhouette.
  final Widget emblem;

  /// Rank 4's look (calling mastery): a gold gleam behind the figure, and the
  /// label of the look (a padlock with what it needs while it is shut).
  final bool accent;
  final String? accentLabel;

  /// The dots under the stage (the callings' own tiles say it on step 2).
  final bool dots;

  /// The accent's line folded into its sign: a tap on the lock (or the
  /// star) reads it (less is more, round 2).
  final bool accentFolded;

  /// A badge in a corner ("Mage" with a star: a dwarf or an orc keeps their figure).
  final String? badge;

  @override
  ConsumerState<HeroDollStage> createState() => _HeroDollStageState();
}

class _HeroDollStageState extends ConsumerState<HeroDollStage> {
  int _dir = 0;
  double _drag = 0;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _countVisit();
  }

  Future<void> _countVisit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final n = prefs.getInt(_hintKey) ?? 0;
      await prefs.setInt(_hintKey, n + 1);
      if (n < heroDollHintVisits && mounted) setState(() => _showHint = true);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(HeroDollStage old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      _dir = 0;
      _drag = 0;
      // Another figure (an arrow, a swipe, the next step): the hint has
      // been read; it is not said twice.
      _showHint = false;
    }
  }

  void _turn(double dx) {
    _drag += dx;
    final steps = (_drag / heroDollStepPixels).round();
    if (steps != 0) {
      setState(() {
        _showHint = false; // turned once: the hint is done
        _dir = (_dir - steps) % 8; // a drag to the right turns it to its left
        _drag -= steps * heroDollStepPixels;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final files = ref.watch(heroDollFilesProvider).value ?? const {};
    final figure =
        heroDollFigureOf(widget.people, widget.calling, _dir, files: files);
    final cut = MediaQuery.of(context).disableAnimations;
    final native = widget.native;
    Widget picture() {
      if (native != null) {
        return NativeHeroPicture(
            figure: native, direction: native.turn(_dir), side: widget.side);
      }
      if (figure.silhouette) {
        return Stack(alignment: Alignment.center, children: [
          const ColorFiltered(
              colorFilter: ColorFilter.mode(inkBlack, BlendMode.srcATop),
              child: InkFigure(roninSprite, size: 150)),
          Opacity(opacity: 0.9, child: widget.emblem),
        ]);
      }
      return Image.asset(figure.asset!,
          width: widget.side,
          height: widget.side,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) =>
              SizedBox(width: widget.side, height: widget.side));
    }

    Widget arrow(int delta) => IconButton.filled(
          key: Key(delta < 0 ? 'rp_doll_prev' : 'rp_doll_next'),
          style: IconButton.styleFrom(
              backgroundColor: inkBlack.withValues(alpha: 0.7),
              foregroundColor: inkPaper),
          icon: Icon(delta < 0 ? Icons.chevron_left : Icons.chevron_right),
          onPressed: () => widget.onStep(delta),
        );

    // A swipe that starts outside the figure's box changes the choice; on the
    // figure it turns it (when it turns), else it changes the choice too.
    final turns =
        native != null ? native.directions.length > 1 : figure.turnable;
    // A native figure taller than the doll's square: the stage grows by
    // what it reaches above, so its head never runs into the row above and
    // it is never shrunk.
    final taller =
        native == null ? 0.0 : NativeHeroPicture.headAbove(native, widget.side);
    final stage = SizedBox(
      width: double.infinity,
      height: widget.side + 40 + taller,
      child: Stack(alignment: Alignment.center, children: [
        // The whole stage swipes to change the choice...
        Positioned.fill(
          child: GestureDetector(
            key: const Key('rp_doll_swipe'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() > 120) widget.onStep(v < 0 ? 1 : -1);
            },
            child: const SizedBox.expand(),
          ),
        ),
        // A faint light of the page's own ink behind every figure: a dark
        // figure (the troll's black hair) stands off the night.
        if (!widget.accent && !figure.silhouette)
          IgnorePointer(
            child: Container(
              key: const Key('rp_doll_glow'),
              width: widget.side + 8,
              height: widget.side + 8,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    inkPaper.withValues(alpha: 0.10),
                    inkPaper.withValues(alpha: 0.04),
                    inkPaper.withValues(alpha: 0),
                  ], stops: const [
                    0.0,
                    0.55,
                    1.0
                  ])),
            ),
          ),
        // Rank 4's look: a gold gleam behind the figure.
        if (widget.accent)
          IgnorePointer(
            child: Container(
              key: const Key('rp_doll_accent'),
              width: widget.side - 2,
              height: widget.side - 2,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    Color(0x55C9A24B),
                    Color(0x22C9A24B),
                    Color(0x00C9A24B),
                  ], stops: [
                    0.0,
                    0.55,
                    1.0
                  ])),
            ),
          ),
        // ...except on a figure that turns: a drag on it turns it.
        AnimatedSwitcher(
          duration: cut ? Duration.zero : const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                  position:
                      Tween(begin: const Offset(0.25, 0), end: Offset.zero)
                          .animate(anim),
                  child: child)),
          child: GestureDetector(
            key: ValueKey('${widget.id}_${widget.calling}'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: turns ? (d) => _turn(d.delta.dx) : null,
            onHorizontalDragEnd:
                turns ? (_) => setState(() => _drag = 0) : null,
            child: Container(
                key: const Key('rp_doll_figure'),
                padding: const EdgeInsets.only(bottom: 12),
                child: picture()),
          ),
        ),
        if (turns)
          Positioned(
            bottom: 2,
            child: _Ring(
                key: const Key('rp_doll_ring'),
                lit: native == null
                    ? _dir
                    : heroDollDirections.indexOf(native.turn(_dir))),
          ),
        if (_showHint && turns)
          Positioned(
            top: 4,
            child: Text(tr(ref, 'tower_doll_turn_hint'),
                key: const Key('rp_doll_turn_hint'),
                style: const TextStyle(color: inkGrey, fontSize: 11)),
          ),
        if (widget.accentLabel != null && widget.accentFolded)
          Positioned(
            right: 54,
            bottom: 40,
            child: Tooltip(
              message: widget.accentLabel,
              triggerMode: TooltipTriggerMode.tap,
              child: Container(
                key: const Key('rp_doll_accent_sign'),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: inkBlack.withValues(alpha: 0.85),
                    border:
                        Border.all(color: widget.accent ? inkGold : inkIron)),
                child: widget.accent
                    ? const Icon(Icons.auto_awesome,
                        size: IconSize.s16, color: inkGold)
                    : const PixelGlyph(PixelGlyphs.lock, size: IconSize.s16),
              ),
            ),
          ),
        if (widget.accentLabel != null && !widget.accentFolded)
          Positioned(
            right: 54,
            bottom: 40,
            child: Container(
              key: const Key('rp_doll_accent_label'),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: inkBlack.withValues(alpha: 0.85),
                  border: Border.all(color: widget.accent ? inkGold : inkIron)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (!widget.accent) ...[
                  const PixelGlyph(PixelGlyphs.lock, size: IconSize.s16),
                  const SizedBox(width: 4),
                ],
                Text(widget.accentLabel!,
                    style: TextStyle(
                        color: widget.accent ? inkGold : inkGrey,
                        fontSize: 11)),
              ]),
            ),
          ),
        if (widget.badge != null)
          Positioned(
            right: 52,
            // Under the hint line, which runs along the top of the stage.
            top: _showHint && turns ? 24 : 6,
            child: Container(
              key: const Key('rp_doll_badge'),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: inkBlack,
                  border: Border.all(color: inkGold),
                  borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.badge!,
                    style: const TextStyle(color: inkGold, fontSize: 11)),
                const SizedBox(width: 3),
                const Icon(Icons.auto_awesome,
                    size: IconSize.inline, color: inkGold),
              ]),
            ),
          ),
        Positioned(left: 0, child: arrow(-1)),
        Positioned(right: 0, child: arrow(1)),
      ]),
    );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      stage,
      const SizedBox(height: 4),
      if (widget.dots)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < widget.count; i++)
            Container(
              width: i == widget.index ? 10 : 7,
              height: i == widget.index ? 10 : 7,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == widget.index ? inkGold : inkSlate),
            ),
        ]),
    ]);
  }
}

/// The ring of eight pips at the figure's feet, the current direction lit.
class _Ring extends StatelessWidget {
  const _Ring({super.key, required this.lit});
  final int lit;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(120, 24), painter: _RingPainter(lit));
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.lit);
  final int lit;

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    for (var i = 0; i < 8; i++) {
      // south (i = 0) is the front of the ring, nearest the viewer.
      final a = 2 * math.pi * i / 8;
      final p = Offset(c.dx - 54 * math.sin(a), c.dy + 9 * math.cos(a));
      canvas.drawCircle(p, i == lit ? 4 : 2.5,
          Paint()..color = i == lit ? inkGold : inkSlate);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.lit != lit;
}
