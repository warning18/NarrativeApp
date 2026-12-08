# Tower sudden-event vignettes redrawn in the original ink style (6 Dec 2026)

The user: "keep the original style, improve the quality though". The six vignettes of the Tower's event cards (UX #1492), now all in the original ink style: cream paper, black and navy flat shapes, one red. Palette of the originals (forced): cream E7E1CD, shade C9C2A6, ink 090A14, navy 28283A, red A53030.
Size **192×128** (the originals were 96×64 shown at ×2, so UX draws these at ×1 in the same frame). Files `art/pixellab-events/handoff/event_{setback,rival,shortcut,parley,merchant,bargain}.png`. Sheet old vs new: `docs/art/boards/event-vignettes-old-new.png` (the three grey stone rooms of parley, merchant and bargain are the UX sheet's, not in the repo, so their 'old' slot is empty).

**Cost: 8 of the cap 12 gens** (`create_image_pixflux`, 192×128, 5 colours forced, seed 1101; retries seed 1111): 6 first pass, then 2 retries (setback and shortcut).
| Event | Subject | How |
|---|---|---|
| setback | a black brick stair with a thick red arrow pointing down onto it | PixelLab (retry 1, whose arrow pointed UP); **the arrow is redrawn by code pointing down** |
| rival | two crossed curved swords over a red disc | PixelLab, first try |
| shortcut | a tall arched door between two black leaf plants | PixelLab, retry 1 (the first was a bare door with specks); the short stair and the arrow of the original are not in it |
| parley | an armoured guard silhouette, helmet, spear, a red sash, on a stair | PixelLab, first try; the beige ghost figure of its cast shadow at the right was cleared by code |
| merchant | a hanging iron lantern with a red glow over a table with jars and a purse, a red disc | PixelLab, first try |
| bargain | balance scales: black coins on one pan, a red gem on the other | PixelLab, first try |

Honest notes: shortcut shows a door but no stair or arrow (the original had a stair); parley keeps a black vertical bar at the right (a rail); setback's arrow is a plain code arrow. Scripts `art/pixellab-events/gen.py`.

## Status (6 Dec 2026): the user's pick; set closed at 8 gens (4 unspent)
- **Used:** `event_parley.png`, `event_merchant.png`, `event_bargain.png` (UX wires them in #1492).
- **Not used (the user keeps the original):** `event_setback.png` and `event_shortcut.png`, as the Manager asked, and also `event_rival.png` (the user keeps the original rival too). The files stay in `art/pixellab-events/`.
