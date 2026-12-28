# The simulator's fight against the app's (a study: nothing live)

QA's docs/qa/descent-540.md (on claude/qa): the app's fight plays things the
simulator does not, so every measured win since they shipped is the
simulator's, not the player's. Branch `claude/core-sim-fight`; switches in
`lib/data/sim_combat.dart` (off: today's simulator, unchanged); job
`test/sim_job_app_fight_test.dart`.

## What the simulator did not play

| In the app | In the simulator before | Now (switch) |
|---|---|---|
| **Momentum** (fight_rounds.dart): each blow landed adds 1 up to 3, a blow taken takes 1 off; at 3 the next strike is a sure critical and it starts over | none | `simMomentum` |
| Hawk's Mark fills the momentum (`chargesMomentum`) | none | with `simMomentum` |
| An **Echo** face plays the face played last round, and since the December fixes the calling's meter counts the copy | the face as printed | `simEchoFaces` |
| A ward on the shield (Thornwall, Frost Margin) lays its status on the foe that strikes it | none | `simWardBite` |
| Windwalker grants a roll to the next round (`bonusRolls`) | none | `simBonusRolls` |
| The December fixes' Hex (only the face that stays pays) and the spell's sky on damage only | already as the app | — |

## What it does to the measured wins

Same seeds, paired (95 %), Heat 0, today's rules (36), no memory:

| Guard | Simulator today | With the app's fight | Change | Cap |
|---|---|---|---|---|
| new player, 16,000 climbs | 3.93 % | **4.58 %** | +0.65 ± 0.27 | **4** |
| careful mage (greedy / spell), 2,400 | 23.04 / 17.71 % | 24.29 / 18.54 % | +1.25 / +0.83 (± 1.1) | 25 |
| careful cleric (greedy / spell), 2,400 | 23.12 / 22.96 % | 24.08 / 24.00 % | +0.96 / +1.04 (± 0.8) | 27 |
| every unlock, Tower, 4,000 | 24.30 % | 25.80 % | +1.50 ± 1.04 | |
| Descent, new player, 4,000 | 4.58 % | 5.67 % | +1.10 ± 0.60 | |
| Descent, every unlock, 4,000 | 31.05 % | 33.23 % | +2.17 ± 1.14 | |

**All of it is the momentum**: with the momentum alone the every-unlock
Tower reads the same 25.80 % on the same seeds. The other three barely
play: in all those climbs an Echo face played 241 times, Hawk's Mark
charged 71 times, Windwalker granted 132 rolls, and no ward ever bit
(Thornwall and Frost Margin are among the skills the Tower almost never
deals, towerPoolTrim's list). The momentum surge played 384,504 times.

Plainly: the players have always been a little stronger than the
simulator said, by about +0.7 point for a new player and +1 to +2 for the
others, because every third blow or so of theirs lands a sure critical the
simulator never gave. **The new player's real win rate is about 4.6 %,
over the 4 % cap**; the careful mage reads 24.3 % against its 25 % cap.

## How close the momentum is to the app's

The simulator's hero is alone, so the party's momentum is his: each strike
that deals damage adds its blows (a Flurry's two; a skill's strikes), each
blow taken takes 1 off, and a full momentum makes his next Attack or Skill
face a sure critical. The app gives the surge to the strike the player picks
(the simulator: the next one), and a sign's or a perk's head start (none in
the Tower's) is not played. Close enough to read the size; the rate itself
could move by a few tenths with a closer model.

## Not done

Nothing live. Turning the switches on as the simulator's default moves every
pinned number of the Tower's tests (the live pin, the careful caps, the new
player's cap, the Descent pin): that is a re-pin with QA's yes, after the
user decides what to do with the cap.
