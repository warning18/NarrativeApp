# Abstract-print cards on the real reward page (pictures only, nothing released)

Local build, branch `claude/ux-2-549` (flag `towerPrintCardsOn`, off by default). Art's nine kept gestures:
ink circle / sweep / drop for gear (weapon / armour piece or shield / other), Hokusai arc / curl / moon / spray for skills and spells (a stable pick by card name),
Tonga planes / band for supplies, purse, dice (a stable pick by name). One table: `towerPrintGestureFor` in `lib/screens/tower/tower_print_card.dart`.
Rarity: 1 to 5 dots (common to legendary; the game has five levels), the existing smoky halo and an edge line in its tint (gold only for legendary).
Boards: 1 gear, 2 skills and spells, 3 supplies / purse / die, 4 rarities (common to legendary, plus a relic), 5 EN 360 with text x1.3 and long names (the card type does not scale; the page text does).

## Round 2 (v3-* files): shape = type, colour = rarity
Shapes by type (one table, `towerPrintShapes`): weapon ink circle, armour ink sweep, shield wave curl, charm wave moon, skill wave arc, spell wave spray, supplies ink drop, die Tonga planes, purse Tonga band.
Colour on the shape itself by rarity (common ink black, uncommon green, rare blue, epic violet, legendary gold), generated from Art's clean layers by `tool/gen_print_shapes.py`.
Hairline in the rarity colour, dots 1 to 5 inside it; a hard vellum outline round the item (no wash); skills show their emblem alone, spells their emblem or a round medallion; purse = number + PIÈCES; die = d6; supplies = icon + count; spells show their Mana.
Files: v3-1 a weapon in the five rarities; v3-2 the nine types in common; v3-3 real offers side by side (gear, skills, spells, loot, gamble); v3-3b side by side vs the fan vs today's thick halo; v3-4 EN 360, text x1.3, long names.
