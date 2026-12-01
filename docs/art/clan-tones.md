# Clan tones for the Tower pouch emblems (1 Dec 2026)

The user: "allow its own clan colour, but it should match the red". Each clan banner cloth takes its clan's colour from the approved banners (`docs/art/design-banners.md`, the 12 Nov decision), tuned to sit with the cut-paper red `A53030`: HSV saturation 0.58, value 0.62 for the flat tone and 0.42 for the shadow (the right fifth of the cloth, one flat step, no gradients). The hue is the clan's. The rest of the picture stays in the five tones.

| Clan | Hue | Flat | Shadow | Source of the hue |
|---|---|---|---|---|
| dominion | 215° blue | `42699E` | `2D476B` | the blue band and lantern glow |
| vigil | 188° teal | `42929E` | `2D636B` | pale slate band, taken to teal so it stays apart from the others |
| compact | 22° copper | `9E6442` | `6B442D` | the copper band |
| mire | 105° green | `599E42` | `3D6B2D` | the green band |
| crows | red | `A53030` | `752438` | really red (the band is the palette red): unchanged |
| penitents | 42° gold | `9E8342` | `6B582D` | the amber and brown of the band, moved to gold so it stays apart from compact |

Done in code by `art/pixellab-cutpaper/tarot/pouch/clan_tones.py` (0 gens). Files: `art/pixellab-cutpaper/tarot/pouch/clans/pouch_clan_<id>_tone.png` (96x64); the five-tone ones without `_tone` are the earlier versions. Board: `docs/art/boards/tower-pouch-clan-tones.png`.

## Touches version (user: "small identifiable touches, not fully coloured")
The cloth stays dark (red only for Crows). The clan colour sits on the hem of the cloth (one pixel edge along the swallowtail), the rod's finials, Compact's trim and, for Penitents, the header strip. Same tones as the table above. Files: `pouch_clan_<id>_touch.png`; function `touches()` in `clan_tones.py`; board `docs/art/boards/tower-pouch-clan-touches.png` (today | full colour | touches). Penitents' cloth turns dark (it was red). 0 gens.
