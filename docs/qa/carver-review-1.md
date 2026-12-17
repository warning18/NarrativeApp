# Carver proposal, review 1 (QA, 17 December 2026)

Paper review of `docs/proposals/carver-skills.md` (claude/core-professions,
a0b4d883b), against main (Fury in `profession_cores.dart`,
`fight_dice_rules.dart`, `sim_fight_party_turn.dart`, `sim_fight_enemy_turn.dart`).
No code run except a small Monte Carlo of the core (below).

## Baseline: Core's numbers match mine
Core: greedy 10.4 % / 2.9 %, spell 9.9 % / 2.4 %, fresh floor 11.3. QA
(`warrior-baseline.md`, same seeds, main a1d9bb63): greedy 10.4 % / 2.9 %,
spell 9.9 % / 2.5 %, fresh greedy floor 11.3 (H3 mean floor 18.0 vs Core's 17.9,
noise). Careful (better of two) is 12.7 % / 3.9 %, which is the figure to
compare a "careful" Carver with, as the Drawer's 15.7 / 7.0 was. **Confirmed:
the proposal's baseline can stand.**

## 1. Fit with the live rules
- **Fury today** is: a damaging confirmed face +1, or the heavy blow ×2.5 when
  Fury is 5 (`fight_dice_rules.dart:910`), +1 per foe blow that gets through (per
  foe move) and +1 per blow the meter stops whole. The proposal keeps both foe
  feeds and moves the hero's feed to landing time. Fits. Two edges to spec:
  the Standfast / Burning Penance weak-link notch (+1 on a Defend / Mana face) is
  at confirm today; say whether it moves to landing (Standfast on Riposte would
  then carve on every reroll).
- **Heavy blow = the confirmed face.** It fires at confirm on whichever damaging
  face the die ends on, so reaching 5 on a reroll and then ending on a Guard
  holds the bar at 5 (good, say so in the proposal) and ending on a weak Slash
  ×2.5s a weak face. The Heavy Blow face is the ×2.5 target; the loop "reroll
  until the big face is last" is the intended play and should be the sim's policy.
- **Stun is not one system yet.** Today Shield Bash, Rockfall and Perfect Guard
  stun through the live Stun; the new "never Stunned two turns running; a boss
  is Weakened 25 %" must apply to **every** warrior Stun source, not only the
  new ones, or today's Shield Bash and the new clean break stack. Spec: the guard
  lives in the status code, per foe.
- **Reuse of live skills is fine** (Bastion Slam, Thornwall, Bulwark Stance,
  Quarry Break, Rockfall, Execute keep ids). Execute "kills below a third as a
  clean break": **exempt bosses and phased foes** (one rule: they resist stacks
  and kills), else it deletes a boss in one round.

## 2. One sentence per orientation
| Orientation | Reads in one sentence? |
|---|---|
| Bastion | Yes: "bank block in the meter, spend it as damage." Best of the five. |
| Berserk | Yes: "overflow hurts, health pays." Clear, but see §4: overflow is rare in play. |
| Breaker | Yes, but only with the Fury bar's exact-landing picture. "Land 5 without overflow to stun" is the Rime of the set and is readable. |
| Runesmith | Borderline: "a die that grows" is one sentence, but five art kinds (Etch, Steady, Pierce, Cleave, Masterwork) at 2-4 Fury each read as a menu, not an identity. First build is fine (First Rune, Etch, Steady Rune, Pierce Rune). |
| Riposte | Yes, if the parry reads. It depends on seeing the foe's die; against "?" foes (Perception) it is a guess by design, so the first hand test should be on a Perception-rich hero. |

## 3. Does "carve as it lands" double the heavy blow too much?
Monte Carlo of the core only (die of 6 faces, 4 striking; Fury 0 to 5; heavy
blow at confirm when the last face strikes and Fury is 5; foe feed per round as
shown; "today" = +1 on the confirmed face only):

| Foe feed (Fury/round) | Heavy blows per round, today | Carver, no rerolls | Carver, 1 reroll | Carver, 2 rerolls (fishing) | Overflow notches/round (fishing) |
|---|---|---|---|---|---|
| 0.6 | 0.19 | 0.21 | 0.29 | 0.37 | 0.55 |
| 1.0 | 0.25 | 0.28 | 0.36 | 0.39 | 0.86 |
| 2.0 | 0.35 | 0.40 | 0.40 | 0.49 | 1.01 |

- The heavy blow comes **about 1.4 to 2 times** as often with fishing (not
  "twice" in every case): twice only when foe feed is low, 1.4 times against
  several foes. It does not double evenly, because the top is 5 and the foes'
  blows already fill it.
- A ×2.5 on the face (1.5 extra) at 0.37 per round instead of 0.19 is about
  +30 % to +50 % damage per round before any skill. That is more than a few
  points of win rate; **expect the core alone to overshoot 15 %** against Core's
  ~10 % today, and the levers (§0: drop "stopped whole", Attack faces only, top
  6) will be needed. Run the core-alone cell first, as for the Drawer.
- **Overflow is the real cost**: at fishing, 0.55 to 1.0 notches a round are
  lost. Berserk's payoff (overflow is damage) is therefore big for free, and
  Breaker's clean break (no overflow) is rare for a fisher: the player must
  stop rerolling to land the top. That is the intended tension, but the sim's
  fisher will overflow far more than a player; the Breaker needs its own "count"
  policy.

## 4. What could explode
1. **Heavy-blow multipliers disagree.** §0 caps the heavy blow at ×3.5, but
   Rampage "+1 per overflow to its ×2.5 base (max +6)", Runic Heavy "+growth to
   the ×2.5 base (max +4)", Weighted Head ×2.75, Anvil Rhythm ×3 and
   Matriarch's Reckoning (+1 each, max +4) can stack past it. Define each as
   flat damage or as a bounded multiplier and state the order; with fishing
   (0.4 heavy blows per round) an uncapped multiplier is the climb's top killer.
2. **Berserk feeds itself.** Savage Face carves 2, Bloodlust carves 2 on a blow
   through, Red Mist hits per overflow (max +4), Frenzy hits at 5 (max +3),
   Carnage keeps overflow (max 3). Cap the sum of overflow damage per round
   (e.g. 6), not each skill. Berserk's health cost is real but War Cry,
   Blood Fury, Red Harvest and Undying heal or save: check the heal cap §0 holds
   for all four together.
3. **Bastion loop (Overbuilt, Brace, Iron Hide).** Overbuilt: block past the cap
   gives 1 Fury per 3 (once a round); Brace: 2 Fury for +3 meter; Iron Hide: each
   Fury overflow adds 1 to the meter. A cycle loses at every hop (3 to 1, 2 to
   3 to 1, 1 to 1 at best), so no net gain, **but** Iron Hide plus Overbuilt on
   a full meter at Fury 5 turns every Defend face into Fury that overflows back
   into the meter: harmless, but make "once a round" cover Iron Hide too.
4. **Stun lock (Breaker).** With the guard "never two turns running" a single
   foe is Stunned at best every other turn (its damage halves): strong against
   an elite, not a lock. The risks are (a) Earthshaker (clean break on every
   foe) and Shield Bash / Rockfall stacking on different foes in the same
   round, which Stuns the whole pack on alternate turns; (b) Perfect Fracture
   (clean break leaves 1 Fury) plus Matriarch's Reckoning and Anvil Rhythm make
   a clean break nearly every round: keep the guard strictly per foe and make a
   blocked Stun still count as the clean break only once a round. Spec what
   Crack the Shell does on a Stun the guard refused.
5. **Runesmith meter gain without a cap.** Iron Rune: "a grown face raises the
   meter by its growth when it lands": up to +3 per landing, 3 landings a
   round, so +9 a round into the meter. Add "once a round".
6. **Arts that net Fury.** Feint nets 0 at best (cost 1, +1 carve), but "one
   fewer" is pure loss; Step Back costs 1 and moves Fury 5 to 4 (net 0 with its
   own cost): fine. Add the QA guard `no art returns more Fury than it costs`
   as a `test/qa_*` file when the code lands; it needs the art list as data.
7. **Soft-locks.** None found on paper. Watch: Second Wind (Fury to 5 at a
   quarter health) and Undying (once a fight) are once-a-fight, good;
   Provoke ("foe strikes you with its weakest move") must not make a foe's
   turn skip to nothing; Measure Them reveals a hidden die and must not change
   the die the foe actually rolls.

## 5. Cost of testing each orientation
| Orientation | New simulator code | Sweep cells (per Drawer's 3 settings) | QA guards |
|---|---|---|---|
| Core alone + 3 starters | the carve-as-lands rule, a fishing policy, Set Your Feet (face-landing block), Blood Price, True Edge | 1 core cell + 1 starters cell | no-overflow-above-5, art-net-Fury list |
| Bastion | almost none (live skills, meter, a few new passives) | 2 (lock/spend variants) | meter never above cap; Overbuilt once a round |
| Breaker | the Stun guard, clean-break flag, a "count" policy | 3 (Stun on/off, boss Weaken, guard) | Stun never two turns running; boss never Stunned by a Carver skill |
| Berserk | overflow damage, Defend-carves rule | 2 | health never below 1 from Pain |
| Runesmith | per-face growth state, rune arts | 3 | growth cap; no rune on overflow |
| Riposte | parry-driven Fury, a hidden-die policy | 3 | parry only on a foe that strikes |
Cheapest first: Bastion (as Core says). Dearest: Runesmith and Riposte (new state
or new information the sim must model).

## 6. Asks of Core (through the Manager)
1. A **fishing policy** in the simulator (reroll while the last face does not
   strike or the bar is not at the target), switchable: `simCarverFish`. Today's
   greedy rerolls only weak faces (`rerollWeakFaces`), so it cannot measure the
   core. As the Drawer: a `kit` switch so a trial plays the whole first build.
2. A **count policy** for the Breaker (stop rerolling at the exact top).
3. The multiplier order and cap (§4.1), one overflow-damage cap (§4.2), and the
   guard applying to old Stun sources (§1).
4. Say whether Standfast / Burning Penance's weak-link notch moves to landing.
5. Heavy-blow base for weak faces: confirm that the ×2.5 applies to the
   confirmed face whatever its size (a Slash 1 becomes 3), as today.

QA, on the first cells (core alone, core and starters), will run the sweeps
the day the switches exist: seeds 2001-3500, 1,500 climbs per cell, careful =
better of greedy and spell (plus a fishing policy), Heat 0 and 3, warrior
only, against `warrior-baseline.md`.
