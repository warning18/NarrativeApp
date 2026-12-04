# Tower: clear numbers and danger (v2.10.144), pictures at 360

From the Player's playtest (`docs/playtest/tower-fun-2026-12.md`, Clarity 2/5).
Pictures in `docs/ux-shots/round-numbers/` (real 360 screens; the "after" parts
are drawn on them).

1. **Gear numbers on the card** (`gear-numbers-360.png`). Today a gear card is a
   name and "GEAR" over a blank body; the numbers show only after Take in the
   equip dialog. After: the card in hand shows the same chips as that dialog
   (ATK 2 +1, Water Dmg 2 +2, Earth Dmg 0 −1: green for better, red for worse)
   against the worn piece, with "vs your Oakwood Staff" under it. On the fanned
   table (cards overlapping) only the lit card shows them; the equip dialog
   after Take is unchanged. A gear card with no piece worn shows plain numbers.
2. **The Trial door shows its fail** (`trial-door-360.png`). Today the door says
   "STR check, 90%. Pass: a finer chest above." and the fail appears only after
   the fight ("fall to floor 3"). After: the door adds a red "Fail: fall to
   floor 3" and a grey "A setback · 1 left this climb" under the pass line.
   The Rest and Bargain doors keep their size.
3. **The wind-up warning outside the fight** (`windup-landing-360.png`). The
   fight's big locked icon is in the foe-dice B pictures (B8). On the floor
   landing the foe card now carries a red plate "Can wind up: −18" when the
   foe's die has a Windup face (Perception allowing it), so a 24-HP hero is
   warned before the first round. Needs Core: the foe's windup damage for the
   landing (from enemyDieFacesOf).
4. **The "×3" badge** on foe names (the Player's note): not drawn; ask Core what
   it means (the affix count?) and give it a word ("3 affixes") before any
   picture.

**Gear icon (the user's addition, 4 Dec):** the card in hand shows the piece's own icon (the item icon of the equip dialog's NEW box) beside "GEAR · weapon", and the worn piece's small icon by "vs your Oakwood Staff" (picture redrawn).
