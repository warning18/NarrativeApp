# Cards and boosters: two directions, samples v2 (Art -> UX-2, user request 28 Dec; the Manager's notes applied). NOT in assets/; the user chooses first.
Boards: `docs/art/boards/cards-boosters-packets.png`, `cards-boosters-frames.png`.
**Packets** (`packets/A`, `packets/B`, `packets/better`; 46 wide: closed 46x88 / clan 46x102, open 46x146 / 46x160, transparent, hard alpha; open shows the real card backs rising):
- A = today's sealed letter, richer, now in WARM tints per kind (cream, cream, darker tan), ribbon and seal in the kind's colour, bigger seal, stitched border, reinforced corners (gear, supplies, clan crows).
- B = a medieval pack, four clearly different materials: dark leather (gear), pale linen with a green cord (supplies), deep red velvet with a gold cord (purse), charcoal cloth with iron straps and a belt band (clan crows: the belt fills the stripe under the crimp). ONE LIGHT stamped emblem on a darker pressed disc on each. Cracked: the tear runs down the pleats of the crimp, the cord cut; open: the mouth torn along the pleats, the crimp folded down at the sides, cards rising. `packet_B_gear_open_painted.png` is the hand-painted open pack (PixelLab image-to-image from the code open pack).
- "Better packet" (richer closure, gear sample, both directions): A = gold ribbon + gilded seal + gilded edge; B = double gold cord, a gold seal at the knot, brass corner caps. Code. When the rule says a floor guarantees better cards, use these; the other kinds get the same treatment by the same recolour (0 gens).
**Frames** (`frames/frame_<A|B>_<common|rare|legendary>.png`, 104x172, transparent centre, 11 px border, thicker bottom, WARM metals so the parchment panels and ink grounds of today's cards stay inside): rarity shows in the silhouette: A common dark iron with a parchment line and notched corners / rare bronze with round corner bosses (gems) and a medallion top and bottom / legendary gold with a crest top and bottom, crown corners and finials. B common iron + leather, cut corners / rare bronze with square corner plates and 8 studs / legendary gold inlay, 20 studs, a five-tooth crown with one broken tooth. Code (hand-pixelled ornaments).
**Gens used: 10 of 24 (14 left).** gearB 3 (pack: seed 1 st 110 kept), materials 3 (supplies, purse, crows, seed 1 st 100, kept as the bodies), gear open 2 (seed 2 st 150 kept), frame polish 2 (A rare and A legendary img2img: the rare filled the centre with noise, the legendary changed little: neither used; the frames are drawn by code).
**Firm cost, full set per direction:** packets 11 kinds x 3 states (+ better): A 0 more gens (recolour and stamp swaps of the existing letter); B 0 more gens (the four bodies exist; the other kinds are palette maps + the kind's emblem), optional hand-painted open pack for the other three materials: 3. Frames 5 rarities x normal and dim: 0 gens (code); optional hand polish of the crest and medallions: 4 to 6.

## v3 (Manager's last notes, 28 Dec)
- Clan packs (`packets/B/packet_B_clan_<id>_<state>.png`, all six, 46x102 / 46x160): rebuilt on the gear pack's simple shape, ONE plain fold above the emblem (no double arch), each clan its own cloth tone (crows charcoal-purple, mire green, dominion blue, vigil slate, compact copper, penitents red-gold), a light stamped clan emblem. Shown: crows and mire.
- Frames (`frames/frame_<A|B>_<common|uncommon|rare|epic|legendary>.png`): all FIVE tiers. One neutral dark warm iron body; today's rarity colours (grey, copper, silver-ice, amber, white-gold) are the ACCENT on shapes that grow: A plain / copper corner caps / silver bosses + medallion / amber corner plates + medallions / white-gold crest + crown corners; B the rarity colour as the inlay, studs 0 / 4 / 8 / 14 / 20, and a five-tooth crown with a broken tooth for legendary.
- "Better packet" B: the gold seal is bigger (radius 8 for 5) and the brass corners are bigger and brighter (10 px), readable at 1x.
Gens: still 10 of 24 (v3 is code).

## v4 (UX-2's request for a fair A vs B on the real pages, 28 Dec)
- A now also has purse (loot page: gear / supplies / purse) and the clans crows, dominion, mire, penitents, 3 states each (`packets/A/packet_A_<kind>_<state>.png`; the clan page shows Domaine / Marais / Pénitents).
- "Better" packets for gear, supplies and purse in both directions (`packets/better/packet_<A|B>_<kind>_better_<state>.png`): A gold ribbon + gilded seal + gilded edge; B double gold cord, gold seal, brass corners.
- Frame tiers by rarity name: common = grey, uncommon = copper, rare = silver-ice, epic = amber, legendary = white-gold (the accent colour; the shapes grow with the tier). Files `frames/frame_<A|B>_<tier>.png`.
Gens: still 10 of 24 (code).

## v5: B packets by chest tier (loot packets of a table share a chest tier, known before opening; never on gamble or clan packs)
- NORMAL (wooden, iron) = `packets/B/packet_B_<gear|supplies|purse>_<state>.png` (today's B).
- BETTER (silver) = `packets/better/packet_B_<kind>_better_<state>.png`: double gold cord, gold seal at the knot, brass corners.
- BEST (gold, void) = `packets/best/packet_B_<kind>_best_<state>.png`: the better set plus a gilded stamp with a dotted gold rim, a gold crimp binding (a broad band and a thin one on the gathered top) and a hanging swallow-tailed gold wax tag at the knot. Apart from better at 1x by SHAPE (the double band and the hanging tag), not only the gold. 0 gens (code, `better.py best`).

## v6 (28 Dec): only two packet looks, normal and better (the "best" set is dropped; `packets/best/` is kept but unused). B epic lowered (four corner plates and a small three-point crest only: no side or bottom medallions); legendary raised (a tall jewelled centre crest, taller teeth, crown corners at the bottom).

## v7 — count mark on the B frames (0 gens)
Top edge, centred: 1 to 5 identical pips (4x6 px, 2 px apart), common 1 … legendary 5; dark metal with the tier inlay.
Epic accent is now violet/pink, legendary gold with the crest above the count mark (legendary frame is 176 px tall, 4 px more than the others; the body shifts down 4).
Grey check (mean lightness of the frame pixels): 55.9 < 62.0 < 76.3 < 86.1 < 100.4, so the order climbs with no twins.

### v7b — calmer B frames (0 gens)
Side and corner studs removed on every tier (the pips replace them). Rare is silver-ice again, epic is violet enamel with dark corner plates, legendary gold with the crown above the edge.
Grey contact sheet: `docs/art/boards/cards-frames-b-count-grey.png` (colour row above, grey row below). Mean lightness: common 55.9, uncommon 62.2, epic ~65, rare 89, legendary 103: silver is the brightest of the first four, epic is darker than silver and below the gold; the pip count tells each tier apart.

### v7c — colours (0 gens)
Epic is dark violet enamel (Apollo purples 402751/7A367B/A23E8C, no pink) with dark-metal plates; rare is silver-ice (577277/A8B5B2/C7CFCC/EBEDE9, no blue). Mean lightness: common 55.9, uncommon 62.2, epic 55.8, rare 89.1, legendary 102.9 (epic is darker than silver and below the gold; the pips separate epic from common).

## v8 — gamble pack and painted open packs (for UX-2's build)
- `packets/B/packet_B_gamble_<closed|cracked|open>.png` (46x88 / 46x88 / 46x146): very dark plum-black cloth, red band and cord, a red "?" on a dark pressed disc. Its own material, never a better version. Material from 1 gen (`B_gamble_0_s1`, init the leather pack, strength 100), shape and recolour by `deriveB2.py`.
- `packets/B/packet_B_<supplies|purse|gamble>_open_painted.png` (46x146): 3 gens (genB4.py, init the code open pack, strength 150, seed 2). PixelLab lost the stamps (blob, mushroom), so the disc is the code stamp put back by code; the rest (cloth, cord, flaps) is PixelLab's.
- Alignment: closed and cracked are the same 46x88 with the same body, the open pack is 46x146 with the same bottom edge (bottom-align them). The cracked tear follows the crimp zig-zag.
- Gens: 4 (1 gamble material + 3 painted open packs), outside the 28 of the cards.

## v9 — open purse and gamble match their closed pack (by hand, 0 gens)
The painted open purse and gamble are withdrawn: the open pack of purse and gamble is now the closed one torn (same cloth, cord and disc; `packet_B_<purse|gamble>_open.png`). The plain purse has no gold any more (cord C09473, pouch stamp cream E7D5B3); gold stays only on the better pack (`packets/better/packet_B_purse_better_*.png`, rebuilt on the new base). The painted open supplies is kept.
