// The goblin's bench and its two shots as one layer of the fight page's stage
// (UX, 2.10.567): [GoblinBench] beside the hero, [GoblinMomentFx] over the
// stage, the tap's card and the long press's table. The page builds the
// data and the words; this only puts them on screen.
import 'package:flutter/material.dart';

import 'goblin_blow_clips.dart';
import 'goblin_machine_bench.dart';
import 'goblin_moment_fx.dart';

class GoblinBenchLayer extends StatefulWidget {
  const GoblinBenchLayer({
    super.key,
    required this.data,
    required this.trigger,
    required this.onTrigger,
    required this.left,
    required this.bottom,
    required this.hero,
    required this.foeAt,
    this.foesAt,
    required this.cardTitle,
    required this.nowRows,
    required this.tableTitle,
    required this.tableRows,
    required this.tableHeads,
    this.pipsBelow = true,
    this.buyLabel,
    this.onBuy,
    this.compact = false,
  });

  /// A short screen (see [GoblinBench.compact]).
  final bool compact;

  /// Spare Parts (the clan offer): the button's words, or null.
  final String? buyLabel;
  final VoidCallback? onBuy;

  final GoblinBenchData data;
  final String trigger;
  final VoidCallback onTrigger;

  /// The bench's box (its left and its bottom edge) in the stage, and the
  /// hero's middle.
  final double left, bottom;
  final Offset hero;

  /// The aimed foe's middle and feet now (stage coordinates), or null.
  final Offset? Function() foeAt;

  /// Every living foe's feet now (for a burst over them all).
  final List<Offset> Function()? foesAt;

  final String cardTitle, tableTitle;
  final List<GoblinBenchRow> Function() nowRows;
  final List<GoblinBenchRow> Function() tableRows;

  /// The table's column heads: parts, the figure, the risk.
  final (String, String, String) tableHeads;

  /// The squares go under the machine (always: a fixed row, the same on every
  /// screen).
  final bool pipsBelow;

  @override
  State<GoblinBenchLayer> createState() => _GoblinBenchLayerState();
}

class _GoblinBenchLayerState extends State<GoblinBenchLayer> {
  final GlobalKey _machine = GlobalKey();
  final GlobalKey<GoblinMomentFxState> _moment = GlobalKey();
  final ValueNotifier<bool> _playing = ValueNotifier(false);
  Offset? _foe;

  Rect? _anchor() {
    final box = _machine.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _card(Widget Function() card) {
    final a = _anchor();
    if (a != null) showGoblinBenchCard(context, a, card());
  }

  @override
  void dispose() {
    _playing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return LayoutBuilder(builder: (context, c) {
      final pic = GoblinBench.pictureFor(context, widget.compact);
      final drop =
          GoblinBench.dropOf(widget.compact, GoblinBench.growOf(context));
      final tail = GoblinBench.tailOf(widget.compact);
      final benchTop = c.maxHeight - widget.bottom - (pic + 14 + drop + tail);
      final foot =
          Offset(widget.left + pic / 2, benchTop + 14 + drop + pic - 4);
      // A tap anywhere ends the moment at once (it reaches what is under it).
      return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _moment.currentState?.skip(),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
                child: GoblinMomentFx(
                    key: _moment,
                    playing: _playing,
                    shotSerial: d.shotSerial,
                    backfired: d.lastBackfired,
                    picture:
                        'assets/visuals/goblin_weapons/${d.weaponId}_${d.shotParts.clamp(1, 7)}.png',
                    bench: foot,
                    hero: widget.hero,
                    foe: _foe ?? widget.foeAt(),
                    clip: goblinBlowClipOf(d.weaponId),
                    backfireClip: goblinBackfireClipOf(d.shotParts),
                    benchScale: pic / 96,
                    ownFirstFrame: d.weaponId != 'boom_hammer',
                    parts: d.shotParts,
                    foes: widget.foesAt?.call() ?? const [])),
            // While a shot plays the page takes every tap: the tap that skips it
            // presses nothing under it (it used to open a foe's panel).
            Positioned.fill(
                child: ValueListenableBuilder<bool>(
                    valueListenable: _playing,
                    builder: (context, playing, _) => playing
                        ? GestureDetector(
                            key: const Key('goblin_moment_barrier'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () {})
                        : const SizedBox.shrink())),
            Positioned(
                left: widget.left,
                bottom: widget.bottom,
                child: GoblinBench(
                    data: d,
                    trigger: widget.trigger,
                    pipsBelow: widget.pipsBelow,
                    buyLabel: widget.buyLabel,
                    onBuy: widget.onBuy,
                    compact: widget.compact,
                    machineKey: _machine,
                    onTrigger: () {
                      // The foe it lands on is where the aimed one stands now.
                      _foe = widget.foeAt();
                      widget.onTrigger();
                    },
                    onTap: () => _card(() => GoblinBenchCard(
                        title: widget.cardTitle, rows: widget.nowRows())),
                    onLongPress: () => _card(() => GoblinBenchCard(
                        title: widget.tableTitle,
                        heads: widget.tableHeads,
                        rows: widget.tableRows())))),
          ]));
    });
  }
}
