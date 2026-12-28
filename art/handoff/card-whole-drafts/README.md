# Whole-card drafts (draft only, nothing in assets/)

Blank cards (no text, no picture), 104x172, Apollo palette. Window and lower panel are flat and empty for UX-2's content.

## What is PixelLab's and what is code
- **PixelLab (bases, `bases/`)**: the whole painted card object (frame, picture window, name band/panel, corner plates, rivets, wear) from text only, 104x172, forced Apollo palette. Three ideas: `leather` (leather bound, riveted corner plates), `parchment` (illuminated page in carved wood), `plate` (stamped iron plate on cloth). All three held; parchment is kept as a third idea, not tiered.
- **Code (`tiers/`, `tiersC.py`)**: the cream backdrop made transparent, the rarity layer: common = base, rare = silver corner plates + silver line round the window + 3 pips, legendary = gold corner plates + gold line + 5 pips + a small gold crown above the top edge (+7 px, so the legendary card is 179 px tall). Pips 1/3/5 are the count mark; uncommon/epic would be 2/4 with copper / violet the same way.
- PixelLab could NOT make the tiers itself: 6 tier prompts at strength 300 and 2 at 100 (plus crown, gold, silver in the prompt) gave the same card, or only a changed wear pattern. So rarity is code on top of the PixelLab base.

## Cost
Cap 28 for this batch. Used 11: 3 ideas (seed 1) + 6 tiers (strength 300, no visible change) + 2 tries (strength 100). 17 left. Rows are in `art/pixellab-cards-boosters/jobsC.json`.
Prompts: `genC.py` (ideas) and `genC2.py` (tiers); fetch with `fetchC.py`.

## Honest notes
- Leather window is landscape, plate window is nearly square; neither matches UX-2's picture window yet, the window could be made portrait in a second pass.
- Rare is silver here (rarity rule: rare was blue in the earlier B frames; UX asked silver-ice).
- Boards: `docs/art/boards/card-whole-drafts.png` (leather x3, plate x3), `card-whole-bases.png` (three ideas).
