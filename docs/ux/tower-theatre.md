# The Tower's doll theatre: the flats (v2.10.20x)

The user chose version B ("dressed"): flat cut-out props in front of the fight
and the floor scenes, each with a soft drop shadow, a slight sway for the
plants and the chains (still under Reduce Motion). The layer is
`lib/screens/tower/tower_theatre.dart`; it takes no tap.

The flats are files in `assets/visuals/tower_theatre/`. Art's flats (claude/art, `docs/art/flats-theatre.md`) are in; the plants are
darkened and their ground line cropped. `tool/gen_theatre_flats.py` drew the
placeholders they replaced. One art pixel is drawn 2
logical px big. Transparent background, palette PNG.

| File | Placeholder size (art px) | Where |
|---|---|---|
| `column.png` | 24 x 96 | upright column at a screen edge |
| `column_broken.png` | 24 x 64 | broken column at the other edge |
| `brazier.png` | 32 x 48 | a brazier on the stone under the party panel / the floor |
| `plant_a.png` | 48 x 27 | a plant clump (sways), cropping the panels' feet |
| `plant_b.png` | 48 x 28 | the smaller clump (sways) |
| `chain.png` | 16 x 64 | a hanging chain (swings) |
| `rubble.png` | 48 x 32 | rubble at a column's foot |

Different sizes are fine (the layout anchors each flat by its foot or its top
and its edge). Keep the flats off the toolbar, the chips, the dice and the
buttons: the layouts are in `_fight` and `_floor` (fractions of the screen).
