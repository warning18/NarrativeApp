// The oath as its own Yes/No moment after the loot (the user chose version B
// of docs/ux-shots/round-grill/): the clan's colour washes the floor, its
// banner hangs large, "Swear to the {clan}?", what you gain (its die, the
// standing) and Swear / Not now. Never a card. The floor's rail stays at the
// left, drawn by the floor screen around this view.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rewards.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart';
import '../../l10n/app_strings.dart';
import '../../providers/clans_provider.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/die_tile.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/pixel_banner.dart';
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart' show towerClanFull, towerClanMotto;
import 'tower_offer_view.dart' show towerDieName;
import '../../data/tower/tower_oath_terms.dart'
    show TowerOath, towerOathLevelAt, towerOathOf;
import '../../theme/palette.dart' show Palette;
import 'tower_no_ink.dart';
import 'tower_oath_card.dart';

class TowerOathMoment extends ConsumerStatefulWidget {
  const TowerOathMoment({
    super.key,
    required this.run,
    required this.data,
    required this.onPick,
  });

  final TowerRun run;
  final TowerData data;

  /// The index in [TowerRun.offer] of the oath sworn, or null for Not now
  /// (every oath left is declined: +1 Ash Mark).
  final void Function(int? index) onPick;

  @override
  ConsumerState<TowerOathMoment> createState() => _State();
}

class _State extends ConsumerState<TowerOathMoment> {
  /// Which clan due is on show (more than one: one after the other).
  int _at = 0;
  bool _done = false;

  /// More of the page lies below the scroll's edge (the fade says so).
  final ValueNotifier<bool> _more = ValueNotifier(false);

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  bool _watch(ScrollMetrics m) {
    final more = m.extentAfter > 4;
    if (more != _more.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _more.value = more;
      });
    }
    return false;
  }

  /// The oaths' second version (rules 38, the art review of 30 December
  /// 2026): the banner, the question and the motto, then ONE panel in the
  /// notice's style (the clan's colour glowing through, square corners, a
  /// tinted edge): gain, cost, the steps' track, a line, the clan's die in one
  /// row. The standing is not on this page (it lives elsewhere).
  List<Widget> _v2(
      BuildContext context,
      String id,
      TowerOath oath,
      Color colour,
      String? dieId,
      int faces,
      String clanFull,
      String motto,
      String? banner) {
    // The phone's own bars are not the page's: the room is what they leave.
    final media = MediaQuery.of(context);
    final height = media.size.height - media.padding.vertical;
    final short = height < 700, tall = height >= 800;
    final descent = widget.run.isDescent;
    final edge = Color.lerp(colour, inkPaper, .45)!;
    return [
      SizedBox(height: short ? 8 : 16),
      // The banner takes the height left once the words, the panel and the
      // answers are laid out: 260 at most, 90 at least, so gain and cost show together on a small phone (then the middle
      // scrolls). What is left over sits above it.
      if (banner != null)
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 90, maxHeight: 260),
              child: CustomSingleChildLayout(
                delegate: const _BannerRoom(),
                child: FittedBox(
                    fit: BoxFit.fill,
                    child: SizedBox(
                        width: pixelBannerSize.width,
                        height: pixelBannerSize.height,
                        child: PixelBanner(id: banner, scale: 1))),
              ),
            ),
          ),
        )
      else
        const Spacer(),
      const SizedBox(height: 6),
      Text(tr(ref, 'tower_oath_ask').replaceAll('{clan}', clanFull),
          key: Key('tower_oath_title_$id'),
          textAlign: TextAlign.center,
          style: inkDisplay(short ? 20 : 26, inkPaper)),
      if (motto.isNotEmpty)
        Text(motto,
            key: Key('tower_oath_motto_$id'),
            textAlign: TextAlign.center,
            style: inkProse(16, Palette.pixelCream, height: 1.25)
                .copyWith(fontStyle: FontStyle.italic)),
      const SizedBox(height: 6),
      Container(
        key: const Key('tower_oath_panel'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        decoration: BoxDecoration(
          color: Palette.apolloOutline.withValues(alpha: .78),
          border: Border.all(color: edge, width: 2),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TowerOathTermsView(
                  oath: oath,
                  step: towerOathLevelAt(widget.run.floor, descent: descent),
                  descent: descent,
                  dark: true,
                  size: 14,
                  tall: tall,
                  short: short),
              if (dieId != null) ...[
                const SizedBox(height: 8),
                Container(height: 2, color: edge),
                const SizedBox(height: 6),
                // The clan's die in one row: the die, then its words, one
                // line each.
                Row(key: const Key('tower_oath_die_row'), children: [
                  DieTile(
                      dieId: dieId,
                      faces: faces,
                      size: tall ? 56 : 44,
                      cutPaper: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FitWordsText(towerOathDieLabel(ref, descent: descent),
                              intrinsicSafe: true,
                              maxLines: 1,
                              minScale: 0.7,
                              style: inkProse(13, Palette.seamLight,
                                  height: 1.25)),
                          FitWordsText(towerDieName(ref, dieId),
                              intrinsicSafe: true,
                              maxLines: 1,
                              minScale: 0.7,
                              style: inkDisplay(16, inkPaper)),
                        ]),
                  ),
                ]),
              ],
            ]),
      ),
      if (dieId != null)
        if (towerNoInkLine(ref, widget.run, widget.data, dieId)
            case final noInk?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: TowerNoInkChip(noInk, key: const Key('tower_oath_no_ink')),
          ),
      // A little room above the answers.
      const SizedBox(height: 16),
    ];
  }

  /// The second version's column sizes its banner from the room left (its
  /// Expanded needs the height the scroll gives it, at least the screen's).
  Widget _fitted(bool v2, {required List<Widget> children}) => v2
      ? IntrinsicHeight(child: Column(children: children))
      : Column(children: children);

  List<int> get _oaths => [
        for (var i = 0; i < widget.run.offer.length; i++)
          if (widget.run.offer[i].kind == TowerRewardKind.clanOath) i,
      ];

  void _swear(int i) {
    if (_done) return;
    setState(() => _done = true);
    widget.onPick(i);
  }

  void _notNow() {
    if (_done) return;
    if (_at + 1 < _oaths.length) {
      setState(() => _at++);
      return;
    }
    setState(() => _done = true);
    widget.onPick(null);
  }

  @override
  Widget build(BuildContext context) {
    final oaths = _oaths;
    if (oaths.isEmpty) return const SizedBox.shrink();
    final i = oaths[_at.clamp(0, oaths.length - 1)];
    final id = widget.run.offer[i].id;
    final f = ref.watch(factionsProvider)[id];
    final clanFull = towerClanFull(ref, id);
    final motto = towerClanMotto(ref, id);
    final colour = f == null ? inkRed : Color(f.color | 0xFF000000);
    final dieId = towerClanDieOf(id, widget.data.dice);
    final faces = dieId == null
        ? 0
        : ((widget.data.dice[dieId] as Map)['numberOfFaces'] as int? ?? 0);
    final now = towerOathStandingOf(widget.run, widget.data)[id] ?? 0;
    final step = towerOathStepOf(widget.run);
    final banner = clanBannerId(id);
    final oath = widget.run.oathTerms ? towerOathOf(id) : null;
    // A short phone (640 px tall): the banner at about 60% and tighter gaps, so
    // the title, the die box and both answers show without a scroll (#1725).
    final compact = MediaQuery.sizeOf(context).height < 720;
    return Stack(key: Key('tower_oath_moment_$id'), children: [
      Positioned.fill(
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
            colour.withValues(alpha: 0.55),
            inkBlack.withValues(alpha: 0.88)
          ])))),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 16, 16),
        // The two answers stay under the text and always in reach; the banner
        // and the words above them scroll when the phone is short (a 640 px
        // phone cut "Not now" off, #1725). On a tall phone the page is as it was.
        child: Column(children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) => _watch(n.metrics),
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (n) => _watch(n.metrics),
                    child: LayoutBuilder(
                      builder: (context, room) => SingleChildScrollView(
                        key: const Key('tower_oath_scroll'),
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: room.maxHeight),
                          child: _fitted(oath != null,
                              children: oath != null
                                  ? _v2(context, id, oath, colour, dieId, faces,
                                      clanFull, motto, banner)
                                  : [
                                      // The bookmarks hang over the top right: the banner starts below them.
                                      SizedBox(height: compact ? 44 : 56),
                                      if (banner != null)
                                        SizedBox(
                                            width: compact ? 67 : 112,
                                            height: compact ? 134 : 224,
                                            child: FittedBox(
                                                fit: BoxFit.fill,
                                                child: PixelBanner(
                                                    id: banner, scale: 1))),
                                      SizedBox(height: compact ? 4 : 10),
                                      Text(
                                          tr(ref, 'tower_oath_ask')
                                              .replaceAll('{clan}', clanFull),
                                          key: Key('tower_oath_title_$id'),
                                          textAlign: TextAlign.center,
                                          style: inkDisplay(
                                              compact ? 22 : 26, inkPaper)),
                                      if (motto.isNotEmpty)
                                        Text(motto,
                                            key: Key('tower_oath_motto_$id'),
                                            textAlign: TextAlign.center,
                                            style: inkProse(14, inkGold,
                                                    height: 1.25)
                                                .copyWith(
                                                    fontStyle:
                                                        FontStyle.italic)),
                                      SizedBox(height: compact ? 4 : 8),
                                      // Oaths v2 (the user's yes of 29 December): what
                                      // the oath gives is its gain, its cost and its
                                      // three steps, as on the approved card.
                                      if (oath != null)
                                        _Box(
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: TowerOathTermsView(
                                                oath: oath,
                                                step: towerOathLevelAt(
                                                    widget.run.floor,
                                                    descent:
                                                        widget.run.isDescent),
                                                descent: widget.run.isDescent,
                                                dark: true,
                                                size: 14),
                                          ),
                                        )
                                      else
                                        Text(tr(ref, 'tower_oath_line_$id'),
                                            textAlign: TextAlign.center,
                                            style: inkProse(13, inkPaper,
                                                height: 1.25)),
                                      SizedBox(height: compact ? 8 : 14),
                                      Row(children: [
                                        if (dieId != null)
                                          Expanded(
                                            child: _Box(
                                              child: Row(children: [
                                                DieTile(
                                                    dieId: dieId,
                                                    faces: faces,
                                                    size: 44,
                                                    cutPaper: true),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                            (oath != null
                                                                ? towerOathDieLabel(
                                                                    ref,
                                                                    descent: widget
                                                                        .run
                                                                        .isDescent)
                                                                : tr(ref,
                                                                    'tower_oath_their_die')),
                                                            style: inkProse(
                                                                10, inkGrey,
                                                                height: 1.25)),
                                                        FitWordsText(
                                                            towerDieName(
                                                                ref, dieId),
                                                            maxLines: 3,
                                                            minScale: 0.6,
                                                            style: inkDisplay(
                                                                14, inkPaper)),
                                                      ]),
                                                ),
                                              ]),
                                            ),
                                          ),
                                        if (dieId != null)
                                          const SizedBox(width: 8),
                                        Expanded(
                                          child: _Box(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                      tr(ref,
                                                          'tower_oath_standing'),
                                                      style: inkProse(
                                                          10, inkGrey,
                                                          height: 1.25)),
                                                  Text('$now/$step',
                                                      style: inkDisplay(
                                                          14, inkPaper)),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        for (var s = 0;
                                                            s < step;
                                                            s++)
                                                          Container(
                                                            width: 12,
                                                            height: 12,
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right: 4),
                                                            decoration: BoxDecoration(
                                                                color: s < now
                                                                    ? inkPaper
                                                                    : Colors
                                                                        .transparent,
                                                                border: Border.all(
                                                                    color: s <
                                                                            now
                                                                        ? inkPaper
                                                                        : inkGrey),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            2)),
                                                          ),
                                                      ]),
                                                ]),
                                          ),
                                        ),
                                      ]),
                                      // A caster's die with no Mana face says so, under
                                      // the two boxes (#1861).
                                      if (dieId != null)
                                        if (towerNoInkLine(ref, widget.run,
                                                widget.data, dieId)
                                            case final noInk?)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: TowerNoInkChip(noInk,
                                                key: const Key(
                                                    'tower_oath_no_ink')),
                                          ),
                                    ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 16,
                child: IgnorePointer(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _more,
                    builder: (context, more, _) => AnimatedOpacity(
                      duration: Motion.fast,
                      opacity: more ? 1 : 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              inkBlack.withValues(alpha: 0),
                              inkBlack.withValues(alpha: 0.88),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          FilledButton(
              key: Key('tower_oath_swear_$id'),
              style: FilledButton.styleFrom(
                  backgroundColor: inkRed,
                  foregroundColor: inkPaper,
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () => _swear(i),
              child: Text(tr(ref, 'tower_swear'))),
          TextButton(
              key: const Key('tower_oath_not_now'),
              onPressed: _notNow,
              child: Text(tr(ref, 'tower_not_now'),
                  style: inkProse(14, inkGold,
                      height: 1.25, weight: FontWeight.w700))),
        ]),
      ),
    ]);
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            border: Border.all(color: inkSlate),
            borderRadius: BorderRadius.circular(8)),
        child: child,
      );
}

/// The banner as tall as the room it is given (half as wide), centred. It
/// asks for no height of its own, so an IntrinsicHeight above it counts only
/// its least height (the ConstrainedBox around it).
class _BannerRoom extends SingleChildLayoutDelegate {
  const _BannerRoom();

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final h = constraints.maxHeight;
    return BoxConstraints.tight(Size(h / 2, h));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
      (size.width - childSize.width) / 2, size.height - childSize.height);

  @override
  bool shouldRelayout(_BannerRoom oldDelegate) => false;
}
