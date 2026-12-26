// The floor's two picture bands in ink (v1.1005, the approved floor): the
// foes standing on the floor's plate and the hero on his own, each in a
// slanted panel (the slant belongs to the picture only), a skewed black
// nameplate on every figure. The plates are the recoloured ones; the figures
// are the sprites in ink.
import 'dart:async';

import '../../../utils/pixel_icons/game_pixel_icons.dart' show EnemyPixelIcon;
import '../../../widgets/hero_anim.dart';
import 'package:flutter/material.dart';

import '../../fight/fight_boss_scene.dart' show bossEastSprite;
import '../../../widgets/fight_sprites.dart';
import 'ink_figure.dart';
import 'ink_kit.dart';
import 'ink_palette.dart';

/// A skewed black nameplate: [child] on it, a paper bar on its left (red when
/// [lit]).
class InkNamePlate extends StatelessWidget {
  const InkNamePlate({super.key, required this.child, this.lit = false});

  final Widget child;
  final bool lit;

  @override
  Widget build(BuildContext context) => Transform(
        transform: Matrix4.skewX(-inkSkew),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 3, 8, 4),
          decoration: BoxDecoration(
            color: inkBlack,
            border: Border(
                left: BorderSide(color: lit ? inkRed : inkPaper, width: 3),
                bottom: BorderSide(color: lit ? inkRed : inkSlate)),
          ),
          child: Transform(
              transform: Matrix4.skewX(inkSkew),
              child: DefaultTextStyle.merge(
                  style: const TextStyle(color: inkPaper), child: child)),
        ),
      );
}

/// What a band shows for one foe.
class InkBandFoe {
  const InkBandFoe(this.id, this.name,
      {this.windUpLabel, this.weak = const [], this.weakLabel = ''});

  final String id;
  final String name;

  /// Its weaknesses, read before the die is picked (#1862): each element's
  /// icon and word, as the foe's page in the fight says them. Empty: none.
  final List<(IconData, String)> weak;

  /// "Weak to" / « Point faible : », said before them when there is room.
  final String weakLabel;

  /// "Can wind up: −18", the blow its wind-up releases (towerFoeWindUpOf),
  /// worded by the screen; null for none.
  final String? windUpLabel;
}

/// The slanted picture: [plate] cover-fitted, slanted top and bottom edges.
class _Band extends StatelessWidget {
  const _Band({
    super.key,
    required this.plate,
    required this.height,
    required this.slantTop,
    required this.slantBottom,
    required this.builder,
  });

  final String plate;
  final double height;
  final double slantTop, slantBottom;
  final Widget Function(double width) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth;
        return InkSlantPanel(
          size: Size(w, height),
          points: [
            Offset(6, slantTop),
            Offset(w - 6, 6),
            Offset(w - 6, height - 6 - slantBottom),
            Offset(6, height - 6),
          ],
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(plate,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.none,
                errorBuilder: (c, e, s) => const ColoredBox(color: inkDeep)),
            builder(w),
          ]),
        );
      });
}

/// The foes standing in a row on [plate], each under its nameplate.
class InkFoeBand extends StatelessWidget {
  const InkFoeBand({
    super.key,
    required this.plate,
    required this.foes,
    this.lit = false,
  });

  final String plate;
  final List<InkBandFoe> foes;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final band = _Band(
        plate: plate,
        height: 150,
        slantTop: 12,
        slantBottom: 0,
        builder: (w) {
          final n = foes.length.clamp(1, 3);
          final cell = (w - 24) / n;
          return Stack(children: [
            for (var i = 0; i < foes.length && i < 3; i++) ...[
              Positioned(
                left: 12 + i * cell,
                bottom: 8,
                width: cell,
                child: Center(
                  child: Builder(builder: (context) {
                    final set = bossEastSprite(foes[i].id) ??
                        enemyFightSprite(foes[i].id);
                    return KeyedSubtree(
                      key: i == 0 ? Key('tower_foe_${foes[i].id}') : null,
                      child: set != null
                          ? InkFigure(set, size: 84)
                          // A foe of the Green Descent has no fight sprite:
                          // Art's drawing of it, at 3x, stands in its place.
                          : foes[i].id == 'descent_gardener'
                              // The Gardener breathes (Art's four frames).
                              ? const DescentGardenerFigure()
                              : foes[i].id.startsWith('descent_')
                                  ? SizedBox(
                                      height: 96,
                                      child:
                                          EnemyPixelIcon(foes[i].id, size: 96))
                                  : const SizedBox(height: 84),
                    );
                  }),
                ),
              ),
              Positioned(
                left: 14 + i * cell,
                top: 20,
                width: cell - 8,
                child: InkNamePlate(
                  lit: lit,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(foes[i].name,
                        maxLines: 1,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: inkPaper)),
                  ),
                ),
              ),
            ],
          ]);
        });
    final shown = foes.take(3).toList();
    if (shown.every((f) => f.weak.isEmpty && f.windUpLabel == null)) {
      return band;
    }
    // Under the frame, never on the foes (the user's rule: the foes always
    // show): one thin line, each foe's column under it (#1862).
    return Column(mainAxisSize: MainAxisSize.min, children: [
      band,
      const SizedBox(height: 2),
      SizedBox(
        key: const Key('tower_foe_line'),
        height: 17,
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          final n = shown.length.clamp(1, 3);
          final cell = (w - 24) / n;
          return Stack(children: [
            for (var i = 0; i < shown.length; i++)
              Positioned(
                left: 12 + i * cell + 2,
                width: cell - 4,
                top: 0,
                bottom: 0,
                child: _FoeLineCell(
                  index: i,
                  foe: shown[i],
                  label: i == 0,
                  alone: shown.length == 1,
                ),
              ),
          ]);
        }),
      ),
    ]);
  }
}

/// One foe's part of the line under the band: its weaknesses (the fight's
/// gold icons and words, "Weak to" before the first foe's) and its wind-up
/// ("Can wind up: −18", red). The fullest form that fits the column shows:
/// words, then a short wind-up, then the label dropped, then icons alone.
class _FoeLineCell extends StatelessWidget {
  const _FoeLineCell(
      {required this.index,
      required this.foe,
      required this.label,
      required this.alone});

  final int index;
  final InkBandFoe foe;
  final bool label;

  /// The floor's only foe: the line is all its own.
  final bool alone;

  static const _words =
      TextStyle(color: inkPaper, fontSize: 11, fontWeight: FontWeight.w700);
  static final _gold =
      _words.copyWith(color: inkGold, fontWeight: FontWeight.w800);
  static const _red = TextStyle(
      color: inkPaper, fontSize: 11, height: 1.2, fontWeight: FontWeight.w800);

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // Measured in the font the line is drawn in (the page's own).
    final base = DefaultTextStyle.of(context).style;
    double text(String t, TextStyle s) {
      final p = TextPainter(
          text: TextSpan(text: t, style: base.merge(s)),
          textDirection: TextDirection.ltr,
          textScaler: scaler)
        ..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final windUp = foe.windUpLabel;
    // "Can wind up: −18" or its number alone.
    final shortWindUp = windUp?.substring(windUp.lastIndexOf(' ') + 1);
    final hasLabel = label && foe.weak.isNotEmpty && foe.weakLabel.isNotEmpty;

    double widthOf(
        {required bool withLabel,
        required bool fullWindUp,
        required bool withWords}) {
      var w = 0.0;
      if (withLabel) w += text(foe.weakLabel, _gold) + 4;
      for (final (j, e) in foe.weak.indexed) {
        if (j > 0) w += 6;
        w += 12 + (withWords ? 3 + text(e.$2, _words) : 0);
      }
      if (windUp != null) {
        w += 6 + 10 + text(fullWindUp ? windUp : shortWindUp!, _red);
      }
      return w;
    }

    return LayoutBuilder(builder: (context, box) {
      final room = box.maxWidth;
      final forms = [
        for (final words in [true, false])
          for (final full in [true, false])
            for (final withLabel in [hasLabel, false]) (withLabel, full, words),
      ];
      final pick = forms.firstWhere(
          (f) =>
              widthOf(withLabel: f.$1, fullWindUp: f.$2, withWords: f.$3) <=
              room,
          orElse: () => forms.last);
      final (withLabel, full, words) = pick;
      return Row(children: [
        if (withLabel) ...[
          Text(foe.weakLabel, maxLines: 1, softWrap: false, style: _gold),
          const SizedBox(width: 4),
        ],
        for (final (j, e) in foe.weak.indexed) ...[
          if (j > 0) const SizedBox(width: 6),
          Icon(e.$1, size: 12, color: inkGold),
          if (words) ...[
            const SizedBox(width: 3),
            Text(e.$2, maxLines: 1, softWrap: false, style: _words),
          ],
        ],
        if (windUp != null) ...[
          // Alone, at the line's end; in a column, right after its marks.
          if (alone) const Spacer() else const SizedBox(width: 6),
          Container(
            key: Key('tower_windup_plate_$index'),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
                color: inkRed, border: Border.all(color: inkPaper, width: 1)),
            child: Text(full ? windUp : shortWindUp!,
                maxLines: 1, softWrap: false, style: _red),
          ),
        ],
      ]);
    });
  }
}

/// The hero standing on [plate], his health on a nameplate beside him.
class InkHeroBand extends StatelessWidget {
  const InkHeroBand({
    super.key,
    required this.plate,
    required this.sprite,
    required this.health,
    required this.healthText,
    required this.healthKey,
    required this.title,
    this.raceId = '',
    this.professionId = '',
  });

  /// With the hero's people and calling, the figure walks in once and then
  /// breathes (widgets/hero_anim.dart); without, today's still.
  final String raceId, professionId;

  final String plate;
  final FightSpriteSet sprite;
  final double health;
  final String healthText;
  final Key healthKey;
  final String title;

  @override
  Widget build(BuildContext context) => _Band(
        key: const Key('tower_hero_figure'),
        plate: plate,
        height: 118,
        slantTop: 0,
        slantBottom: 12,
        builder: (w) => Stack(children: [
          Positioned(
              left: 14,
              bottom: 8,
              child: raceId.isEmpty
                  ? InkFigure(sprite, size: 84)
                  : HeroAnim(
                      key: const Key('tower_hero_anim'),
                      raceId: raceId,
                      professionId: professionId,
                      ink: true,
                      walkIn: true,
                      delayMs: 400,
                      still: InkFigure(sprite, size: 84))),
          Positioned(
            left: 108,
            right: 18,
            top: 30,
            child: InkNamePlate(
              lit: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: inkGrey, letterSpacing: 1)),
                  const SizedBox(height: 3),
                  InkBar(value: health, height: 6),
                  const SizedBox(height: 3),
                  Text(healthText,
                      key: healthKey,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: inkPaper)),
                ],
              ),
            ),
          ),
        ]),
      );
}

/// The Gardener's figure in his fight band (Art's idle, four 48 px frames at
/// 2x): he breathes while motion is on, and stands still on frame 0 when the
/// phone asks for no animation.
class DescentGardenerFigure extends StatefulWidget {
  const DescentGardenerFigure({super.key});

  @override
  State<DescentGardenerFigure> createState() => _DescentGardenerFigureState();
}

class _DescentGardenerFigureState extends State<DescentGardenerFigure> {
  static const _frames = 4;
  static const _size = 96.0;
  Timer? _timer;
  int _frame = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (MediaQuery.of(context).disableAnimations) {
      _frame = 0;
    } else {
      _timer = Timer.periodic(const Duration(milliseconds: 260), (_) {
        if (mounted) setState(() => _frame = (_frame + 1) % _frames);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        key: Key('descent_gardener_figure_$_frame'),
        width: _size,
        height: _size,
        child: ClipRect(
          child: Align(
            alignment: Alignment(-1 + 2 * _frame / (_frames - 1), 0),
            widthFactor: 1 / _frames,
            child: Image.asset(
              'assets/visuals/descent/gardener_idle_east.png',
              width: _size * _frames,
              height: _size,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(width: _size, height: _size),
            ),
          ),
        ),
      );
}
