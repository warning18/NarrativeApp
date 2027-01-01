# Brutalist plates, floors 1-10 (final), 360x640, create_image_pro seed 5 + free hand finishing
One line each, floor edge row (of 640, by eye, +-10):
- `floor_roots_crushing.png`: Roots crushing, floor edge row 430.
- `floor_roots_vast.png`: Roots vast (two groups of far lit openings, high in the dark), floor edge row 395.
- `floor_wells_crushing.png`: Wells crushing (square slot, water along one side), floor edge row 417.
- `floor_wells_vast.png`: Wells vast (shifted up 110 rows, near slab extended with straight joints, darker and greener), floor edge row 410.
- `floor_roots_bonfire.png`: Roots bonfire room (three-quarter view; the fire is NOT painted, only its warm light; upper blocks one flat greyer rust tone), ground line about row 540, the alcove's floor at about 545-590; the left third is plain wall for the page's texts.
- `floor_wells_bonfire.png`: Wells bonfire room (same three-quarter camera; the model had drawn flames, removed and the alcove filled with flat warm bands; cold stone pushed greener and darker; no water or green beam came out), alcove floor about rows 500-600, ground line about row 500, left half plain wall; warm light patch on the floor to the left of the alcove, right edge calm.
Recipe and raw files: `art/pixellab-tower30/` (brutal.py, raw/). All five bought plates of the approved 125 are here.

## Extension (Manager, 1 Jan): the two bonfire rooms are now 360x780 (140 rows added at the TOP by hand)
`floor_roots_bonfire.png` and `floor_wells_bonfire.png` are 360x780: the walls, blocks and ceiling continue straight up in dark tones and fade to near black, one or two tiny lit openings very high, no mirror. Every row number of the short plates moves down by 140: Roots ground line about row 680 (was 540), its alcove floor rows 685-730; Wells ground line about row 640 (was 500), alcove floor about rows 640-740. The files before the extension are in `short_before_extension/`. Rows 0-150 of the new plate are calm and dark (fade into the header).

### Extension, second version (Manager's notes): flat-tone blocks, own heights, ledges
`art/pixellab-tower30/extend_top.py`: the top 140 rows are built block by block: each block (its own width from the plate's top row) carries up by its own 15 to 60 rows in the plate's own top colours, then three tiers of flat tones one step darker each (0.62, 0.42, 0.26 of the block's colour), each closed by a slanted ledge with a lit edge; no gradient, no joint across several columns, no column ends on row 140; the plate's own top darkens by one flat step (0.88) from a row of each block's own (about rows 165 to 215); Roots: the orange column stops at a ledge about row 110, above it dark neutral masses; Wells: ledges with steeper slants in the manner of the ceiling slabs (the slabs' own edges are NOT traced to their corners). Same row numbers (780 tall, ground lines +140).

## Galleries 11-15 (added)
- `floor_galleries_crushing.png` 360x640: shelved slabs both sides, low ceiling, floor edge about row 385, pale beam far end.
- `floor_galleries_bonfire.png` 360x780: same recipe as the Roots/Wells rooms (dark wall left third, low shelter with warm light on the right, no fire drawn; the glowing hollow was dimmed by hand to rust), top 140 rows added in flat-tone blocks. Floor rows ~640-750 of 780. Uncut version in `short_before_extension/`.

## Galleries top redone, Great Shaft 16-20 (added)
- `floor_galleries_bonfire.png`: top 140 rows redone by `art/pixellab-tower30/extend_top2.py` (the plate's own top 80 rows carried up, edges continue, two flat darkening steps on slanted lines, no small blocks).
- `floor_shaft_vast.png` 360x640 (abyss, far bridges, tiny lit openings, floor edge ~row 455), `floor_shaft_crushing.png` 360x640 (ledge between two huge walls, floor edge ~row 520), `floor_shaft_bonfire.png` 360x780 (dark wall left, notch with warm light right, floor rows ~540-610 of 640; a small figure and a flame PixelLab drew were painted out; top by extend_top2.py, 4 rows carried up). Uncut in `short_before_extension/`.

## Outer Wall 21-25 (added)
- `floor_outerwall_crushing.png` 360x640 (cut between two slab walls, pale gold sky strip at the end, floor edge ~row 425); `floor_outerwall_bonfire.png` 360x780 (dark wall left, shelter under a terrace slab right, glow on floor, sea of gold mist; stray star dots removed; top by extend_top2.py). Uncut in `short_before_extension/`.

## Crown 26-30 (added)
- `floor_crown_crushing.png` 360x640 (last stair-slot, white light at the far end, floor edge ~row 485; a tiny figure PixelLab drew at the bottom was painted out), `floor_crown_vast.png` 360x640 (slab floor under the stars, the broken ring in the sky, beam with dust, floor edge ~row 415), `floor_crown_bonfire.png` 360x780 (warm alcove, doorway onto the starry sky, top by extend_top2.py). Uncut in `short_before_extension/`.

## Great Shaft redo and fixes
- `floor_shaft_vast_v2.png` (25 generations, new idea: a thread-thin bridge across a bottomless abyss between two colossal walls, amber lights smaller with depth); v1 `floor_shaft_vast.png` kept for comparison.
- `floor_shaft_crushing.png`: the pit on the right closed by hand, flat lit floor from row 395 across x 150-310 (joints at rows 415, 459, 499), the drop left as a dark crack at x 308-312.
- `floor_shaft_bonfire.png`: top 140 rows rebuilt as plain dark planes (no streaks).

## Floor edge (first row of the flat floor, plate pixels) for UX
fight plates, 640 high: galleries_crushing ~385; shaft_vast ~455, shaft_vast_v2 ~450 (lower than the 395-420 asked: the ledge is deep), shaft_crushing 395; outerwall_crushing ~425; crown_crushing ~485; crown_vast ~415.
bonfire rooms (780 high = 140 added rows on top of the 640 plate): flat floor rows for a figure: galleries ~640-750, shaft ~680-750, outerwall ~640-750 (glow on the floor from ~620), crown ~640-750; the ground line of each is about the 62 % mark of the 640 plate + 140.

## Final names (Manager, 1 Jan)
`floor_shaft_vast.png` = the v2 abyss (floor edge ~450); the first one is `floor_shaft_vast_v1.png` (not to be used). Added `floor_galleries_vast.png` (the kneeling blocks, floor edge ~395) and `floor_outerwall_vast.png` (the broken terrace, floor edge ~410), both 360x640 palette PNGs (from brut_06 / brut_10).

## Shaft crushing, second hand repair
`floor_shaft_crushing.png` redone from the original plate (`art/pixellab-tower30/fix_shaft_crush.py`): the pit is filled inside its own diagonal outline (no straight seam), lit/shadow split continued along the same diagonal, radial joints toward the plate's vanishing point (213,378), the two horizontal joints carried on in broken pieces, stains and cracks taken from the neighbouring slabs, the drop kept as a dark crack at x 308-312.
