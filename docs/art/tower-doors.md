# Tower door icons (2 Dec 2026): proposal and mock, 0 gens so far

Board: `docs/art/boards/tower-doors.png`. Files: `art/pixellab-doors/final/door_<kind>_12.png` (12x12, the rail's 11x12 box) and `door_<kind>_24.png` (26x26: the same drawing at x2 with a one-pixel ink outline, for the card's sign box). Script: `art/pixellab-doors/draw.py`. Kinds: event, market, rest, elite.

| Door | Sign | Colour (stand-in colour in `tower_door_signs.dart`) | Source |
|---|---|---|---|
| Event | a "?" | paper `EFEDE8` (inkPaper) | drawn in code |
| Market | a gold coin with a stamp | gold `C9A24B` (inkGold) | drawn in code |
| Rest | a campfire (logs, flame) | flame orange and yellow, brown logs (the stand-in tint is inkSand) | drawn in code |
| Elite | a red skull | red `C1121A` (inkRed) | drawn in code |

Why code and not PixelLab: the rail box is 11x12, too small for a generated sprite to come out clean (the 12 px size needs hand-placed pixels either way), and the four signs must read as one family. Drawn at 12 px by hand, with the 24 px sign as its x2 twin, they stay crisp and consistent at both sizes. No existing glyph is reused: the Market purse and Elite crossed swords glyphs (24 px, Part 2) are pictures, not signs for an 11 px box, and the stand-ins call for a coin and a skull.

**Cost: 0 gens.** Option if the user wants painterly detail on the card (not the rail): PixelLab versions of the 24 px signs, 1 gen each, 4 to 6 gens with retries; the rail stays hand-drawn.

Usage for UX: draw the 12 px file in the rail box and the 24 px file in the card's sign box at whole scales (`FilterQuality.none`); the stand-in colour map in `towerDoorColor` can go, the colours are in the pixels.


## PixelLab version (2 Dec 2026): the user wants every icon generated with PixelLab
`create_image_pixen` 24x24, transparent, black outline, Apollo snap; the 12 px rail versions are derived from the 24 px ones (the ink ring dropped, a 2x2 reduce, a few pixel choices). 5 gens: 4 first tries and 1 retry (the first "?" was thin and its 12 px version broke; the retry is bold with a dot). Seeds 131 (event, market, rest, elite) and 132 (event retry). Files: `art/pixellab-doors/handoff/door_<kind>_24.png` and `door_<kind>_12.png`; the code versions stay in `final/door_<kind>_24.png` and `_12.png` for comparison. Board: `docs/art/boards/tower-doors-pixellab.png`. Raw: `art/pixellab-doors/raw/`, script `gen.py`.

## Smallest size asked directly (2 Dec 2026): 16x16
The user: ask PixelLab for small, low-detail output instead of downscaling. `create_image_pixen` accepts 16x16 as its smallest (below 32 the canvas must be square; 12 px is not possible). Requested: **16x16 for all four**, prompt "a simple icon, few colours, low detail, bold silhouette". Apollo snap, no resize. 4 gens (seed 141), all first tries kept. Files: `art/pixellab-doors/handoff16/door_<kind>_16.png` (content 12x14 for the "?", 12x12 the coin, 12x14 the campfire, 14x14 the skull). Board: `docs/art/boards/tower-doors-16.png`.
The rail box is 11x12, so these do not fit as they are: **cleanest step is to widen the rail box to 14x14 (or 16x16) and draw the 16 px file at 1x** (a small UX layout change). The other way, fitting them into 11x12, needs a 0.75 scale that makes uneven pixels. The 24 px card sign can use the 16 px file at x1.5? no: use x2 (32 px) or the earlier 24 px PixelLab file.
Door icons in all so far: 9 gens (5 at 24 px, 4 at 16 px).
