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

## Compact and Dominion redone (1 Dec 2026, 4 gens)
Generated with a red banner and a cream emblem (the dark cloth swallowed the emblem before), then the red cloth turned dark in code. Dominion: a cream lantern, a ledger with a seal and a brazier at its foot. Compact: a cream hammer and anvil, an anvil and a crate of tools at its foot. Prompts and seeds: `art/pixellab-cutpaper/tarot/pouch/gen.py` (e_/f_ keys, seeds 86, 87); raw: `art/pixellab-tower-stairs/raw/pouch8_*`, `pouch9_*`. The first versions are kept as `*_v1.png`; the red-cloth versions as `pouch_clan_<id>_red.png`. Known: compact's hem line sits where the cloth was cut at the crate (y 47).

## Final six (1 Dec 2026)
The user kept the touches version for Dominion, Vigil, Crows and Penitents, and asked for new Mire and Compact emblems. Mire: a cream serpent coiled round a reed, jar of reeds at the foot. Compact: a cream hammer on a banner with a full swallowtail, anvil and crate of tools at the foot (the hammer-and-tongs idea came out as a hammer; the anvil is on the floor). 2 gens (seed 88), red banner, black emblem turned cream and the cloth turned dark in code, then the touches. Final files: `art/pixellab-cutpaper/tarot/pouch/final/pouch_clan_<id>.png` (96x64). Board: `docs/art/boards/tower-pouch-clans-final.png`. Earlier versions kept as `*_v1.png`, `*_v2.png`.

## Mire and Compact with the original logos (1 Dec 2026, 0 gens)
The user asked for the approved banner emblems. The cream shapes and the coloured parts (Mire's stem and dot, Compact's studs) are taken from `assets/visuals/banners/clan_<id>.png` and scaled by 0.45 to fit the 26 px wide pouch cloth (17x36 px), coloured parts in the clan tone. The earlier serpent and hammer versions are kept as `pouch_clan_<id>_v2.png`. At this scale some detail of the waves is lost; at native pixels the emblem is 40x88 and would need a banner twice as wide.

## Wider banners, 6 clans (1 Dec 2026, 0 gens)
User: more detail on Mire and Compact, matching the originals. The pouch plate is 96x64 and an original emblem is 40x88, so native size cannot fit; the largest clean scale that fits is 1/2 (20x44, each pixel from a 2x2 block). The cloth is redrawn in code 40 px wide (was about 26), swallowtail, rod, finials, hem touches, foot objects kept. Two rows: `wide/current_<id>.png` (the approved emblems, scaled by a whole number) and `wide/original_<id>.png` (the emblem of `assets/visuals/banners/clan_<id>.png` at 1/2). Script: `clan_wide.py`. Board: `docs/art/boards/tower-pouch-clans-wide.png`.

## Hand-off (1 Dec 2026)
The user chose the wider banners with the original emblems. Handed to UX: `art/pixellab-cutpaper/tarot/pouch/handoff_clans/pouch_clan_<id>.png` (copies of `wide/original_<id>.png`, 96x64), ids dominion, vigil, compact, mire, crows, penitents. The Training emblems (`pouch_training_a/b`) are not used (stats live in the clan pouches); kept as a record. Pouch emblem work in all: 4 + 3 + 9 + 4 + 2 gens = 22.
