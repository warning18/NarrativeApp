# The Descent: guardians' rewards, its own sky, its last guardians, the simulator's skill extras

Core's study for the manager, 25 December 2026, on main 2.10.509. Nothing here is
shipped; each part waits for the user's answer.

Method: the bot (playTowerRun), every unlock, Heat 0, the same seeds in both arms.
8,000 descents per calling unless the table says 4,000 or 2,000. One standard
error is about 0.5 point on 8,000 seeds and 0.7 on 4,000. The study switches are
on branch `claude/core-dstudy` (`towerRewardKindOverride`, `descentSkyStudy`,
`descentDepthScale`, `simSkillExtras`, harness `test/zz_ds_test.dart`).

## 4. #1798: the simulator and the skills' extras (measured first)

I made the simulated hero play a skill's extras as the fight plays them: pierce,
splash (all foes or the number named), a status on every foe, a second status,
and a cleanse. Reflect, a free reroll next round and a charged momentum are not
played yet: two skills, both rare.

Only 11 skills carry such an extra, all rare, epic or legendary. The Tower deals
them seldom (the trim list counts them "almost never dealt").

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 32.9 | 42.8 | 25.1 | 26.7 | 31.4 |
| with the extras | 32.9 | 42.9 | 25.1 | 26.7 | 31.4 |

| Tower win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 25.86 | 21.99 | 28.61 | 19.54 | 24.68 |
| with the extras | 25.86 | 22.00 | 28.61 | 19.65 | 24.77 |

How often the extras were played, per 8,000 climbs:
- cleric: Dawn Lance's pierce, 3,800 times in the Descent and 11,800 in the Tower;
- mage: splash, 480 and 2,500;
- ranger: splash, 135 and 2,500;
- warrior and rogue: never.

**Our figures are off by at most 0.11 point** (cleric and ranger in the Tower).
No guard and no cap is in question. The fix is worth making for honesty, since
a player who picks these cards on purpose gets more from them than the bot does.
It moves no pin beyond noise, so it can ship on its own, with no re-pin
expected.

## 1. #1810: the Descent pays its guardians at depths 5, 10, 15 and 20

Today, these all read the Tower's floor kind for a depth:
- marks, mastery, favour and the end tally;
- Second wind, Early word;
- a card's better rarity.

So the "guardian" rewards fall on the ordinary depths 5, 10, 15 and 20. The
change would read the Descent's own guardians at 6 and 18 (wardens) and 12 and
24 (bosses), with the same totals. Depth 24 would pay a boss, not the Tower's
top bonus.

**Marks and mastery** (between runs, read from the descents above): a descent
earns about **1 mark less on average** (from 28.2 to 27.2 for the warrior, the
same for each calling, about −3.5%), and 1 mastery point less. The reason is
that a reward now comes one depth or more later, and a descent that dies on 23
no longer collects the boss of 20. A full descent earns the same.

**In the run**, a card's better rarity and the perks move to the guardians. A
card won after the last guardian is never played, so one of the four rarity
bumps is lost.

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 32.9 | 42.8 | 25.1 | 26.7 | 31.4 |
| all at the guardians | 32.9 | 41.0 | 24.4 | 25.2 | 31.2 |

Wearing Second wind and Early word (4,000 descents each):

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| perks today | 37.0 | 44.1 | 28.8 | 26.8 | 35.8 |
| perks at the guardians, rarity too | 35.7 | 41.3 | 28.2 | 26.2 | 35.5 |
| perks at the guardians, rarity as today | 36.3 | 43.6 | 27.9 | 27.1 | 35.5 |

**Recommendation:**
- Move marks, mastery, favour, the end tally and both perks to the real
  guardians. That fixes everything players see that is wrong, and it is
  balance-neutral in the run (within 0.7 point).
- Keep the card's better rarity on the depth before each guardian (5, 10, 15,
  20). It reads as "a better card to face the guardian", and moving it costs the
  mage 1.8 and the cleric 1.5 points; the cleric is already low.
- New descents only.

## 2. #1831: the Descent's own sky

Today a descent takes the Tower's rules-16 sky, floor by floor. It brings:
- a certain sandstorm on every node of depths 15 and 20;
- no storm at its guardians;
- snow from depth 21 (Fire −25%).

The proposed table follows the Tower's rules 29 to 31: one sky per stretch,
about half of them clear, never the same weather twice running, the sky giving
one thing and taking one, and no anomaly on an ordinary depth.

| Stretch | Depths | Closed by | Sky if not clear (half the time) |
|---|---|---|---|
| The canopy | 1–6 | the first gate (6) | rain 55% / mist 45% |
| The strangler groves | 7–12 | the Bone Keeper (12) | rain 50% / mist 50% |
| The flooded ruins | 13–18 | the Waking Finger (18) | rain 45% / mist 55% |
| The Glow Cistern | 19–24 | the Gardener (24) | rain 40% / mist 60% |

- Stretches are six depths long, not five, so that a guardian closes each one,
  as in the Tower.
- A guardian's depth under rain is a thunderstorm, told ahead.
- No snow, no dust, no sandstorm.
- Its pairs are the Tower's: rain gives healing +15% and takes Fire and Burn
  −30%; mist makes foes hit 5% weaker but hides their next move.

**Effect on its own:** easier, and unevenly so, because the snow and the forced
sandstorms go:

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 32.9 | 42.8 | 25.1 | 26.7 | 31.4 |
| its own sky | 38.1 | 48.1 | 27.7 | 30.1 | 32.9 |

The mage gains the most (+5.3), the ranger the least (+1.6). With a counterweight
(the descent's foes ×1.18 for ×1.15, guardians and depths 19–20 as in part 3,
4,000 descents):

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| its own sky with the counterweight | 33.7 | 45.3 | 25.0 | 27.6 | 28.1 |

Still uneven: the mage is +2.5 and the ranger −3.3. **The sky cannot ship
without a counterweight by calling.** The knob exists already: rules 30's
Descent scale by calling past depth 5. The guess is mage 1.10 → 1.13 and ranger
1.0 → 0.97, which needs one confirming run before it is proposed. The Descent
also has no forecast box yet; UX would need towerSkiesAhead for a descent.

**Recommendation:** agree the table now. Ship it later, with the counterweight
by calling and UX's box, in one rules number.

## 3. #1859: the last guardians

Lethality is the share of the descents that reached a depth and ended there.
Today the guardians at 18 and 24 are rests:

| Lethality | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| depth 18 (guardian) | 2.5% | 1.9% | 3.5% | 0.9% | 4.1% |
| depth 24 (guardian) | 1.5% | 0.8% | 4.3% | 0.4% | 3.6% |
| depth 19 | 16.3% | 13.4% | 20.1% | 21.9% | 16.6% |

(The deadliest depth is 19, the first after the gate.) A guardian's strength is
`descentDepthScale` on top of the stand-in floor (today ×1.15 everywhere).
Settings measured, 4,000 descents each:

| Setting | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 32.9 | 42.8 | 25.1 | 26.7 | 31.4 |
| **(a)** guardians 18 ×1.30, 24 ×1.35 | 30.2 | 40.2 | 22.1 | 26.1 | 28.8 |
| **(b)** (a), and depths 19 ×1.08, 20 ×1.12 | 30.7 | 41.3 | 23.2 | 27.4 | 29.6 |
| (c) (a), and depths 19 ×1.0, 20 ×1.05, 21 ×1.08 | 33.3 | 43.9 | 25.2 | 29.9 | 30.7 |

Lethality at 18 and 24 with (a) or (b):

| Lethality | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| depth 18 | 6.5% | 5.2% | 9.2% | 1.8% | 9.2% |
| depth 24 | 5.8% | 4.8% | 11.6% | 1.4% | 10.5% |
| depth 19, with (b) | 12.9% | 11.6% | 15.7% | 19.1% | 13.6% |

- (c) makes the mage rise (+1.1) and the cleric +3.2, so it is out.
- ×1.5 and ×1.6 (2,000 descents) went too far: the ranger fell 8 points.
- The cleric barely feels the guardians, since the Kindler handles a single foe
  well (its guardians stay under 2%).

**Recommendation: (b).**
- The guardians become real fights, about 5 to 12% lethal.
- Depth 19's spike softens.
- Each calling moves within 2.2 points; the mage falls by 1.5, and the cleric,
  the low one, gains 0.7.
- New descents only.

## Summary for the user

| # | What | Effect | Recommendation |
|---|---|---|---|
| 1798 | the simulator plays the skills' extras | ≤ 0.11 point | fix; no guard or cap moves |
| 1810 | marks, mastery, favour, tally and perks at the real guardians | −1 mark and −1 mastery a descent; the run within 0.7 | yes; keep the card's better rarity before the guardian |
| 1859 | guardians 18 ×1.30 and 24 ×1.35, depths 19–20 softer | −2.2 to +0.7; mage −1.5 | yes, (b) |
| 1831 | the Descent's own sky (table above) | +1.6 to +5.3 alone | agree the table; ship later with a counterweight by calling and UX's box |

## All four together (the manager's ask, 26 December)

This combines:
- the rewards at the guardians, with the better card kept before each one;
- the guardians' option (b);
- the Descent's own sky;
- the simulator's extras;
- Core-2's #1860 (`claude/core-descent-elites`).

All of it is for new descents only, under one rules number. The counterweight
by calling uses rules 30's Descent scale past depth 5: warrior 0.99 → 1.02,
mage 1.10 → 1.15, rogue 1.00 → 1.02, cleric 1.065 → 1.08, ranger 1.00 (as
today). 8,000 descents each:

| Descent win % | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| today | 32.89 | 42.80 | 25.11 | 26.69 | 31.39 |
| #1860 alone (4,000) | 33.6 | 42.9 | 25.9 | 25.8 | 31.7 |
| all four, no counterweight (4,000) | 36.6 | 45.9 | 27.6 | 29.4 | 30.9 |
| **all four with the counterweight** | **33.24** | **42.55** | **24.55** | **27.79** | **30.19** |

The mage's figure is from its 1.15 run; the other callings were run with the
mage at 1.14, which gave it 43.02.

Every calling stays within 1.5 points of today, the mage is lower, and the
rogue stays above 24. Lethality in the combined run:

| Lethality | warrior | mage | rogue | cleric | ranger |
|---|---|---|---|---|---|
| guardian 18 | 6.0% | 4.5% | 7.5% | 2.2% | 9.8% |
| guardian 24 | 6.6% | 4.3% | 12.1% | 1.2% | 11.9% |
| depth 19 | 11.5% | 10.5% | 13.5% | 19.3% | 11.2% |
