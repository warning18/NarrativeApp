# The Rime bot: what QA's sweep needs from the simulator

QA, 15 December 2026, for Core's Rime PR (v2.10.349). QA does not edit `lib/`, and the sweep's mage bot casts one spell (Arcane Bolt, 45 to 51 a climb, no Frost Bind and no Ember Wave;
[drawer-sweep-b.md](drawer-sweep-b.md)), so a Rime sweep needs a policy that plays Rime on purpose. It belongs in `lib/data/sim_combat*` beside `simDrawerFish`; this is its spec, one
switch (`TOWER_SWEEP_DRAWER=on,starters,rime,bot` or whatever Core names it), and the three checks QA runs on it. Reasons are in [drawer-review-4.md](drawer-review-4.md) §2.

## The policy, in the order a round plays

1. **Start of a fight:** the pool is empty (the Ash Well's start). Round 1 is a pour round: no spell, reroll for a Mana face (as `fish`), hold nothing.
2. **Each roll:** when a Mana face lands with value `v` and the pool is `p` of top `T`:
   - `p + v == T`: pour (an exact landing, once a round).
   - `p + v > T`: **hold** (never go over the top; going over melts every Chill).
   - `p + v < T`: pour if the pool stays 1 or 2 short (Brimming Hand fills it, an exact landing), or if nothing better can be done this round; else hold and keep rerolling.
3. **Before the roll that is likely to land a Mana face** (the die has Mana faces `m` of `n`): **spend down** to `T - v` for the Mana value `v` the die shows, so that the next pour is exact; spend on the spell of step 4.
4. **Spells:** cast Still Air (+2 Chill, 3 mana) or Ice Lance (+1, 3) **in the same round as an exact landing**, so that the Chill reaches 3 inside the round (the decay takes 1 at each foe turn, so a stock never builds); prefer the foe with the most Chill. Cast Cold Snap (+1 on every foe) with three foes. Never cast Ember Wave or any Fire spell (it melts Chill).
5. **After a freeze:** do not hit the Frozen foe with a physical or Ice hit if the freeze is the point (a shatter ends it): pick the Shatterer line (shatter on purpose) or the Frostlock line (hit another foe, keep the first frozen), the two lines being separate policies `rime-shatter` and `rime-lock`.
6. **Bosses and phased foes** resist the freeze: do not spend Chill spells on them; cast Arcane Bolt as today.
7. **Exits:** no free spell when the pool is short of the cost, no health payment (Blood's), nothing else.

## The three runs QA makes with it

1. `rime-lock` and `rime-shatter`, careful (all unlocks, Heat 0 and 3, SPELLFIRST on), 1,500 climbs a cell, on the core plus starters plus Rime's ★ first build.
2. The same with the **starters alone** (no Rime skill), to separate what the bot's way of playing earns from what the skills earn.
3. The Rime guards of §0 as properties on the log: no refund above its cost; a foe never Frozen two turns running; an exact landing counted once a round; Chill never above 3 (or the cap); a freeze ended by a shatter logged.

## What the sweep must write per climb (beyond today's)

Per fight: the pours held, the exact landings, the Chill laid, the freezes landed (and on which kind of foe), the shatters, the rounds the foe lost, the spells cast by name. QA reads the Chill by round to check
whether a landing-only Rime ever reaches 3 (review 4 says it does not) and by floor to see where Rime pays (floors 10 and up).

## The same for the next orientations

Each orientation PR gets one bot: **Tempest** (hold the pool full, pour only past the top, announce the sparks, no Charge on a foe Shocked last turn); **Blood** (cast at 0 mana by health, dive under half, spend Spilt at 10); **Confluence**
(alternate elements every round: Fire, Ice, Electricity; Bellows once a round; no repeat); **Echo** (a higher or a different spell every step, never a cheaper one). QA writes each spec the way this one is written.
