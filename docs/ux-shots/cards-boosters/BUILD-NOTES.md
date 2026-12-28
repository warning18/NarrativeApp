# Cards and boosters: notes to keep for the build (Manager, 28 Dec; no PR before the user chooses)

Direction: B for packs and cards (v2 boards). Clan packs: never shown (the temple stays), no more drawings.
1. B uncommon (copper) and epic (amber) still look alike: Art separates them in tone as well as studs.
2. At 360 and with larger text nothing is cut ("Torse" clipped, "DU NEANT" touching the panel).
3. A clan's skill card: first under the name = what the skill does (its number), then "Serment +2".
4. The set sign must stay fully inside the panel.
5. The lifted card's details box uses the iron frame of the other pop-ups, without repeating the name.
6. Cards that are only a picture ground (die, supplies, purse, hidden gamble card) go into the new family before the PR.
Also: better packet stays off until Core answers; element icons (8) and set sign by Art; tear follows the crimp (pt 4) and Take feedback < 0.5 s (pt 5) still to design.

## Better packet (Core's answer, 28 Dec)
- The three loot packets of a table share `pouch.tier` (ChestTier 0 wooden, 1 iron, 2 silver, 3 gold, 4 void), drawn before they show: the look is per TABLE.
- Plan (B only): tier 0-1 normal; 2 "better" (double gold cord, brass corners); 3-4 "best" (better + gilded stamp + gold crimp binding), apart by shape not only colour.
- Never on the gamble packet (no tier promise) nor on clan packs (no tier; `hasGift` only says a skill card is certain). No new text.
- Read the tier from `towerPouchesOf(run, data)[i].tier` (lib/data/tower/tower_pouch.dart).
