# The Marks page: less on it (real-code prototype, 384 wide)

The one question: **"What can I buy with my marks, and what do I wear?"**
Pictures: `marks-today.png` / `marks-new.png` (the four tabs), `marks-perks-open.png` (the Perks tab once every Unlock is bought).

| Element | Verdict | Why |
|---|---|---|
| Marks balance (paper panel) | KEEP | the number every decision reads |
| "Best floor 17 · 12 climbs, 2 won" | REMOVE | a record, not a decision (the end screen has "Best floor") |
| "Perks for this climb" box above the tabs | MOVE into the Perks tab | it was drawn on every tab and again as "Worn" in the list |
| Four tabs | KEEP, each with a gold number only when something there can be bought now | tells where to go without opening each |
| Unlocks: owned items | FOLD under "Owned · 3" | what is bought is not a choice; what can be bought comes first |
| Unlocks: group headings | KEEP | |
| Perks: sealed ("buy every Unlock to open") | KEEP the line, FOLD the eight greyed rows ("Perks · 8") | eight rows no tap can use |
| Perks: the hint sentence ("chosen at the door...") | REMOVE | said at the door too |
| Perks: open list | KEEP | the wear/buy decision |
| Looks: five identical rows + a note | SWATCH GRID (3 a line): swatch, name, price or state | the Ash trim explains itself on a tap, with a lock |
| Clans: "Unknown" on six cards | REMOVE (nothing until the clan is met) | |
| Clans: motto and "At rank 1: its people greet you" on every card | ON TAP (a message with the motto and the next rank's gift) | the same words six times |
| Clans: favour numbers | KEEP "0 / 10" under the bar | |

Already right: the paper balance panel, the Buy button's red when affordable, the owned/worn badges, the open Perks list.
Gain (page height at 384 wide, measured, today to new): Unlocks 711 to 435 dp, Perks (sealed) 598 to 335, Looks 599 to 375, Clans 1042 to 700.
Prototype branch `claude/ux-2-review-marks` (pictures only; the Marks tests are not re-pinned).

## Round 2 (the art review's points 14 and 16, the Manager's six)
Pictures replaced: `marks-new.png` (225 marks, the shop sealed), `marks-open.png` (every Unlock bought: Perks and Looks open, today next to new), `hero-snow.png` (the hero choice, today next to new). Branch `claude/ux-2-review-marks` @ 99aafdaad.
1. Perks wear a picture, 32 px at a whole number of device pixels (about 52 dp): purse = lucky coin, Deep pockets = big flask, Early word = court seal, Old friend = sword, Second wind = phoenix sigil (red heart-like orb), Keen eye = the dark eye disc (tower_ware_blood), Free hand = dice, Fourth card = card. All existing files; no new art. Not-yet-affordable ones are darkened.
2. Snow behind the content on this page and the hero choice (InkSnowBehind: the flakes are drawn under the page, as the fight and the end screen do).
3. Looks: with the shop sealed one gold line says so, as on Perks. The swatches show each trim's colour and pattern (moth eaten brown, stitch red seam, brass rails, bone knuckles, lamp glow). OPEN QUESTION: no screen draws a trim on the banner today (nothing reads progress.trim except this shop), so those looks are my drawing, not the game's; the banner must wear them or the tab sells nothing.
4. The slot box is gone; "Worn 1/1" says the limit above the list and "Worn" stays on the row.
5. Clans: two columns, the emblem at 76 dp, name, five rank pips; the bar and the favour only once favour is above 0 (a tap gives the motto and the next rank's gift).
6. One Buy button everywhere (Unlocks, Perks, Looks) with the price on it ("Buy · 40"); no plain-text price.
Guards: palette_test passes; qa_tower_keys_test fails on the new keys (a prototype: the real PR names them in a test); the Marks tests are not re-pinned.
