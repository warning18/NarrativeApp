// The direct path's marks (2.10.522, the user's board of 26 December): the
// fire's banner opens the fight itself, and what the pre-battle page asked is
// asked on the fight page before its first roll. The die's swap mark opens a
// short sheet of the hero's dice; the rule that the foes strike first is one
// small dark tag with its icon, on the fire and in the fight, in the same
// words.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_skill_face.dart' show towerDieAssignmentsOf;
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../theme/icon_sizes.dart';
import 'ink/ink_palette.dart';
import 'tower_bastion_view.dart' show towerBastionKitOf, towerFacesAsRolled;
import 'tower_face_disc.dart' show TowerFaceRow;
import 'tower_offer_view.dart' show towerDieName;

/// One small dark tag with its icon: a rule nothing else on the page tells
/// (the foes strike first). The same on the fire and in the fight.
class TowerRuleTag extends StatelessWidget {
  const TowerRuleTag(
    this.words, {
    super.key,
    this.icon = Icons.flash_on,
    this.small = false,
  });

  final String words;
  final IconData icon;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
        decoration: BoxDecoration(
          color: inkBlack.withValues(alpha: 0.78),
          border: Border.all(color: inkSlate),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: IconSize.inline, color: inkPaper),
            const SizedBox(width: 4),
            Flexible(child: Text(words, style: inkProse(11, inkPaper))),
          ],
        ),
      );
}

/// The die's swap mark on the fight page before its first roll: a tap opens
/// the hero's dice ([TowerDiePickSheet]).
class TowerDieSwapMark extends StatelessWidget {
  const TowerDieSwapMark({super.key, required this.label, required this.onTap});

  /// What a screen reader says of it.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          key: const Key('tower_die_swap'),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          // 32 dp to tap, a 22 dp disc drawn.
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: inkBlack,
                  border: Border.all(color: inkGold, width: 1.5),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.swap_horiz,
                  size: IconSize.s16,
                  color: inkGold,
                ),
              ),
            ),
          ),
        ),
      );
}

/// One die the hero may fight with: its id, name and faces as they roll.
typedef TowerDieChoice = ({
  String id,
  String name,
  List<Map<String, dynamic>> faces,
  Map<String, String> assigned,
});

/// The dice of [run]'s hero, in the order the bag lists them, each with its
/// faces as the fight rolls them (the picks that hold, a Carver's kit).
List<TowerDieChoice> towerDieChoicesOf(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
) {
  final hero = towerHeroOf(run, data);
  return [
    for (final id in hero.ownedDice.keys)
      () {
        final assigned = id == hero.diceId
            ? hero.diceSkillAssignments
            : towerDieAssignmentsOf(run, data, id);
        return (
          id: id,
          name: towerDieName(ref, id),
          faces: towerFacesAsRolled(
            hero.ownedDice[id] ?? const [],
            assigned,
            towerBastionKitOf(run, hero),
          ),
          assigned: assigned,
        );
      }(),
  ];
}

/// The hero's dice in a short sheet at the foot of the fight page: one row
/// of 40 dp a die (its name, its faces on one line), the die in play in
/// gold. Tall as [maxHeight] at most (the hero and his bar stay in sight
/// above it); the rows scroll when they need more.
class TowerDiePickSheet extends StatelessWidget {
  const TowerDiePickSheet({
    super.key,
    required this.title,
    required this.dice,
    required this.current,
    required this.onPick,
    required this.maxHeight,
  });

  final String title;
  final List<TowerDieChoice> dice;
  final String current;
  final ValueChanged<String> onPick;
  final double maxHeight;

  static const rowHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context).bottom;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        key: const Key('tower_die_pick'),
        padding: EdgeInsets.fromLTRB(12, 10, 12, 8 + pad),
        decoration: const BoxDecoration(
          color: inkDeep,
          border: Border(top: BorderSide(color: inkGold, width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: inkDisplay(14, inkPaper)),
            const SizedBox(height: 6),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final d in dice)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _row(d),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(TowerDieChoice d) {
    final inPlay = d.id == current;
    return Semantics(
      button: true,
      selected: inPlay,
      child: GestureDetector(
        key: Key('tower_die_pick_${d.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(d.id),
        child: Container(
          height: rowHeight,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: inkBlack,
            border: Border.all(color: inPlay ? inkGold : inkSlate, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                // On one line, smaller when long (the manager).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    d.name,
                    maxLines: 1,
                    style: inkProse(12, inkPaper).copyWith(height: 1.1),
                  ),
                ),
              ),
              // Clear of the first face (the manager: the name touched it).
              const SizedBox(width: 8),
              // The whole row picks the die: its faces take no tap of their
              // own (their tooltips are the bag's).
              Expanded(
                child: IgnorePointer(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: TowerFaceRow(
                      faces: d.faces,
                      side: 28,
                      compact: true,
                      assigned: d.assigned,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 22,
                child: inPlay
                    ? const Icon(
                        Icons.check,
                        color: inkGold,
                        size: IconSize.s16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
