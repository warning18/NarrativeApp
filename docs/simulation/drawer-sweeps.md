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
