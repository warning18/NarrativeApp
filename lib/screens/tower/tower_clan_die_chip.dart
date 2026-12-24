// What a clan gives and takes, in short words (the user's December call on the
// clan temple and the oath: the name, what you gain, what you give up and the
// clan die's faces with a tap, no long text). Looks only: the facts come from
// the Tower's tables (towerClanRipple, towerClanDieOf).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData;
import '../../l10n/app_strings.dart';
import '../../theme/motion.dart';
import '../../theme/stitched_ink.dart';
import '../../widgets/die_tile.dart';
import 'ink/ink_palette.dart';
import 'tower_face_disc.dart' show TowerFaceRow;
import 'tower_offer_view.dart' show towerDieName;

/// [dieId]'s faces from the dice table.
List<Map<String, dynamic>> towerDieFacesOf(TowerData data, String dieId) {
  final row = data.dice[dieId];
  return [
    if (row is Map)
      for (final f in (row['faces'] as List?) ?? const [])
        if (f is Map) Map<String, dynamic>.from(f),
  ];
}

/// "You gain" and its words as chips, each with an arrow up (green) or down
/// (red).
class TowerClanChips extends StatelessWidget {
  const TowerClanChips({
    super.key,
    required this.label,
    required this.words,
    required this.up,
    this.onPaper = false,
  });

  final String label;
  final List<String> words;
  final bool up;

  /// Drawn on the paper card (dark ink) rather than on the dark floor.
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final ink = onPaper ? inkOnPaper : inkPaper;
    final tone = up ? const Color(0xFF468232) : inkRed;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 74,
        child: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(label,
              style: inkProse(11, ink.withValues(alpha: .7), height: 1.2)),
        ),
      ),
      Expanded(
        child: Wrap(spacing: 4, runSpacing: 4, children: [
          for (final w in words)
            Container(
              padding: const EdgeInsets.fromLTRB(3, 1, 6, 1),
              decoration: BoxDecoration(
                  color: tone.withValues(alpha: onPaper ? .12 : .25),
                  border: Border.all(color: tone, width: 1),
                  borderRadius: BorderRadius.circular(3)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    size: 16, color: tone),
                Text(w,
                    style: inkProse(12, ink,
                        height: 1.2, weight: FontWeight.w700)),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

/// The clan's die as a chip, its name and a chevron; a tap opens a row of its
/// faces (each says what it is on a tap), another closes it.
class TowerClanDieChip extends ConsumerStatefulWidget {
  const TowerClanDieChip({
    super.key,
    required this.dieId,
    required this.data,
    required this.label,
    this.onPaper = false,
    this.size = 32,
    this.onOpen,
    this.external = false,
  });

  /// Told when the faces open or close.
  final ValueChanged<bool>? onOpen;

  /// The faces are drawn by the parent (full width, under a row of boxes),
  /// not under the chip.
  final bool external;

  final String dieId;
  final TowerData data;
  final String label;
  final bool onPaper;
  final double size;

  @override
  ConsumerState<TowerClanDieChip> createState() => _TowerClanDieChipState();
}

class _TowerClanDieChipState extends ConsumerState<TowerClanDieChip> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final faces = towerDieFacesOf(widget.data, widget.dieId);
    final ink = widget.onPaper ? inkOnPaper : inkPaper;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      InkWell(
        key: const Key('tower_clan_die_toggle'),
        onTap: () {
          setState(() => _open = !_open);
          widget.onOpen?.call(_open);
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
          decoration: BoxDecoration(
              border: Border.all(
                  color: widget.onPaper
                      ? inkOnPaper.withValues(alpha: .4)
                      : inkSlate),
              borderRadius: BorderRadius.circular(6)),
          child: Row(children: [
            DieTile(
                dieId: widget.dieId,
                faces: faces.length,
                size: widget.size,
                cutPaper: true),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.label,
                        style: inkProse(10, ink.withValues(alpha: .7),
                            height: 1.2)),
                    Text(towerDieName(ref, widget.dieId),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: inkDisplay(14, ink)),
                  ]),
            ),
            if (!widget.external)
              Text(tr(ref, 'tower_clan_die_faces'),
                  style: inkProse(11, ink.withValues(alpha: .7), height: 1.2)),
            AnimatedRotation(
                turns: _open ? .5 : 0,
                duration: Motion.fast,
                child: Icon(Icons.expand_more, size: 20, color: ink)),
          ]),
        ),
      ),
      AnimatedSize(
        duration: Motion.fast,
        alignment: Alignment.topCenter,
        child: _open && !widget.external
            ? Padding(
                key: const Key('tower_clan_die_faces'),
                padding: const EdgeInsets.only(top: 6),
                child: TowerFaceRow(
                    faces: faces, side: 26, alignment: WrapAlignment.center),
              )
            : const SizedBox(width: double.infinity),
      ),
    ]);
  }
}
