// The Tower's door and start screen (v1.847, docs/proposals/
// the-tower-designs.md, direction A): the marks and the best floor, a run
// to continue, and the pick of a people, a calling and a clan for a new
// one (the ones not bought yet lie locked), then Climb.

import 'descent_words.dart';

import '../../tutorial/practice_fight.dart' show offerTowerPractice;
import '../../data/tower/descent_map.dart' show descentDepths;
import '../../data/tower/tower_clans_open.dart'
    show towerCallingsOpenOn, towerStartOathsFor;
import '../../data/tower/tower_descent.dart' show descentOn;
import '../../theme/icon_sizes.dart';
import '../../widgets/fit_title.dart';
import '../../widgets/immersive_notice.dart';
import '../../widgets/ink_confirm.dart';
import '../../widgets/tap_notice.dart' show noticeStay;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_run.dart';
import 'tower_offer_view.dart' show showTowerStandingToast;
import '../../data/tower/tower_tables.dart';
import '../../l10n/app_strings.dart';
import '../../theme/stitched_ink.dart';
import '../race_profession_screen.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_clan_rank_view.dart'
    show showTowerSwornSheet, towerClanRankSwitchOn;
import 'tower_end_screen.dart';
import 'tower_floor_screen.dart';
import 'tower_heat_step.dart';
import 'tower_heat_view.dart' show towerSeamRadius;
import 'tower_coin_view.dart' show TowerMarksIcon;
import 'tower_look.dart';
import '../../data/tower/tower_discovery.dart' show TowerFeature;
import 'tower_discovery.dart';
import 'tower_vica.dart';
import 'tower_entry_door.dart';
import 'tower_door_hero.dart';
import '../../data/tower/tower_last_hero.dart';
import '../../widgets/tower_lights.dart';
import 'tower_marks_screen.dart';
import 'tower_motion.dart';
import 'tower_providers.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot;

/// Character first (2.10.555): a first visit opens the character page
/// before the Tower. Tests that walk the old door turn it off.
bool towerHeroFirstOn = true;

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

class _TowerStartScreenState extends ConsumerState<_TowerStartBody>
    with SingleTickerProviderStateMixin {
  bool _starting = false;

  /// The entry: the door opens, then the camera zooms onto the doorway, then
  /// the screen fades to black (0..1 over both).
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration:
        towerEntryOpening + towerEntryZoom + const Duration(milliseconds: 250),
  );

  /// The hero who climbs next (TowerLastHero): the last one chosen, shown by
  /// the door; null on a first visit, which opens the character page first.
  TowerLastHero? _hero;

  @override
  void initState() {
    super.initState();
    _loadHero();
  }

  Future<void> _loadHero() async {
    final hero = await TowerLastHero.load();
    if (!mounted) return;
    setState(() {
      _hero = hero;
      _heroRead = true;
    });
  }

  /// The saved hero has been read ([_hero] null: none).
  bool _heroRead = false;

  /// The first visit's character page has been weighed (once).
  bool _firstWeighed = false;

  /// Character first (2.10.555): a first visit, no climb saved, opens the
  /// character page before the Tower; its choice comes back to the door.
  /// Weighed once the saved hero and the saved climb are both read (a climb
  /// under way never gets the character page over it).
  void _weighFirstVisit(AsyncValue<TowerState> tower) {
    if (_firstWeighed || !_heroRead || !tower.hasValue) return;
    _firstWeighed = true;
    final run = tower.value?.run;
    if (_hero == null && (run == null || run.isOver) && towerHeroFirstOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hero == null) _changeHero();
      });
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  /// Plays the entry before the hero is chosen (Full motion only).
  Future<void> _playEntry() async {
    if (!towerEntryPlays || !TowerMotion.read(context, ref).full) return;
    // A tap skips it (_skipEntry cancels the ticker): the run goes on at once.
    await _entry.forward(from: 0).orCancel.then<void>((_) {}, onError: (_) {});
  }

  /// A tap while the door opens and the camera zooms: on to the black, so the
  /// 2.85 s are never waited (the user's feedback, #1842).
  void _skipEntry() {
    if (_entry.isAnimating) _entry.value = 1;
  }

  /// The run to begin is a Green Descent (descent_start), not the climb.
  bool _descent = false;

  /// The Heat chosen on the Heat step (0: the plain climb, or none open).
  int _heat = 0;

  /// The end screen of a run lost by leaving its fight, once pushed.
  bool _fightLeftShown = false;
  bool _fightResumedShown = false;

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
        // The title and the button name what is begun, the body what is
        // saved: a Tower's climb or a Green Descent.
        title: tr(ref, towerKeyFor('tower_climb_over_title', descent: descent)),
        body: _fill(
          tr(
            ref,
            towerKeyFor('tower_climb_over_confirm', descent: saved.isDescent),
          ),
          {'n': saved.floor},
        ),
        cancel: tr(ref, 'cancel'),
        confirm: tr(ref, towerKeyFor('tower_climb_over', descent: descent)),
        confirmKey: const Key('tower_climb_over_yes'),
      );
      if (!yes || !mounted) return;
      await ref.read(towerProvider.notifier).end(towerAbandon(saved));
      if (!mounted) return;
    }
    await _playEntry();
    if (!mounted) return;
    final progress = ref.read(towerProvider).value?.progress;
    // The Heat is asked on a step of its own (one choice a screen), once a
    // level is open.
    _heat = 0;
    if (progress != null && progress.heatOpen > 0) {
      final heat = await Navigator.of(context).push<int>(
        MaterialPageRoute(
          builder: (_) =>
              TowerHeatStepScreen(progress: progress, descent: _descent),
        ),
      );
      if (heat == null || !mounted) {
        if (mounted) _entry.value = 0;
        return;
      }
      _heat = heat;
    }
    // A hero chosen by the door: the climb begins with them (a climb under way
    // ended picks again, as before; a Descent always picks).
    if (!_descent && (saved == null || saved.isOver) && _hero != null) {
      await _begin(_hero!.raceId, _hero!.professionId);
      if (mounted) _entry.value = 0;
      return;
    }
    await _pickHero(onChosen: _begin, descent: _descent);
    // Back from the choice: the door is shut again.
    if (mounted) _entry.value = 0;
  }

  /// "Change hero" (and a first visit): the character page; its choice is
  /// the hero by the door, kept for the next visit.
  Future<void> _changeHero() => _pickHero(
        descent: false,
        onChosen: (race, profession) async {
          final hero = TowerLastHero(raceId: race, professionId: profession);
          await hero.save();
          if (!mounted) return;
          setState(() => _hero = hero);
          Navigator.of(context).pop();
        },
      );

  /// The main game's Race & Profession screen, its padlocks the record's.
  Future<void> _pickHero({
    required Future<void> Function(String, String) onChosen,
    required bool descent,
  }) async {
    final progress = ref.read(towerProvider).value?.progress;
    // Every calling open (a rule since v2.10.236): no padlock at all.
    final allCallings = {
      ...towerStartProfessions,
      for (final u in towerUnlocks)
        if (u.kind == TowerUnlockKind.profession) u.value,
    };
    final callingsOpen = towerCallingsOpenOn;
    final locks = _locks(
      callingsOpen
          ? allCallings
          : (progress?.professions ?? towerStartProfessions),
    );
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TowerNight(
          child: RaceProfessionScreen(
            locks: locks,
            onChosen: onChosen,
            descent: descent,
          ),
        ),
      ),
    );
  }

  Future<void> _begin(String race, String profession) async {
    if (_starting) return;
    // Clan rank (a trial): a clan of rank 4 may take the oath before the
    // climb; a dismissed sheet stays on the hero choice.
    final progress = ref.read(towerProvider).value?.progress;
    var sworn = '';
    if (towerClanRankSwitchOn(ref) &&
        progress != null &&
        towerLockOpen(TowerFeature.oaths, progress)) {
      // The same pool the climb checks the oath against (TowerController's
      // towerStartPoolFor, the December review): the record's clans offered
      // oaths the climb then dropped, and the hero's own were never offered.
      final data = await ref.read(towerDataProvider.future);
      if (!mounted) return;
      final oaths = towerStartOathsFor(progress, race, profession, data);
      if (oaths.isNotEmpty) {
        final pick = await showTowerSwornSheet(context, oaths);
        if (pick == null || !mounted) return;
        sworn = pick;
      }
    }
    // The practice fight (lib/tutorial/practice_fight.dart): offered before
    // a climb (not a descent), then the climb begins as before.
    if (!_descent) {
      await offerTowerPractice(context, ref, raceId: race, calling: profession);
      if (!mounted) return;
    }
    setState(() => _starting = true);
    if (!_descent) {
      final hero = TowerLastHero(raceId: race, professionId: profession);
      await hero.save();
      _hero = hero;
    }
    final data = await ref.read(towerDataProvider.future);
    await ref.read(towerProvider.notifier).start(
          data: data,
          raceId: race,
          professionId: profession,
          heat: _heat,
          sworn: sworn.isEmpty ? null : sworn,
          descent: _descent,
        );
    if (!mounted) return;
    setState(() => _starting = false);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const TowerFloorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tower = ref.watch(towerProvider);
    _weighFirstVisit(tower);
    final state = tower.value ?? const TowerState();
    final progress = state.progress;
    final run = state.run;
    // A run lost by leaving its fight (the app closed mid-fight): its end.
    if (state.fightLeft case final lost? when !_fightLeftShown) {
      _fightLeftShown = true;
      final midway = state.leftMidway;
      final oldRules = state.oldRules;
      final heatBefore = state.heatBefore;
      final firstWin = state.firstWinBonus;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(towerProvider.notifier).fightLeftSeen();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => TowerEndScreen(
              run: lost,
              progress: progress,
              fightLeft: midway,
              oldRules: oldRules,
              heatBefore: heatBefore,
              firstWinBonus: firstWin,
            ),
          ),
        );
      });
    }
    // A fight the app closed in starts over (towerResumeFight, v2.10.436):
    // said once.
    if (state.fightResumed && !_fightResumedShown) {
      _fightResumedShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(towerProvider.notifier).fightResumedSeen();
        // At the top, under the bar, taps going through (#1851): never over
        // Continue at the foot as the old snack bar was.
        showTowerStandingToast(
          context,
          tr(
            ref,
            state.run != null && towerFightLastRestart(state.run!)
                ? towerKeyFor(
                    'tower_fight_resumed_last',
                    descent: state.run!.isDescent,
                  )
                : 'tower_fight_resumed',
          ),
        );
      });
    }
    // The Marks shop opens after the first death or win: told once.
    if (towerDiscoveryOn &&
        towerLockOpen(TowerFeature.marksShop, progress) &&
        ref.watch(towerDiscoveryProvider.select((d) => d.loaded))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(towerDiscoveryProvider.notifier).reach('marks');
      });
    }
    // Vica's later firsts on the door (2.10.416): the oaths once a clan may
    // take one, the Green Descent once it opens (the Heat is the Heat step's).
    if (towerDiscoveryOn &&
        ref.watch(towerDiscoveryProvider.select((d) => d.loaded))) {
      final d = ref.read(towerDiscoveryProvider.notifier);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (towerLockOpen(TowerFeature.oaths, progress)) d.reach('oaths');
        if (descentOn && towerLockOpen(TowerFeature.descent, progress)) {
          d.reach('descent');
        }
      });
    }
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: FitTitle(tr(ref, 'tower_name')),
            actions: [
              // The marks, in the bar: their count, and the shop they open (once
              // the first climb is over).
              if (towerLockOpen(TowerFeature.marksShop, progress))
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TowerMarksIcon(),
                    const SizedBox(width: 4),
                    Text(
                      '${progress.marks}',
                      key: const Key('tower_marks_total'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: inkPaper,
                      ),
                    ),
                    const SizedBox(width: 6),
                    TowerVicaTarget(
                      id: 'marks',
                      child: InkButton(
                        buttonKey: const Key('tower_marks_button'),
                        label: tr(ref, 'tower_marks_button'),
                        height: 34,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TowerMarksScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 4),
              const FeedbackSlot(),
            ],
          ),
          body: GestureDetector(
            key: const Key('tower_entry_skip'),
            behavior: HitTestBehavior.translucent,
            onTap: _skipEntry,
            child: AnimatedBuilder(
              animation: _entry,
              builder: (context, _) {
                final total = _entry.duration!.inMilliseconds;
                final ms = _entry.value * total;
                final open = towerEntryOpening.inMilliseconds;
                final zoomMs = towerEntryZoom.inMilliseconds;
                final words = (1 - ms / 300).clamp(0.0, 1.0);
                return TowerEntryScene(
                  opening: (ms / open).clamp(0.0, 1.0),
                  zoom: ((ms - open) / zoomMs).clamp(0.0, 1.0),
                  fade: ((ms - open - zoomMs) / 250).clamp(0.0, 1.0),
                  overlay: (s, origin, room) {
                    final descentCard = descentOn &&
                        towerLockOpen(TowerFeature.descent, progress);
                    // Until the first win, a small closed sign in its place, once a
                    // climb has been played (the first visit stays bare, #1875).
                    final descentSign = descentOn &&
                        !descentCard &&
                        towerLockOpen(TowerFeature.marksShop, progress);
                    final saved = run != null && !run.isOver;
                    // What lies at the page's foot, which Enter keeps above.
                    final foot = _descentCardBottom +
                        (descentCard
                            ? _descentCardHeight + 8
                            : descentSign
                                ? _descentSignHeight + 8
                                : 0) +
                        8;
                    // While the door opens the words and buttons are gone, and a
                    // tap on them does nothing (an unseen "Go down" turned the
                    // climb into a Descent; an unseen Enter began the door again).
                    return IgnorePointer(
                      ignoring: _entry.value > 0,
                      child: Opacity(
                        opacity: words,
                        child: Stack(
                          children: [
                            // The tower's front, dark, with the best climb's
                            // embers and a saved climb's fires (the user's
                            // decision of 26 December 2026). It says what the
                            // question and the goal's sentence said; Enter then
                            // plays the door, which waits behind it.
                            Positioned.fill(
                              child: TowerLights(
                                won: saved && !run.isDescent
                                    ? run.floorsCleared
                                    : 0,
                                best: progress.bestFloor,
                                footClear: foot +
                                    _enterHeight +
                                    (saved ? _continueHeight : 0),
                                label: [
                                  tr(
                                    ref,
                                    'tower_door_goal',
                                  ).replaceAll('{n}', '$towerTop'),
                                  if (progress.bestFloor > 0)
                                    '${tr(ref, 'tower_best').replaceAll('{n}', '${progress.bestFloor}')}.',
                                ].join(' '),
                              ),
                            ),
                            // A first visit, nothing won yet: the goal in one
                            // line above the buttons (the tower is all dark, so
                            // the picture alone says too little). Gone once a
                            // window has been lit.
                            if (progress.bestFloor == 0 &&
                                (!saved || run.floorsCleared == 0))
                              Positioned(
                                left: 16,
                                right: 16,
                                top: room.height -
                                    foot -
                                    _enterHeight -
                                    (saved ? _continueHeight : 0) -
                                    32,
                                height: 26,
                                // On the thin dark band the page's small
                                // lines stand on: it lies over the door.
                                child: Center(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: inkBlack.withValues(alpha: 0.82),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          tr(
                                            ref,
                                            'tower_door_goal',
                                          ).replaceAll('{n}', '$towerTop'),
                                          key: const Key('tower_door_goal'),
                                          maxLines: 1,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(color: inkPaper),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            // The hero who climbs next, by the door (a climb
                            // under way: its own hero, no change), clear of
                            // the windows' middle and above the goal's line.
                            if (saved || _hero != null)
                              Positioned(
                                left: 8,
                                bottom: foot +
                                    _enterHeight +
                                    (saved ? _continueHeight : 0) +
                                    (progress.bestFloor == 0 &&
                                            (!saved || run.floorsCleared == 0)
                                        ? 34
                                        : 4),
                                child: saved
                                    ? TowerDoorHero(
                                        raceId: run.raceId,
                                        professionId: run.professionId,
                                      )
                                    : TowerDoorHero(
                                        raceId: _hero!.raceId,
                                        professionId: _hero!.professionId,
                                        onChange:
                                            _starting ? null : _changeHero,
                                      ),
                              ),
                            // A climb under way (#1764, #1851): Continue is the
                            // main button, in Enter's place under the question,
                            // its floor under it; Enter (a new climb) the second
                            // choice, outlined, lower down and always in view
                            // (above the Green Descent's card, or the page's foot).
                            if (saved)
                              Positioned(
                                left: 16,
                                right: 16,
                                top: room.height -
                                    foot -
                                    _enterHeight -
                                    _continueHeight,
                                height: _continueHeight,
                                child: Center(child: continueBlock(run)),
                              ),
                            Positioned(
                              left: 16,
                              right: 16,
                              top: room.height - foot - _enterHeight,
                              height: _enterHeight,
                              child: Center(
                                child: SizedBox(
                                  width: 190,
                                  child: TowerVicaTarget(
                                    id: 'climb',
                                    child: InkButton(
                                      buttonKey: const Key('tower_climb'),
                                      primary: !saved,
                                      height: saved ? 44 : 48,
                                      minWidth: 190,
                                      label: tr(
                                        ref,
                                        saved
                                            ? 'tower_climb_over'
                                            : 'tower_enter',
                                      ),
                                      onPressed: _starting ? null : _create,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // The Green Descent beside the climb (the setting "Try the
                            // Green Descent", or once the game opens it).
                            if (descentSign)
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: _descentCardBottom,
                                height: _descentSignHeight,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: _descentSign(theme),
                                ),
                              ),
                            if (descentCard)
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: _descentCardBottom,
                                child: TowerVicaTarget(
                                  id: 'descent',
                                  child: _descentCard(theme),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        // Vica presents the Marks once (2.10.415).
        const Positioned.fill(child: TowerVicaGuide(ids: towerVicaStartIds)),
      ],
    );
  }

  /// A climb under way: Continue, the main button, its floor on the
  /// button's second line.
  Widget continueBlock(TowerRun run) => SizedBox(
        width: 210,
        child: InkButton(
          buttonKey: const Key('tower_continue'),
          primary: true,
          height: _continueHeight - 16,
          minWidth: 210,
          label: [
            tr(ref, run.isDescent ? 'descent_continue' : 'tower_continue'),
            run.isDescent
                ? _fill(tr(ref, 'descent_depth_short'), {
                    'n': run.floor,
                    'max': descentDepths,
                  })
                : _fill(tr(ref, 'tower_floor_of'), {'n': run.floor}),
          ].join('\n'),
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TowerFloorScreen())),
        ),
      );

  /// Enter's band; a new climb's when a climb is under way.
  static const double _enterHeight = 52;

  /// The Green Descent's card: its height and its gap to the page's foot.
  static const double _descentCardHeight = 56;
  static const double _descentCardBottom = 8;

  /// The closed sign's height (one line).
  static const double _descentSignHeight = 44;

  /// The Green Descent before the first win: a small closed sign in the
  /// padlocked look of the Heat's closed levels (grey on black, a padlock),
  /// and its name; a tap says how it opens. Nothing of what is
  /// inside.
  Widget _descentSign(ThemeData theme) => Semantics(
        button: true,
        label: '${tr(ref, 'descent_title')}. ${tr(ref, 'descent_locked_line')}',
        excludeSemantics: true,
        child: InkWell(
          key: const Key('tower_descent_locked'),
          borderRadius: BorderRadius.circular(towerSeamRadius),
          onTap: () => showImmersiveNotice(
            context,
            icon: Icons.lock_outline,
            message: tr(ref, 'descent_locked_tap'),
            duration: noticeStay(const Duration(milliseconds: 2200)),
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(towerSeamRadius),
              color: inkBlack.withValues(alpha: 0.85),
              border: Border.all(color: inkGrey, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline,
                    size: IconSize.s16, color: inkGrey),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    tr(ref, 'descent_title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFamily: InkFonts.display,
                      color: inkGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  /// The resume block (the button and the floor under it).
  static const double _continueHeight = 72;

  /// The Green Descent as one line under the climb's buttons: its name (a
  /// tap says what it is) and the button that begins it (tower_descent).
  Widget _descentCard(ThemeData theme) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const h = _descentCardHeight;
          return InkSlantPanel(
            key: const Key('tower_descent_card'),
            size: Size(w, h),
            points: [
              const Offset(8, 4),
              Offset(w - 8, 10),
              Offset(w - 8, h - 4),
              const Offset(8, h - 8),
            ],
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: inkBlack.withValues(alpha: 0.9)),
                Positioned(
                  left: 20,
                  top: 8,
                  right: 20,
                  bottom: 8,
                  child: Row(
                    children: [
                      // Its sentence is said on a tap: the Descent's own first
                      // page tells it.
                      Expanded(
                        child: InkWell(
                          key: const Key('tower_descent_about'),
                          onTap: () => showImmersiveNotice(
                            context,
                            icon: Icons.info_outline,
                            message: _fill(tr(ref, 'descent_start_line'), {
                              'max': descentDepths,
                            }),
                            duration: noticeStay(
                              const Duration(milliseconds: 2200),
                            ),
                          ),
                          child: Row(
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    tr(ref, 'descent_title'),
                                    maxLines: 1,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontFamily: InkFonts.display,
                                      color: inkPaper,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.info_outline,
                                size: IconSize.s16,
                                color: inkGrey,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkButton(
                        buttonKey: const Key('tower_descent'),
                        label: tr(ref, 'descent_start'),
                        onPressed:
                            _starting ? null : () => _create(descent: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}
