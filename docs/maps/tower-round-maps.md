# The Tower's maps: test and new proposals (1 December)

Scope: the floor rail as a map of the climb, and the Tower's place on the
other maps. Docs only; no code. The maps art pass stays parked, and the five
ideas of `docs/maps/tower/` (the cut, what is ahead, the trace, the landing
plan, the Tower on the ball) are not repeated here.

## What I tested

The real floor screen on main v2.10.58, with a stored climb standing on
floors 1, 7, 14, 23 and 30, at 412 x 860 and 320 x 640, English.

| Picture | Shows |
|---|---|
| `tower-round/floors-1-7-14-23-30-at-412.jpg` | the five floors at 412 |
| `tower-round/floors-1-7-14-23-30-at-320.jpg` | the five floors at 320 |
| `tower-round/rail-at-320-doubled.png` | the rail alone at 320, doubled |

Measured: the rail is 40 px wide at both sizes. A floor's row is 26.4 px at
412 and 19.1 px at 320; the hero's head is 26 px and 21.9 px; the numbers
on the rail are 11 px.

**Not tested:** a skip or a fall (the arrow beside the rail), the walk of
the head between floors, French, the start and end screens.

**The Tower's map entries:** there are none to walk. The Tower is not on
the town map, the world map or the ball today; the three views that would
put it there are held on `claude/maps-3` by the user's call ("later").

## What holds

The rail reads at a glance at both sizes: where the party stands, how much
is climbed (lit notches), and the three bosses with their numbers. Nothing
is cut or overflows on the rail itself.

## New proposals

### 1. Name the three parts on the rail (S)

- **What:** a thin bracket down the rail's outer edge for each part (floors
  1 to 10, 11 to 20, 21 to 30), the one stood in lit; no text.
- **Why:** the header says "The Lower Stairs", "The Middle Halls", "The
  Crown", but the rail shows thirty like notches and nothing ties the name
  to a stretch of it.
- **Risk:** low; 3 px of the rail's 40. The rail is UX's widget, so it goes
  through UX or is done with UX's agreement.
- **The player would notice:** the name in the header matches a stretch of
  the rail, and a new part visibly begins after each boss.

### 2. Give the wardens a mark (S)

- **What:** a small diamond in the warden's notch (5, 15, 25), where a
  boss has its number.
- **Why:** a warden's notch is only a little wider than a plain one (see
  the doubled picture); at 320 the difference is 4 px and is easy to miss.
  The player cannot tell from the rail that floor 15 is not an ordinary
  floor.
- **Risk:** low.
- **The player would notice:** six landmarks on the way up instead of three.

### 3. On a short screen, let the head carry the number alone (S)

- **What:** when a row is under about 22 px (a 640 px tall screen), drop
  the red number tag above the head and keep the head; the header already
  says "Floor 14 of 30" beside it.
- **Why:** at 320 x 640 the head (21.9 px) is taller than its row (19.1
  px) and the tag takes another 13 px, so the two cover the notch above
  and part of the next: three floors hidden to show one. On floor 30 the
  tag sits on the boss's own "30" box; one floor under a boss it covers
  the boss's box.
- **Risk:** low; a tall screen keeps today's tag.
- **The player would notice:** on a small phone, the floors just ahead are
  no longer hidden by the marker.

### 4. The climbed part as one lit line (S, a matter of taste)

- **What:** join the lit notches under the head into one continuous lit
  bar, and keep separate notches only for the floors ahead.
- **Why:** thirty boxes with a bar in each is a lot of small marks for one
  fact, "this much is done". A solid lit stretch below and open notches
  above says the same with less to read, and leaves the eye free for the
  landmarks.
- **Risk:** low to medium: it changes the rail's character (the stair of
  windows), so it wants a picture and UX's eye first.
- **The player would notice:** progress reads as a rising bar; the rail
  looks calmer.

### 5. The best floor ever reached, as a tick (S)

- **What:** a small tick on the rail's edge at the highest floor any climb
  reached (the game already stores it), shown only while it is above the
  party.
- **Why:** it gives every climb a near goal on the map itself, and costs
  one mark. Today the record appears only on the start screen.
- **Risk:** low. It shows a number the player already has; no rule
  changes. One more mark on a narrow rail, so only if 1 and 2 leave room.
- **The player would notice:** "I got to here last time" while climbing.

## My order

2 and 3 first (both fix something that is hard to read today), then 1.
4 and 5 only with a picture and the user's taste.

## Addition: doors on the rail (the user's roguelike checklist)

The user said yes to doors, built on today's floor events. This section and
its sketch follow Core's redesigned R3 (`docs/proposals/tower-round-core.md`
on `claude/core-tower-round`, 7d63908d), and replace my first sketch, which
had a door take a floor's place. A hand sketch, no code:
`tower-round/doors-on-the-rail-sketch.png` (412 above, 320 below, four
moments each, floors 1 to 20).

What Core fixed, as the rail needs it: six forks, on the landings after
floors 3, 7, 12, 17, 22 and 27, the same every climb; three doors each, of
different kinds, one always an Event door; four kinds (Event, Market, Rest,
Elite); a door sits between two floors and never replaces a fight; the fork
marks show from floor 1, the doors on reaching the landing; the rail keeps
the door taken; a parley passed skips the next floor's fight and a shortcut
won skips several floors.

### 6. Doors on the rail (M for the rail)

**What the rail shows**

1. **From floor 1: six fork marks.** A small landing mark across the rail
   on the line between two floors (between 3 and 4, 7 and 8, and so on):
   three dots in a flat box. It says "a choice here" and nothing more. It
   sits between the notches, so the thirty floors keep their places and
   their count.
2. **On reaching a fork: its three doors.** When the floor under a fork is
   won, the mark opens into three small boxes side by side on the same
   line, each with its door's sign: "?" Event, a coin Market, a fire Rest,
   a skull Elite. The screen beside the rail shows one card per door with
   the same sign, its name and one line (for an Event door, which event:
   "Event: a parley"). The words live on the cards; the rail carries the
   signs. The door under the finger lights on both.
3. **After: the door taken.** The mark closes to one box with the taken
   door's sign, in gold, and stays. Looking down the rail reads as the
   climb's story: market at 3, rest at 7, the event door at 12.
4. **A floor passed without a fight** (a parley passed): its notch counts
   as climbed but carries a slash instead of the lit bar, so it reads
   "passed, not fought".
5. **A shortcut won:** the floors skipped carry the same slash, and
   today's arrow beside the rail runs from the fork to the floor landed
   on. It is the arrow the rail already draws for a skip; it only starts
   at the door now.

**Sizes.** The rail stays 40 px wide and nothing new is drawn outside it
(the arrow is today's). Three door boxes of 11 x 12 px with a 7 px sign
fit across at both sizes; the taken door's box is 16 x 14 px with a 9 px
sign. A fork's line overlaps the edge of the notch above and below by
about 6 px; at 320 (19 px floors) their middle bars stay clear.

**Why this way.** A straight stair with six marked landings stays readable
at a glance. A drawn web of paths does not fit 40 px, and since the doors
rejoin at the next floor there is no web to draw.

**Risks and what must come with it**

- **The head covers the doors.** The hero's head is taller than a floor's
  row (26 px on 26, 22 px on 19), so standing on the floor under a fork it
  clips the bottom of the middle door (visible in the sketch, second
  moment). While a fork is open the head has to shrink to its row or step
  aside; and the number tag must not sit above the head there (item 3; in
  the sketch it is under the head).
- **7 px signs are small.** They remind the player of the card; they are
  not where a door is learnt. Colour must not be the only difference
  between the four.
- **Four signs want Art's hand** (Core lists them too); the sketch's are
  placeholders. The rail is UX's widget.
- **The slash is a new mark** to learn. If it reads badly in the real
  rail, a hollow notch is the fallback.

**The player would notice:** from the first floor, where the six choices
are; at each one, the three doors beside their cards; afterwards, the
shape of their own climb, with the floors a door let them pass.

**Update, 2 December: as merged (v2.10.94, doors switched off).** The
sketch is redrawn to Core's code (`lib/data/tower/tower_doors.dart`):

- Forks after floors 3, 7, 12, 17, 22 and 27 (`towerForkFloors`); the mark
  sits on the line between floor N and N+1, as drawn before.
- **Where the party stands when choosing.** The door step comes up with the
  run already on floor N+1, before its fight (`towerDoorPending`). So the
  head stands on N+1 and the three door boxes are on the line just under
  it (second moment, on 13). The number tag stays above the head as today
  and covers no door. The head's foot still touches the top of the middle
  box by a pixel or two, since the head is as tall as its row: under an
  open fork the head should be held 4 px shorter, or the boxes sit 3 px
  lower on the line.
- **A shortcut or rival through a door** lands at most on the next gate
  floor (warden or boss), never past it (`towerDoorShortcutLandsOn`).
  Fourth moment: the event door after 12, floors 13 and 14 carry the
  slash, the arrow ends on the warden at 15. There is no such door after
  floor 3 (the warden of 5 is right above).
- The door taken is read from the run's `doors` list, in fork order; the
  three offered from `towerDoorViewOf`.

**Still open for Core** (small, the drawing waits on none of them): what
the Rest door gives in one line, for its card; whether the landings after
10 and 20 (their merchant) want a mark of their own on the rail.

## Chosen by the user: the best-floor tick (item 5), picture first

| Picture | Shows |
|---|---|
| `tower-round/best-floor-tick-412.jpg`, `-320.jpg` | the floor screen with a best of 14: on floor 7 (tick ahead), on floor 23 with the tick gone (A), on floor 23 with the tick kept, faded (B) |
| `tower-round/best-floor-tick-412-rail-x4.png`, `-320-rail-x4.png` | the rail round floors 10 to 18, four times the size |

**How the pictures were made:** the real floor screens of the test above,
with the tick drawn onto them by hand at the rail's measured place. No code;
the rail is UX's widget.

**The mark:** a small gold pennant, 7 px wide and 8 px tall with an ink
edge, in the 8 px margin left of the rail, pointing at the notch of the
best floor ever reached. It is on the side the skip arrow does not use, and
it covers nothing.

**The number it needs is already stored:** `TowerProgress.bestFloor` ("the
highest floor any run reached"), which the start and end screens already
show. Nothing to ask of Core.

**Choices for the user**

- **Once the party is above its best: (A) the tick goes, or (B) it stays,
  faded.** I would take A: above the best there is no "last time" left to
  beat, and the rail is quieter. B keeps a trace of how far the old best is
  behind.
- **While climbing past it:** with A the tick should leave at the moment
  the floor is passed (a good place for a small beat, UX's call).
- **No best yet** (first climb, best 0), or a best of 30: no tick.
- **Size:** it is deliberately small. If it is missed on a phone, the next
  step is 9 x 10 px, which still fits the 8 px margin only by overlapping
  the notch's edge by 1 px.

## Seen on the way, not Maps'

- **UX:** at 320 the floor's title is cut by the STATS / GEAR / DICE
  bookmarks: "Floor 1 o", "Floor 14" and the part's name "The Lower
  Stair", "The Middle Hall" lose their end (see the 320 picture).
- **QA:** the opt-in picture walk `test/qa_hand_test_shots_tower_test.dart`
  (run with `QA_SHOTS`) fails on main during the first floors: its loop
  taps `tower_fight` (line 158) when that button is not on screen, and only
  the pictures up to "floor 1" are written. I did not look further into
  why. It is not part of CI, so nothing is red.
