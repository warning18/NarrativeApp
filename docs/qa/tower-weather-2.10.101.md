# Tower weather sweep, rules 13 forced on (main v2.10.101)

Weather rules 13 shipped off (`towerWeatherRulesLive = false`). This sweep plays the same climbs with the
switch off (live rules, 11) and forced on (`TOWER_SWEEP_WEATHER=on`: rules 13, `towerWeatherOverride = true`).

**Method.** Greedy bot, every unlock, 1,500 seeds x 5 callings (every calling plays every seed) x Heat 0-5
= 45,000 climbs per side, the same seed / calling / Heat on both sides, so each difference is a *paired*
difference with its own 95% half-width. "±" in the brief is read as off vs on. Report: `python3
tool/qa_tower_weather_report.py --off live.jsonl --on on.jsonl`. Run time: 11 min per side, in parallel.
Invariant problems (negative coins, stuck state, bad health...): 0 on 90,000 climbs.

## Verdict: clean. Weather is a little *easier*, not harder, and no floor becomes a wall.

- Mean floor reached rises at every Heat (+0.19 to +0.55 floors, ±0.13): Heat 0 +0.19, 1 +0.23, 2 +0.55, 3 +0.51,
  4 +0.42, 5 +0.27. The win rate moves inside its noise (Heat 0 +0.3 ±0.8, Heat 2 +1.1 ±0.7, Heat 5 0.1 -> 0.3 %).
- The Heat ladder stays whole: mean floor 21.2 / 20.6 / 19.8 / 18.3 / 17.6 / 14.3 (steps 0.6-3.3 floors); wins
  17.3 / 14.1 / 11.4 / 8.4 / 5.8 / 0.3 %. Ash is still out of reach for the bot (0.3 %).
- Storm floors (the certain storm, second round for three): **floor 10's thunderstorm kills less** (Heat 2-5: 10.5 -> 6.1 %
  of climbs, Heat 0: 2.1 -> 1.5 %), **floors 15 and 20's sandstorms barely move** (f15 8.4 -> 7.0 % at Heat 0, f20 10.8 -> 12.0 %; Heat 5
  f15 14.9 -> 14.3 %, f20 5.6 -> 6.3 %), floor 5 unchanged (0.1-0.4 %). Floor 20 stays the deadliest floor (10.5 -> 11.7 %).
- Deaths per band move from the Stairs to the Halls: Stairs 22.4 -> 18.3 % at Heat 3-5 (the damp/rain floors are not
  deadly), Halls 48.6 -> 50.9 % at Heat 3, 71.3 -> 74.7 % at Heat 5, Crown unchanged within 1-1.5 points (more climbs
  reach the Halls, and die there).
- Deadliest foes unchanged in order (catacomb ghoul 11.2 -> 12.3 %, claimant Morrow 10.5 -> 11.7 %, inquisition soldier 11.0 -> 11.1 %, drowned pilgrim 8.9 -> 9.6 %).

## Callings (same seeds, win % off -> on; mean floor diff ±95%)

| calling | all Heats win % | mean floor diff | Heat 0 win % | Heat 3 win % |
|---|---|---|---|---|
| cleric | 8.3 -> 8.7 | +0.40 ±0.10 | 15.5 -> 16.5 | 6.9 -> 7.1 |
| mage | 9.7 -> 10.3 | +0.35 ±0.11 | 17.5 -> 19.0 | 8.7 -> 9.4 |
| rogue | 9.2 -> 9.4 | +0.29 ±0.11 | 18.0 -> 17.3 | 7.9 -> 7.4 |
| warrior | 8.9 -> 8.8 | +0.11 ±0.11 | 18.1 -> 15.3 | 7.4 -> 7.7 |
| ranger | 9.7 -> 10.7 | **+0.69 ±0.12** | 16.3 -> 18.5 | 9.2 -> 10.2 |

Things to know before the flip:
- **The ranger gains the most** (+0.69 floors, +1.0 point of top overall): its mean floor was the lowest (17.05, it dies before
  floor 10 more than the others) and the weather lifts it; the ranger is still the lowest calling by mean floor (17.7 vs 18.4-19.1).
- **The warrior alone does not gain at Heat 0** (win 18.1 -> 15.3, -2.7 ±2.0; mean floor -0.44 ±0.30): a borderline negative,
  at the edge of its noise; at Heat 3 it gains (+0.44). Worth a second look with more seeds if Core wants the spread to stay
  under 2 points: Heat 0 spread of win % is 3.7 points on (15.3-19.0) against 2.6 off (15.5-18.1), both inside the ±1.8-2.0 noise of 1,500 climbs.
- The weather is a mild *help* because the thunderstorm and rain skies hurt the foes as much as the hero (element factors on both sides),
  and the bot's spell-first rule uses them. The proposal's intent ("the weather is a challenge") is not seen in the numbers on
  this bot. A human who reads the intents under the Perception penalty may feel it more; this sweep cannot see that.
- Not measured here: the fight screens' weather overlays (the L3 read-through).

## Reproduce

```
TOWER_SWEEP_WEATHER=live|on TOWER_SWEEP_OUT=out.jsonl TOWER_SWEEP_COUNT=1500 TOWER_SWEEP_HEATS=0,1,2,3,4,5 \
TOWER_SWEEP_POLICIES=greedy TOWER_SWEEP_UNLOCKS=all TOWER_SWEEP_CROSS=1 \
  flutter test test/qa_tower_sweep_test.dart --timeout none
python3 tool/qa_tower_weather_report.py --off live.jsonl --on on.jsonl
```

## Full tables

45000 paired climbs

### By Heat

| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |
|---|---|---|---|---|---|---|---|
| Heat 0 | 7500 | 17.1 | 17.3 | +0.27 ±0.84 | 21.02 | 21.21 | +0.19 ±0.13 |
| Heat 1 | 7500 | 14.1 | 14.1 | +0.05 ±0.79 | 20.36 | 20.59 | +0.23 ±0.13 |
| Heat 2 | 7500 | 10.4 | 11.4 | +1.05 ±0.69 | 19.25 | 19.81 | +0.55 ±0.13 |
| Heat 3 | 7500 | 8.0 | 8.4 | +0.35 ±0.64 | 17.81 | 18.32 | +0.51 ±0.13 |
| Heat 4 | 7500 | 5.3 | 5.8 | +0.52 ±0.55 | 17.19 | 17.61 | +0.42 ±0.12 |
| Heat 5 | 7500 | 0.1 | 0.3 | +0.16 ±0.14 | 14.02 | 14.29 | +0.27 ±0.08 |

### By calling (all Heats)

| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |
|---|---|---|---|---|---|---|---|
| cleric | 9000 | 8.3 | 8.7 | +0.42 ±0.56 | 18.61 | 19.01 | +0.40 ±0.10 |
| mage | 9000 | 9.7 | 10.3 | +0.61 ±0.58 | 18.64 | 18.98 | +0.35 ±0.11 |
| rogue | 9000 | 9.2 | 9.4 | +0.13 ±0.62 | 18.10 | 18.39 | +0.29 ±0.11 |
| warrior | 9000 | 8.9 | 8.8 | -0.17 ±0.60 | 18.97 | 19.08 | +0.11 ±0.11 |
| ranger | 9000 | 9.7 | 10.7 | +1.00 ±0.61 | 17.05 | 17.73 | +0.69 ±0.12 |

### By calling, Heat 0

| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |
|---|---|---|---|---|---|---|---|
| cleric | 1500 | 15.5 | 16.5 | +1.00 ±1.75 | 21.40 | 21.55 | +0.15 ±0.27 |
| mage | 1500 | 17.5 | 19.0 | +1.47 ±1.78 | 21.10 | 21.51 | +0.42 ±0.28 |
| rogue | 1500 | 18.0 | 17.3 | -0.67 ±1.97 | 20.83 | 20.98 | +0.16 ±0.29 |
| warrior | 1500 | 18.1 | 15.3 | -2.73 ±1.96 | 22.24 | 21.80 | -0.44 ±0.30 |
| ranger | 1500 | 16.3 | 18.5 | +2.27 ±1.88 | 19.54 | 20.21 | +0.67 ±0.31 |

### By calling, Heat 3

| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |
|---|---|---|---|---|---|---|---|
| cleric | 1500 | 6.9 | 7.1 | +0.13 ±1.41 | 18.14 | 18.77 | +0.63 ±0.27 |
| mage | 1500 | 8.7 | 9.4 | +0.73 ±1.40 | 18.28 | 18.72 | +0.44 ±0.29 |
| rogue | 1500 | 7.9 | 7.4 | -0.47 ±1.40 | 17.73 | 17.97 | +0.24 ±0.28 |
| warrior | 1500 | 7.4 | 7.7 | +0.33 ±1.40 | 18.35 | 18.79 | +0.44 ±0.28 |
| ranger | 1500 | 9.2 | 10.2 | +1.00 ±1.50 | 16.56 | 17.37 | +0.81 ±0.30 |

### By calling, Heat 5

| group | n | win % off | win % on | diff (pts) ±95% | mean floor off | on | diff ±95% |
|---|---|---|---|---|---|---|---|
| cleric | 1500 | 0.2 | 0.1 | -0.07 ±0.29 | 14.31 | 14.61 | +0.30 ±0.16 |
| mage | 1500 | 0.2 | 0.3 | +0.13 ±0.37 | 14.57 | 14.74 | +0.18 ±0.20 |
| rogue | 1500 | 0.0 | 0.4 | +0.40 ±0.32 | 13.79 | 13.99 | +0.20 ±0.15 |
| warrior | 1500 | 0.0 | 0.2 | +0.20 ±0.23 | 14.30 | 14.44 | +0.14 ±0.16 |
| ranger | 1500 | 0.3 | 0.5 | +0.13 ±0.37 | 13.13 | 13.66 | +0.54 ±0.17 |

### Deaths per band and storm floors (share of climbs that end there)

| Heat | weather | Stairs 1-10 | Halls 11-20 | Crown 21-30 | f5 | f10 | f15 | f20 |
|---|---|---|---|---|---|---|---|---|
| 0 | off | 12.2% | 40.0% | 30.7% | 0.1% | 2.1% | 8.4% | 10.8% |
| 0 | on | 11.3% | 40.3% | 31.1% | 0.1% | 1.5% | 7.0% | 12.0% |
| 1 | off | 13.6% | 42.5% | 29.8% | 0.2% | 2.6% | 9.0% | 11.6% |
| 1 | on | 12.7% | 42.8% | 30.4% | 0.1% | 1.7% | 7.1% | 13.3% |
| 2 | off | 21.0% | 41.4% | 27.2% | 0.4% | 9.9% | 8.6% | 13.3% |
| 2 | on | 17.0% | 43.2% | 28.4% | 0.4% | 5.7% | 7.6% | 14.6% |
| 3 | off | 22.4% | 48.6% | 21.0% | 0.4% | 10.5% | 8.2% | 10.8% |
| 3 | on | 18.3% | 50.9% | 22.5% | 0.4% | 6.1% | 6.8% | 12.1% |
| 4 | off | 22.4% | 52.3% | 19.9% | 0.4% | 10.5% | 9.2% | 10.6% |
| 4 | on | 18.3% | 55.2% | 20.7% | 0.4% | 6.1% | 7.9% | 11.8% |
| 5 | off | 22.4% | 71.3% | 6.1% | 0.4% | 10.5% | 14.9% | 5.6% |
| 5 | on | 18.3% | 74.7% | 6.7% | 0.4% | 6.1% | 14.3% | 6.3% |

### Deadliest floors, on vs off (Heat 0-5 pooled, share of all climbs)

- off: f20 10.5%, f15 9.7%, f30 7.8%, f10 7.7%, f9 5.2%, f25 4.3%, f17 4.2%, f11 4.1%
- on: f20 11.7%, f15 8.5%, f30 7.9%, f9 5.2%, f10 4.5%, f17 4.4%, f16 4.3%, f25 4.2%

### Deadliest foes, on vs off

- off: catacomb_ghoul 11.22%, inquisition_soldier 10.98%, claimant_morrow 10.47%, drowned_pilgrim 8.92%, inquisition_auxiliary 8.56%, void_sovereign 7.79%, inquisition_legate 7.71%, void_hound 6.04%
- on: catacomb_ghoul 12.30%, claimant_morrow 11.69%, inquisition_soldier 11.10%, drowned_pilgrim 9.59%, inquisition_auxiliary 8.71%, void_sovereign 7.92%, void_hound 6.59%, unmade_knight 6.02%

Climbs with invariant problems: 0
