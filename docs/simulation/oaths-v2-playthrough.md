# Oaths v2: the simulator's playthrough (rules 38, branch claude/core-553)

The user's answer of 29 December 2026: "ok, but do a playthrough first to
analyse impact and outcome". This is the simulator's half; QA plays the app.

## Set measured

- **Dominion**: every hit +1/+2/+3 (Attack and Skill strikes); two rolls a round.
- **Vigil**: heal 1/2/3 at each round's start; hits deal 3 less (never below 1).
- **Compact**: a quarter, two fifths, a bit over half of the blocked blow back; hits deal 2 less.
- **Mire**: each landed hit poisons 1/2/3 (3 rounds); each fight starts with 3 poison on the hero.
- **Crows**: Momentum builds twice as fast, holding through 0/1/2 hits; a hit taken ends it.

Each oath grows at the guardians of floors 15 and 25. The clan's die comes at
step II. Penitents is set aside. The old perks (half-price stall, free parley)
are off.

## Method

- The natural climb: the bot swears where it does (about floor 10 and later).
- Rules 38 against 37, paired seeds 1 to 3,200 per calling.
- New player (no unlock) and every unlock.
- The per-oath lines group the rules-38 climbs by the clan sworn ('-' = never
  sworn). Those groups are not random. A climb that swears has already reached
  about floor 10, and a climb that never swears died earlier, so its 0 % is
  not a fair comparison. Compare one oath with another, not an oath with '-'.
- For the clean effect of each oath, sworn from floor 1 against the die alone,
  see rounds 3 to 5 (in the manager's thread).

## Results

Columns: rounds a fight; damage dealt and taken a round; gain acts/amount a
fight; cost acts/amount a fight; where climbs end (dead by floor 10, 11-20,
21-29, won), in %.

- Gain acts:
  - Dominion: strikes carrying the bonus.
  - Vigil: heals that restored health.
  - Compact: thorns dealt.
  - Mire: poisons laid.
  - Crows: doubled builds and holds used (no amount).
- Cost acts:
  - Dominion: rounds that used both rolls.
  - Vigil and Compact: hits reduced, and by how much.
  - Mire: fights opened with poison.
  - Crows: Momentum lost to a hit.

```

== none: overall win rules37 -> 38
warrior    4.81 ->   6.47 (+1.66)  floor 17.3->17.3
rogue      3.78 ->   5.00 (+1.22)  floor 16.0->15.9
ranger     4.97 ->   5.94 (+0.97)  floor 16.8->17.0
mage       4.00 ->   4.97 (+0.97)  floor 17.9->17.9
cleric     4.47 ->   5.97 (+1.50)  floor 19.2->19.3
-- per oath (rules 38, by sworn clan; '-' none sworn): n, win%, floor, rounds/fight, dealt/round, taken/round, gain acts/fight, gain amt/fight, cost acts/fight, cost amt/fight; ends: <=10 / 11-20 / 21-29 / won
warrior  -         n=  826 win   0.0 floor   9.4 r/f  4.9 dealt/r   9.2 taken/r  2.8 gain  0.0/  0.0 cost  0.0/  0.0 ends 74/26/0/0
warrior  dominion  n=  568 win   8.1 floor  20.8 r/f  5.0 dealt/r  18.3 taken/r  2.7 gain  2.2/  4.1 cost  1.0/  0.0 ends 0/51/41/8
warrior  vigil     n= 1127 win   9.4 floor  20.0 r/f  5.6 dealt/r  15.9 taken/r  3.1 gain  2.6/  4.2 cost  2.8/  8.4 ends 0/55/35/9
warrior  compact   n=  621 win   7.4 floor  19.4 r/f  5.3 dealt/r  15.7 taken/r  2.8 gain  1.8/  5.4 cost  2.4/  4.7 ends 0/62/30/7
warrior  mire      n=    7 win  14.3 floor  17.1 r/f  5.4 dealt/r  15.4 taken/r  2.3 gain  1.9/  3.2 cost  0.4/  1.1 ends 0/71/14/14
warrior  crows     n=   51 win  15.7 floor  21.1 r/f  5.3 dealt/r  18.5 taken/r  2.5 gain  2.7/  0.0 cost  0.7/  1.5 ends 0/47/37/16
rogue    -         n= 1185 win   0.0 floor   9.9 r/f  4.2 dealt/r   9.8 taken/r  2.8 gain  0.0/  0.0 cost  0.0/  0.0 ends 68/32/0/0
rogue    dominion  n=  313 win  12.8 floor  21.0 r/f  4.9 dealt/r  16.2 taken/r  2.4 gain  2.4/  4.5 cost  1.1/  0.0 ends 0/52/35/13
rogue    vigil     n=  175 win  11.4 floor  20.9 r/f  4.8 dealt/r  17.1 taken/r  2.9 gain  1.9/  3.4 cost  2.5/  7.6 ends 0/54/34/11
rogue    compact   n=   34 win  14.7 floor  21.4 r/f  5.9 dealt/r  12.9 taken/r  2.3 gain  2.1/  7.7 cost  2.8/  5.7 ends 0/44/41/15
rogue    mire      n=  391 win   4.1 floor  18.6 r/f  4.5 dealt/r  15.3 taken/r  2.4 gain  1.7/  3.1 cost  0.4/  1.2 ends 0/69/27/4
rogue    crows     n= 1102 win   7.2 floor  19.0 r/f  4.7 dealt/r  16.0 taken/r  2.6 gain  2.4/  0.0 cost  0.5/  1.3 ends 0/66/27/7
ranger   -         n= 1005 win   0.0 floor   9.1 r/f  4.7 dealt/r   7.9 taken/r  2.7 gain  0.0/  0.0 cost  0.0/  0.0 ends 74/26/0/0
ranger   dominion  n=  483 win  13.0 floor  22.1 r/f  5.4 dealt/r  14.9 taken/r  2.3 gain  2.8/  5.1 cost  1.0/  0.0 ends 0/41/46/13
ranger   vigil     n=   66 win   9.1 floor  19.6 r/f  5.0 dealt/r  15.2 taken/r  2.8 gain  1.9/  3.3 cost  2.6/  7.9 ends 0/56/35/9
ranger   compact   n=  186 win  10.2 floor  20.4 r/f  5.1 dealt/r  14.2 taken/r  2.5 gain  1.4/  4.2 cost  2.5/  5.0 ends 0/53/37/10
ranger   mire      n=  395 win   6.3 floor  20.2 r/f  5.1 dealt/r  13.4 taken/r  2.2 gain  2.2/  4.0 cost  0.5/  1.4 ends 0/54/40/6
ranger   crows     n= 1065 win   7.2 floor  20.1 r/f  4.9 dealt/r  15.3 taken/r  2.3 gain  2.6/  0.0 cost  0.5/  1.2 ends 0/54/39/7
mage     -         n=  827 win   0.0 floor  12.1 r/f  2.9 dealt/r  10.5 taken/r  1.9 gain  0.0/  0.0 cost  0.0/  0.0 ends 12/88/0/0
mage     dominion  n= 1354 win   7.7 floor  20.1 r/f  3.6 dealt/r  15.6 taken/r  1.8 gain  1.8/  3.2 cost  0.8/  0.0 ends 0/53/39/8
mage     vigil     n=  249 win   5.6 floor  19.5 r/f  3.6 dealt/r  15.1 taken/r  2.2 gain  1.5/  2.5 cost  1.9/  5.7 ends 0/58/36/6
mage     compact   n=  142 win   5.6 floor  19.7 r/f  4.4 dealt/r  10.9 taken/r  1.8 gain  1.6/  4.8 cost  2.2/  4.4 ends 0/53/42/6
mage     mire      n=  378 win   4.2 floor  18.8 r/f  3.4 dealt/r  14.8 taken/r  1.8 gain  1.3/  2.4 cost  0.4/  1.3 ends 0/63/33/4
mage     crows     n=  250 win   6.8 floor  21.3 r/f  3.6 dealt/r  16.5 taken/r  2.0 gain  2.0/  0.0 cost  0.4/  0.9 ends 0/44/49/7
cleric   -         n=  591 win   0.0 floor  11.6 r/f  3.6 dealt/r  12.1 taken/r  2.5 gain  0.0/  0.0 cost  0.0/  0.0 ends 20/80/0/0
cleric   dominion  n= 1641 win   7.7 floor  20.9 r/f  4.1 dealt/r  19.7 taken/r  2.4 gain  2.1/  3.8 cost  0.9/  0.0 ends 0/46/47/8
cleric   vigil     n=  559 win   5.4 floor  21.4 r/f  4.2 dealt/r  18.2 taken/r  2.5 gain  1.0/  1.8 cost  2.1/  6.4 ends 0/43/52/5
cleric   compact   n=   54 win  16.7 floor  23.0 r/f  4.2 dealt/r  17.3 taken/r  2.2 gain  2.1/ 10.6 cost  2.3/  4.6 ends 0/33/50/17
cleric   mire      n=  159 win   8.8 floor  21.0 r/f  4.3 dealt/r  20.9 taken/r  2.7 gain  1.9/  3.5 cost  0.5/  1.5 ends 0/49/42/9
cleric   crows     n=  196 win   5.6 floor  20.8 r/f  3.9 dealt/r  20.3 taken/r  2.5 gain  2.1/  0.0 cost  0.4/  0.9 ends 0/43/51/6

== all: overall win rules37 -> 38
warrior   28.88 ->  36.03 (+7.16)  floor 25.2->25.4
rogue     29.31 ->  30.84 (+1.53)  floor 24.7->24.8
ranger    30.62 ->  34.53 (+3.91)  floor 26.1->26.4
mage      24.34 ->  28.91 (+4.56)  floor 24.6->24.9
cleric    20.12 ->  23.56 (+3.44)  floor 24.1->24.3
-- per oath (rules 38, by sworn clan; '-' none sworn): n, win%, floor, rounds/fight, dealt/round, taken/round, gain acts/fight, gain amt/fight, cost acts/fight, cost amt/fight; ends: <=10 / 11-20 / 21-29 / won
warrior  -         n=   70 win   0.0 floor  10.1 r/f  3.1 dealt/r  11.2 taken/r  2.8 gain  0.0/  0.0 cost  0.0/  0.0 ends 57/43/0/0
warrior  dominion  n=  884 win  38.2 floor  26.0 r/f  4.2 dealt/r  21.4 taken/r  2.7 gain  2.6/  4.4 cost  1.3/  0.0 ends 1/14/47/38
warrior  vigil     n= 1181 win  35.6 floor  25.4 r/f  4.9 dealt/r  18.1 taken/r  3.2 gain  2.7/  4.3 cost  3.3/  9.9 ends 0/18/46/36
warrior  compact   n= 1015 win  37.5 floor  25.9 r/f  4.4 dealt/r  18.7 taken/r  2.9 gain  2.1/  6.4 cost  2.9/  5.8 ends 0/17/46/38
warrior  mire      n=   11 win  18.2 floor  24.8 r/f  4.2 dealt/r  20.2 taken/r  2.6 gain  2.2/  3.5 cost  0.5/  1.6 ends 0/27/55/18
warrior  crows     n=   39 win  30.8 floor  26.1 r/f  4.1 dealt/r  22.1 taken/r  2.5 gain  2.8/  0.0 cost  0.7/  1.5 ends 0/15/54/31
rogue    -         n=  127 win   0.0 floor  11.4 r/f  2.9 dealt/r  11.6 taken/r  3.0 gain  0.0/  0.0 cost  0.0/  0.0 ends 31/69/0/0
rogue    dominion  n=  408 win  39.0 floor  25.9 r/f  4.2 dealt/r  18.2 taken/r  2.5 gain  2.8/  4.6 cost  1.3/  0.0 ends 0/19/42/39
rogue    vigil     n=  245 win  41.6 floor  26.4 r/f  4.3 dealt/r  18.3 taken/r  3.1 gain  2.0/  3.8 cost  2.7/  8.2 ends 0/18/40/42
rogue    compact   n=   48 win  50.0 floor  26.9 r/f  4.9 dealt/r  15.1 taken/r  2.6 gain  2.2/  7.5 cost  3.1/  6.1 ends 0/10/40/50
rogue    mire      n=  833 win  27.3 floor  24.6 r/f  3.9 dealt/r  18.6 taken/r  2.4 gain  2.2/  3.6 cost  0.5/  1.6 ends 1/26/46/27
rogue    crows     n= 1539 win  30.9 floor  25.4 r/f  4.0 dealt/r  18.8 taken/r  2.6 gain  2.9/  0.0 cost  0.7/  1.7 ends 1/20/48/31
ranger   -         n=   65 win   0.0 floor  11.5 r/f  3.5 dealt/r   9.4 taken/r  3.3 gain  0.0/  0.0 cost  0.0/  0.0 ends 26/74/0/0
ranger   dominion  n=  639 win  45.2 floor  27.3 r/f  4.7 dealt/r  16.1 taken/r  2.5 gain  3.1/  5.1 cost  1.4/  0.0 ends 0/11/44/45
ranger   vigil     n=  100 win  27.0 floor  25.7 r/f  4.9 dealt/r  15.9 taken/r  3.4 gain  2.5/  3.9 cost  3.4/ 10.3 ends 0/16/57/27
ranger   compact   n=  287 win  36.2 floor  26.6 r/f  4.7 dealt/r  15.4 taken/r  2.9 gain  1.8/  5.4 cost  3.1/  6.2 ends 0/12/52/36
ranger   mire      n=  566 win  35.9 floor  27.0 r/f  4.5 dealt/r  15.6 taken/r  2.5 gain  2.6/  4.4 cost  0.6/  1.7 ends 0/10/54/36
ranger   crows     n= 1543 win  31.2 floor  26.4 r/f  4.3 dealt/r  17.2 taken/r  2.7 gain  3.1/  0.0 cost  0.8/  1.8 ends 1/13/55/31
mage     -         n=  127 win   0.0 floor  12.6 r/f  1.9 dealt/r  12.1 taken/r  2.0 gain  0.0/  0.0 cost  0.0/  0.0 ends 3/97/0/0
mage     dominion  n= 1848 win  31.3 floor  25.5 r/f  3.1 dealt/r  18.0 taken/r  1.9 gain  2.0/  3.4 cost  1.0/  0.0 ends 0/17/52/31
mage     vigil     n=  341 win  29.9 floor  25.1 r/f  3.3 dealt/r  16.5 taken/r  2.5 gain  1.7/  2.9 cost  2.3/  6.8 ends 0/18/52/30
mage     compact   n=  140 win  44.3 floor  26.3 r/f  3.8 dealt/r  12.8 taken/r  1.8 gain  1.9/  6.0 cost  2.6/  5.2 ends 0/14/42/44
mage     mire      n=  430 win  26.3 floor  25.0 r/f  3.0 dealt/r  17.9 taken/r  1.9 gain  1.5/  2.7 cost  0.5/  1.5 ends 0/19/55/26
mage     crows     n=  314 win  22.0 floor  25.4 r/f  3.1 dealt/r  19.2 taken/r  2.1 gain  2.1/  0.0 cost  0.4/  1.0 ends 0/15/63/22
cleric   -         n=  168 win   0.0 floor  11.0 r/f  2.7 dealt/r  12.8 taken/r  3.2 gain  0.0/  0.0 cost  0.0/  0.0 ends 33/67/0/0
cleric   dominion  n= 1874 win  26.3 floor  25.0 r/f  3.8 dealt/r  21.6 taken/r  2.9 gain  2.3/  3.8 cost  1.1/  0.0 ends 1/17/56/26
cleric   vigil     n=  657 win  20.9 floor  24.8 r/f  3.9 dealt/r  20.0 taken/r  3.1 gain  1.1/  2.0 cost  2.2/  6.5 ends 0/18/61/21
cleric   compact   n=   61 win  36.1 floor  25.9 r/f  3.6 dealt/r  17.9 taken/r  2.2 gain  1.9/  8.4 cost  2.3/  4.6 ends 0/11/52/36
cleric   mire      n=  222 win  21.2 floor  25.0 r/f  3.9 dealt/r  22.1 taken/r  3.2 gain  2.0/  3.4 cost  0.5/  1.5 ends 0/16/63/21
cleric   crows     n=  218 win  25.7 floor  25.2 r/f  3.5 dealt/r  22.9 taken/r  2.8 gain  2.2/  0.0 cost  0.4/  1.0 ends 0/16/59/26
```

## The mix put to the user (branch claude/core-553-mix)

Three numbers differ from the first play branch (claude/core-553 @bcd219927):

- **Dominion**: Attack faces +1/+2/+3, Skill strikes +1/+1/+2 (was +1/+2/+3 on
  every hit). Two rolls a round, as before.
- **Mire**: each fight starts with 2 poison on the hero (was 3).
- **Crows**: Momentum holds through 1/2/3 hits (was 0/1/2).

Vigil and Compact (hits −2) are unchanged. Penitents is set aside.

### Each oath sworn on purpose

Sworn from floor 1, every unlock, the same seeds 1 to 800 per cell, win %.
"Unsworn" is the same seeds with no oath ever offered.

| | unsworn | Dominion | Vigil | Compact | Mire | Crows | spread |
|---|---|---|---|---|---|---|---|
| warrior | 27.6 | 34.1 | 35.8 | 36.5 | 32.0 | 34.1 | 4.5 |
| rogue | 28.8 | 30.5 | 34.8 | 34.0 | 30.5 | 29.8 | 5.0 |
| ranger | 26.8 | 37.4 | 32.2 | 33.1 | 35.2 | 32.0 | 5.4 |
| mage | 24.5 | 31.8 | 31.9 | 29.0 | 26.4 | 30.5 | 5.5 |
| cleric | 17.0 | 22.0 | 19.2 | 24.4 | 21.5 | 21.6 | 5.2 |

How precise these are: with n = 800 a cell is good to about ±3 points (95 %).
The rogue's Dominion, Mire and Crows, 1 to 2 points over unsworn, are level
with it rather than better. What the table does show is that no oath is
clearly worse than not swearing, and that inside a calling the oaths sit
within about 5 points of each other.

The variants measured on the way (same table):

- Dominion on every hit: 39.9 / 36.8 / 43.4 / 33.5 / 25.0.
- Dominion with +1 on Skill strikes at every level: 30.6 / 27.8 / 34.8 / 29.9 /
  19.2.
- Mire as first built (start poison 3): 29.5 / 25.1 / 32.1 / 24.4 / 21.4.
- Mire with foes poisoned 4 rounds: no change. A hit re-applies the poison
  before it runs out.
- Mire with poison 2/3/4 a hit: 32.2 / 29.1 / 33.9 / 27.1 / 24.0.
- Crows holding through 0/1/2 hits: 32.8 / 28.8 / 29.5 / 27.8 / 19.8.

### The natural climb with the mix

Rules 37 against 38, the bot swearing where it does, 3,200 climbs per
calling, paired seeds, win %:

| | new player | every unlock |
|---|---|---|
| warrior | 4.81 → 6.00 | 28.88 → 34.94 (+6.1) |
| rogue | 3.78 → 4.66 | 29.31 → 31.44 (+2.1) |
| ranger | 4.97 → 6.19 | 30.62 → 34.34 (+3.7) |
| mage | 4.00 → 4.78 | 24.34 → 27.88 (+3.5) |
| cleric | 4.47 → 5.31 | 20.12 → 22.53 (+2.4) |
| all | 4.41 → 5.39 (+0.98) | 26.66 → 30.23 (+3.57) |

What the simulator can't see:

- the clan's die at step II (the bot never rolls a clan's die);
- what a lost third roll costs a player;
- choosing an oath to suit a build;
- a player's timing to keep Crows' Momentum.

## The final rules (rules 38, 2.10.561)

The user's yes of 30 December 2026: set B with the Compact's riposte.
Measured on the release code (claude/core-561), seeds as above.

- **Dominion**: Attack faces +1/+2/+3, Skill strikes +1/+1/+2; a roll fewer each round.
- **Vigil**: heal 1/2/3 as each round opens; hits deal 2/3/4 less (never below 1).
- **Compact**: 25/40/55% of what is blocked is stored and added to the next hit that lands (a hit that lands nothing keeps it); hits deal 2 less.
- **Mire**: each hit that lands adds 1/2/3 poison to the foe's, up to 4; 3 poison on the hero as each fight opens.
- **Crows**: Momentum builds twice as fast and survives the first 1/2/3 hits taken each fight; past those, a hit ends it.
- Growth at floors 15 and 25 (depths 12 and 18); the clan's die at step II; Penitents set aside.

### The natural climb (rules 37 → 38, 3,200 climbs per cell)

| calling | new player, 37 | 38 | change | every unlock, 37 | 38 | change |
|---|---|---|---|---|---|---|
| warrior | 4.81 | 5.91 | +1.09 | 28.88 | 34.53 | +5.66 |
| rogue | 3.78 | 4.53 | +0.75 | 29.31 | 31.19 | +1.87 |
| ranger | 4.97 | 5.81 | +0.84 | 30.62 | 34.88 | +4.25 |
| mage | 4.00 | 4.47 | +0.47 | 24.34 | 27.53 | +3.19 |
| cleric | 4.47 | 5.38 | +0.91 | 20.12 | 22.56 | +2.44 |
| all | 4.41 | 5.22 | **+0.81** | 26.66 | 30.14 | **+3.48** |

New players stay within the 1.5-point target. The cleric with every unlock
is at 22.6 %, under its 27 % limit.

### Each oath sworn from floor 1 (every unlock, 800 climbs per cell, about ±3)

| oath | warrior | rogue | ranger | mage | cleric |
|---|---|---|---|---|---|
| unsworn | 27.6 | 28.8 | 26.8 | 24.5 | 17.0 |
| Dominion | 34.1 | 30.5 | 37.4 | 31.8 | 22.0 |
| Vigil | 35.8 | 34.8 | 31.6 | 30.8 | 19.2 |
| Compact | 37.1 | 33.1 | 32.9 | 29.9 | 28.4 |
| Mire | 34.2 | 29.4 | 35.9 | 25.5 | 24.4 |
| Crows | 34.1 | 29.8 | 32.0 | 30.5 | 21.6 |
| spread | 3.0 | 5.4 | 5.8 | 6.2 | 9.1 |

No oath falls under unsworn: the nearest are the rogue's Mire (+0.6) and the
mage's Mire (+1.0). The cleric's Compact leads its other oaths by 4 to 9
points: its small hits gain most from a stored riposte, and its long fights
fill the store. The user chose the riposte at 25/40/55 % knowing this
(20/30/40 % would close the cleric's gap and open the ranger's).

The bot never keeps a Defend face: what fills the Compact's store here is
the armour and the guard. A player who keeps Defend faces fills it faster.

The live pin (qa_tower_live_pin_test, seeds 1 to 500): no unlocks 31 / 174 /
8824 (rules 37: 19 / 162 / 8576), all unlocks 140 / 402 / 12426 (133 / 395 /
12339).
