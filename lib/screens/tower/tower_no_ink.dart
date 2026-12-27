// The warning a die without a Mana face carries for a hero who casts
// (#1861): their spells are paid from the die's Mana faces, so a die with
// none pays none of them. Shown on an oath's die, on a die's card and under
// its "Fight with" button; never to a hero with no spell.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_rewards.dart' show towerDieHasInk;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../l10n/app_strings.dart';
import '../../theme/palette.dart' show ApolloTones, Palette;
import '../../theme/stitched_ink.dart' show inkProse;
import 'ink/ink_palette.dart' show inkBlack;

/// The line on a parchment card: a dark rust, 5:1 on the card's paper.
final Color towerNoInkOnPaper = Color(ApolloTones.fire[3]);

/// The line on any other ground (the floor's brick, a clan's colour): light
/// sand on a solid dark chip, 11:1 whatever is behind it.
const Color towerNoInkText = Palette.apolloSand;
const Color towerNoInkChip = inkBlack;

/// The line for die [dieId], or null when it has a Mana face or the hero
/// casts no spell.
String? towerNoInkLine(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  String dieId,
) {
  if (towerDieHasInk(dieId, data.dice)) return null;
  if (towerHeroOf(run, data).knownSpells.isEmpty) return null;
  return tr(ref, 'tower_die_no_ink');
}

/// The line on its dark chip, for a ground that is not a card's paper.
class TowerNoInkChip extends StatelessWidget {
  const TowerNoInkChip(this.text, {super.key, this.size = 11});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: towerNoInkChip,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(text, style: inkProse(size, towerNoInkText, height: 1.2)),
        ),
      );
}
