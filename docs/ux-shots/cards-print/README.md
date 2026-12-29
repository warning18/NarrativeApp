# Abstract-print cards on the real reward page (pictures only, nothing released)

Local build, branch `claude/ux-2-549` (flag `towerPrintCardsOn`, off by default). Art's nine kept gestures:
ink circle / sweep / drop for gear (weapon / armour piece or shield / other), Hokusai arc / curl / moon / spray for skills and spells (a stable pick by card name),
Tonga planes / band for supplies, purse, dice (a stable pick by name). One table: `towerPrintGestureFor` in `lib/screens/tower/tower_print_card.dart`.
Rarity: 1 to 5 dots (common to legendary; the game has five levels), the existing smoky halo and an edge line in its tint (gold only for legendary).
Boards: 1 gear, 2 skills and spells, 3 supplies / purse / die, 4 rarities (common to legendary, plus a relic), 5 EN 360 with text x1.3 and long names (the card type does not scale; the page text does).
