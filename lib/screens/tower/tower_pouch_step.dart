// The pouch step of a table (rules 7's pouches, tower_pouch.dart; behind
// towerPouchLive): the table's pouches shown face down, each a tall card back
// with its clan's emblem (a loot pouch its vignette); a tap opens one
// (TowerController.openPouch) and its cards come on the table as before.
// The faces keep their size; only the backs are tall.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/fit_words_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_pouch.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../providers/clans_provider.dart';
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import 'ink/ink_palette.dart';
import 'tower_halo.dart';
import 'tower_back_looks.dart';
import 'tower_offer_view.dart' show towerClanName, towerStandingLabel;
import 'tower_styled_card.dart';
import 'tower_motion.dart';

/// A pouch back's height, in card units (a face is [towerStyledCardHeight]):
/// taller, to use the room the faces leave under them.
const double towerPouchBackHeight = 262;

/// The words on a pouch: a clan's name, or the loot pouch's kind.
String towerPouchLabel(WidgetRef ref, TowerPouch pouch) =>
    pouch.kind == TowerPouchKind.clan
        ? towerClanName(ref, pouch.id)
        : tr(ref, 'tower_pouch_${pouch.id}');

/// The pouch's colour band: the clan's, or the loot pouch's own.
Color _towerPouchTint(WidgetRef ref, TowerPouch pouch) {
  switch (pouch.kind) {
    case TowerPouchKind.clan:
      final f = ref.watch(factionsProvider)[pouch.id];
      return f == null ? inkGrey : Color(f.color | 0xFF000000);
    case TowerPouchKind.gear:
      return inkSlate;
    case TowerPouchKind.supplies:
      return inkSand;
    case TowerPouchKind.purse:
      return inkGold;
    case TowerPouchKind.gamble:
      return inkRed;
  }
}

/// The emblem at a pouch back's heart, 98 card units wide.
Widget _towerPouchEmblem(TowerPouch pouch) {
  Widget framed(Widget child, double height) => Container(
        width: 98,
        height: height,
        decoration: BoxDecoration(
            color: inkPaper, border: Border.all(color: inkBlack, width: 2)),
        child: child,
      );
  Widget image(String asset) => Image.asset(asset,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, __, ___) => const SizedBox.shrink());
  switch (pouch.kind) {
    case TowerPouchKind.clan:
      return framed(image('assets/visuals/tower_pouches/${pouch.id}.png'), 114);
    case TowerPouchKind.gear:
      return framed(image('assets/visuals/tower_cards/loot_equipment.png'), 66);
    case TowerPouchKind.supplies:
      return framed(image('assets/visuals/tower_cards/loot_item.png'), 66);
    case TowerPouchKind.purse:
      return framed(image('assets/visuals/tower_cards/loot_money.png'), 66);
    case TowerPouchKind.gamble:
      return framed(image('assets/visuals/tower_cards/seal_blank.png'), 66);
  }
}

/// One pouch's tall back, [width] logical pixels wide.
class TowerPouchBack extends ConsumerWidget {
  const TowerPouchBack(
      {super.key, required this.pouch, required this.width, this.plate = true});

  final TowerPouch pouch;
  final double width;
  final bool plate;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
        width: width,
        height: width * towerPouchBackHeight / towerStyledCardWidth,
        child: FittedBox(
          child: TowerCardBack(
            height: towerPouchBackHeight,
            band: _towerPouchTint(ref, pouch),
            tier: pouch.tier,
            halo: false,
            name: plate ? towerPouchLabel(ref, pouch) : null,
            emblem: _towerPouchEmblem(pouch),
          ),
        ),
      );
}

/// The pouches of a table, side by side; a tap on one opens it. On Full the
/// pouch tapped opens (it grows and fades into the cards that follow) while
/// the others fade; the floor has already moved on to the cards, which fade in
/// under it (v2.10.120, TowerStepSwitcher).
class TowerPouchStep extends ConsumerStatefulWidget {
  const TowerPouchStep(
      {super.key,
      required this.pouches,
      required this.onOpen,
      this.professionId = '',
      this.preferredStat = ''});

  final List<TowerPouch> pouches;
  final void Function(int index) onOpen;

  /// The hero's calling and its damage stat: a clan's stat card never gives
  /// a cleric, a mage or a ranger their own ([towerStatCardGives]), so the
  /// hint names only the stats it can give.
  final String professionId;
  final String preferredStat;

  @override
  ConsumerState<TowerPouchStep> createState() => _TowerPouchStepState();
}

class _TowerPouchStepState extends ConsumerState<TowerPouchStep>
    with SingleTickerProviderStateMixin {
  int _taken = -1;
  late final AnimationController _exit =
      AnimationController(vsync: this, duration: TowerMotion.open);

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  void _open(int index) {
    if (TowerMotion.read(context, ref).full) {
      _taken = index;
      _exit.forward();
    }
    widget.onOpen(index);
  }

  String _hint(WidgetRef ref, TowerPouch p) {
    if (p.kind != TowerPouchKind.clan) {
      return tr(ref, 'tower_pouch_${p.id}_hint');
    }
    final stats = [
      for (final s in p.spec?.stats ?? const <String>[])
        if (towerStatCardGives(widget.professionId, widget.preferredStat, s))
          tr(ref, abilityAbbrevKey(s)),
    ];
    final standing = towerStandingLabel(ref, p.standing);
    return stats.isEmpty ? standing : '$standing\n${stats.join(' · ')}';
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appLanguageProvider);
    final pouches = widget.pouches;
    return LayoutBuilder(builder: (context, box) {
      const gap = 8.0;
      final n = pouches.length.clamp(1, 3);
      final width = ((box.maxWidth - gap * (n - 1)) / n).clamp(60.0, 124.0);
      // The three hints read at one size: the smallest any of them needs.
      final hintStyle =
          Theme.of(context).textTheme.bodySmall ?? const TextStyle();
      final hintScale = [
        for (final p in pouches)
          FitWordsText.bestScale(context, _hint(ref, p), hintStyle, width, 4,
              align: TextAlign.center),
      ].fold<double>(1, math.min);
      Widget pouch(int i) => GestureDetector(
            key: Key('tower_pouch_$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _open(i),
            child: SizedBox(
              width: width,
              child: Column(children: [
                TowerPouchBack(pouch: pouches[i], width: width),
                const SizedBox(height: 6),
                FitWordsText(_hint(ref, pouches[i]),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    scale: hintScale,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
          );
      return AnimatedBuilder(
        animation: _exit,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_exit.value);
          final cards = Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < pouches.length; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                if (_taken < 0)
                  pouch(i)
                else if (i == _taken)
                  // The pouch opens: larger, then into its cards.
                  Transform.scale(
                    scale: 1 + 0.4 * t,
                    child: Opacity(
                        opacity: (1 - ((t - 0.4) / 0.6)).clamp(0.0, 1.0),
                        child: pouch(i)),
                  )
                else
                  Opacity(
                      opacity: (1 - t * 1.6).clamp(0.0, 1.0), child: pouch(i)),
              ],
            ],
          );
          // The halos of the cream backs (the rarity) under the whole row, so
          // no card's smoke falls on its neighbour.
          return ValueListenableBuilder<TowerBackLook>(
            valueListenable: towerBackLook,
            builder: (context, look, _) => look == TowerBackLook.diamonds
                ? cards
                : Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < pouches.length; i++) ...[
                            if (i > 0) const SizedBox(width: gap),
                            SizedBox(
                              width: width,
                              height: width *
                                  towerPouchBackHeight /
                                  towerStyledCardWidth,
                              child: TowerHalo(
                                  index: towerBackHaloOf(pouches[i].tier),
                                  radius: 10,
                                  child: const SizedBox.expand()),
                            ),
                          ],
                        ],
                      ),
                    ),
                    cards,
                  ]),
          );
        },
      );
    });
  }
}
