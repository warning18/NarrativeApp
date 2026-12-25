# One blank face on the dice: 5,000 climbs a line

24 December 2026, on `claude/core-dice-study2` 1937b7700, with Core's own
settings for each column ("today": the Tower as it is; "one blank": S=2;A=2 with
the late, early and Descent scales Core sent). Seeds 5001 to 10000, the greedy
bot, spells first, the peoples crossed. 40 runs, 400,000 climbs, none with a
reported problem.

**How to read it.** Between two shares of one line, the difference is chance
below about 1.6 points near 20%, 1.0 near 7%, 0.6 near 2%; on the "Together"
lines below about 0.7, 0.5 and 0.2. "Median end": the floor or depth where half
the climbs had ended. "Rounds a fight": floors 6 and up, all fights.

**What it says**

- Together, one blank holds the difficulty: the largest gap is 1.5 points
  (Tower with every unlock, Heat 0: 19.8% to 21.3%).
- **The Drawer gains more than the others**: 21.4% to 26.9% in the Tower (the
  only calling well above 20%), 9.7% to 12.5% at Heat 3, 26.5% to 31.9% in the
  Descent at Heat 3. Its late scale (1.09) is too weak. The other callings stay
  within chance or 2 points.
- Fights get a little longer: 0.15 round in the Tower, 0.27 in the Descent; most
  for the Carver (0.41) and the Tracker (0.24 and 0.70). The Drawer's do not.
- The first floors: the same in the Tower (Tracker at Heat 3 without unlocks:
  10.9% to 13.6% dead by floor 5), safer in the Descent (Tracker 9.4% to 4.8%).
- Already so today: the Tracker is behind everywhere, and wins no climb to speak
  of without unlocks.

### Tower, every unlock, Heat 0

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 20.2% | 20.7% | 0.0% | 0.1% | 25 | 25 | 5.44 | 5.85 |
| Drawer | 21.4% | 26.9% | 0.0% | 0.1% | 25 | 26 | 4.17 | 4.09 |
| Inker | 24.1% | 22.3% | 0.0% | 0.0% | 26 | 25 | 5.34 | 5.56 |
| Kindler | 19.4% | 21.2% | 0.0% | 0.2% | 26 | 26 | 4.12 | 4.15 |
| Tracker | 13.8% | 15.6% | 0.2% | 0.3% | 24 | 24 | 5.92 | 6.16 |
| **Together** | 19.8% | 21.3% | 0.0% | 0.1% | 25 | 25 | 4.99 | 5.14 |

### Tower, every unlock, Heat 3

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 6.5% | 7.4% | 0.1% | 0.1% | 20 | 20 | 5.43 | 5.88 |
| Drawer | 9.7% | 12.5% | 0.0% | 0.2% | 22 | 23 | 4.09 | 4.04 |
| Inker | 7.2% | 6.8% | 0.0% | 0.1% | 20 | 18 | 5.28 | 5.53 |
| Kindler | 9.0% | 9.1% | 0.0% | 0.3% | 22 | 22 | 4.32 | 4.35 |
| Tracker | 4.7% | 5.6% | 0.4% | 0.6% | 19 | 19 | 5.89 | 6.18 |
| **Together** | 7.4% | 8.3% | 0.1% | 0.3% | 21 | 21 | 4.97 | 5.14 |

### Tower, no unlock, Heat 0

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 2.1% | 2.0% | 1.7% | 2.3% | 15 | 14 | 4.95 | 5.55 |
| Drawer | 2.9% | 3.1% | 1.2% | 1.3% | 16 | 16 | 3.62 | 3.68 |
| Inker | 2.1% | 1.9% | 1.4% | 0.9% | 14 | 13 | 4.80 | 5.04 |
| Kindler | 1.1% | 1.4% | 0.3% | 0.7% | 17 | 17 | 4.06 | 4.18 |
| Tracker | 0.8% | 0.7% | 6.8% | 7.8% | 11 | 11 | 5.19 | 5.63 |
| **Together** | 1.8% | 1.8% | 2.3% | 2.6% | 15 | 14 | 4.45 | 4.70 |

### Tower, no unlock, Heat 3

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 0.4% | 0.2% | 4.1% | 5.6% | 10 | 10 | 4.90 | 5.53 |
| Drawer | 0.9% | 0.9% | 1.9% | 2.0% | 14 | 14 | 3.50 | 3.59 |
| Inker | 0.3% | 0.2% | 4.4% | 2.5% | 10 | 10 | 4.64 | 4.92 |
| Kindler | 0.3% | 0.4% | 0.7% | 1.2% | 13 | 14 | 4.14 | 4.30 |
| Tracker | 0.1% | 0.2% | 10.9% | 13.6% | 10 | 10 | 5.10 | 5.59 |
| **Together** | 0.4% | 0.4% | 4.4% | 5.0% | 12 | 11 | 4.34 | 4.62 |

### Descent, every unlock, Heat 0

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 32.6% | 32.3% | 0.0% | 0.0% | 20 | 20 | 7.69 | 8.10 |
| Drawer | 42.8% | 44.3% | 0.0% | 0.2% | 21 | 22 | 6.04 | 6.01 |
| Inker | 22.2% | 21.7% | 0.0% | 0.0% | 16 | 17 | 7.62 | 7.87 |
| Kindler | 24.9% | 24.4% | 0.6% | 0.4% | 17 | 16 | 7.10 | 7.22 |
| Tracker | 16.8% | 16.7% | 1.2% | 0.2% | 16 | 15 | 8.48 | 9.18 |
| **Together** | 27.8% | 27.9% | 0.4% | 0.2% | 19 | 19 | 7.32 | 7.59 |

### Descent, every unlock, Heat 3

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 17.8% | 16.6% | 0.0% | 0.0% | 16 | 16 | 7.45 | 7.80 |
| Drawer | 26.5% | 31.9% | 0.0% | 0.3% | 19 | 19 | 5.79 | 5.82 |
| Inker | 11.0% | 11.0% | 0.0% | 0.0% | 15 | 15 | 7.34 | 7.57 |
| Kindler | 13.6% | 15.0% | 0.7% | 0.6% | 15 | 15 | 6.90 | 7.14 |
| Tracker | 7.3% | 8.2% | 1.9% | 0.3% | 14 | 14 | 8.16 | 8.89 |
| **Together** | 15.3% | 16.5% | 0.5% | 0.2% | 15 | 15 | 7.06 | 7.34 |

### Descent, no unlock, Heat 0

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 2.2% | 1.3% | 2.0% | 1.4% | 11 | 10 | 7.30 | 7.77 |
| Drawer | 7.3% | 7.1% | 0.7% | 0.9% | 14 | 14 | 5.89 | 6.04 |
| Inker | 1.3% | 1.6% | 1.7% | 0.4% | 11 | 11 | 7.17 | 7.41 |
| Kindler | 3.1% | 3.9% | 0.2% | 0.1% | 13 | 13 | 6.01 | 6.26 |
| Tracker | 0.3% | 0.3% | 9.4% | 4.8% | 9 | 9 | 7.87 | 8.63 |
| **Together** | 2.8% | 2.8% | 2.8% | 1.5% | 12 | 12 | 6.67 | 6.98 |

### Descent, no unlock, Heat 3

| | Won, today | Won, one blank | Dead by 5, today | one blank | Median end, today | one blank | Rounds a fight after 5, today | one blank |
|---|---|---|---|---|---|---|---|---|
| Carver | 0.6% | 0.4% | 2.3% | 1.6% | 10 | 9 | 7.08 | 7.42 |
| Drawer | 3.1% | 4.1% | 0.7% | 1.0% | 13 | 13 | 5.64 | 5.82 |
| Inker | 0.4% | 0.7% | 2.1% | 0.5% | 10 | 10 | 6.89 | 7.12 |
| Kindler | 1.6% | 1.9% | 0.2% | 0.1% | 13 | 13 | 5.86 | 6.14 |
| Tracker | 0.1% | 0.0% | 11.3% | 6.0% | 9 | 9 | 7.54 | 8.21 |
| **Together** | 1.2% | 1.4% | 3.3% | 1.8% | 12 | 11 | 6.40 | 6.69 |

## The Drawer again, with stronger late foes

Core's two re-runs of the same day: the "one blank" column with the Drawer's late
scale (`LATE`, and `DLATE` in the Descent) at 1.15 and 1.18; same seeds, 5,000
climbs a line. Target: today's level or just under, never more than 0.5 above.

| Drawer, every unlock | | Won | Dead by 5 | Median end | Rounds a fight after 5 |
|---|---|---|---|---|---|
| Tower, Heat 0 | today | 21.4% | 0.0% | 25 | 4.17 |
| Tower, Heat 0 | one blank, 1.09 | 26.9% | 0.1% | 26 | 4.09 |
| Tower, Heat 0 | A, 1.15 | 19.2% | 0.1% | 25 | 4.16 |
| Tower, Heat 0 | B, 1.18 | 16.7% | 0.1% | 24 | 4.20 |
| Tower, Heat 3 | today | 9.7% | 0.0% | 22 | 4.09 |
| Tower, Heat 3 | one blank, 1.09 | 12.5% | 0.2% | 23 | 4.04 |
| Tower, Heat 3 | A, 1.15 | 8.8% | 0.2% | 21 | 4.11 |
| Tower, Heat 3 | B, 1.18 | 7.1% | 0.2% | 21 | 4.14 |
| Descent, Heat 0 | today | 42.8% | 0.0% | 21 | 6.04 |
| Descent, Heat 0 | one blank, 1.09 | 44.3% | 0.2% | 22 | 6.01 |
| Descent, Heat 0 | A, 1.15 | 38.8% | 0.2% | 20 | 6.19 |
| Descent, Heat 0 | B, 1.18 | 35.5% | 0.2% | 20 | 6.27 |
| Descent, Heat 3 | today | 26.5% | 0.0% | 19 | 5.79 |
| Descent, Heat 3 | one blank, 1.09 | 31.9% | 0.3% | 19 | 5.82 |
| Descent, Heat 3 | A, 1.15 | 27.0% | 0.3% | 19 | 5.98 |
| Descent, Heat 3 | B, 1.18 | 23.9% | 0.3% | 18 | 6.04 |

**1.15 meets the target on all four lines** (27.0% against 26.5% is on the limit,
and within chance: about 1.7 points there); 1.18 goes too far. In a straight line
between 1.09 and 1.15, the Tower would stand at today's level at about 1.135 for
both Heats. The Descent pulls two ways: Heat 0 would want about 1.105, Heat 3
about 1.155; at 1.15 its Heat 0 is 4 points harder than today.

Runs C (Tower, `LATE` 1.14) and D (Descent, `DLATE` 1.11, 1.16 from Heat 3 by the new
`DLATE3`), on a8b016d05:

| Drawer, every unlock | | Won | Dead by 5 | Median end | Rounds a fight after 5 |
|---|---|---|---|---|---|
| Tower, Heat 0 | today | 21.4% | 0.0% | 25 | 4.17 |
| Tower, Heat 0 | C, 1.14 | 19.5% | 0.1% | 25 | 4.15 |
| Tower, Heat 3 | today | 9.7% | 0.0% | 22 | 4.09 |
| Tower, Heat 3 | C, 1.14 | 9.2% | 0.2% | 22 | 4.09 |
| Descent, Heat 0 | today | 42.8% | 0.0% | 21 | 6.04 |
| Descent, Heat 0 | D, 1.11 | 42.6% | 0.2% | 21 | 6.08 |
| Descent, Heat 3 | today | 26.5% | 0.0% | 19 | 5.79 |
| Descent, Heat 3 | D, 1.16 | 26.0% | 0.3% | 19 | 6.01 |

All four lines at or under today. The Descent is on its target (42.6% and 26.0%);
the Tower at Heat 0 is 1.9 points under today, just beyond chance (1.6).

Runs E (Tower, `LATE` 1.13) and F (Descent, 1.11 and 1.16, no unlock), a8b016d05.
With run D, every cell for the Drawer:

| Drawer | Won, today | Won, new | Dead by 5, today | new | Rounds a fight, today | new |
|---|---|---|---|---|---|---|
| Tower, every unlock, Heat 0 | 21.4% | 20.0% | 0.0% | 0.1% | 4.17 | 4.13 |
| Tower, every unlock, Heat 3 | 9.7% | 9.7% | 0.0% | 0.2% | 4.09 | 4.08 |
| Tower, no unlock, Heat 0 | 2.9% | 2.2% | 1.2% | 1.3% | 3.62 | 3.72 |
| Tower, no unlock, Heat 3 | 0.9% | 0.5% | 1.9% | 2.0% | 3.50 | 3.62 |
| Descent, every unlock, Heat 0 | 42.8% | 42.6% | 0.0% | 0.2% | 6.04 | 6.08 |
| Descent, every unlock, Heat 3 | 26.5% | 26.0% | 0.0% | 0.3% | 5.79 | 6.01 |
| Descent, no unlock, Heat 0 | 7.3% | 6.3% | 0.7% | 0.9% | 5.89 | 6.10 |
| Descent, no unlock, Heat 3 | 3.1% | 2.5% | 0.7% | 1.0% | 5.64 | 5.99 |

All at or under today; a new Drawer (no unlock) wins a fifth to two fifths fewer
climbs, on shares that were already small.

# The one-blank dice alone, with no scale for any calling

The same day, on `claude/core-dice-study2` 91858db1e, so that Core can refit from
zero. 5,000 climbs a line, seeds 5001 to 10000, the same bot, 40 runs, no problem
reported. Neither column has a scale, a skill splash or the Carver's late 1.035.

| Won, today → one blank | Carver | Drawer | Inker | Kindler | Tracker | Together |
|---|---|---|---|---|---|---|
| Tower, every unlock, Heat 0 | 28.9 → 31.9 | 21.3 → 37.4 | 24.1 → 22.2 | 19.4 → 31.2 | 13.8 → 16.7 | 21.5 → 27.9 |
| Tower, every unlock, Heat 3 | 10.6 → 13.9 | 9.7 → 19.7 | 7.2 → 6.8 | 9.0 → 16.5 | 4.7 → 6.3 | 8.2 → 12.6 |
| Tower, no unlock, Heat 0 | 3.0 → 5.3 | 2.9 → 8.4 | 2.1 → 1.9 | 1.1 → 3.6 | 0.8 → 1.4 | 2.0 → 4.1 |
| Tower, no unlock, Heat 3 | 0.5 → 1.3 | 0.9 → 3.0 | 0.3 → 0.2 | 0.3 → 1.0 | 0.1 → 0.4 | 0.4 → 1.2 |
| Descent, every unlock, Heat 0 | 32.6 → 28.3 | 42.7 → 56.3 | 22.2 → 16.0 | 24.9 → 31.4 | 16.7 → 16.2 | 27.8 → 29.6 |
| Descent, every unlock, Heat 3 | 17.8 → 15.1 | 26.5 → 40.9 | 11.0 → 8.0 | 13.6 → 21.2 | 7.3 → 7.6 | 15.3 → 18.6 |
| Descent, no unlock, Heat 0 | 2.2 → 1.8 | 7.4 → 14.9 | 1.3 → 0.8 | 3.1 → 5.6 | 0.3 → 0.3 | 2.9 → 4.7 |
| Descent, no unlock, Heat 3 | 0.6 → 0.6 | 3.1 → 8.3 | 0.4 → 0.4 | 1.6 → 3.1 | 0.1 → 0.1 | 1.2 → 2.5 |

| No unlock, Heat 0, today → one blank | Carver | Drawer | Inker | Kindler | Tracker | Together |
|---|---|---|---|---|---|---|
| Tower, dead by floor 3 (%) | 0.4 → 1.2 | 0.5 → 0.9 | 0.4 → 0.9 | 0.1 → 0.2 | 2.6 → 3.3 | 0.8 → 1.3 |
| Tower, dead by floor 5 (%) | 1.7 → 3.0 | 1.2 → 1.3 | 1.4 → 3.4 | 0.3 → 0.7 | 6.8 → 7.8 | 2.3 → 3.2 |
| Tower, rounds of the first fight | 3.34 → 3.68 | 1.23 → 1.30 | 2.61 → 2.94 | 1.02 → 1.08 | 3.25 → 3.46 | 2.29 → 2.49 |
| Descent, dead by depth 3 (%) | 0.9 → 2.4 | 0.5 → 0.7 | 0.9 → 2.7 | 0.0 → 0.1 | 6.3 → 8.9 | 1.7 → 3.0 |
| Descent, dead by depth 5 (%) | 2.0 → 4.4 | 0.7 → 0.9 | 1.7 → 4.6 | 0.2 → 0.3 | 9.4 → 12.5 | 2.8 → 4.6 |
| Descent, rounds of the first fight | 4.54 → 4.78 | 2.03 → 2.15 | 3.70 → 4.14 | 1.68 → 1.83 | 4.41 → 4.76 | 3.27 → 3.53 |

Bare, one blank makes the game easier for a good player and harder on the first
floors. The Drawer and the Kindler take most of it (Tower, every unlock: 21.3 to
37.4% and 19.4 to 31.2%); the Inker loses (24.1 to 22.2%, 22.2 to 16.0% in the
Descent); the Carver gains in the Tower and loses in the Descent.

# The released dice (2.10.489, rules 28)

25 December 2026: 2,000 climbs a cell, seeds 1 to 2000, each calling (chance: about
±2 points at 25%, ±0.8 at 4%). First read on the release (c90dee881), whose bot took the
Empty Face for a blow and often played it; then on Core's fix (ff0b3182b), whose bot
rolls it again, as a player does. The game is the same: only the measure was wrong.

| Won (%), the bot at fault → fixed | Carver | Drawer | Inker | Kindler | Tracker |
|---|---|---|---|---|---|
| Tower, every unlock, Heat 0 | 27.0 → 26.9 | 23.1 → 23.3 | 27.4 → 28.1 | 19.6 → 20.4 | 25.1 → 25.1 |
| Tower, every unlock, Heat 3 | 9.2 → 8.8 | 10.3 → 10.4 | 8.7 → 9.3 | 8.7 → 9.3 | 11.8 → 11.7 |
| Tower, no unlock, Heat 0 | 3.5 → 3.5 | 3.4 → 3.7 | 3.4 → 3.5 | 4.6 → 4.8 | 3.9 → 3.9 |
| Tower, no unlock, Heat 3 | 0.6 → 0.6 | 1.0 → 1.2 | 0.5 → 0.6 | 1.4 → 1.5 | 0.9 → 0.8 |
| Descent, every unlock, Heat 0 | 33.7 → 37.4 | 41.6 → 42.0 | 25.1 → 27.4 | 25.9 → 27.8 | 32.9 → 33.1 |
| Descent, every unlock, Heat 3 | 18.9 → 20.1 | 31.0 → 30.9 | 13.2 → 13.5 | 17.4 → 18.8 | 19.9 → 20.2 |
| Descent, no unlock, Heat 0 | 4.8 → 5.0 | 7.8 → 8.3 | 2.4 → 2.6 | 6.0 → 6.4 | 2.5 → 2.8 |
| Descent, no unlock, Heat 3 | 1.8 → 1.9 | 5.0 → 5.5 | 0.8 → 0.8 | 3.1 → 3.6 | 0.7 → 0.7 |

| Dead by floor 5 (%), Tower | Carver | Drawer | Inker | Kindler | Tracker |
|---|---|---|---|---|---|
| every unlock, Heat 0, the bot at fault → fixed | 0.1 → 0.1 | 0.8 → 0.0 | 0.1 → 0.1 | 3.0 → 0.6 | 0.1 → 0.1 |
| every unlock, Heat 3, the bot at fault → fixed | 0.3 → 0.1 | 0.9 → 0.1 | 0.2 → 0.1 | 4.9 → 0.8 | 0.5 → 0.5 |
| no unlock, Heat 0, the bot at fault → fixed | 3.0 → 2.2 | 5.5 → 1.1 | 2.4 → 2.3 | 2.4 → 0.6 | 6.3 → 6.0 |
| no unlock, Heat 3, the bot at fault → fixed | 5.3 → 4.3 | 7.3 → 1.6 | 5.6 → 5.4 | 4.2 → 0.8 | 11.7 → 11.6 |

The user's targets (every unlock, Tower, Heat 0: about 25, 23, 28, 20 and 24) hold.
To watch: a new player at 3.9% against the cap of 4%, and the Carver in the Descent,
37.4% where 33% was aimed for with the bot at fault.
