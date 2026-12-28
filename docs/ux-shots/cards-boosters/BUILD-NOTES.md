# Cards and boosters: notes to keep for the build (Manager, 28 Dec; no PR before the user chooses)

Direction: B for packs and cards (v2 boards). Clan packs: never shown (the temple stays), no more drawings.
1. B uncommon (copper) and epic (amber) still look alike: Art separates them in tone as well as studs.
2. At 360 and with larger text nothing is cut ("Torse" clipped, "DU NEANT" touching the panel).
3. A clan's skill card: first under the name = what the skill does (its number), then "Serment +2".
4. The set sign must stay fully inside the panel.
5. The lifted card's details box uses the iron frame of the other pop-ups, without repeating the name.
6. Cards that are only a picture ground (die, supplies, purse, hidden gamble card) go into the new family before the PR.
Also: better packet stays off until Core answers; element icons (8) and set sign by Art; tear follows the crimp (pt 4) and Take feedback < 0.5 s (pt 5) still to design.

## Better packet (Core's answer, 28 Dec; Manager's decisions)
- A pack shows the tier ITS OWN cards are really dealt at (pure function packet -> tier from Core, null for gamble and clan packs); never the table's tier.
- TWO looks only: normal and better (B: double gold cord + brass corners). Better must stay an event: threshold set so it shows on about one table in four or fewer (Core gives the tier frequencies).
- No new text. Never on the gamble pack.
- Cards: epic frame must be below the legendary at first glance. Rank-up card: the "->" is a missing glyph in the app font: use a drawn pixel arrow icon (Art).

## UX-3 player test (28 Dec, on boards v3)
- Packets: B (sacks read as packs, differ by silhouette without colour). Keep the seal idea and the gamble "?".
- Rarity without colour fails in B (tiers do not climb in grey) and A (1/2, 3/4 alike at 96 dp): add a COUNT MARK, 1-5 identical pips on the top edge; ornaments stay as flavour. Frames: violet epic, gold only for the legendary (Manager).
- Clan-gift face must say the clan: bottom line "Marais · Serment +2"; the skill's number stays first.
- Element icons are tiny at 96 dp: draw them larger (about 12 dp) on the key line.
- Larger text at 360: slot word on its own line or the row layout, never cut ("Torse").
- Keep: three whole cards at 360 and 384, clan colour grounds.

## Better packet: Core's tier numbers (28 Dec)
- Core: `towerPouchDealtTierOf(run, pouch)` (claude/core-541 @0c1bb7ce, lib/data/tower/tower_pouch.dart) = the tier the pack's cards are really dealt at (null for gamble and clan).
- Tower: no table is below Silver, Void is 55-93% of tables: no fixed tier makes "better" an event. Descent: Gold or better (Gear, Supplies) or Silver or better (warrior's Gear, Purse) is about 1 table in 5.
- UX-2 recommendation (awaiting the Manager's call): the "better" look in the Descent only, plain packs in the Tower.

## DECISION (Manager, 28 Dec): the "better" pack is Descent-only
- Tower: packs stay plain. Descent: the better look when the pack's own dealt tier (`towerPouchDealtTierOf`) is Gold or better. ONE threshold for every pack (no lower bar for the warrior's gear or the purse), so the seal always means the same.
- Never on the gamble pack or clan packs (null tier). No new text. No build before the user's yes.
