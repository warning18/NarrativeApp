# The Drawer's skills

For the user's go-ahead on the five Drawer orientations (`professions-v3.md` §2):
*"first think of 3 basic skills common, available at start, that orient the play.
And then 10 standard, 6 high, 3 huge each"*, and the follow-up: *"Yes 19 per
orientation, but some may be common in the standard and high skills."*

**Revision 1 (15 December 2026)** answers QA's review 1 (`docs/qa/drawer-review-1.md`,
PR #1627) and UX-2's note on foe dice. What changed, finding by finding, is in §6.
**Revision 2** answers QA's reviews 2 and 3 (`drawer-review-2.md`, `drawer-review-3.md`)
and the sweeps of PRs (a) and (b): §8.
Where this document and `professions-v3.md` §2 disagree, **this one holds**.

Names are placeholders (Narrative names them after: the pool is to be called
*Ink*, the spells *lines*). Numbers are starting points: every one is set by the
sweeps (`docs/simulation/drawer-sweeps.md`).

---

## 0. The rules every Drawer skill obeys

These hold for every skill below and for any skill added later. QA's guards
(`qa_` tests) check them.

### The core

- **Pour on landing.** A Mana face pours its mana into the pool the moment the die lands, on the roll or any reroll. A face rerolled away **keeps** what it poured: a reroll is also a way to fish for mana.
- **The face the die ends on** adds at confirm only what it did not pour (a critical's extra).
- **Cast mid-round.** Spells can be cast between rolls, before confirming (the game already allows it).
- **Hold a pour.** Before a pour, the Drawer may hold it: the face shows, the mana does not go in (a tap on the landed face, shown as a stoppered flask). This was the skill *Measured Pour*; Rime cannot be played without it, so every Drawer has it.
- **The pool** is 4 + Wisdom (5 for a starting mage). Its state is read as **empty**, **partial**, **exactly full** or **over the top** (mana poured past the top this round, which is lost unless an orientation uses it).

### Which engine runs (review 2, questions 1 and 2)

- **A Drawer runs one engine: its orientation's** (sparks, Spilt, the chain, or Heat and fusions; Chill is the live system and works for everyone).
- **The orientation is chosen at creation** (the user's pick, 16 December 2026): each Drawer picks one of the five; the skills offered follow it; the bridges are the only dip into a second engine. The creation screen's choice is its own PR, after Rime plays.
- **A bridge works on both sides.** For a Drawer of either orientation it names, it does something with that Drawer's own engine, and it switches on a **small, capped slice** of the other engine, only what the bridge needs. The slices:

| Slice | What it is | Cap |
|---|---|---|
| A spark | the bridge makes 1 spark, which zaps as Tempest's do | 1 spark held |
| A chain | the bridge's steps build a chain | ×1.5 |
| A fusion | the mage's own three fusions only (Steam, Plasma, Hail) | — |
| Spilt | health paid through the bridge counts | used only by the bridge |

### Mana income (finding 1, question 1)

- The Drawer keeps **one die and three rolls**, as every hero. No new die is needed: pouring and fishing raise the income on their own (sweep in `drawer-sweeps.md`: with the Ash Well's double and discount kept, the core alone took the careful player from 15.9 % to 35.1 % at H0).
- **The income target:** with the core on and no orientation skill, the Drawer's win rate stays within a few points of today's mage. Chosen (v2.10.347, `drawer-sweeps.md`): **the pour replaces the Ash Well's double and its −1 on spells** (the empty start and the heal after a win stay); the core alone then sits a little under today's mage (careful 12.7 % / 6.1 % against 15.9 % / 6.7 %; fresh floor 14.5), leaving room for the starters and the orientations.
- An orientation's skills then buy its payoff with that income; none of them adds income through refunds alone (below).

### Refunds and free casts (findings 1, 2)

- **A refund never exceeds the mana paid for that spell**, and **a spell is refunded at most once**.
- **A free spell (cost 0) is never refunded**, and no skill makes a spell cost 0 (the 0-cost skills became 1).
- A refund is not a pour: it never lands the pool exactly full, never goes over the top, never makes a spark.
- Discounts never take a spell under 1.
- *No spell nets mana*: QA's guard.

### Counters reset; multipliers cap (finding 3, question 4)

| Counter | Kept for | Resets |
|---|---|---|
| Sparks (Tempest) | the fight | at the fight's end |
| Spilt (Blood) | the fight | at the fight's end, and when a skill spends it |
| Chill on foes (Rime; the live Chill) | the foe | each of the foe's turns takes 1 (live rule); Fire and going over the top melt it |
| Heat (Confluence) | the fight | at the fight's end, and when Wildfire goes off |
| Fusions found (Confluence) | the fight | at the fight's end |
| The chain (Echo) | the fight, across rounds | when broken, and at the fight's end |

Nothing carries from one fight to the next, nor across the climb.

| Multiplier | Cap |
|---|---|
| Evoke (Tempest) | ×3 |
| A spell cast twice (Blood) | once a round |
| The chain (Echo) | ×3 (×4 with Symphony) |
| Any "+N per ..." that grows in a fight | its own stated cap, never above +6 |
| Health a Drawer regains in a round from its skills | 3, +1 per 15 max health over 45 (a starting mage: 3) |
| The chain | multiplies the spell's own damage only, not what the spell sets off |

**The pool never sits above its top** (review 2, question 3). Mana poured past the top
is the round's **overflow**: counted for the round (sparks, *over the top* effects),
then lost. "Over the top" in a skill means "overflow this round above 0".

### One system for one thing (finding 8, question 6)

- **Frost is the live Chill.** Rime adds Chill stacks; at 3 the foe is Frozen (the live rule: it loses its next move, the stacks go, a boss or a foe with phases resists and stays at the cap). **Fire melts** Chill and the freeze, for the Drawer too.
- **A foe is never Frozen on two turns running.** (QA's guard.)
- **Shatter is the live Shatter** (a physical hit on a Frozen foe is a sure critical). Rime's own: *an Ice spell* on a Frozen foe shatters too. No skill needs a 6.
- **Sparks are the Drawer's** (orbs held above the pool, Tempest's one meter). **What a spark does to a foe is the live Charge**: each zap is an Electricity spell hit of **3** (+1 per 4 Intelligence), adding 1 Charge; 3 Charge Shocks (the live rule; a boss resists).
- **A foe Shocked last turn gains no Charge from a spark** (never Shocked by sparks two turns running), as with the freeze.
- **Burn is the live Burn.** Confluence's Kindle lays it; Wildfire sets every Burn off at once.
- **No Blood element.** Blood pays with health; its spells are element None. The fusions use only elements that exist (Fire, Ice, Electricity, Water, Wind, Earth).

### What the player sees before committing (finding 9, UX-2)

- **While the foes' own dice are off** (`foeRealDiceLive`, false today), blind and Mire are **plain cuts** on the foe's next hit (the Chill's way); the freeze is the live Frozen (a skipped turn) and needs no die. **With the foes' dice on**, they act on the landed die as below.
- **Freeze and blind act on the foe's landed die** of this round, not on an unrolled move. The foe's die is shown as it lands at the round's opening (read by Perception against the foe's guile). The freeze or blind shows on that die; when Perception hides the die (a "?" chip), it still shows as a status on the foe's plate.
- **Every spell button shows its outcome before the tap**: the cost, the pool after it, and the orientation's effect: *"over the top: +2 sparks"*, *"lands exactly full: +1 Chill on each foe"*, *"fuses: Steam"*, *"chain ×2 → ×2.5"*, or in red *"breaks your chain: drains 3"*.
- **The chain compares the listed cost**: the spell's own cost, before any discount or refund. The button shows the number the chain will read.
- **A spark's target is random but announced**: each spark shows the foe it will zap before the round resolves; *Lightning Rod* lets the player choose.
- **An exact landing counts once a round.** (QA's guard.)

---

## 1. The three starters (every Drawer, from the first fight)

They work with **today's** dice and spells (finding 6, review §4): the mage's three
spells cost 2, 3, 4 (the Drawer has no Ash Well discount); no spell costs 1 or 5.

| Starter | Kind | Effect | Points toward |
|---|---|---|---|
| **Brimming Hand** | passive | Once a round, a pour that leaves the pool **1 or 2 short of full** fills it | **Up**: exactly full, or over (Rime, Tempest) |
| **Open Vein** | trigger | When the pool is short of a spell's cost by **1**, that 1 can be paid with 3 health (once a round) | **Down**: living empty (Blood) |
| **Two Hands** | passive | Once a round, a spell of **another element** than the last one cast this fight costs 1 less (never under 1) | **Across**: mixing and chaining (Confluence, Echo) |

Brimming Hand was the strongest by far (+1 on every round's first Mana face): it now
helps only the landing it is named for. Two Hands is a discount, not a refund, so it
cannot loop. Swept (`drawer-sweeps.md`, PR b): the first wording left Brimming Hand
and Two Hands doing nothing and Open Vein carrying all, hence these numbers; the
core and the three starters together are today's mage within a point.

---

## 2. The shared pool

### Shared standard skills (3)

| Skill | Kind / cost | Effect | Offered by |
|---|---|---|---|
| ◆ **Arc** | spell, 2, Electricity | 2 damage; with overflow this round, +1 spark (a spark slice for Confluence) | Tempest, Confluence |
| ◆ **Ice Lance** | spell, 3, Ice | 4 damage, +1 Chill | Rime, Confluence |
| ◆ **Measure** | spell, 1 | The next pour this round is +1 or −1, the player's choice | Tempest, Rime, Echo |

The shared standards are the **plainest** of each list (review 2, finding 5): a step
below the orientation's own damage, so they are a bridge to take, not the first pick.

(*Vein Face* is Blood's own now: turning health into mana belongs to Blood, not to
Tempest.)

### Shared high skills: the bridges (9)

A bridge joins two orientations whose goals fit together. Blood (empty) no longer
shares a pool goal with Rime (measure the pour) or Tempest (over): its bridges to them
join Blood's *health* with their *foe effects* instead (finding 7).

Each bridge says what it does for a Drawer of each side (review 2, finding 1; the
slices are in §0).

| Bridge | For the first | For the second |
|---|---|---|
| ◆ **Red Lightning** (Tempest, Blood) | Once a round, a zap heals you 2 (within the cap) | Once a round, paying health makes a spark (slice) |
| ◆ **Hail Cell** (Tempest, Rime) | A zap on a Chilled foe adds 1 Chill | Once a round, an exact landing makes a spark (slice) |
| ◆ **Storm Chorus** (Tempest, Echo) | Once a round, a spell costlier than the last adds a spark | Once a round, a chain step makes a spark (slice) |
| ◆ **Cold Blood** (Blood, Rime) | A spell paid partly with health adds 1 Chill to its target | A Frozen foe's skipped turn heals you 2 (within the cap) |
| ◆ **Blood Rhythm** (Blood, Echo) | A spell paid partly with health is a chain step (slice) | A broken chain costs 3 health instead of draining the pool |
| ◆ **Blood Alchemy** (Blood, Confluence) | A spell paid partly with health fuses as Fire with the one before (slice) | Once a round, a smother costs 2 health instead of the Heat |
| ◆ **Thaw Burst** (Rime, Confluence) | When Fire melts a foe's Chill, each stack melted deals 2 | (the same) |
| ◆ **Ice Cadence** (Rime, Echo) | An exact landing is a chain step (slice) | An Ice spell that steps the chain adds 1 Chill |
| ◆ **Chain Reaction** (Confluence, Echo) | Each fusion is a chain step (slice) | A step of another element than the last fuses (slice) |

Every pair of orientations except Tempest + Confluence shares a high bridge. Those
two meet through the shared standard **Arc**.

---

## 3. The five orientations

Each has its sub-builds, its **one meter** and **one payoff**, then the skills it
offers: its own (plain names) and the shared ones (◆, above). ★ marks the
**first build**: 5 standard, 3 high and 1 huge per orientation (with the starters
and bridges), built and swept first. The rest is built only if the sweep says the
orientation needs more choice (the "19 per orientation" is the ceiling, not the
first build: review §5).

### Tempest (over the top)

- **Meter:** sparks (0–3). Each point of mana poured past the top becomes a spark; each spark zaps its announced foe once a round (a 3-damage Electricity hit, +1 per 4 Intelligence; +1 Charge, the live Charge and Shock; no Charge on a foe Shocked last turn).
- **Payoff:** an Electricity spell cast with 3 sparks **evokes** them: each spark hits ×2, then they go.
- **Risk:** a 4th spark discharges on the Drawer (2 damage per spark held, shown before the pour).
- **Sub-builds:** *Hoarder* (hold 3, evoke), *Static Field* (many small zaps), *Rod* (aim the sparks, turn their risk into defence).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Static Face | S | face (Mana 2, Electricity) | The spark cap is 4 this round | Hoarder |
| ★ Downpour | S | spell, 3 | All mana over full this round becomes sparks now | Hoarder |
| ★ Conductor | S | spell, 2 | Sparks zap twice this round | Static Field |
| ★ Insulate | S | passive | A 4th spark becomes 3 block, not a discharge | Rod |
| Bolt | S | spell, 4, Electricity | 6 damage, +2 per spark held (max +6) | Hoarder |
| Grounding | S | passive | A zap on a foe already Charged adds 2 Charge | Rod |
| Spill Over | S | spell, 1 | The next pour this round counts double toward sparks only | all |
| Lightning Ward | S | spell, 2 | Block = 2 per spark held (at most 6; the sparks stay) | Rod |
| ★ ◆ Arc · ◆ Measure | S | shared | (§2) | Static Field, all |
| ★ Thunderhead | H | passive | The evoke hits ×3 instead of ×2 | Hoarder |
| ★ Fork | H | passive | Each zap jumps to a second foe (half its damage, no Charge) | Static Field |
| Lightning Rod | H | passive | You choose each spark's target | Rod |
| ◆ Red Lightning · ◆ Hail Cell · ◆ Storm Chorus | H | shared bridges | (§2) | combos |
| ★ Eye of the Storm | X | passive | Spark cap 5; a 6th spark becomes block, never a discharge | Hoarder |
| Ball Lightning | X | spell, 4 (once a fight) | A spark that stays all fight (counts toward the cap) | Static Field |
| Supercell | X | passive | Every 3 points of overflow this fight: +1 to every zap (max +3; the fight only) | all |

Changes: *Ground Wire* (beaten by Lightning Rod) became Grounding; *Overcharge*
(two mana lost for one spark) became Spill Over; Bolt and Supercell are capped.

### Blood (empty)

- **Meter:** Spilt (0–10).
- **Engine:** whenever the pool is short, the rest of a spell's cost can be paid with health, 2 a mana; each health paid adds 1 Spilt.
- **Payoff:** at 10 Spilt, **Red Tide**: heal half the damage dealt this round (within the cap); Spilt goes to 0. (*Red Tide* names only this payoff.)
- **Risk:** **no mending**: Heal faces do nothing for the Drawer; it heals only through Blood's own skills, within the heal cap of §0 (3 a round for a starting mage).
- **Sub-builds:** *Leech* (sustain by dealing damage), *Bloodrush* (dive low for power), *Bleed* (damage over time).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Vein Face | S | face (blank) | Can be cashed for 3 health → 2 mana (+3 Spilt) | all |
| ★ Bloodletting | S | spell, 4 health | 7 damage | Bloodrush |
| ★ Leech Line | S | spell, 2 | 5 damage, heal 2 (within the cap) | Leech |
| ★ Haemorrhage | S | spell, 3 | The foe bleeds 2 a turn for 3 turns | Bleed |
| Thin Blood | S | passive | Under half health, health pays 3 for 2 mana (not 4) | Bloodrush |
| Scab | S | trigger | The first health payment each round also gives block equal to the health paid | Leech |
| Clot | S | spell, 1 | Spend 4 Spilt: 2 mana (once a round) | all |
| Quickening | S | trigger | When Spilt reaches 5 from below, the next spell costs 1 less; used up when cast; armed again only after Spilt falls under 5 (spent) and climbs back | Bloodrush |
| Bloodhound | S | passive | Spells +1 damage per 25 % health missing (max +3) | Bloodrush |
| Bleed Out | S | spell, 2 | A bleeding foe takes its bleed's turns left at once (2 a turn, at most 6) | Bleed |
| ★ Frenzy | H | passive | At 5 Spilt or more, the first spell each round casts twice (the copy heals nothing) | Bloodrush |
| ★ Open Wounds | H | passive | A bleeding foe takes +2 from your spells | Bleed |
| ◆ Red Lightning · ◆ Cold Blood · ◆ Blood Rhythm · ◆ Blood Alchemy | H | shared bridges | (§2) | combos |
| ★ Exsanguinate | X | spell, all Spilt (min 5) | Damage = 2 × the Spilt spent | Bloodrush |
| Undying Vein | X | trigger | Once a fight, at 0 health: back at 1 health (no free spell) | Leech |
| Crimson Sea | X | passive | Bleeds you cause tick +1 per 3 Spilt (max +3) | Bleed |

Changes: Spilt resets each fight and when spent; healing is capped a round;
*Quickening* (was *Pulse*) is used up; *Crimson Sea* no longer keeps Spilt or doubles
damage; Frenzy doubles one spell a round, not every spell; Bloodhound is a slope
with a cap (QA: "a gauge, not a threshold"); the *Sanguine Pool* sub-build is gone
(health into mana is not Blood's identity), Bleed replaces it.

### Rime (measure your pour)

- **Meter:** the live **Chill** on each foe. In a Rime Drawer's fight it **holds**: it does not fall at the foe's turn (the live rule takes 1); Fire, a freeze and going over the top still clear it (revision 3: one landing a round now builds). **On a boss or a foe with phases it falls as the live rule says**: they resist the freeze, so a held Chill would sit at the cap all fight (−30 % on their hits).
- **Engine (the user's pick, trigger (a)):** each time a pour lands the pool **exactly on the cost of an Ice spell** the Drawer knows (once a round), the foe that hits hardest and can still freeze gains 1 Chill. *Pour exactly what you will cast.* Ice spells chill as today. (It was "exactly full": a landing came 0.06 times a fight on floors 10+, so Rime was not felt; now 0.9, with 0.6 freezes a fight: `drawer-sweeps.md`.)
- **Payoff:** the live freeze at 3 Chill (the foe loses its turn, or its landed die with the foes' dice on; a boss resists; never two turns running), and the live Shatter. **Rime's ice holds against the Drawer's own Shatter**: its physical hit on a Frozen foe still strikes critical, and the freeze stays (revision 3: the live rule let the Drawer's own die undo the turn it paid to skip, and Frostlock fought Shatterer).
- **Risk:** going over the top **melts**: every foe's Chill goes to 0. The pool's top matters only here (and for Brimming Hand): a pour that would pass it is **held** on the die (hold-a-pour, UX-2's long-press: a HOLD seal, the drop hanging on the die, its level previewed on the mana meter; the user keeps today's meter, no vial); a second long-press, a reroll of the die or Confirm releases it.
- **Sub-builds:** *Frostlock* (freeze, a control game), *Shatterer* (freeze, then break), *Bulwark* (defence from exact landings).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| Hoarfrost Face | S | face (Mana 1, Ice) | If it lands the pool exactly full, +1 more Chill on the foe you target | all |
| ★ Still Air | S | spell, 1 | +2 Chill on a foe | Frostlock |
| ★ Glacier | S | spell, 2 | Block = the pool | Bulwark |
| ★ Brittle | S | passive | Frozen foes take +50 % from every hit of yours | Shatterer |
| ★ Cold Snap | S | spell, 1 | +1 Chill on every foe | Frostlock |
| Icicle | S | trigger | An exact landing also deals 2 to every foe | Shatterer |
| Frozen Ward | S | trigger | An exact landing also gives 4 block | Bulwark |
| Brim Guard | S | trigger | The first exact landing each fight gives block = the pool | Bulwark |
| ★ ◆ Ice Lance · ◆ Measure | S | shared | (§2; Measure comes with the second build) | Shatterer, all |
| ★ Glass Shards | H | trigger | A Shatter also hits the other foes for half | Shatterer |
| ★ Rime Bite | H | passive | Your spells deal +1 per Chill on their target | Frostlock |
| ◆ Hail Cell · ◆ Cold Blood · ◆ Thaw Burst · ◆ Ice Cadence | H | shared bridges | (§2) | combos |
| ★ Absolute Zero | X | trigger | Once a fight, after 15 Chill laid in all: every foe that can freeze is Frozen (not a boss; not two turns running) | Frostlock |
| Shatterpoint | X | passive | Any Ice spell of yours on a Frozen foe shatters it (Glass Shards splashes once a round) | Shatterer |
| Winter's Heart | X | passive | A pour past the top no longer melts: each point past the top lays 1 Chill on the foe you target | Bulwark |

Changes: Frost is the live Chill; *Measured Pour* is the core's *hold*, replaced by
Brim Guard; *Permafrost* (frozen two moves) is gone, Rime Bite replaces it; the shatter
needs no 6; Winter's Heart no longer freezes on overflow.

**The set-up time** (finding 5): Ice spells chill as today and Still Air adds 2, so a
foe can be frozen in round 2 of a 3-round fight: the exact landings are the
engine that keeps it going on long fights, not the only way in.

**Revision 3, as built in the simulator (v2.10.349):** the first build is Cold Snap,
Still Air (1 mana), Ice Lance, Glacier, Brittle (+50 %), Glass Shards, Rime Bite and
Absolute Zero; Hoarfrost Face and Measure come with the second build (a face and a
pour to steer need the fight's buttons first). Still Air at 2 or 3 made the freeze
cost a round's damage, and Rime played under the plain Drawer; at 0 it was a lock
(+14 points). *Fire is Rime's trade-off, kept on purpose*: Ember Wave melts the
Drawer's own Chill, and the spell button says so ("melts 4 Chill") before the tap.
*Winter's Heart* changed because holding a pour made going over the top a choice:
the huge skill now turns the overflow into Chill instead of saving it. Under trigger (a)
it stays a choice the player makes (release a held drop past the top on purpose);
the Human's Rime cell (the first landing each fight lays 2 Chill) fires about once a
fight on floors 10+ now that landings come 0.9 times a fight.

### Confluence (mixing)

- **Meter:** Heat (0–5): each Fire spell +1.
- **Engine:** a spell **fuses** with the spell cast just before it, this round or the last, when their elements differ (below). One spell a round is enough to fuse every round from the second.
- **Payoff:** at Heat 5, **Wildfire**: every live Burn on every foe goes off at once; Heat goes to 0.
- **Risk:** the same element twice in a row **smothers**: no fusion, and Heat goes to 0 (shown on the button).
- **Sub-builds:** *Alchemist* (find and stack fusions), *Pyromancer* (Heat and Wildfire), *Prism* (faces that count as elements).

| Fusion | Of | Effect |
|---|---|---|
| **Steam** | Fire + Ice | Fire melts the foe's Chill (live rule); each stack melted blinds: its next hit −15 % a stack (with the foes' dice on: its landed die −1 a stack) |
| **Plasma** | Fire + Electricity | The foe's Burn jumps to a second foe |
| **Hail** | Ice + Electricity | The second spell also hits every other foe for half |
| **Conduct** | Water + Electricity | +1 Charge on every foe |
| **Firestorm** | Wind + Fire | +1 Burn on every foe |
| **Mire** | Earth + Water | The foe's next hit −25 % (with the foes' dice on: its landed die −2) |

The mage's own three spells (Electricity, Ice, Fire) give Steam, Plasma and Hail from
the first fight; Prism faces open the others.

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Prism Face | S | face (Mana 1, any element) | Its pour counts as any element for this round's fusion | Prism |
| ★ Kindle | S | spell, 2, Fire | Burn = half the pool (min 1) | Pyromancer |
| ★ Bellows | S | spell, 1 (no element; once a round) | Heat +2 | Pyromancer |
| ★ Catalyst | S | spell, 1 | The next fusion this round is doubled | Alchemist |
| Reagent | S | passive | The first fusion each fight is doubled | Alchemist |
| Fuse Ward | S | trigger | Each fusion gives block = the pool | Alchemist |
| Mixed Palette | S | trigger | A third element in one round: the third spell costs 1 less | Prism |
| Smoulder | S | passive | Burns tick +1 per 2 Heat (max +2) | Pyromancer |
| ★ ◆ Arc · ◆ Ice Lance | S | shared | (§2) | Alchemist |
| ★ Wildfire Heart | H | trigger | Wildfire at Heat 4 | Pyromancer |
| ★ Grand Fusion | H | trigger | Three elements in a row: the third spell makes all three fusions (once a round) | Alchemist |
| Prismatic | H | passive | Each element face counts as two elements | Prism |
| ◆ Blood Alchemy · ◆ Thaw Burst · ◆ Chain Reaction | H | shared bridges | (§2) | combos |
| ★ Philosopher's Stone | X | passive | Each new fusion found in a fight: +1 to all fusions for that fight (max +3) | Alchemist |
| Inferno | X | passive | Wildfire leaves Heat at 1 | Pyromancer |
| Elemental Crown | X | passive | The same element twice no longer smothers: it fuses with itself (doubled) | Prism |

Changes: no Blood fusions; Stoke (Fire) became Bellows (no element), so the Pyromancer
no longer smothers itself; *Litmus* is gone (the button shows the fusion for every
Drawer), Reagent replaces it; *Fuse Shield* (3 block) became Fuse Ward; Mixed
Palette is a discount; Philosopher's Stone is per fight and capped.

### Echo (chaining)

- **Meter:** the chain (×1 to ×3), kept **across rounds** within a fight.
- **Engine:** each spell whose listed cost is **higher** than the last one's, or **a different spell of the same cost**, adds +0.5 to the chain. The same spell again **holds** it (no step, no break).
- **Payoff:** each spell's own damage × the chain (not what the spell sets off: a Burn, a zap, a splash).
- **Risk:** a cheaper spell **breaks** the chain to ×1, and the rest of the pool drains (shown in red on the button).
- **Sub-builds:** *Finale* (a long chain into one big spell), *Refrain* (repeat the best spell), *Metronome* (steady chains, round after round).

With the mage's own spells (2, 3, 4), one spell a round over three rounds builds ×2
without ever needing more than one spell's mana: the chain is paid over the fight,
not in one round (finding 7). From there the same spell only holds it: going past
×2 takes Echo's own skills (Step Face, Ladder, Rising Bolt), not four casts of one
spell (review 3, finding 1).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Step Face | S | face (Mana 1) | The next spell counts one higher for the chain | Finale |
| ★ Ladder | S | spell, 1 | Chain +0.5 even if cheaper (once a round) | all |
| ★ Refrain | S | spell, its own cost | Cast the last spell again (once a round; no chain step) | Refrain |
| ★ Grace Note | S | spell, 1 | Starts a chain at ×1.5 if none runs | Metronome |
| Tempo | S | trigger | At ×2 or more, the first spell each round costs 1 less | Metronome |
| Rising Bolt | S | spell, 3 | 2 damage per +0.5 of the chain | Finale |
| Rest | S | trigger | A round with no spell holds the chain (no break) | Metronome |
| Counterpoint | S | passive | Once a fight, a broken chain does not drain the pool | all |
| Canon | S | passive | Refrain's copy takes the chain's multiplier | Refrain |
| ★ ◆ Measure | S | shared | (§2) | Finale |
| ★ Crescendo | H | trigger | A spell cast at ×3 hits every foe | Finale |
| ★ Steady Hand | H | passive | Spells of listed cost 3 or more add +0.75 to the chain (not +0.5) | Finale |
| ◆ Storm Chorus · ◆ Ice Cadence · ◆ Blood Rhythm · ◆ Chain Reaction | H | shared bridges | (§2) | combos |
| ★ Symphony | X | passive | The chain's cap is ×4 | Finale |
| Endless Refrain | X | passive | Refrain twice a round, the second at +1 cost | Refrain |
| Perfect Pitch | X | passive | Once a round, a cheaper spell holds the chain instead of breaking it | Metronome |

Changes: the chain is kept across rounds (the old *Da Capo* is the rule now); the step is +0.5 with a ×3 cap; Grace Note and Refrain are no longer
free; Symphony raises the cap instead of squaring; Perfect Pitch holds once a round,
not always.

---

## 4. Where they fit in the game's offers

| Tier | Rarity today | Where it comes from |
|---|---|---|
| **Starter** (3) | — | Known from the start, as a calling's first skill is today |
| **Standard** | common, uncommon | Level-up and loot tables (the Tower's first band, floors 1–9, mostly) |
| **High** | rare | Floors 11–19 and a warden's table; the story's clan gifts |
| **Huge** | epic, legendary | Floors 21–29, a boss's table, a clan's oath; one at most per climb |

How a shared skill is offered:
- A shared skill comes up for any Drawer whose orientation offers it. A Drawer who already holds it is not offered it again.
- Since the bridges are shared and high-tier, they turn up once a player is already leaning one way, so a second orientation shows up as a discovery.

**The count.** First build (★): 5 S, 3 H, 1 X per orientation, shared included:
about 40 distinct skills with the starters. The full tables (3 shared standard,
9 bridges, 77 own) are the ceiling.

---

## 5. The peoples, for a solo climb (finding 10, question 5)

**The Tower hero climbs alone**: no ally, in the Tower or the Descent. Every cell
works solo. Each people has one theme across the five, and no cell doubles an
orientation's main chance.

| | Tempest | Blood | Rime | Confluence | Echo |
|---|---|---|---|---|---|
| **Human** (*a second chance*) | The first discharge each fight does not hurt | The first health payment each fight costs 1 less | The first exact landing each fight lays 2 Chill | The first smother each fight is ignored | The first broken chain each fight does not drain |
| **Elf** (*precision*) | Sparks aim at the foe with the most Charge (a Shock sooner) | Spilt +1 for each 4 health paid | Once a fight, one short of full counts as exact | A Prism Face counts as two elements | Step Faces count two higher |
| **Dwarf** (*endurance*) | A 4th spark becomes 2 block (Insulate's half) | Block is paid before health | +2 block while any foe is Frozen | Heat never falls between rounds | A broken chain keeps half the pool |
| **Orc** (*force*) | A discharge also hits every foe for 1 | Bloodletting +2 damage | A Shatter spreads 1 Chill to the other foes | Wildfire's burns +1 each | A broken chain hits its target for the mana drained |
| **Voidkin** (*the rift*) | One rift die a turn (§5 of `professions-v3.md`), its face from another orientation, played as that orientation's slice (§0) | (the rift die) | (the rift die) | (the rift die) | (the rift die) |

---

## 6. QA's review 1: what changed

| # | Finding | Answer |
|---|---|---|
| 1 | The mana economy cannot run; refunds are the engine and the hole | The core's pour and fishing raise the income (swept, §0); refunds are capped at the cost paid, once a spell, never on a free spell; no 0-cost spell remains; Two Hands, Mixed Palette, Tempo are discounts |
| 2 | Still Air is a hard lock | Freeze is the live Chill/Frozen (boss resists, a freeze costs one move); never Frozen two turns running; Still Air adds 2 Chill; Permafrost and the melt-refreeze loop are gone. (*Thaw* and *Crackle* are not in this document: they were not part of the design.) |
| 3 | Echo and Tempest scale without a ceiling | Every counter resets at the fight's end; evoke ×3, chain ×3 (×4), "+1 per" max +3; Philosopher's Stone and Supercell are per fight |
| 4 | Blood heals itself into immortality | A heal cap (20 % of max health a round, in points since revision 2); Red Tide heals half and spends Spilt; Quickening is used up; Crimson Sea and Frenzy reworked; Undying Vein gives no free spell |
| 5 | Payoffs a normal build does not reach | Rime: Ice spells and Still Air chill too (freeze by round 2); Confluence: Bellows has no element, the mage's spells give 3 fusions on day one, no Blood fusions; Echo: the chain spans the fight |
| 6 | Dead and mandatory skills | Ground Wire, Overcharge, Litmus, Fuse Shield, Scab reworked; *hold a pour* is a core rule; Hoarfrost Face adds Chill; Shatter needs no 6 (*Rime Coat* is not in this document) |
| 7 | Bridges between opposite goals; Echo's costs | Blood's bridges join health with foe effects (Red Lightning, Cold Blood, Blood Alchemy); Vein Face is Blood's own; Echo's chain is paid over rounds |
| 8 | Too many words; name clashes | Chill, Charge, Shatter and Burn are the live systems; one meter per orientation (sparks, Spilt, Chill, Heat, chain); sub-builds renamed (Leech, Bulwark, Finale), *Pulse* became Quickening, the Blood fusion Pulse is gone |
| 9 | Rules that need hidden information | Freeze and blind act on the foe's landed die (UX-2), shown on it or on the plate; every spell button previews its outcome; the chain reads the listed cost; sparks announce their target |
| 10 | The Human row is dead in the Tower | Every people's row reworked for a solo climb (§5); the Elf's Rime cell is once a fight |

**QA's six questions:**

1. **Dice and rerolls:** one die, three rolls, the mage's dice as today. The pour and fishing raise the income; the target is the Drawer within a few points of today's mage before any orientation skill (`drawer-sweeps.md`).
2. **A face rerolled away** keeps what it poured (the user's core: "each time a mana face lands").
3. **Refunds, free casts and discounts** do not change the cost the chain compares: it reads the listed cost (the spell's own, before any discount or refund).
4. **Resets:** the table in §0. All at the fight's end at the latest; nothing carries across the climb.
5. **An ally in the Tower:** no. Every people's cell works alone.
6. **Frost/Chill, spark/Charge, burn/Burn:** one system each. Frost is Chill; a spark is the Drawer's orb whose zap is an Electricity hit (Charge); burn is Burn.

---

## 8. Revision 2: QA's reviews 2 and 3, and the sweeps

**The core and the starters are swept** (`docs/simulation/drawer-sweeps.md`): the pour
replaces the Ash Well's double and −1 (the core alone: 12.7 % / 6.1 %, a little under
today's mage), and the core with the starters is today's mage within a point
(15.7 % / 7.4 % against 15.9 % / 6.7 %; fresh floor 15.0). A fishing bot does not do
better (`fishall` 14.5 %). The orientations start from there (review 3, finding 3).

| Review | Finding | Answer |
|---|---|---|
| 2.1, 3.9 | Bridges need the partner's engine | One engine per Drawer; each bridge says what it does for each side, with a capped slice of the other engine (§0, §2) |
| 2.2, 3.9 | Orientation chosen or found | The user's call (asked through the manager); the rules hold either way |
| 2.3 | Can the pool sit above its top? | Never: overflow is counted for the round, then lost (§0) |
| 2.4 | One huge skill does not stop a runaway | Each huge skill is capped on its own: Ball Lightning once a fight, Supercell +3, Crimson Sea +3, Symphony ×4, Perfect Pitch once a round, Inferno leaves Heat at 1, Philosopher's Stone +3 a fight, Absolute Zero at 15 Chill and not on bosses, Shatterpoint Ice spells only |
| 2.4, 3.9 | One huge a climb: table or build? | **A table rule**: a Drawer who holds a huge skill is not dealt another; a reward that would give one offers a swap instead |
| 2.5 | The shared standards are the best | Arc 2 damage, Ice Lance 4: the plainest of each list (§2) |
| 2.6 | Steamworks' lock | Gone in revision 1 (Thaw Burst, no refreeze) |
| 3.1 | Echo: the same spell counts | A step needs a higher cost or a different spell; the same spell holds; the chain multiplies the spell's own damage only |
| 3.2 | Sparks too weak, and a stun-lock | A zap is 3 (+1 per 4 Intelligence); no Charge from sparks on a foe Shocked last turn |
| 3.3 | The core too strong | Cut (above) |
| 3.4 | Blind and Mire need the foes' dice | Plain cuts on the next hit while the foes' dice are off; the die versions when they go live |
| 3.5 | Rime freezes in round 1 | The Drawer starts empty (the Ash Well's start), so 5 mana in round 1 needs pours first; Still Air is now 3 (Still Air + Ice Lance: 6). Rime's sweep checks it against the 1.5× rule |
| 3.6 | Blood's heal cap; Quickening; Red Tide | 3 a round for a starting mage (+1 per 15 max health over 45); Quickening re-arms only after Spilt is spent under 5; *Red Tide* is only the payoff (the skill High Water is cut in revision 3) |
| 3.7 | Confluence starved; Bellows | A spell fuses with the one before it, this round or the last: one spell a round fuses; Bellows once a round |
| 3.8 | Cap conflicts; Elf cells | Each growing bonus states its cap (never above +6; Bloodhound +3, Bolt +6); the Elf's Tempest and Confluence cells changed (§5) |
| 3.10 | 5/3/1 against the asked 10/6/3 | The first build is a slice, swept first; the **second build** (below) completes 10/6/3 per orientation |

**The second build** (after each orientation's first build meets the targets):
- **Tempest:** Bolt, Grounding, Spill Over, Lightning Ward (standard); Lightning Rod (high); Ball Lightning, Supercell (huge).
- **Blood:** Thin Blood, Scab, Clot, Quickening, Bloodhound, Bleed Out (standard); Undying Vein, Crimson Sea (huge).
- **Rime:** Cold Snap, Icicle, Frozen Ward, Brim Guard (standard); Shatterpoint, Winter's Heart (huge).
- **Confluence:** Reagent, Fuse Ward, Mixed Palette, Smoulder (standard); Prismatic (high); Inferno, Elemental Crown (huge).
- **Echo:** Tempo, Rising Bolt, Rest, Counterpoint, Canon (standard); Endless Refrain, Perfect Pitch (huge).
- **The bridges** come with the second build of either side, so each is swept with both engines' first builds in place.

## 9. Revision 3: QA's review 4

| # | Finding | Answer |
|---|---|---|
| 1 | Rime's Chill does not build (the live decay takes 1 a foe turn) | In a Rime fight the Chill holds; Fire, a freeze and overflow still clear it (built and swept, v2.10.349) |
| 2 | Holding a pour kills Winter's Heart and the Human Rime cell | Winter's Heart turns the overflow into Chill on a chosen foe; the Human's Rime cell: the first exact landing each fight lays 2 Chill |
| 3 | Brimming Hand makes the exact landing nearly free | Swept: it already fills a pour 1 or 2 short, so a wider window adds nothing; Rime with the starters is +2.2 / +1.4 over the plain Drawer, not trivial |
| 4 | Shatter ends the freeze; Ember Wave melts Rime's Chill | Rime's ice holds against the Drawer's own Shatter (built); Fire melting Rime's Chill is a kept trade-off, shown on the spell button |
| 5 | The empty start delays set-up | Swept by band: Rime's freezes come as often on floors 1–9 (0.28 a fight) as on 10+ (0.33); the empty start stays for now |
| 6 | Tempest, Blood and Confluence numbers | Set in each orientation's PR with its own bot (QA writes each spec) |
| 7 | The 10/6/3 recount | Fixed: Tempest +Lightning Ward, Blood +Bleed Out (standard); High Water and Duet cut (high) |
| 8 | An orientation sweep needs its own bot | Rime's bot built from QA's spec (lock, shatter, spend-down, build, holdall) |

| 9 (QA's sweep of #1634) | Chill holds at the cap on a boss all fight | On a boss or a phased foe it falls as the live rule says (built on the trigger branch) |
| 10 | Lightning Ward and Bleed Out without numbers | Lightning Ward: 2 block a spark held, at most 6; Bleed Out: the bleed's turns left at once, at most 6 |
| 11 | Winter's Heart and the Human Rime cell fire about never | They hang on the trigger the user picks: with "pour what an Ice spell costs", Winter's Heart reads the overflow the same way; re-checked after the choice |

**Still open (to the manager and the user):** the exact landing fires 0.06 times a
fight on floors 10+ and a freeze 0.33. The pool rarely sits near its top, because
spells spend it every round. Rime is worth playing (+2 points) but is not *felt*.
Reaching about one freeze a fight needs another trigger, for example "pour exactly
what your next Ice spell costs", or a brim line partway up the pool.

## 7. What comes next

- **PR (a), the core** (pour on landing, the pool's states), off: PR #1628, v2.10.347, swept (`drawer-sweeps.md`).
- **PR (b), the starters**, off, swept against the core alone.
- **Then one orientation per PR**, its ★ first build and a bot policy; a sweep per orientation at H0 and H3 for the targets (careful player 15 % / 5 % ±3; no orientation above 1.5× another; no single skill or bridge that wins alone; the fresh mage at about floor 14–15).
- **The core's *hold a pour*** comes with Rime's PR (the first one that needs it).
- **Narrative:** names (Ink, lines, no painting words).
- **UX:** the pool gauge with its marked sweet spot, the spark orbs, the Spilt and Heat meters, the previews on the spell buttons, the freeze and blind on the foe's die.
