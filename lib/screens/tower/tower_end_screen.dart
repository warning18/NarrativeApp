// The end of a run of the Tower (v1.847, the-tower-designs.md screen 6):
// where it ended, the marks it earned and the total, and the way on (the
// marks, another climb, the menu).
import 'descent_words.dart';
import '../../widgets/fit_title.dart';
import '../../widgets/tower_lights.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/tower/descent_map.dart' show descentDepths;
import '../../data/tower/tower_mastery.dart';
import '../../data/tower/tower_clan_rank.dart';
import '../../data/tower/tower_calling_name.dart';
import '../../gamedata/db_schema.dart' show professionsSchema;
import '../../providers/game_db_providers.dart' show localizedDbProvider;
import '../../widgets/ink_button.dart' show InkButton;
import 'tower_clan_rank_view.dart' show towerClanRankName, towerClanTitle;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import 'tower_backdrop.dart';
import 'tower_end_style.dart';
import 'tower_end_tally.dart';
import 'tower_heat_view.dart';
import 'tower_look.dart';
import 'tower_coin_view.dart' show TowerMarksIcon;
import 'tower_floor_screen.dart';
import 'tower_providers.dart';
import 'tower_recap_view.dart';
import 'tower_marks_shop.dart' show towerMarksCounts;
import 'tower_marks_screen.dart';
import 'tower_marks_text.dart';
import 'tower_clan_rank_view.dart' show TowerClanEndCard;
import 'tower_mastery_view.dart';
import 'tower_start_screen.dart';
import 'tower_close_line.dart';
import 'ink/ink_snowfall.dart' show SnowFlakesLayer;
import 'ink/ink_weather.dart'
    show InkSeasonBehind, SnowFlakesHandOff, inkSnowFieldOf;
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot;

/// The end of a run, in the Tower's night theme (its body below).
class TowerEndScreen extends StatelessWidget {
  const TowerEndScreen({
    super.key,
    required this.run,
    required this.progress,
    this.fightLeft = false,
    this.oldRules = false,
    this.heatBefore = -1,
    this.firstWinBonus = 0,
  });

  /// The first-win bonus this run banked (firstWinBonusOf, before end()).
  final int firstWinBonus;

  /// The record's highest Heat won before this run (a level opens when the
  /// run won above it).
  final int heatBefore;

  /// The run that ended (dead, won or left).
  final TowerRun run;

  /// The Tower's record with this run's marks banked.
  final TowerProgress progress;

  /// The run was lost by leaving its fight (the app closed mid-fight,
  /// TowerRun.fightBegun): a line says so.
  final bool fightLeft;

  /// The run was begun under the Tower's first rules and closed as it
  /// loaded (towerRetireOldRules): a line says so.
  final bool oldRules;

  @override
  Widget build(BuildContext context) => TowerNight(
        floor: run.floor,
        child: _TowerEndBody(
          run: run,
          progress: progress,
          fightLeft: fightLeft,
          oldRules: oldRules,
          heatBefore: heatBefore,
          firstWinBonus: firstWinBonus,
        ),
      );
}

class _TowerEndBody extends ConsumerWidget {
  const _TowerEndBody({
    required this.run,
    required this.progress,
    this.fightLeft = false,
    this.oldRules = false,
    this.heatBefore = -1,
    this.firstWinBonus = 0,
  });

  final int heatBefore;
  final int firstWinBonus;

  final TowerRun run;
  final TowerProgress progress;
  final bool fightLeft;
  final bool oldRules;

  /// A new climb with the hero and the Heat that just ended, started at once
  /// (a new descent after a descent).
  Future<void> _climbSame(BuildContext context, WidgetRef ref) async {
    final data = await ref.read(towerDataProvider.future);
    // A second tap while the first climb is begun: the first one opens.
    if (ref.read(towerProvider.notifier).starting) return;
    await ref.read(towerProvider.notifier).start(
          data: data,
          raceId: run.raceId,
          professionId: run.professionId,
          heat: run.heat,
          // After a Green Descent, a new descent (#1759).
          descent: run.isDescent,
        );
    if (!context.mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const TowerFloorScreen()),
    );
  }

  /// The recap's hint in the reader's language: nothing while Narrative's
  /// line for it is not in the strings (tr then answers the key itself).
  String _recapHint(WidgetRef ref) {
    final id = progress.recapHintOf(run);
    final text = tr(ref, towerKeyFor(id, descent: run.isDescent));
    return text == id ? '' : text;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final won = run.status == TowerStatus.won;
    final line = switch (run.status) {
      TowerStatus.won => tr(
          ref,
          towerKeyFor('tower_victory', descent: run.isDescent),
        ),
      TowerStatus.dead => tr(
          ref,
          towerKeyFor('tower_death', descent: run.isDescent),
        ),
      _ => tr(ref, towerKeyFor('tower_left', descent: run.isDescent)),
    }
        .replaceAll('{n}', '${run.floorReached}');

    final paper = towerEndText(context);
    // What can move the player: said outside the folded details only when it
    // happens (a mastery rank gained, a Heat opened, a clan rank reached).
    final news = <Widget>[];
    Widget sign(String text, Key key) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Flexible(
                child: Container(
                  key: key,
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
                  decoration: BoxDecoration(
                    color: inkGold,
                    border: Border.all(color: inkBlack, width: 2),
                  ),
                  child: Text(
                    text,
                    style: paper.titleSmall?.copyWith(
                      color: inkBlack,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    if (run.professionId.isNotEmpty) {
      final earned = towerMasteryPointsOf(run);
      final after = progress.masteryOf(run.professionId);
      final before = (after - earned).clamp(0, after);
      final rank = towerMasteryRankOf(after);
      if (rank > towerMasteryRankOf(before)) {
        final name = towerCallingNameIn(
          ref.watch(localizedDbProvider(professionsSchema)).value ?? const {},
          run.professionId,
        );
        news.add(
          sign(
            '${tr(ref, 'tower_mastery_tab').replaceAll('{calling}', name)} · '
            '${tr(ref, 'tower_mastery_seal').replaceAll('{n}', '$rank')}',
            const Key('tower_end_news_rank'),
          ),
        );
      }
    }
    if (run.clanRank) {
      for (final e in towerFavourOf(run).entries) {
        final now = progress.favour[e.key] ?? e.value;
        final r = towerClanRankOf(now);
        if (r > towerClanRankOf((now - e.value).clamp(0, now))) {
          news.add(
            sign(
              tr(ref, 'tower_clan_rank_line')
                  .replaceAll('{clan}', towerClanTitle(ref, e.key))
                  .replaceAll('{rank}', towerClanRankName(ref, r)),
              Key('tower_end_news_clan_${e.key}'),
            ),
          );
        }
      }
    }
    final heatNew = won && !run.isDescent && run.heat > heatBefore;
    // What the Marks can buy now (the number lights only when it is above 0):
    // the Marks screen's own count.
    final counts = towerMarksCounts(progress);
    final buyable = counts.unlocks + counts.perks + counts.looks;

    Widget wide(double w, Widget b) => SizedBox(width: w, child: b);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: FitTitle(
          tr(ref, run.isDescent ? 'descent_title' : 'tower_name'),
        ),
        actions: const [FeedbackSlot()],
      ),
      // The snow falls behind the band, the cards and the buttons: the
      // scope's overlay hands its flakes to this page (SnowFlakesHandOff).
      body: SnowFlakesHandOff(
        child: TowerBackdrop(
          floor: run.floorReached,
          asset: run.status == TowerStatus.abandoned
              ? null
              : towerEndPlate(won: won),
          child: Stack(
            children: [
              // The tower behind the page (the user's decision of 26
              // December 2026): the best climb's embers, the floor of the
              // fall in red, held in the gap above the buttons; the whole
              // front lit for a win.
              if (run.status != TowerStatus.abandoned)
                Positioned.fill(
                  child: TowerLights(
                    descent: run.isDescent,
                    won: won ? run.floorReached : run.floorsCleared,
                    best: math.max(
                      run.floorReached,
                      run.isDescent ? progress.bestDepth : progress.bestFloor,
                    ),
                    fell: won ? null : run.floorReached,
                    focus: won ? null : run.floorReached,
                    focusAt: 0.71,
                    topClear: 100,
                    veil: 0.58,
                    label: tr(
                      ref,
                      towerKeyFor('tower_best', descent: run.isDescent),
                    ).replaceAll(
                      '{n}',
                      '${math.max(run.floorReached, run.isDescent ? progress.bestDepth : progress.bestFloor)}',
                    ),
                  ),
                ),
              if (inkSnowFieldOf(context) case final snow?)
                Positioned.fill(child: SnowFlakesLayer(field: snow)),
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      // Flakes fall behind the band, the cards and the buttons.
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            InkSeasonBehind(
                              minWidth: 0,
                              child: TowerEndBand(
                                title: run.isDescent
                                    ? tr(ref, 'descent_depth_short')
                                        .replaceAll(
                                          '{n}',
                                          '${run.floorReached}',
                                        )
                                        .replaceAll('{max}', '$descentDepths')
                                    : tr(ref, 'tower_floor_of').replaceAll(
                                        '{n}',
                                        '${run.floorReached}',
                                      ),
                                titleKey: const Key('tower_end_floor'),
                                line: line,
                                lineKey: const Key('tower_end_line'),
                                colors: towerEndBandColors(
                                  won: won,
                                  left: run.status == TowerStatus.abandoned,
                                ),
                                extra: oldRules
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Text(
                                          tr(ref, 'tower_old_climb_ended'),
                                          key: const Key('tower_end_old_rules'),
                                          style: paper.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      )
                                    : fightLeft
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Text(
                                              tr(
                                                ref,
                                                towerResumeFightOn
                                                    ? towerKeyFor(
                                                        'tower_fight_closed_third',
                                                        descent: run.isDescent,
                                                      )
                                                    : 'tower_fight_left',
                                              ),
                                              key: const Key(
                                                'tower_end_fight_left',
                                              ),
                                              style: paper.bodyLarge?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          )
                                        : switch (towerCloseLine(ref, run)) {
                                            final close? => Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 4,
                                                ),
                                                child: Text(
                                                  close,
                                                  key: const Key(
                                                      'tower_end_close'),
                                                  style:
                                                      paper.bodyLarge?.copyWith(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              ),
                                            null => null,
                                          },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (run.status == TowerStatus.dead &&
                                      run.killer != null) ...[
                                    InkSeasonBehind(
                                      minWidth: 0,
                                      child: TowerRecapPanel(
                                        compact: true,
                                        descent: run.isDescent,
                                        killer: run.killer!,
                                        hint: _recapHint(ref),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  InkSeasonBehind(
                                    minWidth: 0,
                                    child: TowerEndSlab(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            color: inkRedDeep,
                                            padding: const EdgeInsets.fromLTRB(
                                              8,
                                              3,
                                              8,
                                              3,
                                            ),
                                            child: Text(
                                              towerEarnedText(ref, run.marks),
                                              key: const Key(
                                                'tower_end_earned',
                                              ),
                                              style: paper.titleMedium
                                                  ?.copyWith(color: inkPaper),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          // The total after the gain, one line.
                                          Row(
                                            children: [
                                              const TowerMarksIcon(),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  '${towerMarksCountText(ref, progress.marks)} · '
                                                  '${tr(ref, towerKeyFor('tower_best', descent: run.isDescent)).replaceAll('{n}', '${run.isDescent ? progress.bestDepth : progress.bestFloor}')}',
                                                  key: const Key(
                                                    'tower_end_bank',
                                                  ),
                                                  style: paper.bodySmall,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (heatNew)
                                            TowerHeatEndLines(
                                              heat: run.heat,
                                              won: won,
                                              openedNew: true,
                                            ),
                                          ...news,
                                          Theme(
                                            data: Theme.of(context).copyWith(
                                              dividerColor: Colors.transparent,
                                            ),
                                            child: ExpansionTile(
                                              key: const Key(
                                                'tower_end_details',
                                              ),
                                              tilePadding: EdgeInsets.zero,
                                              childrenPadding: EdgeInsets.zero,
                                              iconColor: inkPaper,
                                              collapsedIconColor: inkPaper,
                                              title: Text(
                                                tr(ref, 'tower_end_details'),
                                                style: paper.bodySmall,
                                              ),
                                              children: [
                                                if (run.status ==
                                                        TowerStatus.dead &&
                                                    run.killer != null) ...[
                                                  TowerRecapDetails(
                                                    descent: run.isDescent,
                                                    killer: run.killer!,
                                                    hint: _recapHint(ref),
                                                  ),
                                                  const SizedBox(height: 8),
                                                ],
                                                if (!heatNew)
                                                  TowerHeatEndLines(
                                                    heat: run.heat,
                                                    won: won,
                                                    openedNew: false,
                                                  ),
                                                const SizedBox(height: 8),
                                                TowerEndTally(
                                                  run: run,
                                                  after: progress,
                                                  firstWinBonus: firstWinBonus,
                                                ),
                                                if (run.professionId
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 12),
                                                  TowerMasteryEndCard(
                                                    run: run,
                                                    progress: progress,
                                                  ),
                                                ],
                                                if (run.clanRank) ...[
                                                  const SizedBox(height: 12),
                                                  TowerClanEndCard(
                                                    run: run,
                                                    progress: progress,
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // The way on, pinned: one width each, the snow behind them.
                    // No lit window behind the buttons or the gold line: from
                    // the first button down the tower goes to near black (it
                    // fades in over the block's first rows).
                    DecoratedBox(
                      key: const Key('tower_end_foot_shade'),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.08],
                          colors: [
                            inkDeep.withValues(alpha: 0),
                            inkDeep.withValues(alpha: towerEndFootShade),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final full = c.maxWidth;
                            final half = (full - 10) / 2;
                            return InkSeasonBehind(
                              minWidth: 0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: InkButton(
                                      buttonKey: const Key(
                                        'tower_end_again_same',
                                      ),
                                      primary: true,
                                      height: 46,
                                      minWidth: full,
                                      label: tr(
                                        ref,
                                        run.isDescent
                                            ? 'descent_again_same'
                                            : 'tower_climb_same',
                                      ),
                                      onPressed: () => _climbSame(context, ref),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      wide(
                                        half,
                                        InkButton(
                                          buttonKey: const Key(
                                            'tower_end_again',
                                          ),
                                          height: 46,
                                          minWidth: half,
                                          label: tr(
                                            ref,
                                            towerKeyFor(
                                              'tower_climb_again',
                                              descent: run.isDescent,
                                            ),
                                          ),
                                          onPressed: () => Navigator.of(context)
                                              .pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const TowerStartScreen(),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      wide(
                                        half,
                                        Stack(
                                          alignment: Alignment.centerRight,
                                          children: [
                                            InkButton(
                                              buttonKey: const Key(
                                                'tower_end_marks',
                                              ),
                                              height: 46,
                                              minWidth: half,
                                              label: tr(
                                                ref,
                                                'tower_marks_button',
                                              ),
                                              onPressed: () =>
                                                  Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const TowerMarksScreen(),
                                                ),
                                              ),
                                            ),
                                            // Lit only when something can be bought.
                                            if (buyable > 0)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 12,
                                                ),
                                                child: IgnorePointer(
                                                  child: Text(
                                                    '$buyable',
                                                    key: const Key(
                                                      'tower_end_marks_lit',
                                                    ),
                                                    style: paper.titleMedium
                                                        ?.copyWith(
                                                      color: inkGold,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    key: const Key('tower_end_back'),
                                    onPressed: () => Navigator.of(context)
                                        .popUntil((r) => r.isFirst),
                                    child: Text(tr(ref, 'tower_back')),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How dark the page's foot lies over the tower, under the way on.
const double towerEndFootShade = 0.94;
