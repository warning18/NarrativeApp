# Maps' art, step A: today | pixel grid | vector + pixel marks

A first look for the user to choose a direction. Nothing shipped; nothing in
`lib/` on main.

| Sheet | View |
|---|---|
| `01-town-today-pixel-vector-360.png` | Saltmouth, Town, 360 wide; Night above, Parchment below |
| `02-chart-today-pixel-vector-360.png` | Mid-game World, one "+" in, 360 wide; Night above, Parchment below |

Each row: today, then (1) pixel grid, then (2) today's shapes with flat
colours and pixel marks.

## How the pictures were made (read before judging)

These are **mock-ups made by a throw-away generator**, not the painters
redrawn. The real screens were captured in three layers (ground, ground with
roads and marks, everything), and `generator.py.txt` then:

- **1. pixel grid:** shrinks the ground, roads and marks to a coarse grid
  (town 1.5 px cells, chart 2 px cells), snaps every cell to a colour of the
  shared palette, and enlarges it with hard edges;
- **2. vector + pixel marks:** keeps today's shapes at full size and snaps
  them to the same colours, so washes become flat bands;
- in both: the sea in one flat colour with a one-ink line along the coast,
  placeholder 16 px marks (a house for a town, a pin for the party; drawn by
  hand, 0 generations) and the names laid back on top untouched, so the 12 px
  floor and the three fonts are exactly today's.

Colours: only the shared palette (`art/pixellab-icons/shared_palette.json`),
a hand-picked subset per look, plus the clans' approved hues mixed once with
the ground for the holders' tints. No new colour, no new font, no PixelLab
call.

## What the pictures can and cannot tell

They show fairly: what flat shared-palette colours do to each look; how a
coarse grid reads next to crisp names; the size and weight of pixel marks on
the chart; that soft washes (relief shade, fog) turn into bands.

They do **not** show fairly:

- **Outlines.** A filter cannot give every shape one clean ink outline. Only
  the coast is inked, and on Parchment not even that: the sea and the
  unreached land are the same cream today, so the generator finds no coast.
  A real redraw would outline blocks, walls, roads and the coast alike.
- **The pixel grid's drawing.** Real pixel art would be drawn on the grid
  (straight walls, clean diagonals, tiles); the mock-up only samples today's
  curves, so small town blocks turn to mush. Art's note
  (`docs/art/design-maps-pixel.md`) points at a tileset for this.
- **Buttons, plates and name frames:** left as today (UX's, step B).
- **The town's marks:** only the party's mark is replaced; pins, locks and
  "?" are in the names layer and are today's.

## What I see in them

- **Night holds up in both ways**; Parchment loses most of its character
  once flattened (land, sea and roofs all fall on three creams). Parchment
  needs its own named tones in step B, or the look goes.
- The shared palette has **no deep sea colour** for Night (today's dark teal
  has no neighbour; the mock-up uses the indigo `2C2044`) and **no pink**
  (the Crows' tint had to come from the clan hue). Both are gaps for UX.
- On the chart the globe's ground is already close to pixel art; **most of
  the difference between 1 and 2 is in roads and marks**, and names stay
  crisp either way. On the town the two ways differ a lot, and the grid is
  the weaker one at this size unless the town is redrawn as tiles.
- Pixel marks at 24 px read well and are the clearest single gain.

## Frame cost

**Not measured.** The mock-ups are still pictures, so there is nothing to
time. What is known: a pixel-grid ground would be a small picture rendered
once and drawn with hard edges each frame, which is how the globe's skin
already works (timed in `docs/maps/review-2026-11/perf-2.md`); the cost that
matters is rendering that picture when the view changes. It has to be timed
on a real build before the direction is fixed.

## Proposed next step

If the user leans one way from these, redraw **one** view properly in the
painter on the scratch branch (Saltmouth in the chosen way, Night first), so
outlines and drawing can be judged fairly, and time it.

## Files

- `generator.py.txt`: the generator.
- `capture_test.dart.txt`: the throw-away test that takes the layer captures.
- `scratch.patch.txt`: the layer switches added to the two painters on the
  scratch branch (`claude/maps-2`); never to be merged.
