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
import 'tower_no_ink.dart';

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
    // A short phone (640 px tall): the banner at about 60% and tighter gaps, so
    // the title, the die box and both answers show without a scroll (#1725).
    final compact = MediaQuery.sizeOf(context).height < 720;
    return Stack(
      key: Key('tower_oath_moment_$id'),
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colour.withValues(alpha: 0.55),
                  inkBlack.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 16),
          // The two answers stay under the text and always in reach; the banner
          // and the words above them scroll when the phone is short (a 640 px
          // phone cut "Not now" off, #1725). On a tall phone the page is as it was.
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (n) => _watch(n.metrics),
                        child: NotificationListener<ScrollMetricsNotification>(
                          onNotification: (n) => _watch(n.metrics),
                          child: LayoutBuilder(
                            builder: (context, room) => SingleChildScrollView(
                              key: const Key('tower_oath_scroll'),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: room.maxHeight,
                                ),
                                child: Column(
                                  children: [
                                    // The bookmarks hang over the top right: the banner starts below them.
                                    SizedBox(height: compact ? 44 : 56),
                                    if (banner != null)
                                      SizedBox(
                                        width: compact ? 67 : 112,
                                        height: compact ? 134 : 224,
                                        child: FittedBox(
                                          fit: BoxFit.fill,
                                          child: PixelBanner(
                                            id: banner,
                                            scale: 1,
                                          ),
                                        ),
                                      ),
                                    SizedBox(height: compact ? 4 : 10),
                                    Text(
                                      tr(
                                        ref,
                                        'tower_oath_ask',
                                      ).replaceAll('{clan}', clanFull),
                                      key: Key('tower_oath_title_$id'),
                                      textAlign: TextAlign.center,
                                      style: inkDisplay(
                                        compact ? 22 : 26,
                                        inkPaper,
                                      ),
                                    ),
                                    if (motto.isNotEmpty)
                                      Text(
                                        motto,
                                        key: Key('tower_oath_motto_$id'),
                                        textAlign: TextAlign.center,
                                        style: inkProse(
                                          14,
                                          inkGold,
                                          height: 1.25,
                                        ).copyWith(fontStyle: FontStyle.italic),
                                      ),
                                    SizedBox(height: compact ? 4 : 8),
                                    Text(
                                      tr(ref, 'tower_oath_line_$id'),
                                      textAlign: TextAlign.center,
                                      style: inkProse(
                                        13,
                                        inkPaper,
                                        height: 1.25,
                                      ),
                                    ),
                                    SizedBox(height: compact ? 8 : 14),
                                    Row(
                                      children: [
                                        if (dieId != null)
                                          Expanded(
                                            child: _Box(
                                              child: Row(
                                                children: [
                                                  DieTile(
                                                    dieId: dieId,
                                                    faces: faces,
                                                    size: 44,
                                                    cutPaper: true,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          tr(
                                                            ref,
                                                            'tower_oath_their_die',
                                                          ),
                                                          style: inkProse(
                                                            10,
                                                            inkGrey,
                                                            height: 1.25,
                                                          ),
                                                        ),
                                                        FitWordsText(
                                                          towerDieName(
                                                            ref,
                                                            dieId,
                                                          ),
                                                          maxLines: 3,
                                                          minScale: 0.6,
                                                          style: inkDisplay(
                                                            14,
                                                            inkPaper,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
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
                                                  tr(
                                                    ref,
                                                    'tower_oath_standing',
                                                  ),
                                                  style: inkProse(
                                                    10,
                                                    inkGrey,
                                                    height: 1.25,
                                                  ),
                                                ),
                                                Text(
                                                  '$now/$step',
                                                  style: inkDisplay(
                                                    14,
                                                    inkPaper,
                                                  ),
                                                ),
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
                                                        margin: const EdgeInsets
                                                            .only(
                                                          right: 4,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: s < now
                                                              ? inkPaper
                                                              : Colors
                                                                  .transparent,
                                                          border: Border.all(
                                                            color: s < now
                                                                ? inkPaper
                                                                : inkGrey,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            2,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    // A caster's die with no Mana face says so, under
                                    // the two boxes (#1861).
                                    if (dieId != null)
                                      if (towerNoInkLine(
                                        ref,
                                        widget.run,
                                        widget.data,
                                        dieId,
                                      )
                                          case final noInk?)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: TowerNoInkChip(
                                            noInk,
                                            key: const Key('tower_oath_no_ink'),
                                          ),
                                        ),
                                  ],
                                ),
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
                      height: 28,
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
                  ],
                ),
              ),
              FilledButton(
                key: Key('tower_oath_swear_$id'),
                style: FilledButton.styleFrom(
                  backgroundColor: inkRed,
                  foregroundColor: inkPaper,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _swear(i),
                child: Text(tr(ref, 'tower_swear')),
              ),
              TextButton(
                key: const Key('tower_oath_not_now'),
                onPressed: _notNow,
                child: Text(
                  tr(ref, 'tower_not_now'),
                  style: inkProse(
                    14,
                    inkGold,
                    height: 1.25,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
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
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      );
}
