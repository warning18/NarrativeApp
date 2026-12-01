# Tower: UX round, test notes and new proposals

UX-2, docs only. Nothing here is built. Only **new** items: the pouch screen, the
weather and the snow fixes are left out.

## How it was tested

- **Walk.** The real app played through the Tower's own playthrough harness
  (`test/support/tower_playthrough.dart`, seed 5): menu, door, floors 1 to 5
  (pre-battle, dice, rolled, won, lost), Level Ups, spoils, offers, end, marks. At
  **320 x 568 French at 1.3x text** and **412 x 860 English**, real fonts.
  No overflow was reported at either size (the harness's check), so everything
  below is about overlap, truncation and readability, which it does not see.
  Not walked in this pass: events, the gear step and the bookmarks (the walk's
  seed did not reach them); they were checked in earlier rounds.
- **Frame cost.** `tester.pump(16 ms)` × 200 on the door, a floor and a Tower
  fight, one weather at a time (`towerSkyOverride`). This is build + layout +
  paint recording on the test host, **relative numbers only**; I have no
  on-device profile yet (a phone is several times slower than this host; the
  ratio is a guess, not a measurement).
- Pictures: `docs/ux-shots/round-tower-ux/` (the walk as contact sheets, and the
  320 FR problems cropped).

## Frame cost (ms per 16 ms frame, test host)

| Screen | clear sky | snow | rain + drift | ash + drift | fog | storm |
|---|---|---|---|---|---|---|
| Door | 0.71 | 0.96 | 0.79 | 0.98 | n/a | 1.00 |
| Floor | **0.04** | **1.99** | 1.54 | 1.31 | n/a | 1.29 |
| Tower fight | **0.05** | 1.48 | 0.84 | 1.26 | 1.07 | 1.74 |

Reading: a screen with a clear sky is idle (0.04 to 0.05 ms: nothing repaints
without a reason, which is good). **The weather is the whole continuous cost** of
the floor and the fight: 1 to 2 ms a frame here, and the floor with snow is the
worst. On a slow phone that is a real share of a 16 ms frame, so the items
under "Frame cost" below pay most.

## Problems found at 320 FR 1.3x (readability)

1. **Floor header and spoils title run under the three tabs.** "Étage 1 sur 30"
   (and the kicker above it) are hidden behind STATS / ÉQUIP / DÉS; the spoils
   title shows only "B…" (`1-fr320-...-issues.png`, first two panels).
2. **Door: the marks panel breaks word by word.** "0 Marque de cendre" wraps to
   four lines because the MARQUES button takes the row's width, and "Meilleur
   étage · ascensions · victoires" is squeezed under it (third panel).
3. **Level Up: the app-bar title is cut to "Monter de n…"** (fourth panel;
   `LevelUpScreen` is shared, so this one is not Tower-only).

## New items

| # | What | Why | Size | Risk | The player notices |
|---|---|---|---|---|---|
| 1 | **Floor and spoils titles clear of the tabs.** Reserve the tab column's width in the header (or let the title wrap and fit) | Problem 1: the floor number is unreadable at 320 FR | S | low (layout only) | Every floor says which floor it is, on a small phone |
| 2 | **Door marks panel: button under the count on narrow widths** (or a shorter label), the count on one line | Problem 2 | S | low | A readable marks total on the door |
| 3 | **Level Up title fits** (fit-to-width as the floor title does, or the shorter "Niveau"-style string) | Problem 3 | S | low (a string key, Narrative's wording) | The title reads whole |
| 4 | **One clock for all the weather.** The snow field already ticks at 30 fps on a timer; the drift, storm and ember layers each run their own vsync ticker at 60 fps (up to three more per screen). Drive them from the scope's clock | Fewer wake-ups and half the repaints on rain, ash, storm and Heat floors; one place to throttle | S | low (same look at 30 fps; the storm's lightning timing is on the same time base) | Smoother on a slow phone, nothing else |
| 5 | **Batch the snow flakes.** Up to 140 `drawRect` with 140 new `Paint` objects per tick; group by size and colour into a few `drawRawPoints` with shared paints | The floor with snow is the most expensive weather (1.99 ms here); allocations are the cheap win | S | low (identical pixels, a test can compare) | Smoother snow floors |
| 6 | **Cache the drifts.** Each tick rebuilds every piece's path with `pow`/`exp`/`sin` per point; a drift changes over seconds. Paint drifts from a cached picture refreshed about 5 times a second, flakes every tick | Cuts the per-piece maths on screens with many pieces (the end screen and the door have a dozen) | M | low to medium (shed and knock animations must still look continuous) | Nothing, and a cooler phone on long climbs |
| 7 | **Fight weather: no `Path.combine` clip.** The weather layer is clipped by `DiceHoles` (a `Path.combine` difference per hole, rebuilt on every reclip, drawn anti-aliased); instead skip the particles that fall inside a hole (a rectangle test per particle) | Removes a path boolean and an AA clip from every frame of a roll. On the test host the path build alone is small (0.1 ms for 6 holes), so measure on a device before doing it | S to M | low | Smoother dice rolls in weather |
| 8 | **A frame-budget guard for the weather.** If frames run longer than about 20 ms for two seconds, halve the particle counts, then switch the fall off (the snow caps and the rain-wet stay) | A safety net for slow phones that does not need a setting | M | medium (a heuristic: needs hysteresis so it does not flicker) | Slow phones stay playable; fast ones see no change |
| 9 | **Pre-battle screen: fewer blocks.** Today: the doctrine, the "high ground" rule, the foe's lore, its stat line, your equipment, the mana line and the equipped die, in small type, with a gap above Enter Battle (`floor-N-prebattle` in the sheets). Make the two rules one-line chips (tap to read), put the mana explanation behind an info icon | The most text on any Tower screen; on 320 FR it scrolls | M | low to medium (Core's rules text stays, only its presentation changes; Narrative owns the wording) | Faster to Enter Battle, less reading each floor |
| 10 | **Fight board: give the spare height to the panels.** At 412 the dice board is about 45% of the screen for one to three dice (`floor-N-rolled`); the foes' and hero's panels are short | The art (Art's stairs plates) is mostly hidden by an empty board | M | medium (the board's size is tied to the dice holes and the throw animation; needs a picture first) | Bigger foes and more of the stairs in the fight |

## Not proposed (checked, left alone)

- Idle screens cost nothing (0.04 ms), so there is no polling to remove.
- The walk found no overflow at either size.

## Order I would take

1, 2, 3 (cheap, the user sees them at once on small phones), then 4 and 5
together (one small PR, measurable), then 9. Items 6 to 8 only after a device
profile says the weather still costs too much; 10 is a design question for the
user (it changes how a fight looks).
