// The practice fight's coach (practice_fight.dart): one bubble at a time over
// the fight, lighting up the part it talks about, each waiting for what it
// asks (practiceStepsFor) or for Next. The fight stays playable under it: only
// the bubble and the End practice button take taps. UX-2 draws its final look;
// this is the plain tour bubble (speech_bubble.dart).
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../widgets/practice_overlay.dart';
import '../providers/companion_name_provider.dart';
import '../providers/player_session_provider.dart';
import 'guide_tour.dart' show guidePortraitAsset, tutorialTargetRect;
import 'practice_fight.dart';

class PracticeCoach extends ConsumerStatefulWidget {
  const PracticeCoach(
      {super.key, required this.calling, required this.signals});

  final String calling;
  final PracticeSignals signals;

  @override
  ConsumerState<PracticeCoach> createState() => _PracticeCoachState();
}

class _PracticeCoachState extends ConsumerState<PracticeCoach> {
  late final List<PracticeStep> _steps = practiceStepsFor(widget.calling);
  int _index = 0;
  Map<PracticeUntil, int> _baseline = {};
  Timer? _poll;

  /// The fight has begun (its action bar is on screen): the coach speaks.
  bool _fightOn = false;
  Rect? _target;

  @override
  void initState() {
    super.initState();
    _baseline = Map.of(widget.signals.counts);
    widget.signals.changes.addListener(_check);
    // The meters and the fight's layout are read, not heard: a light poll.
    _poll = Timer.periodic(const Duration(milliseconds: 250), (_) => _check());
  }

  @override
  void dispose() {
    _poll?.cancel();
    widget.signals.changes.removeListener(_check);
    super.dispose();
  }

  PracticeStep get _step => _steps[_index];

  bool get _last => _index == _steps.length - 1;

  bool _done(PracticeStep step) => switch (step.until) {
        null => false,
        // Or the round played it already (a last reroll confirming by
        // itself spends the full meter): with no Next, never stuck.
        PracticeUntil.meterFull => practiceMeterFull(widget.calling) ||
            widget.signals.countOf(PracticeUntil.confirmed) >
                (_baseline[PracticeUntil.confirmed] ?? 0),
        final cue => widget.signals.countOf(cue) > (_baseline[cue] ?? 0),
      };

  void _check() {
    if (!mounted) return;
    final on = _fightOn || tutorialTargetRect('fight.actions') != null;
    if (on && !_last && _done(_step)) {
      _next();
      return;
    }
    final target = _step.target == null ? null : _targetRect(_step.target!);
    if (on != _fightOn || target != _target) {
      setState(() {
        _fightOn = on;
        _target = target;
      });
    }
  }

  /// [id]'s rect in this overlay's own coordinates.
  Rect? _targetRect(String id) {
    final global = tutorialTargetRect(id);
    final box = context.findRenderObject();
    if (global == null || box is! RenderBox || !box.hasSize) return null;
    return global.shift(-box.localToGlobal(Offset.zero));
  }

  void _next() {
    if (_last) {
      _end();
      return;
    }
    setState(() {
      _index++;
      _baseline = Map.of(widget.signals.counts);
      _target = _step.target == null ? null : _targetRect(_step.target!);
    });
  }

  void _end() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      // Under the title bar, between its icon rows' ends.
      final end = Positioned(
        top: MediaQuery.paddingOf(context).top + 58,
        left: 0,
        right: 0,
        child: Center(
            child: TextButton.icon(
          key: const Key('practice_end'),
          onPressed: _end,
          icon: const Icon(Icons.close),
          label: Text(tr(ref, 'practice_end')),
        )),
      );
      if (!_fightOn) return Stack(children: [end]);
      // The hint's look is the practice overlay's (widgets/practice_overlay.dart).
      return PracticeHint(
        size: size,
        target: _target,
        title: _speakerName(),
        portrait: _step.speaker == PracticeSpeaker.none
            ? null
            : guidePortraitAsset(
                ref.watch(playerSessionProvider).alignmentLabel),
        text: tr(ref, _step.textKey),
        counter: tr(ref, 'practice_counter')
            .replaceAll('{n}', '${_index + 1}')
            .replaceAll('{total}', '${_steps.length}'),
        // A step that asks for a gesture waits for it (#1747): no Next.
        nextLabel: _step.until != null && !_last
            ? ''
            : tr(ref, _last ? 'practice_end' : 'practice_next'),
        skipLabel: tr(ref, 'practice_skip'),
        onNext: _next,
        onSkip: _end,
        stepKey: ValueKey('practice_step_${_step.textKey}'),
      );
    });
  }

  /// The bubble's speaker: the guide's name, the one the player gave the dog
  /// (companionNameProvider) or else practice_coach_name (Vica), or no
  /// title for a step with no speaker.
  String _speakerName() {
    if (_step.speaker == PracticeSpeaker.none) return '';
    final named = ref.watch(companionNameProvider);
    return named.isNotEmpty ? named : tr(ref, 'practice_coach_name');
  }
}
