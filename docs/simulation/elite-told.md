# Rules 33: the Elite told, and every rank does something (26 December 2026)

Two faults found in play, fixed for new climbs on rules 33 (TowerRun.eliteTold,
TowerRun.rankFloor); a climb begun before keeps its rules.

## 1. The Elite told before its fight

QA's replay (seed 681102426, floor 2): a lone foe became an Elite as the fight
opened (`rollFightElite`, `eliteChance` 12 %), which no page could announce,
and the win paid nothing extra (coins, XP and loot read the floor's plan).

Rules 33 settles the floor's Elite before the fight, on the same 12 %, from the
floor's own stream (`TowerStream.towerElite`, `towerEliteToldFloorOf`): the
banner reads `TowerFloor.elite`, the fight draws none (`eliteTold`). QA's guard
`qa_tower_elite_told_test`: 98 lone fights, 0 wrong (14 on rules 32).

How the settled Elite pays was measured, 4,000 climbs a calling, every unlock,
Heat 0, seeds 1 to 4000 (win %):

| calling | rules 32 | a0 told, paid as today | a told, paid in full | b told, coins + loot, no extra XP |
|---|---|---|---|---|
| warrior | 25.80 | 25.82 | 25.43 | 25.75 |
| mage | 22.40 | 22.43 | 22.00 | 22.50 |
| rogue | 28.57 | 28.70 | 27.60 | 28.60 |
| cleric | 19.35 | 19.27 | 18.80 | 19.12 |
| ranger | 23.90 | 23.88 | 23.35 | 24.35 |

(a) costs about half a point a calling, confirmed on seeds 4001 to 8000 (rogue
28.43 against 27.88, cleric 20.43 against 20.15); the XP alone (c) and the coins
and loot alone (b) are each neutral, so the cost is their sum, not a foe scaling
(foes do not scale on the hero's level). (b) is the rule: `TowerFloor.elitePays`
(coins, loot) and `elitePaysXp` (false for a settled Elite the plan did not make).
The bot never dodges a told Elite; a player can talk past one only on a parley
floor (4 of 160 told Elites, 400 seeds).

## 2. Every rank gains at least one on its main number

Core-2's count: a rank adds +25 % to damageMod and heal and +0.1 to the
multiplier, rounded, so many ranks moved nothing (base damage 4: 46 of 276 rank
steps; Channel and Prayer's mana never moved, and they struck for 1 instead).
Today (rules 32, 1,000 climbs a calling) an empty rank is shown 0.04 to 0.29
times a climb and taken 0.01 to 0.12 times.

Rules 33 (`applySkillTier`'s rankFloor): each rank at least +1 on the skill's
main number (`skillPowerAt` at the hero's base damage; a step that already moves
keeps its own); Channel and Prayer +1 mana a rank and their multiplier kept (no
strike). 0 empty steps at every base 3 to 10. The rank die says "Mana 2 to 3".

On top of (b), 4,000 climbs a calling (win %): r1 (this rule) warrior 25.60,
mage 22.90, rogue 28.62, cleric 19.20, ranger 24.48; r2 (an empty rank not
offered, not kept) 25.45, 22.35, 28.60, 19.12, 23.68. Both within noise of (b)
(one set of 4,000 is about ±0.9). The newcomer guard (qa_tower_sim_test) holds
on rules 33.

A rank that still gains nothing on rules 33 (Winter's Hush, whose step moves
no number) is not offered.

## 3. As shipped

Rules 33 live (b + r1), commit 01fff6eb7, `test/sim_job_elite_told_test.dart`
(its out file's first line: `# rules 33 rankFloor true eliteTold true`). 4,000
climbs a calling, all unlocks, Heat 0, seeds 1 to 4000, run on QA's machine
after it matched one of Core's jobs seed for seed.

| calling | rules 32 | rules 33 | change |
|---|---|---|---|
| warrior | 25.80 | 25.78 | -0.02 |
| mage | 22.40 | 22.53 | +0.13 |
| rogue | 28.57 | 28.63 | +0.06 |
| cleric | 19.35 | 19.13 | -0.22 |
| ranger | 23.90 | 24.55 | +0.65 |

Every calling within noise (a difference of two sets of 4,000 is about ±1.0).

The same job measures a Descent with `RDESC=1`. A Descent's rules are capped
at 16, so its header reads `rules 16`, and the rank floor is on only for a
descent begun on rules 33.

Descent, begun on rules 32 (no rank floor) and on rules 33 (rank floor; the
told Elite is never drawn in a Descent), 4,000 descents a calling, all unlocks,
seeds 1 to 4000, same commit, run by QA (win %):

| calling | rules 32 | rules 33 |
|---|---|---|
| warrior | 32.15 | 32.18 |
| mage | 41.98 | 42.00 |
| rogue | 25.28 | 25.28 |
| cleric | 27.30 | 27.30 |
| ranger | 30.90 | 30.93 |

At most one win in 4,000 apart: the rank floor touches a Descent's fights, it
does not move them.

The caps, seeds 1 to 8000, Heat 0, rules 32 → 33 (QA, on c14d2dca8):

| guard | rules 32 | rules 33 | cap |
|---|---|---|---|
| new player (no unlocks) | 3.83 | 3.76 | 4 |
| careful mage (greedy / spell) | 22.64 / 18.11 | 22.80 / 18.38 | 25 |
| careful cleric (greedy / spell) | 24.40 / 24.41 | 24.32 / 24.36 | 27 |

The new player on fresh seeds 8001 to 16000: 4.03 → 4.14 % (322 → 331 wins),
so 3.93 → 3.95 % on 16,000. Rules 33 does not move it, but it sits right at
the 4 % cap; whether to trim is the manager's or the user's call. A change that
helps a new player needs a 16,000-seed reading first.
