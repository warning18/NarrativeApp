# The Rime bot: what QA's sweep needs from the simulator

QA, 15 December 2026, for Core's Rime PR (v2.10.349). QA does not edit `lib/`, and the sweep's mage bot casts one spell (Arcane Bolt, 45 to 51 a climb, no Frost Bind and no Ember Wave;
[drawer-sweep-b.md](drawer-sweep-b.md)), so a Rime sweep needs a policy that plays Rime on purpose. It belongs in `lib/data/sim_combat*` beside `simDrawerFish`; this is its spec, one
switch (`TOWER_SWEEP_DRAWER=on,starters,rime,bot` or whatever Core names it), and the three checks QA runs on it. Reasons are in [drawer-review-4.md](drawer-review-4.md) §2.

## The policy, in the order a round plays

1. **Start of a fight:** the pool is empty (the Ash Well's start). Round 1 is a pour round: no spell, reroll for a Mana face (as `fish`), hold nothing.
2. **Each roll:** when a Mana face lands with value `v` and the pool is `p` of top `T`:
   - `p + v == T`: pour (an exact landing, once a round).
   - `p + v > T`: *(withdrawn 16 December: there is no hold; every Mana face pours as it lands and going over the top melts Rime's Chill.)* The bot avoids the melt by **not rerolling a Mana face that would pass the top**, and by spending down first (step 3); it cannot refuse a pour.
   - `p + v < T`: pour if the pool stays 1 or 2 short (Brimming Hand fills it, an exact landing), or if nothing better can be done this round; else keep the face and keep rerolling.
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

## Addendum, 16 December: the trigger the user picked (a)

The user picked Rime trigger (a), **one foe**. **Clarified by the Manager on 16 December: the rule reads the pool AFTER the pour** landing exactly on a known Ice spell's cost (not the pour's own value): a pool of 3 after a pour can trigger a 3-cost spell, whatever the face's value was (the code's `rimeLandingOf(pool, ...)`). Read "pour" below as "pour that leaves the pool on". The first version of this addendum said "a pour equal to the next Ice spell's cost": chills one foe (the exact landing as an engine is replaced, v2.10.350). The bot changes in four places:

1. **Which spell is "next".** The bot names the Ice spell it will cast after the pour *before* the roll (the cheapest one that does the job: Still Air 1 or Cold Snap 1 if known, else Frost Bind or Ice Lance 3). Mana faces of the mage's dice are 1 or 2: a 1-cost spell matches a Mana 1 face (the apprentice die), a 3-cost one matches nothing but a Brimming Hand fill. **Report which spell costs the bot actually plays**; if the only Ice spells it knows cost 3 and the dice show 1 and 2, the trigger can never fire and the sweep should say so.
2. **Pour or hold.** Pour a Mana face of value `v` when `v` equals the cost of the named spell and the pool stays within its top (the chill is the reward); hold a pour that equals the cost only if it goes over the top; pour any other face as before (income), holding past the top.
3. **Then cast it in the same round** (the chill needs a foe, the cast adds its own Chill): the freeze line is Cold Snap, then Still Air on the foe the pour chilled (the one foe the trigger picks: log which).
4. **Spend-down** (step 3 of the policy) changes target: spend down to `T - v`, but only to make room for a pour whose value equals the named spell's cost; no spend-down for a pour that would not trigger.

**Log per fight (new):** pours that triggered (value = cost), pours that did not and why (value differs, over the top, no Ice spell known), the Ice spells known and their costs at that moment, the foe chilled, freezes (and from which source: trigger or spell), the rounds the foe lost. Core's figure to check: **0.62 freezes a fight on floors 10+** (15.7% / 6.9% careful).

**Play-check in a widget test** (QA, when the wiring is in): the real fight with a Drawer hero on the live app: pour a Mana face equal to the next Ice spell's cost; the spell button shows "chills one foe" before the tap; the foe's plate shows the Chill; the long-press on the die holds a pour (idea A). Written as a `qa_` guard once v2.10.350 is on main.

## Addendum, 16 December (second): no hold-a-pour

The user dropped hold-a-pour, manual and auto (Core removes it in v2.10.351): **every Mana face pours as it lands, and a pour past the top melts Rime's Chill.** What changes for the bot:

1. **No hold step.** Steps 2 and the addendum's "pour or hold" lose the hold branch: a face that lands pours, in the roll and in every reroll.
2. **The melt is now a risk the bot manages by timing.** It must not reroll a Mana face when the pool plus the face's value passes the top and a foe holds Chill (a reroll lands the face again, and pours again); it spends down first (the spend-down step stays: cast the Ice spell before the roll that is likely to land a Mana face) so that the pool has room.
3. **The overflow counts.** A pour past the top melts every foe's Chill; the log must count **melts** (pours past the top) and the Chill lost to them, per fight, instead of "pours held". The earlier figure (0.002 held pours a fight) said the hold was nearly unused; the melt rate is the number to watch now.
4. **Landings and freezes unchanged:** the trigger (a) reads the pool after the pour on an Ice spell's cost; same bot lines (`lock`, `shatter`), same logs.

The play-check test (`test/qa_drawer_rime_fight_test.dart`) loses its hold, auto-hold, release and preview steps and keeps the landing, the Chill that holds, and a pour past the top that lands at once and melts.
