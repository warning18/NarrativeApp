// The Tower's door and start screen (v1.847, docs/proposals/
// the-tower-designs.md, direction A): the marks and the best floor, a run
// to continue, and the pick of a people, a calling and a clan for a new
// one (the ones not bought yet lie locked), then Climb.
import '../../data/tower/descent_map.dart' show descentDepths;
import '../../data/tower/tower_clans_open.dart' show towerCallingsOpenOn;
import '../../data/tower/tower_descent.dart' show descentOn;
import '../../providers/combat_settings_provider.dart'
    show towerCallingsOpenProvider;
import '../../widgets/fit_title.dart';
import '../../widgets/ink_confirm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_clan_rank.dart'
    show towerClanRanksFor, towerClanStartOathsOf;
import '../../data/tower/tower_progress.dart';
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart';
import '../race_profession_screen.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_marks_text.dart';
import 'tower_backdrop.dart';
import 'tower_clan_rank_view.dart'
    show showTowerSwornSheet, towerClanRankSwitchOn;
import 'tower_end_screen.dart';
import 'tower_floor_screen.dart';
import 'tower_heat_step.dart';
import 'tower_coin_view.dart' show TowerMarksIcon;
import 'tower_marks_shop.dart' show TowerDoorPerks;
import 'tower_look.dart';
import 'tower_marks_screen.dart';
import 'tower_descent_try.dart';
import 'tower_providers.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot;

/// The Tower's door, in the Tower's night theme (its body below).
class TowerStartScreen extends StatelessWidget {
  const TowerStartScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TowerNight(child: _TowerStartBody());
}

class _TowerStartBody extends ConsumerStatefulWidget {
  const _TowerStartBody();

  @override
  ConsumerState<_TowerStartBody> createState() => _TowerStartScreenState();
}

class _TowerStartScreenState extends ConsumerState<_TowerStartBody> {
  bool _starting = false;

  /// The run to begin is a Green Descent (descent_start), not the climb.
  bool _descent = false;

  /// The Heat chosen on the Heat step (0: the plain climb, or none open).
  int _heat = 0;

  /// The end screen of a run lost by leaving its fight, once pushed.
  bool _fightLeftShown = false;

  String _fill(String text, Map<String, Object> values) {
    var out = text;
    values.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }

  /// The callings not yet bought lie padlocked on the creation screen, with
  /// what they cost.
  Map<String, String> _locks(Set<String> open) => {
        for (final u in towerUnlocks)
          if (u.kind == TowerUnlockKind.profession && !open.contains(u.value))
            u.value: _fill(tr(ref, 'tower_bought_with_marks'), {'n': u.cost}),
      };

  /// The main game's Race & Profession screen picks the hero; the run starts
  /// when it hands the pick back, and takes its place.
  Future<void> _create({bool descent = false}) async {
    _descent = descent;
    // A climb saved: asked first. Yes ends it (towerAbandon), its marks
    // banked, before the new one begins; never overwritten unseen.
    final saved = ref.read(towerProvider).value?.run;
    if (saved != null && !saved.isOver) {
      final yes = await showInkConfirm(
        context,
        title: tr(ref, 'tower_climb_over_title'),
        body: _fill(tr(ref, 'tower_climb_over_confirm'), {'n': saved.floor}),
        cancel: MaterialLocalizations.of(context).cancelButtonLabel,
        confirm: tr(ref, 'tower_climb_over'),
        confirmKey: const Key('tower_climb_over_yes'),
      );
      if (!yes || !mounted) return;
      await ref.read(towerProvider.notifier).end(towerAbandon(saved));
      if (!mounted) return;
    }
    final progress = ref.read(towerProvider).value?.progress;
    // The Heat is asked on a step of its own (one choice a screen), once a
    // level is open.
    _heat = 0;
    if (progress != null && progress.heatOpen > 0) {
      final heat = await Navigator.of(context).push<int>(MaterialPageRoute(
          builder: (_) => TowerHeatStepScreen(progress: progress)));
      if (heat == null || !mounted) return;
      _heat = heat;
    }
    // Every calling open (Core's trial, off): no padlock at all.
    final allCallings = {
      ...towerStartProfessions,
      for (final u in towerUnlocks)
        if (u.kind == TowerUnlockKind.profession) u.value,
    };
    final callingsOpen =
        ref.read(towerCallingsOpenProvider) || towerCallingsOpenOn;
    final locks = _locks(callingsOpen
        ? allCallings
        : (progress?.professions ?? towerStartProfessions));
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TowerNight(
        child: RaceProfessionScreen(
          locks: locks,
          onChosen: _begin,
        ),
      ),
    ));
  }

  Future<void> _begin(String race, String profession) async {
    if (_starting) return;
    // Clan rank (a trial): a clan of rank 4 may take the oath before the
    // climb; a dismissed sheet stays on the hero choice.
    final progress = ref.read(towerProvider).value?.progress;
    var sworn = '';
    if (towerClanRankSwitchOn(ref) && progress != null) {
      final oaths = towerClanStartOathsOf(towerClanRanksFor(progress.favour),
          pool: progress.clans);
      if (oaths.isNotEmpty) {
        final pick = await showTowerSwornSheet(context, oaths);
        if (pick == null || !mounted) return;
        sworn = pick;
      }
    }
    setState(() => _starting = true);
    final data = await ref.read(towerDataProvider.future);
    await ref.read(towerProvider.notifier).start(
        data: data,
        raceId: race,
        professionId: profession,
        heat: _heat,
        sworn: sworn.isEmpty ? null : sworn,
        descent: _descent);
    if (!mounted) return;
    setState(() => _starting = false);
    await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TowerFloorScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = InkColors.of(context);
    final state = ref.watch(towerProvider).value ?? const TowerState();
    final progress = state.progress;
    final run = state.run;
    // A run lost by leaving its fight (the app closed mid-fight): its end.
    if (state.fightLeft case final lost? when !_fightLeftShown) {
      _fightLeftShown = true;
      final midway = state.leftMidway;
      final oldRules = state.oldRules;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(towerProvider.notifier).fightLeftSeen();
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) => TowerEndScreen(
                run: lost,
                progress: progress,
                fightLeft: midway,
                oldRules: oldRules)));
      });
    }
    return Scaffold(
      appBar: AppBar(
          title: FitTitle(tr(ref, 'tower_name')),
          actions: const [FeedbackSlot()]),
      body: TowerBackdrop(
        floor: 1,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // The tagline, and the marks in the corner (a shop of its own,
              // not a second choice on this screen).
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text(tr(ref, 'tower_tagline'),
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(fontStyle: FontStyle.italic)),
                ),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const TowerMarksIcon(),
                    const SizedBox(width: 4),
                    Text(towerMarksCountText(ref, progress.marks),
                        key: const Key('tower_marks_total'),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(color: inkPaper)),
                  ]),
                  const SizedBox(height: 4),
                  InkButton(
                    buttonKey: const Key('tower_marks_button'),
                    label: tr(ref, 'tower_marks_button'),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const TowerMarksScreen())),
                  ),
                ]),
              ]),
              const SizedBox(height: 12),
              // The one decision: the card that goes on (or begins) a climb.
              _climbCard(run, progress, theme),
              // The Green Descent beside the climb (the setting "Try the
              // Green Descent", or once the game opens it).
              if (ref.watch(descentTryProvider) || descentOn) ...[
                const SizedBox(height: 10),
                _descentCard(theme),
              ],
              const SizedBox(height: 6),
              Text(
                  [
                    _fill(tr(ref, 'tower_best'), {'n': progress.bestFloor}),
                    _fill(tr(ref, 'tower_runs_line'),
                        {'r': progress.runs, 'w': progress.wins}),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (run != null && !run.isOver)
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    key: const Key('tower_climb'),
                    onPressed: _starting ? null : _create,
                    child: Text(tr(ref, 'tower_start_new_climb')),
                  ),
                ),
              if (progress.perks.isNotEmpty) ...[
                const SizedBox(height: 14),
                const TowerDoorPerks(),
              ],
              const SizedBox(height: 8),
              Text(tr(ref, 'tower_save_note'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              // The three bands of the tower, top to bottom (v1.900).
              const SizedBox(height: 18),
              for (final band in [3, 2, 1]) _bandPane(band, theme, ink),
            ],
          ),
        ),
      ),
    );
  }

  /// The run to go on with: its band's plate in a slanted panel, the floor it
  /// stands on, and the button that goes on (red).
  Widget _climbCard(TowerRun? run, TowerProgress progress, ThemeData theme) =>
      LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const h = 104.0;
          return InkSlantPanel(
            size: Size(w, h),
            points: [
              const Offset(8, 10),
              Offset(w - 8, 2),
              Offset(w - 8, h - 8),
              const Offset(8, h - 8),
            ],
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(towerBackdropAsset(towerBandOf(run?.floor ?? 1)),
                  fit: BoxFit.cover, filterQuality: FilterQuality.none),
              Positioned(
                left: 20,
                top: 14,
                right: 20,
                bottom: 14,
                child: ColoredBox(
                  color: inkBlack.withValues(alpha: 0.82),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(children: [
                      Expanded(
                        child: Text(
                            run == null || run.isOver
                                ? tr(ref, 'tower_start_new_card')
                                : run.isDescent
                                    ? _fill(tr(ref, 'descent_depth_short'),
                                        {'n': run.floor, 'max': descentDepths})
                                    : _fill(tr(ref, 'tower_floor_of'),
                                        {'n': run.floor}),
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily: InkFonts.display, color: inkPaper)),
                      ),
                      if (run != null && !run.isOver)
                        InkButton(
                          buttonKey: const Key('tower_continue'),
                          primary: true,
                          label: tr(ref, 'tower_continue'),
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const TowerFloorScreen())),
                        )
                      else
                        InkButton(
                          buttonKey: const Key('tower_climb'),
                          primary: true,
                          label: tr(ref, 'tower_climb'),
                          onPressed: _starting ? null : _create,
                        ),
                    ]),
                  ),
                ),
              ),
            ]),
          );
        },
      );

  /// The Green Descent as a second card under the climb's: its name, one line
  /// on what it is, and the button that begins it (tower_descent).
  Widget _descentCard(ThemeData theme) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const h = 108.0;
          return InkSlantPanel(
            key: const Key('tower_descent_card'),
            size: Size(w, h),
            points: [
              const Offset(8, 4),
              Offset(w - 8, 10),
              Offset(w - 8, h - 4),
              const Offset(8, h - 8),
            ],
            child: Stack(fit: StackFit.expand, children: [
              ColoredBox(color: inkBlack.withValues(alpha: 0.9)),
              Positioned(
                left: 20,
                top: 12,
                right: 20,
                bottom: 12,
                child: Row(children: [
                  Expanded(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(tr(ref, 'descent_title'),
                                maxLines: 1,
                                style: theme.textTheme.titleMedium?.copyWith(
                                    fontFamily: InkFonts.display,
                                    color: inkPaper)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                              _fill(tr(ref, 'descent_start_line'),
                                  {'max': descentDepths}),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: inkGrey)),
                        ]),
                  ),
                  const SizedBox(width: 10),
                  InkButton(
                    buttonKey: const Key('tower_descent'),
                    label: tr(ref, 'descent_start'),
                    onPressed: _starting ? null : () => _create(descent: true),
                  ),
                ]),
              ),
            ]),
          );
        },
      );

  /// One band of the tower as a slanted ink panel of its own picture: its name
  /// and floors, as the run to go on is drawn.
  Widget _bandPane(int band, ThemeData theme, InkColors ink) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          const h = 76.0;
          final up = band.isEven;
          return InkSlantPanel(
            size: Size(w, h),
            points: [
              Offset(8, up ? 10 : 4),
              Offset(w - 8, up ? 4 : 10),
              Offset(w - 8, h - 8),
              const Offset(8, h - 6),
            ],
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(towerBackdropAsset(band),
                  fit: BoxFit.cover, filterQuality: FilterQuality.none),
              ColoredBox(color: inkBlack.withValues(alpha: 0.6)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(children: [
                  Expanded(
                    child: Text(tr(ref, 'tower_band_$band'),
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: InkFonts.display, color: inkPaper)),
                  ),
                  Text('${(band - 1) * 10 + 1}\u2013${band * 10}',
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontFamily: InkFonts.display, color: inkPaper)),
                ]),
              ),
            ]),
          );
        }),
      );
}
