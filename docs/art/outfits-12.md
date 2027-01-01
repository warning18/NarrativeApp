# The 12 other characters: one outfit line each (free study, nothing bought)
Goblin, Naga, troll x Drawer (mage), Inker (rogue), Kindler (cleric), Tracker (ranger). The Carver (warrior) is done.
Rules for all: no weapon, nothing in the hands; face and body untouched, only the garment changes; horns, antlers and goggles stay visible (a hood goes behind them); the Naga wears it on the torso (no legs); the troll's is scaled to its build, bare arms where it will not fit.
Main colours are the starter icons' (steel blue, ember orange, green); brown is second.

| calling | one colour | one silhouette piece | at 50 px |
|---|---|---|---|
| Drawer (mage, draws with ink) | deep indigo/violet | long open robe, ink-stained cuffs, a small ink pot and a rolled scroll at the belt, no metal | the long robe skirt |
| Inker (rogue) | steel blue (about #466082) over charcoal, brown second | pointed hood up, short cloak to the hip | the hood (the only hooded calling) |
| Kindler (cleric) | ember orange and gold | long front tabard with a gold stripe, high collar | the vertical stripe |
| Tracker (ranger) | moss green (about #467846), brown second | short cape on one shoulder, diagonal chest strap, head bare | slanted shoulder line and the strap |

## Test prompt, goblin Drawer (route A, `edit_image_pro_flash`, 5 gens, one image)
Image: the finished goblin front (`warriors-stills/goblin8/native64/goblin_olive_64_south.png`). Prompt: "Same goblin, same face, same body, same pixels. Change only the clothes: a long open robe in deep indigo violet reaching below the knees, ink-stained cuffs, a small ink pot and a rolled scroll hanging at the belt, no metal, nothing in the hands. Keep the pixel art style and the outline." If the face or body drifts, route B (16 candidates, 10 gens) with the goblin as labelled reference and its style as style image.
Price of the test: A 5; views 1 and six clips 6 after it (12 in all).

## Kindler redraw as a real garment (proposal, 5 gens each = 15; nothing bought)
Source: the finished front of each creature (the Carver still). Common end: "Hood lowered, hair, antlers and horns fully visible, keep the head unchanged. Nothing in the hands, no metal. The clothes are never the colour of the skin. Keep the pixel art style and the outline."
- Goblin: "Same goblin, same face, same ears, same hair, same goggles, same body and height, same pixels. Change only the clothes: a short ember orange mantle over both shoulders with a high gold collar, and a long open coat in the same ember orange reaching the knees, worn over the body with sleeves to the wrists, a gold stripe down the front, a dark belt, the legs and feet as before." + common end.
- Naga: "Same naga, same face, same antlers, same crest, same scaled body and coiled tail, same height, same pixels. The clothes go on the torso only, down to the top of the coil: a short ember orange mantle over both shoulders with a high gold collar, and a long open coat in the same ember orange ending at the top of the coil, sleeves to the wrists, a gold stripe down the front; the coil is unchanged." + common end.
- Troll: "Same troll, same face, same nose, same pointed ears, same curved horns, same dreadlocks, same body and height, same pixels. Change only the clothes: an ember orange mantle over both shoulders with a high gold collar, and a long open coat in the same ember orange to the knees with short sleeves to the elbows so the bare forearms and hands stay visible, a gold stripe down the front, the trousers and feet as before." + common end.

## Kindler redrawn as a real garment (done, 15 gens, 1073.75 -> 1058.75, no retry)
Files `warriors-outfits/<creature>_kindler.png` (finished), `_kindler2_raw.png` (model), `_kindler_flag.png` (the first flag version, kept aside). Heads put back from the stills pixel for pixel; the 25 to 30 pixels of collar and mantle that rise into the ear rows on the Naga and troll are kept from the edit.

## Quote for the views and clips of the 12 (nothing bought)
Per character: views = create_character v3 with the finished front as reference = 1.0 (receipts of the troll and the Naga; the balance page also lists a sprite import of 0.25 among the small steps, so I will read the balance before and after the first one: worst case 1.25); clips = 6 x 1 (pixminimax, 8 frames, one direction: receipts of 12 clips). 12 characters x 7 = **84**, worst case 87 with an import fee on each. Optional: one redo per character = up to +12 (not included; I ask before any).
How the backs stay right: a view is drawn by the model from the front, so a coat, cape or cowl gets an invented back. So (1) buy the 8 views; (2) check all 8 and repair by hand before any clip: the back of each garment is the same colour with the front's stripe, strap or trim removed (Kindler: ember coat, no stripe on the back; Tracker: the strap crosses the other way, the cape on the same shoulder; Inker: charcoal cowl, no blue edge lost; mage: plain violet robe, the belt pot and scroll on the same side); heads, horns, antlers and dreadlocks pasted from the approved views (the seven approved back heads); (3) save each repaired view back with save_to_asset (free, with an undo); (4) only then buy the six clips, which start from those saved rotations, so the clip's back, side and front are the repaired ones. Clips of garments that flap (cape, coat) can wobble; I read each clip, and fix the row alignment free.
