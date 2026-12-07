# Maps' art, step A

## Second round: Saltmouth really redrawn, two ways (Night, 360)

The user's answer to the first sheets was "neither yet": a real redraw of
each way first. This is it, drawn by the painter itself on the scratch
branch (`claude/maps-2`, never for main).

| Sheet | Shows |
|---|---|
| `03-saltmouth-redrawn-night-360.png` | today, 1 pixel grid, 2 smooth shapes: the Town view, then the plan page zoomed in |
| `04-saltmouth-redrawn-crops.png` | the same three, cropped and doubled, to judge the line |

Both ways: flat colours, one ink line (`0A0807`) round the coast, the town,
the water, bridges, story buildings, the wall and its towers; houses get
their ink line once zoomed in. 24 px pixel marks for the party, a shut
district's padlock and an unknown district's "?" (hand-drawn placeholders,
0 generations). Names, plates and fonts are today's; the 12 px floor holds.

- **1. Pixel grid:** the plan is drawn without smoothing on a grid of 2 px
  cells (lines one cell wide) and shown enlarged with hard edges. It is
  drawn on the grid, not sampled from a picture.
- **2. Smooth shapes:** the same drawing at the screen's own sharpness, ink
  1.3 px.

### Colours used (shared palette) and the gaps

Land `28282E`, town ground `4E4B47`, shut block `3B3743`, roofs `483634`,
streets `62687C`, water `2D528A`, wood `887051`, stone `7B705A`, dashes and
hatch `8A92A0`, marks `F2C14E` `C4A34A` `CFC4AE` `FAF2DA`; story buildings
take the shared colour nearest their district's.

Gaps for UX (step B):
- **Sea at Night:** no deep sea tone in the shared palette; `2C2044`
  (indigo) stands in for today's dark teal.
- **A holder's tint:** the block under a held district is the clan's hue
  mixed 40 % into the block tone (Crows here), which is not a palette
  colour. Each clan needs a named dark tone, or the tint must be shown
  another way (an outline, a banner).

### Not done in this round

- The flag crests over the districts and the story pins are today's.
- Lanterns, stalls, trees, boats, fields and the hour's wash are left out.
- Parchment, and the chart view (skipped: it is a second painter, about
  the same work again).

### Timings

`timings.txt`. Time to build and paint one frame while dragging the zoomed
plan (40 frames) and after zoom taps (60 frames), in the test runner on
this machine:

| | pan, median | pan, worst | zoom, median | zoom, worst |
|---|---|---|---|---|
| today | 6.1 ms | 18.1 ms | 5.7 ms | 17.5 ms |
| 1 pixel grid | 6.5 ms | 12.4 ms | 6.1 ms | 19.4 ms |
| 2 smooth shapes | 4.5 ms | 12.9 ms | 5.0 ms | 10.5 ms |

**These are not slow-phone numbers.** No phone or slow-phone profile is
available to this session; the test runner does not rasterise on a GPU, so
the figures compare the three ways with each other and nothing more. What
they do say: neither way costs more than today on the CPU side; the pixel
grid redraws its small picture on every frame of a drag (94 redraws in the
run) and still stays level with today; smooth is the lightest, mostly
because it leaves out today's washes and small marks. A real device run is
still owed before a direction is fixed.

### What I see

- Both read as the game's look far more than today's plan does: the ink
  line and the flat roofs do most of it.
- **Pixel grid:** strongest match to the sprites and icons, and names stay
  crisp over it. Weak points: at the whole-town size houses are 2 to 3
  cells and lose their shapes; curves (coast, wall) stair-step; the grid
  would shimmer while dragging unless the view snaps to cells.
- **Smooth:** keeps every house's shape at any zoom and pans cleanly; reads
  a little more "vector map" than "pixel game", though the ink line pulls
  it close.
- The hatch on shut districts is too loud in both and needs toning down.

---

## First round: mock-ups (superseded)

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
- `scratch.patch.txt`: everything the scratch branch (`claude/maps-2`) adds
  to `lib/`: the layer switches and the two redraws; never to be merged.
- `redraw_test.dart.txt`: the throw-away test that takes the second round's
  pictures and timings.
