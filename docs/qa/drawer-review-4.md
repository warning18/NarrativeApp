# Drawer review 4: revision 2 of the skills (`54fee0507`), and Rime

QA, 15 December 2026. Review of `docs/proposals/drawer-skills.md` revision 2 on `claude/core-professions`: does each answer of §8 close its finding, and a close reading of Rime, the first
orientation PR (v2.10.349). Paper only, on [review 3](drawer-review-3.md). The live code read for it: `lib/combat/element_stacks.dart` (Chill decays by one at each of the fighter's turns,
a physical hit on a Frozen fighter is a sure critical and **ends the freeze**, an Ice hit on a Frozen fighter does not stack), the mage's spells (2, 3, 4) and the sweep's bot (one spell:
45 to 51 Arcane Bolts a climb, no Frost Bind, no Ember Wave).

## 1. Does each answer close its finding?

| Finding | Answer in §8 | Closed? |
|---|---|---|
| 2.1, 3.9 bridges need the partner's engine | One engine, a capped slice of the other (a spark, a chain, a fusion, Spilt) | **Yes**: each bridge says what it does on each side; the slices are tabled. One gap: Thaw Burst is "the same" on both sides, but a Rime Drawer's only Fire is the mage's Ember Wave, which melts the Rime Drawer's own Chill |
| 2.2 orientation chosen or found | The user's call | Open (the user) |
| 2.3 pool above its top | Never: overflow counted for the round, then lost | **Yes** |
| 2.4 huge skills win alone | Each capped; one huge a climb is a table rule with a swap | **Yes** for the caps; see 3.5 for two that still need numbers |
| 2.5 shared standards are the best | Arc 2 damage, Ice Lance 4 | **Yes** |
| 2.6 Steamworks' lock | Gone | **Yes** |
| 3.1 Echo, the same spell counts | A higher cost or a different spell; the same holds; the chain multiplies the spell's own damage | **Yes** (the mage's 2, 3, 4 make x2.5 in three spells, then only a 4-cost holds it) |
| 3.2 sparks weak, and a stun-lock | A zap is 3 (+1 per 4 Intelligence); no Charge on a foe Shocked last turn | **Lock closed; damage now probably too high**, see 3.2 |
| 3.3 the core too strong | Cut; swept | **Yes**: QA's own sweep reproduces it ([drawer-sweep-a](drawer-sweep-a.md), [drawer-sweep-b](drawer-sweep-b.md)) |
| 3.4 blind and Mire need the foe dice | Plain cuts while they are off | **Yes** |
| 3.5 Rime freezes in round 1 | The Drawer starts empty; Still Air 3 | **No**: it fixed the wrong end, see §2 |
| 3.6 Blood: cap, Quickening, Red Tide | Cap 3 a round; Quickening re-arms after Spilt falls; High Water | **Closed, probably overshot**, see 3.3 |
| 3.7 Confluence starved; Bellows | One spell a round fuses (with the last, this round or the last); Bellows once a round | **Partly**: the spell a round is itself unaffordable, see 3.4 |
| 3.8 cap conflicts; Elf cells | Each bonus states its cap (never above +6) | **Yes** (Bloodhound +3, Bolt +6) |
| 3.10 5/3/1 against 10/6/3 | A second build completes 10/6/3 | **Not quite**: by the tables Tempest has 9 standard, Blood 9 standard and 7 high, Echo 7 high (Vein Face became Blood's own, and Blood and Echo take four bridges). Recount |

## 2. Rime (v2.10.349), read closely

1. **The exact landing does not build Chill, because Chill decays.** The engine is "each exact landing (once a round) every foe gains 1 Chill". The live rule lowers every foe's Chill by 1 at each of its turns (`decayStacks`; the doc's own counter table says so). One landing a round is +1, the foe's turn is -1: **a foe held by landings alone never passes 1 Chill**, never reaches 3. Revision 2 still says the exact landings "keep it going on long fights". They do not; the only way to 3 is +3 *in one round* (Still Air +2 and a landing, 3 mana and a pour), which is a spell a round, not an engine. Rime Bite (+1 damage per Chill) is worth 0 or 1 under the same arithmetic.
2. **The hold rule removes the risk, and so a skill.** With "hold a pour" the Drawer never has to go over the top, so Rime's "risk" (over the top melts every Chill) is a choice, and *Winter's Heart* (melts only half) is dead. Tempest's overflow is voluntary too, which is right; Rime's is not a risk any more.
3. **Brimming Hand turns the exact landing into an almost free one.** "Once a round, a pour that leaves the pool 1 or 2 short fills it": any Drawer reaches full whenever a pour lands near the top, and that also counts as an exact landing, so every Rime effect (+1 Chill on every foe, Icicle 2 to every foe, Frozen Ward 4 block, Brim Guard, Ice Cadence's chain step, Hail Cell's spark) fires every round the pool is near full. Hold keeps the choice. The fill is also +1 or +2 free mana, an income the doc did not count; QA's sweep puts the starters at +1 to +3 points.
4. **Shatter ends the freeze, so Brittle and the Shatterer fight the Frostlock.** Live: a physical hit on a Frozen foe is a critical and removes the freeze (it was meant to lose one turn, and the shatter gives that turn back). Revision 2 adds that an Ice spell shatters too. Brittle (+2 from every hit on a Frozen foe) therefore pays on **one** hit, the shattering one; the mage's Attack faces are physical (element None) and also shatter. Shatterer (freeze, then break) and Frostlock (freeze, keep it) cannot be built together; Shatterpoint and Glass Shards are the Shatterer's.
5. **From an empty start nothing happens before round 3.** The Drawer starts a fight empty; Still Air costs 3, Ice Lance 3, a landing needs the pool near the top: round 1 is a pour round for every orientation. The fights on floors 1-9 last 3.1 rounds, so a Rime Drawer's first freeze comes after the fight is nearly over; it pays on floors 10+ (5.5 and 8.1 rounds), when the climbs are won or lost. Say so in the targets: the early floors play as the core alone; tune Rime for floors 10-30.
6. **A Rime Drawer's own Fire spell undoes it.** Ember Wave (Fire, 4, every foe) melts all Chill; Steam makes it a feature for Confluence, a loss for Rime. A Rime bot must not cast it. Thaw Burst turns the loss into 2 damage a stack, which is the bridge to take.
7. **What a Rime bot must do** (so the sweep means something): spend down to `top - v` before a Mana face it can see, hold a pour that would overshoot, cast Ice Lance and Still Air in the same round as a landing to reach 3, avoid Ember Wave. The sweep's mage bot casts only Arcane Bolt today.
8. **Rime's sweep targets.** Frost control against the 1.5x rule: an every-other-turn freeze (never twice running) on non-boss foes is up to half of a foe's actions; measure its win rate against Echo's and Tempest's, and the boss floors (10, 19, 20, 30) where it does nothing.

Ask Core: Chill 3 in a round is the payoff, so state it ("a round's Chill, not a stock"); or give Rime its own counter that does not decay while the Drawer lands (a Frost meter), at the cost of "one system for one thing"; drop Winter's Heart or make it do something under hold; count Brimming Hand's fill as income; settle whether a shatter ends the freeze for Rime.

## 3. The other findings on revision 2

1. **The sweep's bot hides most of the design.** One spell cast (see above), so fusions, the chain and Rime's set-up are never played. Each orientation PR needs its own bot (the doc says so: "a bot policy"); before it, a sweep of an orientation measures the core plus a skill the bot ignores.
2. **Sparks may now be too strong.** A zap is 3 (+1 per 4 Intelligence): about 4 for a starting mage, 6 at 12 Intelligence, an Electricity hit that adds Charge, one a spark a round, with Conductor twice and Fork on a second foe, free once built. Three sparks are 12 to 18 a round against Arcane Bolt at about 4 to 6 for 2 mana; the foes of floor 5 have about 20 health. The lock is closed (a foe Shocked last turn takes no Charge from sparks), but the pendulum swung from 1 damage to a spark that out-damages the spell. Measure before the Tempest PR; the cost is a full pool held (no casting) and an 8-health discharge.
3. **Blood may have overshot the other way.** A heal cap of 3 a round (a starting mage), Red Tide healing half the damage within that cap: the payoff is at most 3. Paying 2 health a mana for 2- to 4-cost spells is 4 to 8 health a cast, so a Blood Drawer loses more than it heals every round it casts, and falls from 42 health in about 6 casts. Blood's identity ("the emptier, the harder") needs a number of what it gains; as written the sweep will likely show Blood below the targets. Measure with a Blood bot.
4. **Confluence still needs a spell every round.** "One spell a round fuses with the last" is a better rule, but a spell is 2 to 4 mana and the mage casts 2.3 to 2.6 spells a **fight**: a fusion every round is not affordable on the core's income, so Heat 5 (five Fire spells, or Bellows twice and one Kindle) takes most of a fight. The rule helps; the income decides. Also: a mage who casts Ember Wave twice in a row smothers (Heat 0): the preview must show it.
5. **Two huge skills still need a number.** Ball Lightning (a permanent spark, once a fight) and Absolute Zero (15 Chill laid, not a boss) are capped by words; with the numbers of 3.2 and §2.1 they need a figure, not "stays all fight".
6. **Small:** Elf Tempest ("sparks aim at the foe with the most Charge") is a strict gain over random and is Lightning Rod's by tier 2; the Human Rime cell ("the first overflow each fight does not melt") is dead under hold; the Dwarf Rime "+2 block while any foe is Frozen" is a block of 2.

## 4. What to ask Core (new)

1. Rime: the Chill arithmetic (§2.1) and Winter's Heart under hold (§2.2); whether a shatter ends the freeze for Rime (§2.4).
2. Count Brimming Hand's fill as income in the sweeps.
3. Spark damage and Blood's gain: the numbers, then the bots.
4. A bot policy for each orientation before it is swept (Rime first).
5. Recount 10/6/3.

## 5. For phase 2

- Rime's PR: an independent sweep with a Rime bot of QA's own (the rules of §2.7) and Core's, against today's mage and the 1.5x rule, plus the guards of §0 as tests: no refund above its cost, a foe never Frozen twice running, an exact landing counts once a round, Chill never above its cap, a freeze ended by a shatter.
- Sweep of PR (b): done, [drawer-sweep-b](drawer-sweep-b.md): Core's numbers reproduce.
