# The tower lights up (mock-ups, 26 December 2026)

Asked by the user through the Manager: every floor won lights a window of the
tower, so the climb is seen, and the best climb stays as a faint mark. Source:
the bold idea in `docs/feedback/tower-art-review/review.md`.

Pictures only, no code. Every frame is 384 x 832. No image was generated: the
boards use `assets/visuals/tower_plates/plate_c3.png`, the hero's back view
from the hero choice, `assets/visuals/descent/descent_rootstair.png` and the
lamp of `descent_gardener.png`. Today's pages are real stills of main
(2.10.519); the end page is the approved one of `claude/ux-2-review-end`.

| Board | What it shows |
|---|---|
| `lit-1-entrance.png` | the entrance: today; first visit (dark tower); back with a best climb of 12 (embers); after the top was reached |
| `lit-2-after-a-win.png` | the second after a win: floors 1, 5, 14 and 30, and the one second of the new window, enlarged |
| `lit-3-end.png` | death on floor 9: the approved page; the second before it; the same page with the tower behind |
| `lit-4-descent.png` | the Descent: 24 lamps going down the root stair |

## How it reads

- Thirty places on the front: ten rows of three. Floors run left to right,
  bottom to top. Floor 2 is the door: its round window lights.
- A won floor burns. A warden's (5, 15, 25) is amber, a giant's (10, 20, 30)
  white. The best climb stays as embers. The floor that killed you is red.
- The new window glows for one second, then burns like the others.

## What the picture replaces

- Entrance: "Reach the top of the Tower: 30 floors." and "Would you like to
  enter?"; "Best floor 12" wherever it is written.
- Floor page: the ladder of thirty squares on the left edge and "of 30".
- End page: "You reached floor 9." and "Best floor 12" (at 384 x 832 only).

## Limits, said plainly

- The plate has 29 bays and a door; four middle bays are empty in the art and
  are filled here from a neighbour. A clean plate would be one image from Art.
- The entrance's door-opening frames are drawn for today's close-up. The
  boards suppose the tower page comes first and Enter cuts to that close-up.
- The end page at 360 x 640 has no gap for the tower to show through.
- The plate has no sky: the blue sky of a win needs a new plate.
- The Descent's lamps are hung by eye along the steps.
- Stills only: the one second is drawn as four frames, not played.

## Built (2.10.529)

The user approved on 26 December 2026: the entrance, the end of a climb, the
Descent, and the one-second view after guardians only (the Tower's 5, 10, 15,
20, 25, 30; the Descent's 6, 12, 18, 24).

- `lib/widgets/tower_lights.dart`: the picture and the second. Two tables
  (`towerLightsWindows`, `towerLightsLamps`) are all that moves with a plate.
- `assets/visuals/tower_lights/`: both plates are Art's (plate C for the
  tower, the code stair for the Descent); `art/` here keeps Art's pairs and
  tables as delivered on `claude/art`, `art/handoff/tower-lights/`.
- `make_standin.py` cuts both: `python3 docs/maps/tower-lights/make_standin.py`.
- No number and no save field: lit = the run's floors won, embers = the best
  floor already kept, red = the floor of the fall. Three states, one flame
  colour, no legend (the Manager's correction of 26 December).
- Stills of the real pages: `built-*.png`.
