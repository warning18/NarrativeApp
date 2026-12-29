// The skill check's d20 in its own pop-in, then straight on (v2.10.180, the
// user's feedback of 5 December 2026, the storyboard docs/ux-shots/round-skill-
// check): Face it saves the roll (towerResolveCheck); this pop-in then
// tumbles the die, holds the verdict until a tap (2.10.551), and goes on: back to the
// floor, or, when the landing's next step is the fight and the check failed,
// to an "Ambush!" alert (red edge flashing twice, the word slamming in) that
// stays until the player taps (v2.10.194, the user: "the ambush pop-in stays
// until tapped"), then the fight. A passed check that ends in the fight
// still fades into it. Reduce Motion: the die is set down at once, no flash
// or slam, a short cross-fade and the word held still. Looks only.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_event_outcomes.dart' show towerCheckResultOf;
import '../../data/tower/tower_events.dart';
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_one_choice.dart';
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/d20_roll.dart';
import 'ink/ink_palette.dart';
import '../../widgets/ink_popup.dart' show inkPopupInside, inkPopupPanel;
import '../../widgets/tap_notice.dart' show noticeStay, noticesWaitForTap;

/// How long the verdict holds once the die has landed.
const Duration towerCheckHoldPass = Duration(milliseconds: 1000);
const Duration towerCheckHoldFail = Duration(milliseconds: 1200);

/// How long the alert shows before the fight, and still under Reduce Motion.
const Duration towerCheckAlert = Duration(milliseconds: 800);

/// The fade out when nothing follows.
const Duration towerCheckFade = Duration(milliseconds: 300);

/// After a check resolved into [run]: whether the fight comes next, with no
/// other step to show first (a skill to place, doors, a store, an event, the
/// pedlar are shown as ever, never skipped).
bool towerCheckAmbushOf(TowerRun run, TowerData data) =>
    towerLandingStepOf(run, data) == TowerLandingStep.fight;

class TowerCheckRoll extends ConsumerStatefulWidget {
  const TowerCheckRoll({
    super.key,
    required this.result,
    required this.ambush,
    required this.onDone,
  });

  final TowerEventResult result;

  /// The fight follows (towerCheckAmbushOf): after a failed check the alert
  /// plays, after a passed one the pop-in fades into the fight.
  final bool ambush;

  /// The pop-in is over; the screen goes on to the floor, or to the fight
  /// when [ambush].
  final VoidCallback onDone;

  @override
  ConsumerState<TowerCheckRoll> createState() => _TowerCheckRollState();
}

enum _Phase { rolling, holding, alert, fading }

class _TowerCheckRollState extends ConsumerState<TowerCheckRoll>
    with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.rolling;
  Timer? _timer;
  bool _started = false;
  late final AnimationController _alert = AnimationController(
    vsync: this,
    duration: towerCheckAlert,
  );

  bool get _still => MediaQuery.of(context).disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduce Motion sets the die down at once: no landing callback comes
    // from a die that does not roll, so the hold starts now.
    if (_still) _landed();
  }

  void _landed() {
    if (!mounted || _phase != _Phase.rolling) return;
    setState(() => _phase = _Phase.holding);
    // The verdict stays until a tap (2.10.551: no timed pop-in); the tests
    // keep the old hold.
    if (noticeStay(
      widget.result.passed ? towerCheckHoldPass : towerCheckHoldFail,
    )
        case final hold?) {
      _timer = Timer(hold, _next);
    }
  }

  void _next() {
    if (!mounted) return;
    // The alert is for a failed check; a passed one that ends in the fight
    // goes on with the calm fade (no flash, no word).
    if (widget.ambush && !widget.result.passed) {
      // The alert waits for a tap (it is never closed by a timer).
      setState(() => _phase = _Phase.alert);
      if (_still) {
        _alert.value = 1;
      } else {
        _alert.forward();
      }
    } else if (widget.ambush) {
      // A passed check that still ends in the fight: no fade, which would
      // show the floor's old screen for a moment; the pop-in stays until the
      // fight covers it (tower_floor_screen.dart's _checkDone).
      _timer = Timer(const Duration(milliseconds: 150), _finish);
    } else {
      setState(() => _phase = _Phase.fading);
      _timer = Timer(
        _still ? const Duration(milliseconds: 200) : towerCheckFade,
        _finish,
      );
    }
  }

  void _finish() {
    if (!mounted) return;
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _alert.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final check = towerCheckResultOf(result);
    final theme = Theme.of(context);
    final color = result.passed ? inkPaper : inkRed;
    final signed = check == null
        ? ''
        : (check.modifier >= 0
            ? '+ ${check.modifier}'
            : '- ${-check.modifier}');
    final showVerdict = _phase != _Phase.rolling;
    final alert = _phase == _Phase.alert;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: alert
          ? _finish
          : _phase == _Phase.holding
              ? () {
                  _timer?.cancel();
                  _next();
                }
              : null,
      child: AnimatedOpacity(
        key: const Key('tower_check_roll'),
        opacity: _phase == _Phase.fading ? 0 : 1,
        duration: _still ? const Duration(milliseconds: 200) : towerCheckFade,
        child: ColoredBox(
          color: inkBlack.withValues(alpha: 0.88),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 28),
                  padding: inkPopupInside(context),
                  decoration: inkPopupPanel(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (check != null)
                        D20Roll(
                          key: const Key('tower_check_d20'),
                          roll: check.roll,
                          success: result.passed,
                          size: 120,
                          rolling: !_still,
                          onLanded: _landed,
                        ),
                      AnimatedOpacity(
                        opacity: showVerdict ? 1 : 0,
                        duration: Motion.fast,
                        child: Column(
                          children: [
                            if (check != null)
                              Text(
                                tr(ref, 'tower_event_roll_line')
                                    .replaceAll('{roll}', '${check.roll}')
                                    .replaceAll('{mod}', signed)
                                    .replaceAll('{total}', '${check.total}')
                                    .replaceAll('{dc}', '${check.dc}'),
                                key: const Key('tower_check_line'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: color,
                                ),
                              ),
                            Text(
                              tr(
                                ref,
                                result.passed
                                    ? 'tower_event_passed'
                                    : 'tower_event_failed',
                              ).toUpperCase(),
                              key: const Key('tower_check_verdict'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: color,
                                letterSpacing: 2,
                              ),
                            ),
                            // It waits for a tap (2.10.551): it says so, as the
                            // floor's pop-in does (QA).
                            if (noticesWaitForTap && _phase == _Phase.holding)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  tr(ref, 'tower_arrival_tap'),
                                  key: const Key('tower_check_tap'),
                                  style: const TextStyle(
                                    fontFamily: InkFonts.prose,
                                    fontSize: 12.5,
                                    fontStyle: FontStyle.italic,
                                    color: inkSand,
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
              if (alert) _AmbushAlert(progress: _alert, still: _still),
            ],
          ),
        ),
      ),
    );
  }
}

/// The red edge, flashing twice, and the word slamming in over the pop-in.
class _AmbushAlert extends ConsumerWidget {
  const _AmbushAlert({required this.progress, required this.still});

  final Animation<double> progress;
  final bool still;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final t = progress.value;
          // Two flashes in the first half; none when still.
          final flash = still ? 0.0 : (t < 0.5 ? (1 - ((t * 4) % 1)) : 0.0);
          // The word slams in from large over the first fifth.
          final slam = still
              ? 1.0
              : Curves.easeOutBack.transform((t / 0.25).clamp(0.0, 1.0));
          final scale = still ? 1.0 : 1.7 - 0.7 * slam;
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: inkRed.withValues(
                        alpha: still ? 0.9 : 0.35 + 0.65 * flash,
                      ),
                      width: 14,
                    ),
                  ),
                ),
              ),
              Center(
                child: Opacity(
                  opacity: still ? 1 : slam.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      key: const Key('tower_check_ambush'),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width - 56,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                      color: inkBlack.withValues(alpha: 0.9),
                      // One line, shrunk to the width (French is longer: it
                      // wrapped to "EMBUSCAD / E !" at 320).
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tr(ref, 'tower_check_ambush').toUpperCase(),
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: InkFonts.display,
                            fontSize: 40,
                            letterSpacing: 3,
                            color: inkRed,
                            shadows: [Shadow(blurRadius: 6, color: inkBlack)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // The way on, once the word has landed.
              Align(
                alignment: const Alignment(0, 0.62),
                child: Opacity(
                  opacity: still || t >= 1 ? 1 : 0,
                  child: Text(
                    tr(ref, 'tower_check_tap'),
                    key: const Key('tower_check_tap'),
                    style: const TextStyle(
                      fontFamily: InkFonts.prose,
                      fontSize: 14,
                      color: inkPaper,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
