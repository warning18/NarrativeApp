# The Tower's transitions: measured on v2.10.113, corrected and re-measured on v2.10.124

> **CORRECTION (3 December).** The first version of this page (#1329, v2.10.113) said "a climb is about 800 taps, 85% of them only move on, 2.66 taps a round".
> **That was wrong and is withdrawn.** The harness tapped Roll Dice and Confirm while those buttons were still disabled (the round opening, the dice animation),
> re-tapped until one landed, and its bot rerolled up to the forced third roll; every one of those taps was counted. The harness now taps a button once it is enabled, counts only taps that
> change the game, and the bot rolls once and confirms. **A fight round is 2 taps by hand and 1 tap with "Roll for me"; fast rounds play an easy fight with no tap.**
> What stood from the first measurement (the non-fight steps and their times, no stuck screen, no jump of floor or health) is unchanged below, re-measured on v2.10.124.
> The blank frame, the floor flash and the gear decision resuming one step early, found on v2.10.113, are **fixed** (v2.10.117 and later): 0 flags on this run and the gear step resumes on the gear step.

## What was measured, and how

- **The app, tap by tap.** `test/qa_tower_transitions_test.dart` (`QA_TRANS=<dir>`, one calling a process; `QA_TRANS_AUTOROLL=1` Roll for me; `QA_TRANS_FAST=1` fast rounds) drives the real app (live rules 13: doors, weather, clan pouches, rare cards)
  with a seeded climb per calling (seed 7, human, every unlock, 412x860 EN, the app's default dice speed, fights seeded), on **main v2.10.124**. Every tap is logged: its kind, the screens seen until the picture is steady and the time that takes on the animation clock
  (virtual time, 50 ms resolution): `docs/qa/tower-transitions-2.10.113/{off,roll-for-me,fast}/<calling>-from1.jsonl`. Driver `test/support/tower_transitions.dart`, tables `tool/qa_tower_transitions_report.py`, `tool/qa_tower_fight_modes_report.py`, `tool/qa_tower_autoroll_report.py`.
- **A tap counts only if it changes the game** (a die rolled, the round played, another screen). The bot waits for a button to be enabled (waits are recorded as waits, not taps), rolls once and confirms (no reroll), drinks a potion under half health, picks a target when the game asks.
- **A CHOICE** is a pick between options (a pouch, a card, a door, a stat, gear on or not, a potion, a target, a parley or a bargain); a **MOVE** only goes on (Fight, Enter, Roll, Confirm, Take, Return, Continue).
- **Steady** is measured: the keyed widgets of the screen, their rectangles, the texts and the fades are fingerprinted every 50 ms; steady = unchanged four samples. Unkeyed motion (leaves, snow) is not seen, so times are floors. Time excludes the player's thinking.
- The harness's naive bot dies on floor 2 to 11, so the widget numbers cover floors 1 to 11. **Full-climb figures are estimates**: the simulator's first winning seed per calling gives fights and rounds; the app's measured cost per step turns them into taps and time.
- One climb a process (a second climb in a process stalls on the Tower's tables loading, a harness limit).

## Headline

1. **A fight round is 2 taps by hand (Roll Dice, Confirm), 1 with "Roll for me", and none in a fast round.** The three modes are in the next table, per fight and per round.
2. **The round's time is the dice animation, not the taps.** By hand: Roll Dice takes 2.25 s until Confirm shows, Confirm 50 ms, the Roll button is not enabled for a further 200 ms at the round opening: **2.4 s a round**.
   With Roll for me the dice roll themselves 2.5 s after the round opens (v2.10.124; 3.0 s on v2.10.120 before the fix): **2.5 s a round**, so the setting saves one tap and costs about 0.1 s a round.
3. **Outside the fights a floor asks 3.2 choices and 1.9 moves** (pouch, card, gear, door, event, level up), each settling in 50 to 450 ms; the longest are the setback d20 (1.85 s) and a parley's Talk (1.35 s).
4. **A won climb**, estimated from the simulator's winning seeds (~29 fights, 107 to 208 rounds): about 450 to 660 taps by hand (97 of them choices) and 5 to 9 minutes of animation; Roll for me removes one tap a round (107 to 208 taps); fast rounds remove the taps of every easy fight they play.
5. **No stuck screen, no jump of floor or health, no blank frame, no flash** (0 flags on this run).

## The three ways to play a fight (five callings, same seed, v2.10.124)

| mode | climbs: floors reached | fights | rounds | taps a fight | taps a round | seconds a fight | seconds a round | fights fast rounds played alone |
|---|---|---|---|---|---|---|---|---|
| off (by hand) | 9, 2, 9, 5, 11 | 33 | 204 | 15.6 | 2.53 | 15.5 | 2.51 | 0 |
| on (Roll for me) | 9, 2, 9, 4, 4 | 26 | 124 | 4.8 | 1.00 | 12.1 | 2.54 | 0 |
| fast rounds | 9, 9, 11, 5, 11 | 41 | n/a | 7.7 | n/a | 19.4 | n/a | 26 |

- fast rounds: 26 of 41 fights played with no tap at all (median 12.7 s); 15 handed back to the player (hurt or danger; median 21 taps, 28.1 s)

- The fight table counts every tap in a fight (Roll, Confirm, potions, targets), so by hand it reads 2.53 a round; the per-calling table below counts Roll + Confirm only (2.00 and 1.00).
- Fast rounds are offered on ordinary fights up to Heat 3 and stop when the hero is at half health or a blow could fell them: they played most fights alone (no tap) and handed the rest back to the player.
- The climbs end on different floors in each mode, so the modes are compared per fight and per round, not in total.

Per calling, by hand against Roll for me (a round is one effective Confirm):

| calling | Roll for me | floor reached | rounds | taps in rounds (roll + confirm) | taps a round | animation + waits a round, s | all taps in the climb |
|---|---|---|---|---|---|---|---|
| warrior | off | 9 | 46 | 92 | 2.00 | 2.41 | 188 |
| warrior | on | 9 | 42 | 42 | 1.00 | 2.47 | 118 |
| mage | off | 2 | 13 | 26 | 2.00 | 2.36 | 48 |
| mage | on | 2 | 9 | 9 | 1.00 | 2.44 | 22 |
| rogue | off | 9 | 35 | 70 | 2.00 | 2.38 | 168 |
| rogue | on | 9 | 32 | 32 | 1.00 | 2.46 | 109 |
| cleric | off | 5 | 43 | 86 | 2.00 | 2.41 | 147 |
| cleric | on | 4 | 24 | 24 | 1.00 | 2.44 | 57 |
| ranger | off | 11 | 67 | 134 | 2.00 | 2.39 | 288 |
| ranger | on | 4 | 17 | 17 | 1.00 | 2.46 | 50 |

- **off**: 204 rounds, 2.00 taps a round, 2.40 s of animation and waiting a round
- **on**: 124 rounds, 1.00 taps a round, 2.46 s of animation and waiting a round
- manual: Roll Dice tap settles in 2250 ms (median), Confirm 50 ms; the button is not ready for 200 ms (median, 97 waits) at the round opening
- Roll for me: the dice roll themselves 2500 ms (median) after the round opens (p90 2500), Confirm 50 ms


## The 10 worst moments (v2.10.124)

| # | moment | numbers | where |
|---|---|---|---|
| 1 | **The dice animation of every manual round**: Roll Dice until Confirm shows | 2,250 ms a round; ~200 rounds a won climb is ~7.5 min | fight, by hand |
| 2 | **Roll for me's wait**: the dice roll themselves after the round opens | 2,500 ms a round (3,000 before v2.10.124) | fight, Roll for me |
| 3 | **A fast fight handed back** when the hero is hurt: it has played the easy start alone, then the player takes over | see the fast row above | fight, fast rounds |
| 4 | **The setback test's d20** (Face it) | 1,850 ms, a move with one button | event: setback |
| 5 | **A parley's Talk** before the floor shows again | 1,350 ms | event: parley |
| 6 | **Victory: Return** is a fixed 1.0 s every time | 1,000 ms, 29 of 29 | victory |
| 7 | **The gear step's "Equip"** and **the offer's Confirm** | 450 ms each | gear, offer |
| 8 | **The door step**: pick a door responds in 300 ms and settles in 450 ms | 7 of 7 | door step |
| 9 | **The pre-battle screen is not resumable**: leave on it and Continue lands on the floor stand (one tap more) | 5 of 5 climbs | resume |
| 10 | **A fight cannot be left with back**: 4 backs, no dialog, the roll stays (the fight is not lost; there is just no way out) | checked once | fight |

## Limits

- Floors 1 to 11 only in the widget (the bot dies), 412x860 EN; late floors, storms and seasons are not in this recording. Fast rounds are measured on the same early floors (Heat 0).
- The potion rule of the harness (a potion under half health) makes potion taps frequent; they are listed apart and are not in the Roll + Confirm counts.
- Times are floors (unkeyed motion is not seen) and exclude the player's own time.

## Full tables on v2.10.124, by hand (from `tool/qa_tower_transitions_report.py`)

## Climbs

| calling | floor reached | taps | choices | moves | virtual time (min) | ended |
|---|---|---|---|---|---|---|
| warrior | 9 | 188 | 48 | 140 | 3.2 | end screen at floor null |
| mage | 2 | 48 | 12 | 36 | 0.8 | end screen at floor null |
| rogue | 9 | 168 | 49 | 119 | 2.6 | end screen at floor null |
| cleric | 5 | 147 | 35 | 112 | 2.6 | end screen at floor null |
| ranger | 11 | 288 | 80 | 208 | 4.7 | stopped at the floor limit |

## Per step

| step (tap) | n | kind | until the screen changes, ms (median / p90) | until steady, ms (median / p90 / max) | flags |
|---|---|---|---|---|---|
| fight: roll the dice | 204 | move 204 | 50 / 50 | 2250 / 2250 / 2250 | 0 |
| victory: Return | 29 | move 29 | 50 / 50 | 1000 / 1000 / 1000 | 0 |
| fight: a potion | 108 | choice 108 | 50 / 150 | 150 / 500 / 500 | 0 |
| gear step: put on | 26 | choice 26 | 50 / 50 | 450 / 450 / 450 | 0 |
| floor stand: Fight | 70 | move 70 | 100 / 100 | 250 / 250 / 750 | 0 |
| pouch step: open a pouch | 38 | choice 38 | 50 / 50 | 300 / 300 / 300 | 0 |
| fight: confirm (the round plays) | 204 | move 204 | 50 / 50 | 50 / 50 / 50 | 0 |
| offer: tap a card | 38 | choice 38 | 50 / 50 | 250 / 250 / 250 | 0 |
| event: event_face | 4 | move 4 | 50 / 50 | 1850 / 1850 / 1850 | 0 |
| offer: Confirm | 12 | move 12 | 50 / 50 | 450 / 450 / 450 | 0 |
| event: parley_talk | 3 | choice 3 | 50 / 50 | 1350 / 1350 / 1350 | 0 |
| pre-battle: enter | 33 | move 33 | 50 / 50 | 100 / 100 / 100 | 0 |
| start screen: Continue climb | 5 | move 5 | 100 / 100 | 500 / 500 / 500 | 0 |
| door step: take it | 7 | move 7 | 50 / 50 | 300 / 300 / 300 | 0 |
| offer: Take | 38 | move 38 | 50 / 50 | 50 / 50 / 50 | 0 |
| door step: pick a door | 7 | choice 7 | 300 / 300 | 450 / 450 / 450 | 0 |
| main menu: Tower | 5 | move 5 | 100 / 100 | 250 / 250 / 250 | 0 |
| defeat: Continue | 4 | move 4 | 50 / 50 | 250 / 250 / 250 | 0 |
| event: shortcut_decline | 3 | choice 3 | 50 / 50 | 50 / 50 / 50 | 0 |
| event: merchant_leave | 1 | choice 1 | 50 / 50 | 50 / 50 / 50 | 0 |

## Taps per floor (all callings)

| floor | climbs reaching it | choices (mean) | moves (mean) | moves in fights (mean) |
|---|---|---|---|---|
| 1 | 5 | 4.4 | 10.4 | 4.4 |
| 2 | 5 | 5.6 | 15.0 | 11.2 |
| 3 | 4 | 7.2 | 14.0 | 8.0 |
| 4 | 4 | 7.5 | 22.5 | 16.5 |
| 5 | 4 | 10.2 | 30.8 | 25.5 |
| 6 | 3 | 5.0 | 18.3 | 7.3 |
| 7 | 3 | 5.0 | 10.7 | 6.0 |
| 8 | 3 | 2.0 | 1.0 | 0.0 |
| 9 | 3 | 5.3 | 18.0 | 14.0 |
| 10 | 1 | 12.0 | 42.0 | 30.0 |
| 11 | 1 | 10.0 | 28.0 | 18.0 |

## A full climb (simulator, the first winning seed per calling, live rules, every unlock) with the widget's costs

Measured in the app: 2.00 taps a fight round (Roll Dice, Confirm; the bot never rerolls), 3.2 choices and 1.9 moves a floor outside the fights (pouch, offer, gear, doors, events, level up), 3 moves of fight overhead (Fight, Enter, Return). Medians of the animation clock: roll 2250 ms, confirm 50 ms, Return 1000 ms, Fight 250 ms, Enter 100 ms.

| calling | seed | fights | rounds | decisions the bot made | est. taps (choices + moves) | est. animation time, min |
|---|---|---|---|---|---|---|
| warrior | 1 | 29 | 208 | 39 | 658 (97 + 561) | 8.6 |
| mage | 3 | 29 | 107 | 38 | 456 (97 + 359) | 4.8 |
| rogue | 1 | 29 | 201 | 39 | 644 (97 + 547) | 8.4 |
| cleric | 9 | 28 | 183 | 38 | 605 (97 + 508) | 7.6 |
| ranger | 9 | 28 | 191 | 38 | 621 (97 + 524) | 8.0 |

## Flags

- none

## Back and resume

- warrior on floor (floor 1): same: back path start; back at floor, floor 1, health 62 / 62
- warrior on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 62 / 62
- warrior on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- warrior on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- warrior on gear (floor 1): same: back path start; back at gear, floor null, health 
- warrior on door (floor 3): same: back path start; back at door, floor 4, health 
- warrior on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 75 / 75
- mage on floor (floor 1): same: back path start; back at floor, floor 1, health 38 / 38
- mage on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 38 / 38
- mage on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- mage on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- mage on gear (floor 1): same: back path start; back at gear, floor null, health 
- rogue on floor (floor 1): same: back path start; back at floor, floor 1, health 52 / 52
- rogue on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 52 / 52
- rogue on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- rogue on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- rogue on gear (floor 1): same: back path start; back at gear, floor null, health 
- rogue on door (floor 3): same: back path start; back at door, floor 4, health 
- rogue on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 55 / 55
- cleric on floor (floor 1): same: back path start; back at floor, floor 1, health 66 / 66
- cleric on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 66 / 66
- cleric on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- cleric on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- cleric on gear (floor 1): same: back path start; back at gear, floor null, health 
- cleric on door (floor 3): same: back path start; back at door, floor 4, health 
- cleric on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 14 / 69
- ranger on floor (floor 1): same: back path start; back at floor, floor 1, health 54 / 54
- ranger on prebattle (floor 1): DIFFERENT: back path floor > start; back at floor, floor 1, health 54 / 54
- ranger on pouch (floor 1): same: back path start; back at pouch, floor null, health 
- ranger on offer:pouch (floor 1): same: back path start; back at offer:pouch, floor null, health 
- ranger on gear (floor 1): same: back path start; back at gear, floor null, health 
- ranger on door (floor 3): same: back path start; back at door, floor 4, health 
- ranger on event:event_face (floor 4): same: back path start; back at event:event_face, floor 4, health 56 / 57
