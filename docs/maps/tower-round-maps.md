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

Asked: every few floors a choice between doors (rest, an elite for better
loot, a shop or an event), shown on the floor rail. This is how the rail
would show it. A hand sketch, no code:
`tower-round/doors-on-the-rail-sketch.png` (412 above, 320 below; three
moments each).

### 6. Doors on the rail (M for the rail; the doors themselves are Core's)

**What the rail shows**

- **Doors ahead.** The next fork's notch is split into its doors, side by
  side inside the rail: one small box per door with its sign (a fire for
  rest, a skull for the elite, a coin for the shop, "?" for an event).
  Two or three doors fit; the rail stays 40 px wide and nothing is drawn
  outside it. Forks further up show only that they are forks (a notch
  with a broken bar), not what they hold, until they are the next one.
- **Choosing.** When the floor under a fork is won, the split notch
  lights, and the screen beside it shows one card per door with the same
  sign, its name and one line on what it holds ("Rest: + health",
  "Elite: better loot", "Shop: spend coins"). The words live on the
  cards; the rail only carries the signs. The door under the finger
  lights on both.
- **The path taken.** Once through, the notch closes to one box holding
  the sign of the door taken, in gold. Looking down the rail then reads
  as the story of the climb: fight, fight, elite, fight, rest...

**Sizes.** At 412 a floor is 26 px on the rail: three door boxes of 11 px
with an 8 px sign each. At 320 a floor is 19 px: the same three boxes fit,
the sign stays 8 px. An 8 px sign is small: it is a reminder of the card,
not the place to learn what a door is. The taken door's sign has the
whole notch and is 12 px.

**Why this way.** It keeps the rail a single straight stair with a few
marked landings, so it stays readable at a glance. A drawn web of
branching paths (the usual roguelike map) does not fit 40 px and would
turn the rail into a second screen; with doors that rejoin at the next
floor there is no web to draw anyway.

**Risk.** Medium. The head and its number tag cover the notch above the
party (item 3), so on the floor just under a fork they hide the doors;
the sketch shows it at 412 in the middle picture. Item 3, or keeping the
tag below the head near a fork, has to come with this. Four signs to
learn; colour must not be the only difference between them. The rail is
UX's widget and the signs want Art's hand (the sketch's are placeholders).

**The player would notice:** a choice coming two or three floors before
it arrives, and afterwards the shape of their own climb on the rail.

**Open questions for Core** (they change the drawing):
- Which floors fork, and are they fixed or drawn per climb? Fixed floors
  could be marked from the start of the climb.
- Two doors or three, and can the same kind appear twice?
- Does a door replace the floor's fight, or come between two floors? The
  sketch assumes it replaces a floor.
- Are the doors of a fork known from the start, or only when it is next?
  The sketch assumes "only when next", which also keeps the rail quiet.
- Wardens and bosses: never a fork (assumed).

## Seen on the way, not Maps'

- **UX:** at 320 the floor's title is cut by the STATS / GEAR / DICE
  bookmarks: "Floor 1 o", "Floor 14" and the part's name "The Lower
  Stair", "The Middle Hall" lose their end (see the 320 picture).
- **QA:** the opt-in picture walk `test/qa_hand_test_shots_tower_test.dart`
  (run with `QA_SHOTS`) fails on main during the first floors: its loop
  taps `tower_fight` (line 158) when that button is not on screen, and only
  the pictures up to "floor 1" are written. I did not look further into
  why. It is not part of CI, so nothing is red.
