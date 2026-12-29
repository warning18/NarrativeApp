// Vica's one line (the user's yes of 26 December, in place of the parchment
// bubble with a green "Got it"): an iron frame with her portrait at whole
// pixels and ONE short sentence; a tap anywhere closes it, and that tap does
// nothing else on the page under it. A thin gold ring marks what it names,
// the page is not dimmed. A tap on the ringed thing does what the line tells
// the player to do, in ONE tap, and reads the line away; a tap anywhere else
// only closes it.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../widgets/ink_popup.dart';
import 'ink/ink_palette.dart' show inkGold;

/// The line, [text] beside [portrait] (a guidePortraitAsset), set where [top]
/// or the foot of the page leaves room: it never sits on the floor's main
/// button, the hero, the foes or the die. [onClose] runs on the tap anywhere.
class TowerVicaLine extends StatelessWidget {
  const TowerVicaLine({
    super.key,
    required this.text,
    required this.portrait,
    required this.onClose,
    this.top,
    this.bottom,
    this.left = 12,
    this.ring,
    this.through = const [],
  });

  final String text;
  final String portrait;
  final VoidCallback onClose;

  /// Distance from the top (or, with [bottom], from the foot) of the page.
  final double? top, bottom;

  /// Where the line starts on the left (the cards' page keeps the ladder's
  /// foot clear).
  final double left;

  /// What the line names, in the page's coordinates: a thin gold ring round
  /// it, the page not dimmed.
  final Rect? ring;

  /// The floor's main buttons (the flag): a tap on one goes through to it,
  /// whatever the line says, and reads the line away with it ("a notice
  /// never swallows the tap of a floor's main button").
  final List<Rect> through;

  Widget _barrier(Rect r, {Key? key}) => Positioned.fromRect(
        rect: r,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onClose,
          child: const SizedBox.expand(),
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, box) {
            final all = Offset.zero & box.biggest;
            // Kept inside the page, so a ring on an edge never makes a box of
            // negative size.
            final hole = ring?.inflate(3).intersect(all);
            return Stack(
              children: [
                // The tap that closes is taken here: the page never sees it,
                // except on the main buttons.
                _Holes(
                  holes: [for (final t in through) t.intersect(all)],
                  child: Stack(
                    children: [
                      if (hole == null)
                        _barrier(all, key: const Key('tower_vica_line_tap'))
                      else ...[
                        _barrier(
                          Rect.fromLTRB(0, 0, all.width, hole.top),
                          key: const Key('tower_vica_line_tap'),
                        ),
                        _barrier(
                          Rect.fromLTRB(0, hole.bottom, all.width, all.height),
                        ),
                        _barrier(
                          Rect.fromLTRB(0, hole.top, hole.left, hole.bottom),
                        ),
                        _barrier(
                          Rect.fromLTRB(
                            hole.right,
                            hole.top,
                            all.width,
                            hole.bottom,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                for (final t in through)
                  Positioned.fromRect(
                    rect: t,
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerUp: (_) => onClose(),
                      child: const IgnorePointer(child: SizedBox.expand()),
                    ),
                  ),
                if (ring != null)
                  Positioned.fromRect(
                    rect: ring!.inflate(3),
                    // The tap goes through to the thing (it does what the line
                    // says) and the line reads away with it.
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerUp: (_) => onClose(),
                      child: IgnorePointer(
                        child: DecoratedBox(
                          key: const Key('tower_vica_line_ring'),
                          decoration: BoxDecoration(
                            border: Border.all(color: inkGold, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: left,
                  right: 12,
                  top: top,
                  bottom: bottom,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClose,
                    child: InkPopupNotice(
                      pad: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                      // One flat fill under the portrait and the words.
                      child: ColoredBox(
                        color: inkPopupFill,
                        child: Row(
                          children: [
                            Image.asset(
                              portrait,
                              key: const Key('tower_vica_line_portrait'),
                              // Whole pixels: the 64 px picture at one dp a pixel.
                              width: 64,
                              height: 64,
                              filterQuality: FilterQuality.none,
                              isAntiAlias: false,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                text,
                                key: const Key('tower_vica_line_text'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: inkPopupText, height: 1.25),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
}

/// Lets a touch inside any of [holes] fall through to what lies under.
class _Holes extends SingleChildRenderObjectWidget {
  const _Holes({required this.holes, super.child});
  final List<Rect> holes;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHoles(holes);

  @override
  void updateRenderObject(BuildContext context, _RenderHoles r) =>
      r.holes = holes;
}

class _RenderHoles extends RenderProxyBox {
  _RenderHoles(this.holes);
  List<Rect> holes;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    for (final h in holes) {
      if (h.contains(position)) return false;
    }
    return super.hitTest(result, position: position);
  }
}
