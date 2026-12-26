// The end of a run of the Tower (v1.847, the-tower-designs.md screen 6):
// where it ended, the marks it earned and the total, and the way on (the
// marks, another climb, the menu).
import 'descent_words.dart';
import '../../widgets/fit_title.dart';
import 'package:flutter/material.dart';

import '../../data/tower/descent_map.dart' show descentDepths;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_recap.dart';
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
import 'tower_marks_screen.dart';
import 'tower_marks_text.dart';
import 'tower_clan_rank_view.dart' show TowerClanEndCard;
import 'tower_mastery_view.dart';
import 'tower_start_screen.dart';
import 'tower_close_line.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot;

/// The end of a run, in the Tower's night theme (its body below).
class TowerEndScreen extends StatelessWidget {
  const TowerEndScreen(
      {super.key,
      required this.run,
      required this.progress,
      this.fightLeft = false,
      this.oldRules = false,
      this.heatBefore = -1,
      this.firstWinBonus = 0});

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
          firstWinBonus: firstWinBonus));
}

class _TowerEndBody extends ConsumerWidget {
  const _TowerEndBody(
      {required this.run,
      required this.progress,
      this.fightLeft = false,
      this.oldRules = false,
      this.heatBefore = -1,
      this.firstWinBonus = 0});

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
        descent: run.isDescent);
    if (!context.mounted) return;
    await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TowerFloorScreen()));
  }

  /// The recap's hint in the reader's language: nothing while Narrative's
  /// line for it is not in the strings (tr then answers the key itself).
  String _recapHint(WidgetRef ref) {
    final id = towerRecapHintOf(run.killer!, run);
    final text = tr(ref, towerKeyFor(id, descent: run.isDescent));
    return text == id ? '' : text;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final won = run.status == TowerStatus.won;
    final line = switch (run.status) {
      TowerStatus.won =>
        tr(ref, towerKeyFor('tower_victory', descent: run.isDescent)),
      TowerStatus.dead =>
        tr(ref, towerKeyFor('tower_death', descent: run.isDescent)),
      _ => tr(ref, towerKeyFor('tower_left', descent: run.isDescent)),
    }
        .replaceAll('{n}', '${run.floorReached}');

    final paper = towerEndText(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title:
            FitTitle(tr(ref, run.isDescent ? 'descent_title' : 'tower_name')),
        actions: const [FeedbackSlot()],
      ),
      body: TowerBackdrop(
        floor: run.floorReached,
        asset: run.status == TowerStatus.abandoned
            ? null
            : towerEndPlate(won: won),
        child: SafeArea(
          // The way on (the buttons) is always built below the cards.
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Where it ended: a band across the top (the user's pick, V2:
                // blood for a death), then the cards as dark slabs.
                TowerEndBand(
                  title: run.isDescent
                      ? tr(ref, 'descent_depth_short')
                          .replaceAll('{n}', '${run.floorReached}')
                          .replaceAll('{max}', '$descentDepths')
                      : tr(ref, 'tower_floor_of')
                          .replaceAll('{n}', '${run.floorReached}'),
                  titleKey: const Key('tower_end_floor'),
                  line: line,
                  lineKey: const Key('tower_end_line'),
                  colors: towerEndBandColors(
                      won: won, left: run.status == TowerStatus.abandoned),
                  // A climb begun under the first rules, closed as it loaded
                  // (towerRetireOldRules): why it ended.
                  extra: oldRules
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(tr(ref, 'tower_old_climb_ended'),
                              key: const Key('tower_end_old_rules'),
                              style: paper.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)))
                      : fightLeft
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              // With restarts on, only a third close ends a
                              // fight this way (towerFightRestartsMax).
                              child: Text(
                                  tr(
                                      ref,
                                      towerResumeFightOn
                                          ? towerKeyFor(
                                              'tower_fight_closed_third',
                                              descent: run.isDescent)
                                          : 'tower_fight_left'),
                                  key: const Key('tower_end_fight_left'),
                                  style: paper.bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w700)))
                          // How close the fall was, only when truly close
                          // (2.10.437).
                          : switch (towerCloseLine(ref, run)) {
                              final close? => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(close,
                                      key: const Key('tower_end_close'),
                                      style: paper.bodyLarge?.copyWith(
                                          fontStyle: FontStyle.italic))),
                              null => null,
                            },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (run.status == TowerStatus.dead &&
                            run.killer != null) ...[
                          TowerRecapPanel(
                              descent: run.isDescent,
                              killer: run.killer!,
                              hint: _recapHint(ref)),
                          const SizedBox(height: 14),
                        ],
                        TowerEndSlab(
                          title: tr(ref, 'tower_marks_name'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                color: inkRedDeep,
                                padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                                child: Text(towerEarnedText(ref, run.marks),
                                    key: const Key('tower_end_earned'),
                                    style: paper.titleMedium
                                        ?.copyWith(color: inkPaper)),
                              ),
                              const SizedBox(height: 4),
                              Row(children: [
                                const TowerMarksIcon(),
                                const SizedBox(width: 6),
                                Flexible(
                                    child: Text(
                                        '${towerMarksCountText(ref, progress.marks)} · '
                                        '${tr(ref, towerKeyFor('tower_best', descent: run.isDescent)).replaceAll('{n}', '${run.isDescent ? progress.bestDepth : progress.bestFloor}')}',
                                        style: paper.bodySmall)),
                              ]),
                              const SizedBox(height: 4),
                              TowerHeatEndLines(
                                  heat: run.heat,
                                  won: won,
                                  // A descent's win opens no Tower level
                                  // (#1768): no "is open" line for it.
                                  openedNew: won &&
                                      !run.isDescent &&
                                      run.heat > heatBefore),
                              const SizedBox(height: 8),
                              TowerEndTally(
                                  run: run,
                                  after: progress,
                                  firstWinBonus: firstWinBonus),
                            ],
                          ),
                        ),
                        // The calling's mastery: the points of this climb, its rank.
                        if (run.professionId.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          TowerMasteryEndCard(run: run, progress: progress),
                        ],
                        // Clan rank (a trial): the favour each clan earned.
                        if (run.clanRank) ...[
                          const SizedBox(height: 14),
                          TowerClanEndCard(run: run, progress: progress),
                        ],
                        const SizedBox(height: 16),
                        // One tap: the same hero and the same Heat go up again.
                        InkButton(
                          buttonKey: const Key('tower_end_again_same'),
                          primary: true,
                          height: 46,
                          label: tr(
                              ref,
                              run.isDescent
                                  ? 'descent_again_same'
                                  : 'tower_climb_same'),
                          onPressed: () => _climbSame(context, ref),
                        ),
                        const SizedBox(height: 8),
                        InkButton(
                          buttonKey: const Key('tower_end_again'),
                          label: tr(
                              ref,
                              towerKeyFor('tower_climb_again',
                                  descent: run.isDescent)),
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(MaterialPageRoute(
                                  builder: (_) => const TowerStartScreen())),
                        ),
                        const SizedBox(height: 8),
                        InkButton(
                          buttonKey: const Key('tower_end_marks'),
                          label: tr(ref, 'tower_marks_button'),
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const TowerMarksScreen())),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          key: const Key('tower_end_back'),
                          onPressed: () =>
                              Navigator.of(context).popUntil((r) => r.isFirst),
                          child: Text(tr(ref, 'tower_back')),
                        ),
                      ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
