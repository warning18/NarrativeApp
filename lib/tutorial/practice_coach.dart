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
import '../widgets/practice_strip_coach.dart';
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
  /// The new fight page is up (its die strip): its lesson and its look.
  bool _newPage = false;
  late List<PracticeStep> _steps = practiceStepsFor(widget.calling);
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
    final strip = _keyed('simple_strip');
    if (strip != null && !_newPage && _index == 0) {
      _newPage = true;
      _steps = practiceStepsNewPageFor(widget.calling);
    }
    final on = _fightOn ||
        tutorialTargetRect('fight.actions') != null ||
        strip != null;
    if (on && !_last && _done(_step)) {
      _next();
      return;
    }
    final target = _step.target == null ? null : _targetRect(_step.target!);
    final veiled = _newPage ? _redButtons().join() : '';
    if (on != _fightOn || target != _target || veiled != _veiled) {
      _veiled = veiled;
      setState(() {
        _fightOn = on;
        _target = target;
      });
    }
  }

  /// [id]'s rect in this overlay's own coordinates.
  /// The first element on the screen whose widget is keyed [key].
  Element? _keyed(String key) {
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      final k = e.widget.key;
      if (k is ValueKey<String> && k.value == key) {
        final box = e.renderObject;
        if (box is RenderBox && box.attached && box.hasSize) {
          found = e;
          return;
        }
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return found;
  }

  /// The button whose words are [words] (or start with them), enabled.
  Element? _button(String words) {
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is ButtonStyleButton && w.onPressed != null) {
        var says = false;
        void text(Element c) {
          final t = c.widget;
          if (t is Text &&
              (t.data == words || (t.data ?? '').startsWith('$words ('))) {
            says = true;
          }
          if (!says) c.visitChildren(text);
        }

        e.visitChildren(text);
        if (says) {
          found = e;
          return;
        }
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return found;
  }

  Rect? _globalOf(Element? e) {
    final box = e?.renderObject;
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// A part of the new fight page ('page.*').
  Rect? _pageRect(String id) => switch (id) {
        'page.roll' => _globalOf(_button(tr(ref, 'roll_dice_button'))),
        'page.reroll' => _globalOf(_button(tr(ref, 'reroll_button'))),
        'page.confirm' => _globalOf(_button(tr(ref, 'confirm_roll_button'))),
        // The die alone, in the middle of its row (the row holds the
        // buttons too).
        'page.die' => () {
            final row = _keyedType('FightDieRow');
            final rect = _globalOf(row);
            if (row == null || rect == null) return null;
            final side = ((row.widget as dynamic).dieSize as num).toDouble();
            return Rect.fromCenter(
                center: rect.center, width: side + 8, height: side + 8);
          }(),
        'page.gauge' =>
          _globalOf(_keyed('simple_fury_tap') ?? _keyed('simple_gauge_tap')),
        'page.foe' => () {
            // The foe's plate: its name, its health and its next blow.
            final parts = [
              _globalOf(_keyed('fight_plate_name')),
              _globalOf(_keyed('fight_plate_hp')),
              _globalOf(_keyed('fight_plate_next')),
            ].nonNulls.toList();
            if (parts.isEmpty) return null;
            return parts.reduce((a, b) => a.expandToInclude(b));
          }(),
        'page.spells' => _globalOf(_keyed('spells_button')),
        _ => null,
      };

  /// The game's own red buttons that can be pressed now (Roll, Confirm), on
  /// the screen: veiled while Next is asked.
  List<Rect> _redButtons() => [
        for (final k in ['roll_dice_button', 'confirm_roll_button'])
          _globalOf(_button(tr(ref, k))),
      ].nonNulls.toList();

  /// What the veils covered at the last build (a button that turns live
  /// after the dice land asks for a new one).
  String _veiled = '';

  /// The first element whose widget's type is named [type].
  Element? _keyedType(String type) {
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget.runtimeType.toString() == type) {
        found = e;
        return;
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return found;
  }

  Rect? _targetRect(String id) {
    final global =
        id.startsWith('page.') ? _pageRect(id) : tutorialTargetRect(id);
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
      if (_newPage) {
        final strip = _globalOf(_keyed('simple_strip'));
        final box = context.findRenderObject();
        final origin = box is RenderBox && box.hasSize
            ? box.localToGlobal(Offset.zero)
            : Offset.zero;
        var top = strip == null ? null : strip.top - origin.dy;
        // A step to read about a part of the scene, on a short phone: in the
        // strip sheet, so the line never lies on the scene (the foe's plate
        // stands right under the title bar there).
        final words = tr(ref, _step.textKey);
        final sheet = _step.sheet ||
            (_step.until == null &&
                size.height < 700 &&
                _target != null &&
                top != null &&
                // About the scene, or too long for the strip's free row.
                (_target!.bottom < top || words.length > 110));
        // A sheet about the gauge opens under it, the gauge lit above.
        if (sheet &&
            _target != null &&
            top != null &&
            _target!.top >= top - 1) {
          top = _target!.bottom + 2;
        }
        Rect? local(Rect? r) => r?.shift(-origin);
        // The line over the page's "Your turn" word (hidden under it).
        final yourTurn = local(_globalOf(_keyed('simple_your_turn')));
        // A short phone: the line in the strip's free row under the buttons,
        // so the foe's plate stays readable.
        final row = local(_globalOf(_keyedType('FightDieRow')));
        final pad = MediaQuery.paddingOf(context);
        final free = !sheet && size.height < 700 && row != null
            ? Rect.fromLTRB(
                8, row.bottom - 6, size.width - 8, size.height - pad.bottom - 2)
            : null;
        // Never over the part it asks for (the spells button stands in that
        // row): then just above that part, over the strip, so the foe's plate
        // and the figures stay readable.
        // A part standing above the row and reaching into it (the die): the
        // line just under that part.
        final t = _target;
        final onTarget = free != null && t != null && free.overlaps(t);
        final under = onTarget && t.center.dy < free.top
            ? Rect.fromLTRB(free.left, t.bottom + 2, free.right, free.bottom)
            : null;
        final roomUnder = under != null && under.height >= 60;
        final slot = onTarget ? (roomUnder ? under : null) : free;
        final foot = onTarget && !roomUnder ? t.top - 4 : null;
        final asksNext = !sheet && (_step.until == null || _last);
        // While Next is asked, the game's own red buttons are veiled grey.
        final veils = asksNext
            ? [for (final r in _redButtons()) r.shift(-origin)]
            : const <Rect>[];
        return PracticeStripCoach(
          last: _last,
          lineTop: yourTurn?.top,
          lineSlot: slot,
          lineBottom: foot,
          veils: veils,
          size: size,
          look: sheet ? PracticeStripLook.sheet : PracticeStripLook.line,
          stripTop: top,
          target: _target,
          title: _speakerName(),
          portrait: guidePortraitAsset(
              ref.watch(playerSessionProvider).alignmentLabel),
          text: tr(ref, _step.textKey),
          counter: tr(ref, 'practice_counter')
              .replaceAll('{n}', '${_index + 1}')
              .replaceAll('{total}', '${_steps.length}'),
          nextLabel: _step.until != null && !_last
              ? ''
              : tr(ref, _last ? 'practice_end' : 'practice_next'),
          skipLabel: tr(ref, 'practice_skip'),
          onNext: _next,
          onSkip: _end,
          stepKey: ValueKey('practice_step_${_step.textKey}'),
        );
      }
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
