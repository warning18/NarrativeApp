# The Descent: the route map, two layouts (pictures only)

The user's idea: a second Tower-like mode going down into jungle-overgrown
titan-age ruins, on a branching route where each depth offers two or three
paths that cross and rejoin. This is Maps' part of the proposal round: how
the player sees that route. **Hand sketches, no code, not the game.** Core is
writing the rules; the counts here (9 depths, 2 to 3 nodes a depth) and the
names are placeholders.

| Sketch | Layout |
|---|---|
| `A-scroll-map.png` | A. The whole route as one map, scrolled down |
| `B-one-depth-and-minimap.png` | B. One depth at a time, the route as a mini-map |

Each sheet shows 412 x 860 and 320 x 640, the same moment: the hero on depth
3, an elite just won, two ways down.

## What both show

- **The start at the top** (an arch), **the boss at the bottom**, known from
  the first step; depths numbered going down.
- **Seven node signs:** fight (a sword), elite (a skull), event ("?"), rest
  (a fire), shop (a coin), treasure (a chest), boss (a horned skull).
- **Five states**, told apart by line and shape as well as colour:
  travelled (gold, joined by a solid gold path), where the hero stands (his
  head on the node), reachable next (paper outline with corner studs, solid
  paper path), seen but not reachable yet (grey, dashed path), not yet seen
  (a dim dot, no sign, no path).
- **Paths as right-angled runs**, like cut stone channels, so crossings and
  rejoinings stay readable when two paths share a stretch.
- **The look:** the ink Tower's dark ground, paper and gold marks and red
  button, on a wall of ruined stone blocks with moss on their tops, vines
  down the sides and roots from the ceiling. One green family is the only
  new colour; the marks themselves stay ink, paper, gold and red, so it
  reads as the same game.

## A. The whole route as one map, scrolled

The map fills the screen and scrolls down; the foot holds the node picked
(its sign, name and one line) and "Go down".

- **For it:** the route is the screen. Crossings and rejoinings are seen
  directly, planning two or three depths ahead is natural, and the travelled
  path is always in view. Closest to what players of the genre expect.
- **Against it:** a node says little by itself (one line in the foot, after
  a tap). At 320 three columns of 34 px nodes fit, but four would not. The
  map is one more thing to scroll on a small screen.
- **Sizes:** nodes 40 px at 412 and 34 px at 320; a depth is 74 px and 58
  px tall, so about nine and seven depths show at once.

## B. One depth at a time, with a mini-map

The screen is the choice: where the hero stands, then a card per way down
with its sign, name, one line, and "then" the signs of what that way leads
to. A narrow strip on the left holds the whole route as small marks, the
current depth framed; a tap opens it whole (which is layout A).

- **For it:** the choice is in words, which suits events and anything with
  a rule to explain. It is the Ashen Tower's screen turned sideways (a rail
  on the left, the floor beside it), so the two modes feel like one game,
  and it holds at 320 without squeezing.
- **Against it:** the branching is only hinted at; "then" shows one step
  ahead, and a player who wants to plan a route must open the map. Two
  views to build and keep in step.
- **Sizes:** the strip is 64 px at 412 and 56 px at 320; its marks are 8 px
  and carry no sign, only state.

## My view

**B as the screen, A as the map it opens**, if both can be afforded: the
choice in words every time, the whole route one tap away. If only one is
built, **A**: without it the mode does not show its one new idea, the
branching route.

## Open questions (they change the drawing)

- **Core:** how many columns at most (three fits 320; four does not in A)?
  How far ahead is the route revealed (the sketch shows two depths beyond
  the reachable one)? Is the boss's place known from the start (assumed)?
  Can a path skip a depth?
- **UX:** the screens, the cards and the button are UX's; these sketches
  only place things.
- **Art:** the seven signs and the jungle wall are placeholders drawn by
  hand; the real ones are Art's (no PixelLab call was made).
- **Narrative:** the depth's name ("The Root Gallery") and the nodes' lines
  are stand-ins.

## Files

`sketch-generator.py.txt` draws both sheets.
