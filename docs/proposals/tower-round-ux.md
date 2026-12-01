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

## Addendum: the roguelike checklist, UX part

The frame is the user's checklist. Below only what is UX's: the screens of the
branching doors and of the death recap, and the feel of fights. New items only.
Core leads the rules of each; every item names what it needs from them.

### Fight length and feel (gap 4, "pacing and one more run")

Measured on the real Tower fight (simulated time, taps instant, so the game's own
animation and waits only, no thinking time): a round with **no reroll costs about
2.7 s at the default speed** (the throw 1.7 s and the rest 0.45 s before Confirm
works, then 0.45 s for the hit and the foe's answer); **each reroll adds 2.25 s**.
At 2x: 1.65 s and +1.2 s; at 4x: 1.1 s and +0.65 s. That is a floor: the resolve
wait grows with the number of hits ((hits − 1) × 160 ms + 450 ms) and the foe's
answer comes on top. A fight of 6 rounds and 3 rerolls is about 23 s of animation
at the default speed; 4x cuts it to about 9 s. (Sent to QA with the method.)

| # | What | Why | Size | Risk | The player notices |
|---|---|---|---|---|---|
| 11 | **Tap to land.** A tap on the board while the dice tumble lands them at once (the roll controller jumps to its end, then the usual 0.45 s rest or none). The tumble still plays in full the first time | The throw is 1.7 s of the 2.25 s of every roll; a veteran waits for it 20 times a climb | S | low (`_rollController.value = 1` is what a quick resolve already does) | Fights as fast as the player wants, the show kept for the first fights |
| 12 | **Keep-the-best, one tap.** After the first roll, a "Keep all" chip next to Reroll/Confirm that confirms the faces as they are | The common choice (a good roll) takes two taps today (a die, then Confirm) | S | low | One tap less on most rounds |
| 13 | **Skip the foe's answer pause on a lethal blow** (and on a round with no foe left standing the 450 ms wait is already 60 ms in a quick resolve; make the Tower's last hit the same) | The last blow of a fight waits for effects that no longer matter | S | low | The victory screen arrives sooner |
| 14 | **Climb again on the last settings.** The end screen's button goes to the start screen; add "Climb again · same Heat and calling" that starts the run straight away (the start screen stays one tap away) | "Restart in one tap" for the one-more-run loop; today it is Climb again, then the Heat, then Climb | S | low (UX only: the start screen's last choices are already stored) | The next run starts in one tap |

### The death recap (gap 3, screens; the rules and the hint are Core's, the words Narrative's)

| # | What | Why | Size | Risk | The player notices |
|---|---|---|---|---|---|
| 15 | **A recap panel on the end screen**: what ended the climb (the foe's figure and name, the round it fell on, the last blow's line), your build as the existing icon strip (clan standing and gifts, dice, gear, skills) and one line of hint | Today the end screen counts floors and marks and says nothing about the loss, so a lost run teaches nothing | M | low for the layout; needs Core to keep the last blow and the round in the run's record (the v2.10.55 fight records have the fight, not yet the killing blow's text) and a hint table (Core + Narrative) | A loss that says what happened and what to try next |
| 16 | **The recap as a share/"learn" card**: the same panel, one tap to see the whole build full screen (the hero sheet's layout, read-only) | The hero sheet already exists mid-run; reuse it after the death | S | low | The build you died with, readable |

### Branching doors (gap 2, screens; the rail is Maps', the rules Core's, the words Narrative's)

| # | What | Why | Size | Risk | The player notices |
|---|---|---|---|---|---|
| 17 | **A door step between floors** every few floors: two or three face-down cards in the pouch screen's own style (card back + the type's picture: rest, elite for better loot, shop or event), pick one, with the same Back and Confirm as the pouches | Reuses the pouch screen's widgets (one component, two uses), so the cost is the data; the climb gets a path choice | M (UX), L overall | medium (a new step in the floor flow: the floor screen's state machine and the resume/save need Core's `towerDoorsOf(run)`) | A real choice of path, in the same visual language |
| 18 | **The rail remembers the doors**: a small icon on each notch of the floors already climbed (rest, elite, shop), and a fork mark on the next choice | The rail is the run's map; a choice you cannot see afterwards is not a path | M | medium (the rail is Maps' and Core's rules decide the data: needs the fork field in the run and a notch-icon API from the rail) | The climb reads as a route |

### Synergies and builds (gap 1, only the screen side)

| # | What | Why | Size | Risk | The player notices |
|---|---|---|---|---|---|
| 19 | **A "combines with" mark on offered cards.** The offer view already has a clean slot for a tag on a card (`cardTag`, meant for "a new synergy"); fill it with a small mark when a card works with something you own, and a line under the card saying with what | Rule-changing cards only matter if the player can see what they combine with; a clear build direction early | S for UX once Core exposes `towerSynergyOf(card, run)` | low | Cards that point at your build |

### Order for the addendum

11 and 12 first (small, immediate, no rules), then 14. 15 as soon as Core keeps the
killing blow in the run record. 17 and 18 after the pouch screen ships (they reuse
it). 19 whenever Core has the synergy query. Item 13 rides with 11.
