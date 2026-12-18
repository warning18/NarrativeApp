// The practice fight's coach (practice_fight.dart): one bubble at a time over
// the fight, lighting up the part it talks about, each waiting for what it
// asks (practiceStepsFor) or for Next. The fight stays playable under it: only
// the bubble and the End practice button take taps. UX-2 draws its final look;
// this is the plain tour bubble (speech_bubble.dart).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../widgets/speech_bubble.dart';
import 'guide_tour.dart' show tutorialTargetRect;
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
        PracticeUntil.meterFull => practiceMeterFull(widget.calling),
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
      final target = _target;
      final width = math.min(size.width - 24, 420.0);
      final left = (size.width - width) / 2;
      // The bubble sits by its target, on the side with room: above a target
      // low on the screen, below one high on it; mid-screen with none.
      final above = target == null || target.center.dy > size.height / 2;
      final tailX = target == null
          ? width / 2 - 9
          : (target.center.dx - left - 9).clamp(12.0, width - 30);
      final bubble = SizedBox(
        width: width,
        child: SpeechBubble(
          key: ValueKey('practice_step_${_step.textKey}'),
          speaker: tr(ref, 'practice_coach_name'),
          fullText: tr(ref, _step.textKey),
          shown: tr(ref, _step.textKey),
          counter: '${_index + 1} / ${_steps.length}',
          nextLabel: tr(ref, _last ? 'practice_end' : 'practice_next'),
          nextKey: const Key('practice_next'),
          onNext: _next,
          tailX: tailX,
          tailDown: above && target != null,
        ),
      );
      return Stack(children: [
        if (target != null)
          Positioned.fromRect(
            rect: target.inflate(4),
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('practice_light'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: Theme.of(context).colorScheme.primary, width: 3),
                ),
              ),
            ),
          ),
        if (target == null)
          Positioned(
              left: left, top: size.height * 0.3, width: width, child: bubble)
        else if (above)
          Positioned(
              left: left,
              bottom: math.max(8, size.height - target.top + 10),
              width: width,
              child: bubble)
        else
          Positioned(
              left: left,
              top: math.min(size.height - 160, target.bottom + 10),
              width: width,
              child: bubble),
        end,
      ]);
    });
  }
}
