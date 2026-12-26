# The Drawer's sweeps

The Drawer (the mage reworked, `docs/proposals/drawer-skills.md`) is built in
small PRs, each off by default, each swept here before it is switched on.

**The targets** (the manager, for the user):
- the careful player per orientation within 15 % / 5 % (±3) at H0 / H3, all unlocks;
- no orientation above about 1.5× another's win rate;
- the Drawer overall no more than a few points above today's mage;
- no single skill or bridge combo that wins alone;
- the fresh mage still reaching about floor 14–15.

**How:** `test/qa_tower_sweep_test.dart` with `TOWER_SWEEP_CALLINGS=mage`.
- *Careful*: all unlocks, Heat 0 and 3, `TOWER_SWEEP_SPELLFIRST=1`, the greedy and the spell policies (the careful player is the better of the two).
- *Fresh*: no unlocks, Heat 0, greedy.
- `TOWER_SWEEP_DRAWER=on` turns the core on, as chosen; `double`, `disc` and `nowis` move its levers (below).

## PR (a): the core (v2.10.347)

The core: a Mana face pours as the die lands, on the roll and every reroll; a face
rerolled away keeps its pour; the confirm adds only the rest. The simulator's bot
rerolls weak faces (`rerollWeakFaces`), so a Mana face it rolls away now pours.

The levers (`lib/combat/drawer_core.dart`):
- `single` / `double`: the Ash Well's multiplier on a Drawer's Mana face (`drawerAshWellMultiplier`);
- `nowis`: a pour is the face's own mana, and the Wisdom bonus comes once, at confirm (`drawerPourWisdom` false);
- `nodisc` / `disc`: whether the Drawer's spells keep the Ash Well's −1 (`drawerAshWellDiscount`).

### Iteration 1: the core alone, against today

| Setting | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh H0 (win, floor) | Climbs per row |
|---|---|---|---|---|
| **Today** (core off) | 15.9 / 12.9 | 6.7 / 5.8 | 0.7 %, 15.2 | 1,500 |
| Core on | 35.1 / 30.9 | 18.9 / 15.4 | 3.7 %, 17.2 | 1,500 |
| on, `single` | 25.9 / 22.1 | 14.1 / 11.0 | 2.2 %, 16.6 | 1,000 |
| on, `nowis` | 30.5 / 26.4 | 15.4 / 13.2 | 2.7 %, 16.9 | 1,000 |
| on, `single,nowis` | 21.9 / 18.7 | 10.2 / 8.5 | 2.1 %, 16.4 | 1,000 |
| on, `single,nowis,nodisc` | 9.8 / 8.2 | 4.5 / 3.2 | 0.8 %, 14.2 | 1,000 |
| **on, `single,nodisc`** (chosen) | **12.7** / 10.4 | **6.1** / 3.6 | 0.9 %, **14.5** | 1,000 |

The core alone more than doubles the mage: fishing makes rerolling a Mana face free,
and with the Ash Well's double and the Wisdom bonus (Wisdom ÷ 2 a face: none for a
starting mage at Wisdom 1, more as the climb's stat picks and gear raise it) a face
rolled away is worth more and more mana as the climb goes. QA's review 1 found the
mana economy too thin *without* the core; with it, the income is ample, and the
levers bring it back.

### The choice

**The Drawer's pour replaces the Ash Well's double and its −1 on spells**; the Ash
Well's empty start and its heal after a win stay; the Wisdom bonus pours with the
face. Live values: `drawerAshWellLive` 1, `drawerAshWellDiscountLive` false,
`drawerPourWisdomLive` true.

- The core alone sits a little **under** today's mage: careful 12.7 % / 6.1 % against 15.9 % / 6.7 %, the fresh mage at floor 14.5 (target 14–15).
- That leaves the room the starters (PR b) and each orientation's skills will take; each is swept against this line, and the levers can still move if an orientation needs it.
- One rule reads clean for the player: *a Mana face gives what it shows (plus Wisdom), the moment it lands.*

## PR (b): the three starters

On top of the core as chosen (`TOWER_SWEEP_DRAWER=on,starters`; one alone:
`on,brim`, `on,vein`, `on,hands`). 1,000 climbs a row.

### Iteration 1: as in drawer-skills.md revision 1

Brimming Hand +1 on a pour one short of full; Open Vein 2 health; Two Hands on the
round's second spell.

| Setting | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh floor |
|---|---|---|---|
| Core alone | 12.7 / 10.4 | 6.1 / 3.6 | 14.5 |
| + Brimming Hand | 13.0 / 10.4 | 6.0 / 3.8 | 14.5 |
| + Open Vein | 15.4 / 13.8 | 7.5 / 4.8 | 15.3 |
| + Two Hands | 13.1 / 10.2 | 6.2 / 3.4 | 14.5 |
| All three | 15.9 / 13.8 | 8.1 / 5.0 | 15.3 |

Brimming Hand and Two Hands did nothing: a pour landing exactly one short is rare,
and two spells in one round are rarely affordable. Open Vein carried the starters
alone.

### Iteration 2: Brimming Hand and Two Hands widened

Brimming Hand fills a pour 1 or 2 short; Two Hands is once a round, on a spell of
another element than the fight's last.

| Setting | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh floor |
|---|---|---|---|
| + Brimming Hand | 14.5 / 11.1 | 6.5 / 3.5 | 14.6 |
| + Two Hands | 13.6 / 10.8 | 6.8 / 4.2 | 14.6 |
| All three (Open Vein 2 health) | 16.7 / 14.0 | 8.5 / 5.1 | 15.4 |

### Iteration 3: Open Vein at 3 health (chosen)

| Setting | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh floor |
|---|---|---|---|
| + Open Vein (3 health) | 15.3 / 13.5 | 7.0 / 3.9 | 14.9 |
| **All three** | **15.7** / 14.6 | **7.4** / 3.9 | **15.0** |
| Today's mage, for reference | 15.9 / 12.9 | 6.7 / 5.8 | 15.2 |

The core and the starters together are today's mage, give or take a point: the
orientations start from there. Each starter moves the careful player by +1 to +3
points alone (noise about ±1 at 1,000 climbs). Open Vein still moves it most,
because the bot casts before it rolls; in play, a pour can pay for the same round's
spell, which helps Brimming Hand and Two Hands more than the sweep shows.

### The fishing player (QA's sweep of v2.10.347)

QA: the bot has no will to fish, so a player who rerolls for Mana faces on purpose
might earn more. Two fishing bots, with the core and the starters
(`TOWER_SWEEP_DRAWER=on,starters,fish` / `fishall`):
- `fish`: a Mana face that has poured is rerolled while the pool has room (it gives nothing more at confirm);
- `fishall`: every face is rerolled while the pool has room and rolls are left.

| Bot | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh floor |
|---|---|---|---|
| The sweep's bot | 15.7 / 14.6 | 7.4 / 3.9 | 15.0 |
| `fish` | 15.6 / 14.6 | 7.4 / 3.9 | 15.0 |
| `fishall` | 14.5 / 11.9 | 6.0 / 5.7 | 14.0 |

Fishing does not pay past what the bot already does: it rerolls most Mana faces as
weak already, and fishing everything gives up the die's own blow for mana the
pool cannot always spend. **The bound on paper:** a round pours at most three faces
(the roll and two rerolls), so fishing adds at most two faces' mana a round, and
only while the pool has room; the pool's top caps it.

## The Drawer casts after its die (a correction to the sweeps above)

The sweeps above had the simulated Drawer cast its spells **before** its die, as the
other callings do (their mana comes at confirm, so it makes no difference to them).
The Drawer's mana pours as the die lands and the fight lets it cast between the
rolls, so a pour pays for the same round's spell. Built while testing Rime: the
simulator's Drawer now casts **after** its die (`simDrawerCastsAfter`; the old way
with `TOWER_SWEEP_DRAWER=...,castfirst`).

This lifts the Drawer by about 6 points, so the numbers of PRs (a) and (b) above
were low. Re-swept (careful player, all unlocks, greedy, 2,000 to 3,000 climbs; the
fishing bot):

| Setting | Careful H0 | Careful H3 | Fresh floor |
|---|---|---|---|
| Today's mage | 15.9 | 6.7 | 15.2 |
| Core as merged (v2.10.347) | 16.1 | 6.8 | 14.9 |
| Core, the Wisdom bonus once at confirm | 12.2 | 4.9 | 14.4 |
| Core + starters as in iteration 3 (Open Vein 3) | 22.1 | 9.6 | — |
| + only Brimming Hand / Open Vein / Two Hands (core as merged) | 18.2 / 20.9 / 18.1 | 7.3 / 9.1 / 7.5 | — |

### Iteration 4: the core and the starters, re-tuned

| Setting (Wisdom once at confirm) | Careful H0 greedy / spell | Careful H3 greedy / spell | Fresh floor |
|---|---|---|---|
| Open Vein 5, Brimming Hand 1 short | 15.2 / 13.6 | 6.0 / 4.6 | 15.0 |
| (one alone: Brimming Hand 1 short / Open Vein 5 / Two Hands) | 12.4 / 15.2 / 14.4 | 5.2 / 6.0 / 5.6 | — |
| Open Vein 4, Brimming Hand 2 short | 17.2 / 15.2 | 7.2 / 5.5 | 15.4 |
| **Open Vein 6, Brimming Hand 2 short (chosen)** | **13.8** / 13.2 | **5.8** / 4.5 | **14.8** |
| (one alone: Brimming Hand 2 short / Open Vein 6) | 14.4 / 12.9 | 5.3 / 5.4 | — |

**Chosen:** the Wisdom bonus comes once, at confirm (`drawerPourWisdomLive` false);
Open Vein takes 6 health; Brimming Hand fills a pour 1 or 2 short. The core and
the starters sit a little under today's mage, the place the core alone was meant
to hold; each starter alone adds +0.7 to +2.2 (Two Hands +2.2, Brimming Hand +2.2,
Open Vein +0.7), and they no longer stack past one another. At 3 to 5 health Open
Vein carried the starters (+3 alone, as much as all three).

## PR (c): Rime, the first build (simulator)

Rime on top of the core and the starters as re-tuned (13.8 % / 5.8 %). The sweep
grants Rime's skills by floor, as the tables would deal their tiers
(`rimeSpellFloors`, `rimeSkillFloors`), and its bot plays a freeze line (Cold Snap,
then Still Air on the foe that hits hardest), holds a pour that would melt Chill,
and casts no Fire on a chilled foe. `TOWER_SWEEP_DRAWER=on,starters,fish,rime`;
2,000 climbs a row, careful greedy. The sweep prints the Drawer's events
(`DRAWER {...}`: exact landings, freezes, held pours, per Rime fight).

| Iteration | Careful H0 | Careful H3 | Freezes / fight | Finding |
|---|---|---|---|---|
| Still Air 3, Brittle +2 (rev 2), cast before the die | 14.1 vs 15.6 base | 5.3 vs 6.7 | 0.14 | the freeze costs a round's damage |
| freeze only a foe the die will not strike | 14.4 | 5.8 | — | the hero's own physical hit shattered the ice (the live rule ends a freeze) |
| Rime's ice holds against its own Shatter | 14.6 | 5.6 | — | still mana-starved |
| the bot saves the pool for a freeze | 12.3 | 4.8 | — | worse: saving costs more than it buys |
| Exact landing found once a fight in 10 | — | — | 0.04 exact | the bot spent the pool before its die: found the cast-before flaw |
| **cast after the die** (base 13.8 / 5.8): Still Air 2 | 13.1 | 4.8 | 0.15 | still a trap |
| without the freeze lines (ablation) | 13.8 | 5.7 | — | Rime's passives alone add nothing: they wait on freezes |
| exact landing lays 2 Chill | 13.9 | 4.8 | 0.16 | the engine is not the bottleneck |
| freeze spells at 0 mana (ablation) | **27.4** | **13.2** | 0.55 | a free freeze is a lock: the cost is the whole balance |
| Still Air 1 | 14.1 | 6.2 | 0.29 | even with Arcane Bolt at equal mana |
| **Still Air 1, Brittle +50 % on a Frozen foe (chosen)** | **14.4** / 12.8 spell | **6.3** / 4.5 spell | 0.29 | a little over the plain Drawer; fresh mage floor 14.9 |

**What Rime teaches:** a freeze is worth about one Arcane Bolt at equal mana, and a
free one is a stun-lock (+14 points). So Rime's payoff is the **damage on a Frozen
foe** (Brittle, the Shatter that no longer breaks Rime's own ice), not more freezes.
The bot never uses Glacier or Ice Lance (Arcane Bolt outranks them): left in the
first build for the player, to be weighed in the second.

### Rime, iteration 2: QA's review 4 and QA's bot spec (#1633)

On the re-tuned base (13.8 % / 5.8 %). The sweep now prints the Drawer's events per
floor band (`DRAWER {...}`: exact landings, freezes, held pours per Rime fight).

- **The Chill holds** in a Rime Drawer's fight (`rimeChillHoldsLive`): it no longer falls at the foe's turn (review 4: one landing a round could never build). `thaws` restores the live decay.
- **QA's bot lines:** `lock` (the die strikes a foe that is not Frozen), `shatter` (it strikes a Frozen one), `spend` (cast before the die so its Mana face can land the pool exactly full), `build` (Cold Snap while no freeze is in reach). (`holdall`, holding every pour past the top, was removed with the hold in v2.10.351.)
- **The landing window** (`window=N`: up to N under the top counts as exact).

| Bot (2,000 climbs, careful greedy) | H0 | H3 | Exact / fight (1–9, 10+) | Freezes / fight (1–9, 10+) |
|---|---|---|---|---|
| base (core + starters, no Rime) | 13.8 | 5.8 | — | — |
| Rime, the Chill thaws (live decay) | 14.4 | 6.3 | 0.15, 0.06 | 0.27, 0.30 |
| **Rime, the Chill holds** | **15.4** | **6.7** | 0.15, 0.06 | 0.27, 0.33 |
| + `lock`, `spend` | 16.0 | 7.2 | 0.15, 0.06 | 0.28, 0.33 |
| + `shatter`, `spend` | 15.4 | 6.7 | 0.15, 0.06 | 0.27, 0.33 |
| + `lock`, window 1 or 2 | 16.0 | 7.2 | 0.15, 0.06 | 0.28, 0.33 |
| + `lock`, `build` | 14.8 | 6.2 | 0.15, 0.06 | 0.29, **0.48** |

Fresh mage (lock): floor 15.2 (window 1), 14.9 (build).

**What it says:**
- Rime is now worth playing: the lock line is +2.2 / +1.4 over the plain Drawer, inside the targets (15 / 5 ±3). Ice holding against the Drawer's own Shatter makes the lock and shatter lines differ little; lock is a little better.
- **The engine is not felt.** An exact landing comes 0.06 times a fight on floors 10 and up, a freeze 0.33 times. The pool rarely sits near its top: spells spend it every round, and as Wisdom grows it gets larger than a pour. Spending down cannot help (there is nothing to spend down from). A wider window adds nothing because Brimming Hand already fills a pour 1 or 2 short. Building Chill with Cold Snap brings freezes to 0.48 a fight, but costs a point.
- To reach about one freeze a fight on floors 10+, the trigger itself has to change, not its power: for example a landing measured against the spell about to be cast ("pour exactly what your next Ice spell costs"), or a brim line partway up the pool. That is a design call, put to the manager and the user.

### Rime, the trigger trial (branch `claude/core-rime-trigger`, for the user's pick)

The manager's three options for a felt engine. `rimeTrigger`: `top` (exactly full,
v2.10.349), `spell` (a pour that lands the pool exactly at the cost of an Ice spell
the Drawer knows: "pour exactly what your Ice spell costs"), `half` (exactly half the
pool). `one`: the landing chills only the foe that hits hardest and can still freeze,
not every foe. With this branch, a boss's or phased foe's Chill falls as the live rule
says (QA's sweep of #1634). QA's seeds (2001–3500), 1,500 climbs, careful greedy, the
lock line.

| Trigger | H0 | H3 | Landings / fight (1–9, 10+) | Freezes / fight (1–9, 10+) | Fresh floor |
|---|---|---|---|---|---|
| base (no Rime) | 14.0 | 5.7 | — | — | — |
| (c) `top`, as merged | 14.9 | 5.9 | 0.15, 0.06 | 0.28, 0.33 | — |
| (a) `spell`, every foe | 19.3 | 8.3 | 0.12, 0.90 | 0.30, 0.72 | — |
| **(a) `spell`, one foe** | **15.7** | **6.9** | 0.12, 0.89 | 0.30, **0.62** | 15.9 |
| (b) `half` (Core's seeds 1–2000) | 15.4 | 7.0 | 0.01, 0.01 | 0.28, 0.33 | 15.1 |

- **(a) is felt:** a landing almost every fight on floors 10+, about twice the freezes, at +1.7 / +1.2 over the base when it chills one foe. Chilling every foe is +5 / +2.6: too strong.
- **(b) is dead:** an exact mid-pool landing almost never happens (Brimming Hand fills near the top only).
- **(a) makes the pool's top nearly meaningless to Rime:** the landing reads the spell's cost, not the top. The top still matters for the melt (a pour past it clears the Chill) and for Brimming Hand, but "fill it to the brim" becomes "pour exactly what you will cast". Rime would read as *measure*, not *brim*.
- On floors 1–9 the Ice spells come one by one (Cold Snap on floor 2, Still Air on 3, Ice Lance on 7), so (a) fires little there: 0.12 landings a fight.

## PR (d): Rime in the fight (v2.10.350), the user's picks

The user picked trigger (a) with one foe: `rimeTriggerLive` 'spell',
`rimeLandingChillsAllLive` false (the simulator's numbers are the trial's, above:
15.7 % / 6.9 % against the base's 14.0 % / 5.7 % on QA's seeds; 0.89 landings and
0.62 freezes a fight on floors 10+). The fight now plays Rime as the simulator does:
the landing and the melt on each pour, the Chill that holds (a boss's falls), never
frozen two turns running, the Chill spells as stacks, Glacier, Brittle, Rime Bite,
Glass Shards, the ice that holds against the Drawer's own Shatter, and Absolute
Zero. A pour that would pass the top is held on the die (hold-a-pour).

Brittle and Rime Bite are added to the hit before the foe's shields, in the fight as
in the simulator (QA's sweep of #1637 found them after the hit in the fight: fixed in
the same PR).

### Trigger (a) as the bot plays it (QA's addendum, #1636)

The landing as built reads **the pool after the pour** against the costs of the Ice
spells the Drawer knows (the pool lands exactly on what a spell costs, so the spell can
be cast with it). QA's addendum reads it as **the pour's own value** equal to the cost;
under that reading a 3-cost spell could only trigger through a Brimming Hand fill
(the mage's Mana faces are 1 and 2). The sweep logs each pour (`DRAWER {...}`):
`land@N` (a landing on an Ice cost N), `miss-off` (the pool off every Ice cost),
`miss-noice` (no Ice spell known yet), `miss-used` (the round's landing already
spent). QA's seeds, 1,500 climbs, careful greedy, lock line (15.7 % / 6.9 %):

| Per Rime fight | landings | at cost 1 | at 2 | at 3 | miss: off | miss: no Ice | miss: used | freezes |
|---|---|---|---|---|---|---|---|---|
| all floors | 0.52 | 0.50 | 0.014 | 0.009 | 0.06 | 0.04 | 0.13 | 0.47 |

**95 % of the landings are on cost 1** (Cold Snap, Still Air): the pool, spent down by
the round's spells, lands on 1 with a small pour. Ice Lance (3) and Glacier (2, Ice)
rarely set it off. So with 1-cost Ice spells known, trigger (a) reads in play as
"a small pour into a nearly empty pool" more than "measure the pour": a design point
for the manager and the user (for example, reading only the dearest Ice spell known).

### Lock against shatter, 4,000 climbs a cell (QA's seeds from 2001)

| Line | H0 greedy / spell | H3 greedy / spell | Freezes / fight (1–9, 10+) |
|---|---|---|---|
| base (core + starters, no Rime) | 14.8 / 12.1 | 5.8 / 4.3 | — |
| lock (the die strikes a foe that is not Frozen) | 17.4 / 13.7 | 7.8 / 5.8 | 0.30, 0.63 |
| shatter (the die strikes the Frozen foe) | 18.4 / 14.9 | 8.1 / 6.0 | 0.30, 0.64 |

Rime's lift on these seeds: lock +2.6 / +2.0, shatter +3.6 / +2.3 (H0 / H3 greedy). The two lines are level within noise (a difference's 95 % half-width is about 1.2 points
at H0): shatter edges it, as QA found. With the Drawer's ice holding against its own
Shatter, the shatter line gets the critical and keeps the freeze, so it should be at
least as good; nothing in Rime's numbers depends on which line the bot plays. (These
4,000 seeds run higher than QA's 1,500: 17.4 for lock against 15.7.)

## v2.10.351: no hold (the user, 16 December)

The user dropped hold-a-pour, the manual hold and Rime's auto-hold alike: holding
killed the reroll's risk. Every Mana face pours the moment it lands; a pour past the
top melts the Chill. Removed from the fight (`drawerHoldApi` is now `drawerPoolApi`,
the pool's listenable only) and from the simulator's bot (spend-down stays: playing
around the risk, not avoiding it). The hold fired 0.002 times a fight, so:

| QA's seeds, 1,500 climbs, careful greedy | H0 | H3 | Landings / fight, 10+ | Freezes / fight, 10+ | Fresh floor |
|---|---|---|---|---|---|
| base (core + starters) | 14.0 | 5.7 | — | — | — |
| Rime (lock), with the hold (v2.10.350) | 15.7 | 6.9 | 0.89 | 0.62 | 15.9 |
| **Rime (lock), no hold** | **15.7** | **7.0** | 0.89 | 0.62 | 15.9 |
