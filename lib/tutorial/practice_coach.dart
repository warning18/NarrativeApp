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
import '../widgets/practice_overlay.dart';
import '../widgets/practice_strip_coach.dart';
import '../providers/companion_name_provider.dart';
import '../screens/fight/fight_page_parts.dart'
    show FightFoePlate, FightHeroPlate;
import '../providers/player_session_provider.dart';
import 'guide_tour.dart' show guidePortraitAsset, tutorialTargetRect;
import 'practice_fight.dart';

class PracticeCoach extends ConsumerStatefulWidget {
  const PracticeCoach({
    super.key,
    required this.calling,
    required this.signals,
  });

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

  /// The Roll step shown over a step that needs a thrown die while only
  /// Roll is on screen (a round the player moved on).
  bool _rollFirst = false;

  PracticeStep get _step => _rollFirst
      ? _steps.firstWhere(
          (st) => st.until == PracticeUntil.rolled,
          orElse: () => _steps[_index],
        )
      : _steps[_index];

  bool get _last => _index == _steps.length - 1;

  bool _done(PracticeStep step) => switch (step.until) {
        null => false,
        // Or the round played it already (a last reroll confirming by
        // itself spends the full meter): with no Next, never stuck.
        PracticeUntil.meterFull => practiceMeterFull(widget.calling) ||
            widget.signals.countOf(PracticeUntil.confirmed) >
                (_baseline[PracticeUntil.confirmed] ?? 0),
        // A reroll or a stroke the player skips: the round confirmed moves
        // the lesson on all the same (never stuck while rounds go by).
        PracticeUntil.rerolled ||
        PracticeUntil.spellCast =>
          widget.signals.countOf(step.until!) > (_baseline[step.until!] ?? 0) ||
              widget.signals.countOf(PracticeUntil.confirmed) >
                  (_baseline[PracticeUntil.confirmed] ?? 0),
        final cue => widget.signals.countOf(cue) > (_baseline[cue] ?? 0),
      };

  void _check() {
    if (!mounted) return;
    if (_last) widget.signals.finished = true;
    final strip = _keyed('simple_strip');
    if (strip != null && !_newPage && _index == 0) {
      _newPage = true;
      _steps = practiceStepsNewPageFor(widget.calling);
    }
    final on = _fightOn ||
        tutorialTargetRect('fight.actions') != null ||
        strip != null;
    // The fight over, won or lost (it goes on with no button): straight to
    // the last step, whose End practice is the way out.
    if (on && !_last && (widget.signals.won || (_newPage && _heroDown()))) {
      setState(() {
        _index = _steps.length - 1;
        _baseline = Map.of(widget.signals.counts);
        _target = null;
      });
      return;
    }
    if (on && !_last && _done(_steps[_index])) {
      _next();
      return;
    }
    // A step waits for a button that is on screen, and names it: Confirm
    // chosen where Reroll was asked leaves a new round with only Roll, so
    // the Roll step is shown again until the die is thrown; a die thrown
    // while Roll was asked has nothing left to wait for.
    var rollFirst = false;
    if (on && _newPage && !_last) {
      final roll = _button(tr(ref, 'roll_dice_button')) != null;
      final confirm = _button(tr(ref, 'confirm_roll_button')) != null;
      final needsDie = switch (_steps[_index].until) {
        PracticeUntil.rerolled ||
        PracticeUntil.meterFull ||
        PracticeUntil.confirmed ||
        PracticeUntil.held =>
          true,
        _ => false,
      };
      rollFirst = needsDie && roll && !confirm;
      if (_steps[_index].until == PracticeUntil.rolled && confirm && !roll) {
        _next();
        return;
      }
    }
    if (rollFirst != _rollFirst) setState(() => _rollFirst = rollFirst);
    final target = _step.target == null ? null : _targetRect(_step.target!);
    final veiled =
        _newPage ? '${_redButtons().join()}|${_roundLines().join()}' : '';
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

  /// The figures and their plates on the new page, which the line never
  /// covers.
  List<Rect> _sceneParts({bool platesOnly = false}) {
    final out = <Rect>[];
    void visit(Element e) {
      final w = e.widget;
      final k = w.key;
      if (w is FightFoePlate ||
          w is FightHeroPlate ||
          (!platesOnly &&
              k is ValueKey<String> &&
              (k.value == 'simple_hero' ||
                  k.value.startsWith('simple_foe_')))) {
        final r = _globalOf(e);
        if (r != null) out.add(r);
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return out;
  }

  /// How many lines [words] take in the line look on a [width] phone: the
  /// portrait, Next and Skip beside them (Next's plate taken at 100).
  int _linesBesideButtons(String words, double width) {
    final style = (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(fontSize: 13.5, height: 1.25);
    final painter = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: math.max(80, width - 230));
    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines;
  }

  /// Whether the hero's plate reads 0 health.
  bool _heroDown() {
    var down = false;
    void visit(Element e) {
      if (down) return;
      final w = e.widget;
      if (w is FightHeroPlate && w.hp <= 0) {
        down = true;
        return;
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return down;
  }

  /// The round's line, left of the die between rounds (its words).
  List<Rect> _roundLines() {
    final out = <Rect>[];
    void visit(Element e) {
      final k = e.widget.key;
      if (k is ValueKey<String> && k.value.startsWith('simple_struck_line_')) {
        final r = _globalOf(e);
        if (r != null) out.add(r);
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return out;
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
              center: rect.center,
              width: side + 8,
              height: side + 8,
            );
          }(),
        'page.gauge' => _globalOf(
            _keyed('simple_fury_tap') ?? _keyed('simple_gauge_tap'),
          ),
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

  void _end() {
    if (_last) widget.signals.finished = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        // Under the title bar, between its icon rows' ends.
        // Before the fight the page has its own tags at the top and its Enter
        // button at the foot: the way out stands just above that button.
        final end = Positioned(
          bottom: MediaQuery.paddingOf(context).bottom + 96,
          left: 0,
          right: 0,
          child: Center(
            child: TextButton.icon(
              key: const Key('practice_end'),
              onPressed: _end,
              icon: const Icon(Icons.close),
              label: Text(tr(ref, 'practice_end')),
            ),
          ),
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
          final long = _step.until == null &&
              !_last &&
              top != null &&
              _linesBesideButtons(words, size.width) > 4;
          final pad0 = MediaQuery.paddingOf(context);
          final t0 = _target;
          final sheetLeavesPart = t0 == null ||
              top == null ||
              t0.bottom < top ||
              size.height - pad0.bottom - t0.bottom >= 140;
          final sheet = _step.sheet ||
              (_step.until == null &&
                  size.height < 700 &&
                  _target != null &&
                  top != null &&
                  // About the scene, or too long for the strip's free row.
                  (_target!.bottom < top || words.length > 110)) ||
              // A line to read that would run past four lines beside its
              // buttons (a narrow column): the sheet, on any phone, unless the
              // sheet would cover the part it speaks of (then the line puts
              // its buttons under the words).
              (long && sheetLeavesPart);
          // A sheet about the gauge opens under it, the gauge lit above.
          // Not when that leaves it too little room (a part low in the strip,
          // on a short phone): then it covers the strip, the words say where.
          if (sheet &&
              _target != null &&
              top != null &&
              _target!.top >= top - 1 &&
              size.height -
                      MediaQuery.paddingOf(context).bottom -
                      _target!.bottom >=
                  140) {
            top = _target!.bottom + 2;
          }
          Rect? local(Rect? r) => r?.shift(-origin);
          // The line over the page's "Your turn" word (hidden under it).
          final yourTurn = local(_globalOf(_keyed('simple_your_turn')));
          // A sheet never lies on the Fury row, the die or the button a step
          // names: it opens at the top of the scene, above the highest figure
          // or plate, when that leaves room for it.
          Rect? sheetRoom;
          if (sheet) {
            // Plates stand above their figures: the room ends above the highest.
            final highest = [
              for (final r in _sceneParts(platesOnly: true))
                r.shift(-origin).top,
            ].fold<double>(size.height, math.min);
            final room = Rect.fromLTRB(
              12,
              MediaQuery.paddingOf(context).top + 52,
              size.width - 12,
              highest - 8,
            );
            if (room.height >= 150) sheetRoom = room;
          }
          // A short phone: the line in the strip, so the foe's plate and the
          // figures stay readable. The places it may take, best first; it takes
          // the first its height fits in:
          // - the strip's free row under the dice and buttons;
          // - just under the part it points at, when that part reaches into
          //   the row from above (the die);
          // - over the strip's top rows, its foot just above the part and the
          //   die (the spells button stands in the free row; a taller strip,
          //   the Inker's and the Tracker's, leaves that row too thin).
          final row = local(_globalOf(_keyedType('FightDieRow')));
          final die = local(_pageRect('page.die'));
          final pad = MediaQuery.paddingOf(context);
          final t = _target;
          final rooms = <PracticeLineRoom>[];
          if (!sheet && size.height < 700 && row != null) {
            final left = 8.0, right = size.width - 8;
            final free = Rect.fromLTRB(
              left,
              row.bottom - 6,
              right,
              size.height - pad.bottom - 2,
            );
            if (t == null || !free.overlaps(t)) {
              rooms.add(PracticeLineRoom(free));
            } else if (t.center.dy < free.top) {
              rooms.add(
                PracticeLineRoom(
                  Rect.fromLTRB(left, t.bottom + 2, right, free.bottom),
                ),
              );
            }
            if (top != null) {
              var foot = die?.top ?? row.top;
              if (t != null && t.top >= top) foot = math.min(foot, t.top);
              // Its top may rise out of the strip to just under the lowest
              // figure or plate.
              final lowest = [
                for (final r in _sceneParts()) r.shift(-origin).bottom,
              ].where((b) => b <= top! + 2).fold<double>(0, math.max);
              rooms.add(
                PracticeLineRoom(
                  Rect.fromLTRB(
                    left,
                    math.min(top + 2, lowest + 2),
                    right,
                    foot - 4,
                  ),
                  foot: true,
                ),
              );
              // Else over the dice too, just above the part asked for, when
              // the step needs no die (the spells button).
              final needsDice = switch (_step.until) {
                PracticeUntil.rolled ||
                PracticeUntil.rerolled ||
                PracticeUntil.meterFull ||
                PracticeUntil.confirmed ||
                PracticeUntil.held =>
                  true,
                _ => false,
              };
              if (!needsDice && t != null && t.top >= top && t.top > foot) {
                rooms.add(
                  PracticeLineRoom(
                    Rect.fromLTRB(
                      left,
                      math.min(top + 2, lowest + 2),
                      right,
                      t.top - 4,
                    ),
                    foot: true,
                  ),
                );
              }
            }
            // Last, the top of the scene, its foot just above the highest plate
            // (it hides the "Your turn" word, as on a tall phone).
            final highest = [
              for (final r in _sceneParts()) r.shift(-origin).top,
            ].fold<double>(size.height, math.min);
            if (highest < size.height) {
              rooms.add(
                PracticeLineRoom(
                  Rect.fromLTRB(left, pad.top + 2, right, highest - 4),
                  foot: true,
                ),
              );
            }
          }
          final asksNext = !sheet && (_step.until == null || _last);
          // While Next is asked, the game's own red buttons are veiled grey.
          // The part the step lights stays red (the strike's Confirm).
          // Not at the last step: "Finish the dummy, or end the practice".
          final veils = asksNext && !_last
              ? [
                  for (final r in _redButtons())
                    if (t == null || !r.shift(-origin).overlaps(t))
                      r.shift(-origin),
                ]
              : const <Rect>[];
          return PracticeStripCoach(
            last: _last,
            lineTop: yourTurn?.top,
            lineRooms: rooms,
            stacked: long && !sheet,
            lineAvoid: [for (final r in _roundLines()) r.shift(-origin)],
            veils: veils,
            size: size,
            look: sheet ? PracticeStripLook.sheet : PracticeStripLook.line,
            sheetRoom: sheetRoom,
            stripTop: top,
            target: _target,
            title: _speakerName(),
            portrait: guidePortraitAsset(
              ref.watch(playerSessionProvider).alignmentLabel,
            ),
            text: tr(ref, _step.textKey),
            counter: _last
                ? ''
                : tr(ref, 'practice_counter')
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
                  ref.watch(playerSessionProvider).alignmentLabel,
                ),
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
      },
    );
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
