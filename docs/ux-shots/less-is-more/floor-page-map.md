# The floor page goes: what it does today and where each part goes

(UX-3, 26 December 2026; the facts below are read on main 4bd9bc23f.)

**Key fact:** the fire page and the floor page are the same widget (`_FloorIntro`). The floor page is the fire page without its scene, shown when `_bonfireNow` is false:
- an event view (shortcut, parley, setback, rival, the floor after an event, a revisit, a bargain store);
- elite, warden or boss floors;
- ambush floors;
- a landing step that isn't the fight yet (pedlar, an unanswered event);
- a pending setback roll after the fight.

**The move:** the fire scene on every floor. The banner opens the pre-fight screen. Each part the floor page alone drew goes as follows.

| What only the floor page does | Where it goes | Rules |
|---|---|---|
| Die choice, 2+ dice ("Fight with …") | By the fire: the banner's first tap shows the dice in one row (the one in play lit) and the picked die's faces; the second tap fights with it (`chooseDie`, then the fight, as today). The Dice tab's Play stays. | Unchanged: the die is saved before the session is built, as today. |
| Single-die Fight button | The banner (as on ordinary floors today) | Unchanged |
| Shortcut / parley / bargain (the landing's event step) | The same event modal, over the fire scene; the banner is greyed until it's answered | Unchanged: the landing step stays before the fight |
| Setback told (test and odds) | A small d20 sign on the banner; its words on tap and on the pre-fight screen | Info only |
| Setback rolled (after the fight) | The same modal and d20 pop-in, over the fire | Unchanged, if `resolveCheck` stays at the same point (to check with Core) |
| Event result line, revisit line | The arrival pop-in (shown once) | Info only |
| Rival (round limit) | A rule chip on the pre-fight screen | Info only |
| Danger band (boss/warden) | The banner's colour and the pre-fight screen's title | Info only |
| Foe band, wind-ups, weakness (#1862) | The pre-fight foe cards, as small icons on each foe | Info only |
| Hero band | The hero by the fire (health only when hurt) | Info only |
| Tags (affix, condition, elite, hex, ambush) | Pre-fight rule chips (condition and affixes already there; elite and hex added) | Info only |
| Coins, next loot, heat, oaths, title, floor name | The tabs (Gear: coins; Stats: oaths, heat) and the rail; the floor name gone | Info only |
| Merchant | Already works from the fire | Unchanged |
| Arrival and ambush pop-ins, pedlar | Already screen-level | Unchanged |
| Saved climb reopened | Same screen, so same paths | Unchanged |
| Back | From the pre-fight screen to the fire (already); from the fire to the Tower start (as today) | Unchanged |

**Needs a word from Core:**
1. The fire look widened to elite, warden, boss, event and revisit floors. `_bonfireNow` and `towerBonfireFloor` are UX files, but the banner's `onEnter` must keep the landing-step guards the hidden Fight button enforces today.
2. The pending setback check rendered over the fire: the same call at the same point.

**Nothing needs a new rule, number or roll order.**
