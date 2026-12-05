# The Tower's doll theatre: the flats (v2.10.20x)

The user chose version B ("dressed"): flat cut-out props in front of the fight
and the floor scenes, each with a soft drop shadow, a slight sway for the
plants and the chains (still under Reduce Motion). The layer is
`lib/screens/tower/tower_theatre.dart`; it takes no tap.

The flats are files in `assets/visuals/tower_theatre/`. Until Art's arrive they
are placeholders drawn by `tool/gen_theatre_flats.py`; **Art's files replace
them under the same names**, no code to change. One art pixel is drawn 2
logical px big. Transparent background, palette PNG.

| File | Placeholder size (art px) | Where |
|---|---|---|
| `column.png` | 12 x 96 | upright column at a screen edge |
| `column_broken.png` | 12 x 70 | broken column at the other edge |
| `brazier.png` | 14 x 26 | a brazier on the stone under the party panel / the floor |
| `plant_a.png` | 20 x 14 | a plant clump (sways), cropping the panels' feet |
| `plant_b.png` | 14 x 10 | the smaller clump (sways) |
| `chain.png` | 3 x 24 | a hanging chain (swings) |
| `rubble.png` | 24 x 8 | rubble at a column's foot |

Different sizes are fine (the layout anchors each flat by its foot or its top
and its edge). Keep the flats off the toolbar, the chips, the dice and the
buttons: the layouts are in `_fight` and `_floor` (fractions of the screen).
