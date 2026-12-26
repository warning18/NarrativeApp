# Why new players' climbs end on floor 10 (#1241)

Core-2, 26 December 2026, on main 2.10.510. The study moved no rule; what shipped
from it is at the end.
Climbs with no unlocks at Heat 0, played by the Tower's bot, seeds 1 to 8000
for each calling (40,000 climbs) unless said otherwise. "±" is the 95% margin
of a difference between the same seeds.

## In short

- It still holds: **18.2% of new rogues' climbs end on floor 10**.
- The hero arrives worn, with one potion. After floor 7 nothing on offer
  heals, so a warning alone changes nothing.
- **Proposal: a merchant on floor 9's landing**, as floor 19 has before the
  floor-20 boss, with one line saying who waits above. Rogue 18.2 → 7.8%,
  all callings 8.2 → 3.4%.
- The cost: new players' wins go from about 3.7 to 3.9%, under the 4% cap
  with almost no room left.

## Where the climbs end

| calling | end on floor 10 | end before it | floors that end most climbs | average floor | wins |
|---|---|---|---|---|---|
| warrior | 8.4% | 19.4% | 10 (8.4), 9 (8.1), 16 (6.4) | 16.1 | 3.6% |
| **rogue** | **18.2%** | 19.2% | **10 (18.2)**, 9 (8.0), 13 (7.1) | 14.9 | 3.9% |
| ranger | 11.9% | 22.1% | 10 (11.9), 13 (7.5), 9 (6.6) | 15.2 | 3.3% |
| mage | 1.4% | 3.2% | 13 (11.0), 11 (9.3), 15 (8.5) | 17.6 | 3.5% |
| cleric | 1.1% | 3.4% | 13 (12.8), 23 (8.7), 18 (8.2) | 19.1 | 4.9% |

With every unlock, 0.8% of the rogues' climbs end there and at most 0.4% of
the others' (seeds 1 to 4000): this is a new player's wall only.

## What kills them

Rogues at the giant's door (seeds 1 to 4000):

| | health on arrival | potions | rounds |
|---|---|---|---|
| those who win | 76% | 2.5 | 8.2 |
| those who fall | 55% | 1.4 | 6.9 |

42% of the rogues arrive with a single potion. Of those also under 60%
health, two in three fall; at 95% health or more, one in eleven.

The same floor-10 fight, fought again 10 times from each arrival with one
thing changed (1,000 climbs a calling). Share of fights lost:

| change | warrior | rogue | ranger |
|---|---|---|---|
| none | 9.2% | **21.0%** | 14.6% |
| arrives at full health | 1.3 | 8.3 | 6.3 |
| one more potion | 4.6 | 12.3 | 7.9 |
| two more potions | 2.0 | 6.8 | 4.5 |
| full health and one more potion | 0.5 | 4.0 | 3.4 |
| the giant's damage 5, not 6 | 5.8 | 9.8 | 8.9 |
| the giant's health 58, not 68 | 5.9 | 13.6 | 9.1 |
| the giant without its Smite | 3.8 | 11.2 | 6.7 |
| the giant without its weakness | 9.3 | 21.0 | 14.7 |

- **It is wear, not a burst.** The last round takes 14% of the rogue's max
  health on average.
- **The rogue needs about 8 rounds**, the mage 3.5: twice the blows to take.
- **Telling the weakness would not help them.** The giant is weak to
  Electricity, which these three callings do not deal. It is what carries the
  mage: 1.7% of its fights lost, 23.9% without it.
- **Nothing on offer heals after floor 7.** The last loot table and the last
  sure merchant door are floor 7's. Floors 8 and 9 give 10% of the health
  back and, at most, a card (a skill, a spell, a stat).

## What was tried

| | rogue, floor 10 | all, floor 10 | average floor, all | wins, all |
|---|---|---|---|---|
| today | 18.2% | 8.2% | 16.57 | 3.83% |
| **A. a merchant on floor 9's landing** | **7.8%** | **3.4%** | **16.97** | **3.95%** |
| B. A, and the giant ×.86 for the rogue (now ×.90) | 4.4% | 2.7% | 17.03 | 3.96% |
| C. floor 10's merchant moved to floor 9 | 7.8% | 3.4% | 16.65 | 3.76% |

On seeds 1 to 4000 only (today: rogue 19.2%, all 8.4%, wins 3.77%):

| | rogue, floor 10 | all, floor 10 | wins, all |
|---|---|---|---|
| a warning alone (after floor 7, the hurt take a Rest door, the others a Market) | 19.4% | 8.4% | 3.79% |
| 30% of the health given free before the giant | 10.4% | 4.4% | 3.83% |
| the giant ×.82 for the rogue, nothing else | 11.4% | 6.8% | 3.75% |
| A, and a warned player who buys the salve under 90% health | 7.2% | 3.1% | 3.88% |

- **A is affordable.** Before the giant most rogues hold 3 to 11 coins, and
  salve and potions are half price up to floor 10. 91% of the rogues who
  meet the stall buy the potions, 25% the salve. The boon plays no part.
- **C only moves the wall**: the deaths go to floors 11 to 13 and the average
  floor hardly rises.
- **Veterans are not touched by A** (every unlock, seeds 1 to 4000): wins
  23.88 → 23.96% (+0.09 ± 0.35).

## The 4% cap

The guard's own draw (the calling drawn by the seed), two sets of 8,000:

| | seeds 1 to 8000 (the guard) | seeds 8001 to 16000 | both |
|---|---|---|---|
| today | 3.59% | 3.80% | 3.69% |
| A | 3.83% | 4.00% | 3.91% |
| A, the warned player | 3.70% | 4.06% | 3.88% |
| B | 3.74% | 3.99% | 3.86% |
| C | 3.69% | 3.74% | 3.71% |

A passes the guard, but leaves about 0.1 point. An 8,000-climb reading moves
by about 0.2, so any later change that helps new players could turn it red.

## Proposal

1. **A merchant on floor 9's landing** for new climbs: floor 9 added to
   `towerR11ShopFloors` behind a switch saved with the climb.
2. **The stall says why it is there**, in one line for Narrative, along the
   lines of "The Blank Judge waits above. Mend first, and carry two potions."

B is not needed: with A the rogue's worst floor is 13, as the mage's and the
cleric's are. If the 4% cap must keep more room, the giant ×.82 for the rogue
alone is the cheaper choice: it costs no wins, but does nothing for the
warrior and the ranger.

## Shipped in 2.10.515

Proposal A, on the user's yes of 26 December 2026 (told that new players'
wins may sit slightly above 4%), together with Whirlwind's 0.5 splash
(#1879): `lib/data/tower/tower_floor9_stall.dart`, saved with the
climb (`TowerRun.floor9Stall`), so a climb under way keeps its rules; never in
the Green Descent. The trader's line there is Narrative's.

New players' wins with both, on the guard's own draw:

| | seeds 1 to 8000 (the guard) | seeds 8001 to 16000 | all 16,000 |
|---|---|---|---|
| main 2.10.510 | 3.59% | 3.80% | 3.69% |
| 2.10.513 (the simulator plays the skills' extras) | 3.60% | 3.84% | 3.72% |
| and Whirlwind's 0.5 splash | 3.60% | 3.86% | 3.73% |
| 2.10.513 and the merchant | 3.83% | 4.01% | 3.92% |
| **all three** | **3.83%** | **4.03%** | **3.93%** |

Under 4% on 16,000 climbs, but the reading is good to ±0.3 points: the true
share could be a little over 4%. The two changes add up; neither feeds the
other. The merchant is the one that takes the room.

With every unlock, the careful player's ceilings hold: the mage 52 of 240
(21.7%, ceiling 25%), the cleric 608 of 2,400 (25.3%, ceiling 27%).

## Limits

The bot drinks a potion in a fight only under 40% health and buys a salve
only under 60%. A careful person does better, a hurried one worse. The
warning's own effect on a real player cannot be measured here.
