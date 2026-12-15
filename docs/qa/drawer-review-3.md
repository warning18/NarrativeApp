# Drawer review 3: revision 1 of the skills (`ce81799`, `1af73ab`)

QA, 15 December 2026. Review of `docs/proposals/drawer-skills.md` revision 1 on `claude/core-professions` (it answers reviews 1 and 2 and UX-2's foe-die note),
as a delta on [review 1](drawer-review-1.md) and [review 2](drawer-review-2.md). Paper only. Facts used: pool 4 + Wisdom; spells at 2-4; Mana faces 1 in 6 to 10;
fights of 3.1 rounds on floors 1-9, 5.5 on 10-19, 8.1 on 20-30; live Chill/Charge/Burn (`lib/combat/element_stacks.dart`, `status_effect.dart`);
`foeRealDiceLive = false` (`lib/combat/foe_real_dice.dart`).

A note on the record: Core's §6 says *Thaw*, *Crackle* and *Rime Coat* "were not in this document". They were in the first version (`ada3cad`, one line each, found by
`git show ada3cad:docs/proposals/drawer-skills.md`) and are gone from `2c0e8e6` on. No finding depends on it.

## 1. What revision 1 fixed (checked line by line)

Resolved: the refund stack (a refund never exceeds the cost, once a spell, never on a free spell, no 0-cost spell left, Two Hands/Tempo/Mixed Palette are discounts with a floor of 1);
Still Air as a hard lock (live Chill, a boss resists, never Frozen twice running, Permafrost and the melt-refreeze loop gone); the counters' resets and a heal cap;
Pulse/Crimson Sea/Red Tide's runaway (Quickening is used up, Crimson Sea cut to a cap, Frenzy once a round); the unreachable Echo cost of 11 (the chain now spans rounds);
the Steam/"Fire melts" contradiction (Steam *is* the melt); the mandatory Measured Pour (a core "hold a pour"); Blood fusions with no Blood element; Arc's "over full" (now defined:
mana poured past the top this round); the Human row (solo table); name clashes (Pulse, Glacier, Crescendo renamed; Red Tide is still both a payoff and a skill, see §3.6);
the shared standard skills (Vein Face is Blood's only; three left). The new §0 is a good rulebook: most of it can be checked by a test.

## 2. Findings on revision 1 (to forward, in plain words)

1. **Echo's chain became trivial and the strongest thing in the doc.** "A spell whose listed cost is **equal to or higher** than the last one's adds +0.5": the same spell, cast again, counts.
   Four casts of Arcane Bolt (2, or 1 with the Ash Well) make x3, and the chain is kept across rounds, so every spell of the fight hits x3 (x4 with Symphony). The "rising cost" the old doc paid so dearly for is now free: no mixed spells, no Ladder needed.
   Ask: strictly higher (or a different spell), or a cap on what the chain multiplies (the chain applies to the spell's damage only, not to hits it causes).
2. **Tempest's sparks are too weak to pay and still lock a foe.** A zap is "1 Electricity damage": less than an Attack face (1-2); three sparks zapping for a round are 3 damage; an evoke is 3 sparks x2 = 6 (x3 with Thunderhead: 9), against an Arcane Bolt that hits 1.35 x the hero's damage for 2 mana. The price is real: the pool must be **held full** (no casting) to overflow, and a 4th spark "discharges on the Drawer for 2 per spark held" (8 on a 42-health mage).
   Meanwhile each zap adds 1 **Charge**, and **3 Charge Shocks** a foe (it loses its next turn): three sparks on one foe (Lightning Rod, or Conductor's second zap) shock a non-boss foe every round. The new rule "never Frozen twice running" covers Chill only; the live Shock has no such rule (checked in `element_stacks.dart`). So Tempest is both below the line on damage and a stun-lock in the same breath.
   Ask: a real spark damage figure, "never Shocked twice running", and the same boss/phase resist stated for Tempest.
3. **The core alone more than doubles the win rate (15.9% to 35.1% at Heat 0), and no add-on can pay that back.** Core's sweep says it itself, and the cause is in the rules: a rerolled Mana face **keeps** what it poured, so each of the three rolls is a new chance to pour: about three times the income of a die that counts only its last face (0.5 to 1.2 mana a round on today's dice, against 0.17 to 0.4 before).
   The targets (a careful player 15% / 5% +-3 *per orientation*, none above 1.5x another) are then lower than the core alone. Either the core is cut (a pour kept only while the die stays on it, one pour a round, a smaller Mana value) or the orientation targets move. Do not ship orientations on a 35% base.
4. **The control skills lean on a system that is switched off.** "Freeze and blind act on the foe's landed die" (Still Air, Steam's "landed die -1 a stack", Mire's "-2", Frozen "the foe's landed die does not act") need the foes' own dice (`foeRealDiceLive = false`, a trial off since it was built). Without them there is no landed die to blind. The Chill/Frozen part is live and works without it (a Frozen foe skips its turn); Steam and Mire do not.
   Ask: ship the foe dice first, or write blind and Mire as a plain damage cut.
5. **Rime is probably the safest orientation by a wide margin.** Still Air (+2 Chill, 2 mana) and Ice Lance (+1, 3 mana) freeze a foe in the first round for 5 mana: a pool of 5. Never twice running still removes half of the foe's actions on every non-boss fight, and Shatterpoint (any spell on a Frozen foe shatters: a sure critical) and Rime Bite (+1 per Chill) pay on top.
   It also costs nothing the other orientations pay: the exact landing is optional (the freeze comes from Ice spells), and the "hold a pour" removes the risk of going over. To measure in phase 2 against the 1.5x rule.
6. **Blood is still the most sustained.** The heal cap is **20% of max health a round**: 8 of 42 on a starting mage, above what a floor 1-9 fight deals in a round, so a Drawer that deals damage never goes down; Leech Line, Red Tide, Scab (block = health paid), Red Lightning stack up to the cap every round.
   Also: *Red Tide* is a payoff, a trigger and a skill ("Red Tide also heals at 7 Spilt"); Quickening "at 5 Spilt, the next spell costs 1 less, used up when cast" does not say whether it re-arms while Spilt stays above 5 (then every spell is cheaper forever).
   Ask: cap in points (say 3-4 a round at the start) rather than a share; write when Quickening re-arms.
7. **Confluence is mana-starved and its Heat has a loop.** A fusion needs two spells of two elements in a round: the mage's own, Fire/Ice/Electricity, cost 4+3+2: a fusion costs 5-7 of a pool of 5, so one fusion in a fight on today's income. Reagent, Fuse Ward, Philosopher's Stone, Grand Fusion pay on a thing that happens once.
   Bellows (1 mana, no element, Heat +2) has no limit a round: three casts is Heat 6, a Wildfire every round for 3 mana plus one Burn. Ask: Bellows once a round.
8. **Small contradictions left.** The global cap "any +1 per ... that grows in a fight: +3" against Bloodhound max +4 and Bolt max +6 (3 sparks x 2). Orc and Elf cells that repeat a rule (the Elf Confluence "the fusion shows one round ahead" is now every Drawer's preview; the Elf Tempest "sparks aim at the weakest" is Lightning Rod's by tier 2). The Voidkin's rift die draws a face from another orientation, whose engine may not be running (see 9).
9. **The new questions of review 2 are still open**, and the revision does not touch them: do all five engines (sparks, Spilt, Chill, Heat, chain) run for every Drawer, and what does a bridge turn on? (Cold Blood on a Rime Drawer has no health payment to react to; Blood Alchemy on a Confluence Drawer needs the health-paid engine.) Is the orientation chosen once or found in a run? Is the one-huge-skill rule one of the tables or of the build?
10. **The count promise changed.** The user asked for 10 standard, 6 high, 3 huge per orientation; the first build is 5, 3, 1 per orientation with the starters and bridges (about 40 skills in all, 19 per orientation as the ceiling). Say so to the user, or the first build reads as a cut.

## 3. Per orientation (short)

1. **Tempest:** payoff too small (2), a stun-lock by Charge (2); the discharge's risk (8 health) bigger than the reward. Fork (a jump of 1 damage, no Charge) and Spill Over (counts double toward sparks) are the only skills that change what a spark is worth.
2. **Blood:** sustained, with the 20% cap (6); Exsanguinate (2 x Spilt, minimum 5, so 10-20 damage) is now the real finisher; Clot (4 Spilt for 2 mana, once a round) pays back about a third of what Vein Face costs, which is fine.
3. **Rime:** the safest (5); watch Absolute Zero ("after 10 Chill laid in all": Cold Snap on every foe reaches it by round 3) and Glass Shards with Shatterpoint (every spell shatters and splashes half).
4. **Confluence:** the pieces are good, the income is not (7); Steam against Rime's Chill is the only place where Fire's "melt" pays instead of hurting.
5. **Echo:** dominant as written (1); the break/drain risk is the only cost left, and it is shown on the button.

## 4. What to ask Core

1. Echo's chain: strictly higher, or a cap on what it multiplies.
2. Tempest: a damage number for a spark and a Shock rule.
3. The core: the pour kept after a reroll triples income; pick the cut or the targets.
4. Foe dice: before the Drawer's control skills, or rewrite blind/Mire.
5. Blood's heal cap in points; Quickening's re-arm; Red Tide named once.
6. Bellows once a round; Echo/Confluence incomes for the first fight.
7. Answers to review 2's questions (engines, orientation, huge skill).

## 5. For phase 2 (when PR (a) opens)

- A sweep of the core alone (the careful mage 15.9% to 35.1%, to be reproduced and then re-measured after each cut), then each orientation's first build against it.
- Guards ready to write from §0: no spell nets mana; a refund never exceeds its cost; a carried counter resets at the fight's end; a foe is never Frozen (and, if added, Shocked) twice running; an exact landing counts once a round; the chain reads the listed cost.
