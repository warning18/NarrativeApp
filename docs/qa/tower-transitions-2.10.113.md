# The Tower's transitions on main v2.10.113 (`c30d779e`)

Measured for the Manager, who needs numbers to judge UX's motion and Core's flow proposals. Test-only: nothing in `lib/` was touched.

## What was measured, and how

- **The app, tap by tap.** `test/qa_tower_transitions_test.dart` (`QA_TRANS=<dir>`) drives the real app (live rules: 13, doors and weather on, clan pouches, rare cards)
  with a seeded climb per calling (seed 7, human, every unlock, 412x860 EN, the app's default dice speed, fights seeded). Every tap is logged with its kind,
  the screens seen until the picture is steady, and the time that takes on the animation clock (virtual time, 50 ms resolution), in `docs/qa/tower-transitions-2.10.113/<calling>-from1.jsonl`.
  Driver: `test/support/tower_transitions.dart`; tables: `tool/qa_tower_transitions_report.py`.
- **A tap is a CHOICE** when the player picks between options (a pouch, a card, a door, a stat, whether to put the gear on, a potion, a parley or a bargain) and a **MOVE** when it only
  goes on (Fight, Enter, Roll dice, Confirm, Take, Return, Continue).
- **Steady** is measured: the keyed widgets of the screen, their rectangles, the texts and the fade opacities are fingerprinted every 50 ms; steady = unchanged four samples in a row.
  Motion that carries no key (the leaves, the snow, a slide of an unkeyed layer) is not seen, so a time here is a floor, not a ceiling. Time is the animation clock, not the player's thinking.
- **The climbs end at floor 5 to 10** (the harness plays the fights the naive way: Roll, Confirm, a potion when hurt; the cleric dies on floor 5, the mage on 9, the others on the floor-10 boss),
  so the widget numbers cover floors 1 to 10. For a **full 30-floor climb** the simulator's first winning seed per calling gives the fights, rounds and floors, and the widget's measured
  cost per step turns them into estimated taps and animation time (the "A full climb" table; an estimate, not a recording).
- One climb a process (a second climb in the same process stalls on the Tower's tables loading: "Still gathering the pages…"; a test-harness limit, not seen in the app).

## Headline

1. **A climb is about 800 taps and 85% of them only move on.** A won climb is 29 fights and about 200 rounds; a round costs 2.66 taps (Roll dice, its rerolls, Confirm).
   Outside the fights a floor asks 3.3 choices and 2.1 moves (pouch, card, gear, door, event, level up). So the real decisions of a climb are about 100 taps (pouches, cards, gear, doors, events) against 600 to 700 moves.
2. **No transition is slow on its own; the fights are where the time goes.** Roll dice settles in 300 ms (p90 1,050, max 1,300), Confirm in 300 ms (p90 600), the three-step fight overhead (Fight 250 ms, Enter 100, Return 1,000) is about 1.4 s a floor.
   A winning climb is about 3 minutes of animation (2.1 mage to 3.4 warrior) before any thinking; the longest single moments are 1.85 s (the setback d20), 1.4 s (a potion) and 1.35 s (a parley).
3. **No stuck screen, no disabled-button wait** (the Fight and Return buttons were enabled each time, 0 ms), **no floor-number or health jump** (0 flags on 3,000+ taps), no double animation seen.
4. **What is rough** (the 10 worst moments below): a blank frame (the rail and tabs with no card) of 50 to 100 ms between steps, a floor stand flashing before an event modal, the gear decision resuming one step early, a fixed 1 s Return, and 533 potion taps (the harness's rule; the animation is 1.4 s each).


## The 10 worst moments

Ranked by what a player sees, not only by time.

| # | moment | numbers | where |
|---|---|---|---|
| 1 | **The setback test's d20** (Face it) takes 1.85 s before the screen is steady, a fixed wait on a move with one button | 1,850 ms, 5 of 5 climbs (floor 4) | event: setback test |
| 2 | **Fight rounds**: Roll dice (300 ms, up to 1.3 s) then Confirm (300 ms, up to 0.8 s), 2.66 taps a round, ~200 rounds a won climb: the whole climb is these two buttons | 1,723 Roll taps, 1,036 Confirms in 5 climbs | fight |
| 3 | **A potion** drinks for 1.4 s (a fixed animation: the screen is the same, only the numbers move) | 1,400 ms max, 200 median, 533 taps | fight |
| 4 | **A parley's Talk** 1.35 s before the floor shows again | 1,350 ms, 4 of 4 | event: parley |
| 5 | **Victory: Return** is a fixed 1.0 s every time (35 of 35), the fight screen leaving | 1,000 ms | victory |
| 6 | **A blank frame** between the pouch's Take and the gear step: the rail and the tabs with no card, 50 to 100 ms | 36 of 52 Takes (via `other`) | offer to gear step |
| 7 | **A floor stand flashes** between the gear step's "Equip" and an event modal (the stand shows, then the setback test over it) | 5 times | gear to event |
| 8 | **Blank frames before an event** after a door (Take it) and after a card's Confirm (one 50 to 100 ms frame each) | 4 and 4 | door/confirm to event |
| 9 | **The gear decision resumes one step early**: leave on "Equip the …?" with the back button, Continue, and the pouch offer is shown again (not the gear question) | 5 of 5 climbs | resume: gear step |
| 10 | **The pre-battle screen is not resumable**: leave on it and Continue lands on the floor stand (harmless, one tap more); the fight itself cannot be left with back at all (4 backs, no dialog, the roll stays) | 5 of 5 climbs; fight check once | resume: pre-battle, fight |

Also seen: the door step's "pick a door" takes 450 ms before it responds and 600 ms to be steady (the reveal).

## Limits

- Floors 1 to 10 only in the widget (death), 412x860 EN; seasons, storms and the late floors' screens are not in this recording.
- The potion rule of the harness inflates potion taps (they are counted as choices in "taps per floor"); the fight tap counts per round are unaffected.
- Whether the card tapped before leaving on the gear step is kept or released after the resume was not checked.
- Times are floors (unkeyed motion is not seen) and exclude the player's own time.

## Full tables (from `tool/qa_tower_transitions_report.py`)

## Climbs

| calling | floor reached | taps | choices | moves | virtual time (min) | ended |
|---|---|---|---|---|---|---|
| warrior | 10 | 846 | 138 | 708 | 8.4 | end screen at floor null |
| mage | 9 | 593 | 118 | 475 | 6.3 | end screen at floor null |
| rogue | 10 | 837 | 121 | 716 | 8.5 | end screen at floor null |
| cleric | 5 | 592 | 173 | 419 | 5.9 | end screen at floor null |
| ranger | 10 | 833 | 130 | 703 | 8.7 | end screen at floor null |

## Per step

| step (tap) | n | kind | until the screen changes, ms (median / p90) | until steady, ms (median / p90 / max) | flags |
|---|---|---|---|---|---|
| fight: roll the dice | 1723 | move 1723 | 50 / 300 | 300 / 1050 / 1300 | 0 |
| fight: confirm (the round plays) | 1036 | move 1036 | 100 / 450 | 300 / 600 / 800 | 0 |
| fight: a potion | 533 | choice 533 | 150 / 300 | 200 / 500 / 1400 | 0 |
| victory: Return | 35 | move 35 | 50 / 50 | 1000 / 1000 / 1000 | 0 |
| floor stand: Fight | 90 | move 90 | 100 / 300 | 250 / 300 / 750 | 0 |
| offer: tap a card | 52 | choice 52 | 50 / 50 | 250 / 250 / 250 | 0 |
| event: event_face | 5 | move 5 | 50 / 50 | 1850 / 1850 / 1850 | 0 |
| event: parley_talk | 4 | choice 4 | 50 / 50 | 1350 / 1350 / 1350 | 0 |
| offer: Confirm | 16 | move 16 | 50 / 50 | 300 / 450 / 450 | 4 |
| offer: Take | 52 | move 52 | 50 / 50 | 100 / 100 / 100 | 36 |
| pre-battle: enter | 40 | move 40 | 50 / 50 | 100 / 100 / 100 | 0 |
| door step: pick a door | 9 | choice 9 | 450 / 450 | 600 / 600 / 600 | 0 |
| pouch step: open a pouch | 47 | choice 47 | 50 / 50 | 50 / 50 / 50 | 0 |
| gear step: put on | 31 | choice 31 | 50 / 50 | 50 / 100 / 100 | 5 |
| main menu: Tower | 5 | move 5 | 100 / 100 | 250 / 250 / 250 | 0 |
| start screen: Continue climb | 5 | move 5 | 100 / 100 | 250 / 250 / 250 | 0 |
| defeat: Continue | 5 | move 5 | 50 / 50 | 250 / 250 / 250 | 0 |
| door step: take it | 9 | move 9 | 50 / 50 | 50 / 100 / 100 | 4 |
| event: shortcut_decline | 4 | choice 4 | 50 / 50 | 50 / 50 / 50 | 0 |

## Taps per floor (all callings)

| floor | climbs reaching it | choices (mean) | moves (mean) | moves in fights (mean) |
|---|---|---|---|---|
| 1 | 5 | 16.2 | 40.0 | 33.0 |
| 2 | 5 | 13.0 | 49.8 | 45.8 |
| 3 | 5 | 9.6 | 40.0 | 34.0 |
| 4 | 5 | 18.2 | 102.4 | 96.4 |
| 5 | 5 | 32.2 | 139.0 | 133.6 |
| 6 | 4 | 16.5 | 67.8 | 56.8 |
| 7 | 4 | 9.2 | 39.2 | 34.5 |
| 8 | 4 | 2.0 | 1.0 | 0.0 |
| 9 | 4 | 15.5 | 93.8 | 88.5 |
| 10 | 3 | 20.3 | 117.7 | 108.7 |

## A full climb (simulator, the first winning seed per calling, live rules, every unlock) with the widget's costs

Measured in the app: 2.66 moves a fight round (a Roll dice tap and its rerolls, then Confirm), 3.3 choices and 2.1 moves a floor outside the fights (pouch, offer, gear, doors, events, level up), 3 moves of fight overhead (Fight, Enter, Return). Medians of the animation clock: roll 300 ms, confirm 300 ms, Return 1000 ms, Fight 250 ms, Enter 100 ms.

| calling | seed | fights | rounds | decisions the bot made | est. taps (choices + moves) | est. animation time, min |
|---|---|---|---|---|---|---|
| warrior | 1 | 29 | 208 | 39 | 804 (100 + 704) | 3.4 |
| mage | 3 | 29 | 107 | 38 | 535 (100 + 435) | 2.1 |
| rogue | 1 | 29 | 201 | 39 | 785 (100 + 685) | 3.3 |
| cleric | 9 | 28 | 183 | 38 | 734 (100 + 634) | 3.1 |
| ranger | 9 | 28 | 191 | 38 | 756 (100 + 655) | 3.2 |

## Waits the player sits through

- none (no disabled button waited on)

## Flags

- offer: Take: via other (36x)
- gear step: put on: via floor (5x)
- offer: Confirm: via other (4x)
- door step: take it: via other (4x)

## Back and resume

- warrior on floor (floor 1): same: back path start; back at floor, floor 1, health 62 / 62
- warrior on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 62 / 62
- warrior on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- warrior on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- warrior on gear (floor 1): DIFFERENT: back path start; back at offer:pouch, floor null, health 
- warrior on door (floor 3): same: back path start; back at door, floor 4, health 
- warrior on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 73 / 75
- mage on floor (floor 1): same: back path start; back at floor, floor 1, health 38 / 38
- mage on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 38 / 38
- mage on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- mage on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- mage on gear (floor 1): DIFFERENT: back path start; back at offer:pouch, floor null, health 
- mage on door (floor 3): same: back path start; back at door, floor 4, health 
- mage on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 41 / 41
- rogue on floor (floor 1): same: back path start; back at floor, floor 1, health 52 / 52
- rogue on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 52 / 52
- rogue on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- rogue on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- rogue on gear (floor 1): DIFFERENT: back path start; back at offer:pouch, floor null, health 
- rogue on door (floor 3): same: back path start; back at door, floor 4, health 
- rogue on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 55 / 55
- cleric on floor (floor 1): same: back path start; back at floor, floor 1, health 66 / 66
- cleric on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 66 / 66
- cleric on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- cleric on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- cleric on gear (floor 1): DIFFERENT: back path start; back at offer:pouch, floor null, health 
- cleric on door (floor 3): same: back path start; back at door, floor 4, health 
- cleric on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 59 / 69
- ranger on floor (floor 1): same: back path start; back at floor, floor 1, health 54 / 54
- ranger on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 54 / 54
- ranger on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- ranger on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- ranger on gear (floor 1): DIFFERENT: back path start; back at offer:pouch, floor null, health 
- ranger on door (floor 3): same: back path start; back at door, floor 4, health 
- ranger on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 52 / 57
- fight (first roll): same: back path fight:roll > fight:roll > fight:roll > fight:roll; not on the start screen: fight:roll

## The 10 worst moments (longest until steady, a tap, not a wait)

| # | calling | floor | step | ms until steady | screens seen |
|---|---|---|---|---|---|
| 1 | warrior | 4 | event: event_face | 1850 | event:event_face > floor |
| 2 | mage | 4 | event: event_face | 1850 | event:event_face > floor |
| 3 | rogue | 4 | event: event_face | 1850 | event:event_face > floor |
| 4 | cleric | 4 | event: event_face | 1850 | event:event_face > floor |
| 5 | ranger | 4 | event: event_face | 1850 | event:event_face > floor |
| 6 | warrior | 5 | fight: a potion | 1400 | fight:roll |
| 7 | rogue | 3 | fight: a potion | 1400 | fight:roll |
| 8 | rogue | 4 | fight: a potion | 1400 | fight:roll |
| 9 | rogue | 9 | fight: a potion | 1400 | fight:roll |
| 10 | ranger | 10 | fight: a potion | 1400 | fight:roll |
