# Tower Stats and Gear sheets with PixelLab art (approved, for UX; no wiring from Art)

Approved pictures: `docs/art/boards/sheets-stats-mock.png` and `docs/art/boards/sheets-gear-mock.png` (412 wide; the left panel is today, the right the approved art). The hero stays at today's size (no bigger hero). Layout stays UX's (`lib/screens/tower/tower_bookmarks.dart`).

New files, `art/pixellab-sheets/handoff/` (Apollo palette, hard alpha):
| File | Size | Where |
|---|---|---|
| `sheet_chip_hp_16.png`, `sheet_chip_armour_16.png`, `sheet_chip_damage_16.png`, `sheet_chip_level_16.png` | 16×16 | the four chips on the Stats sheet, in place of the Material icons (draw at ×2 = 32 px, nearest-neighbour) |
| `sheet_radar_medallion_96.png` | 96×96, transparent outside the disc | behind the ability radar (draw at about ×3 = 288 px, centred on the radar) |
| `sheet_gear_alcove_180x320.png` | 180×320 | the Gear sheet's stage behind the hero: draw at ×2.29 across the panel width; the pedestal is where the hero's feet go (about y = 231 of 320) |

Reused, nothing new to make:
- Gear slot tiles: `assets/visuals/cards/plate_{common,uncommon,rare,epic,legendary}.png` (40×40 rarity frames), scaled ×1.6 to the 64 px tile; the rarity of the item picks the frame (an empty slot uses `plate_common`).
- Empty slots: the white silhouettes `assets/icons/glyphs/slot_{head,weapon,banner,body,legs,feet}.png` tinted slate (394A50) at ×2, instead of the word 'empty'.
- Stats: gem-shaped pips (a diamond, gold filled and grey outline empty) and the chips' card-frame look are drawn in code in the mock; the title ribbon `assets/visuals/levelup/ribbon.png` is unchanged. The radar polygon and spokes stay UX's.

Cost: 6 gens of 10, all first tries; set closed. Catalogue `docs/art/catalogue.md`, notes `docs/art/sheets-stats-gear.md`.
