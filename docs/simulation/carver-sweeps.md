# The Carver's sweeps (the warrior)

The numbers behind `docs/proposals/carver-skills.md` (on `claude/core-professions`),
as `drawer-sweeps.md` holds the Drawer's. Every cell: QA's seeds (2001 on), the
Tower with every unlock, warrior only; **careful** = the better of greedy and
spell cards, the bot fishing for Fury (`simCarverFish` 1) unless said; **fresh** =
no unlock, greedy. Sweep switch: `TOWER_SWEEP_CARVER` (qa_tower_sweep_test.dart).

**Targets** (the Drawer's, the user's answer 6): careful about 15 % at Heat 0 and
5 % at Heat 3 (±3); fresh floor 14 to 15; no orientation above 1.5× another.

## Baseline: today's warrior (v2.10.354)

| | Heat 0 | Heat 3 |
|---|---|---|
| Careful, greedy (1,500) | 10.4 %, floor 22.0 | 2.9 %, floor 17.9 |
| Careful, spell | 9.9 %, floor 21.9 | 2.4 %, floor 17.7 |
| Fresh (1,000) | 0.2 %, floor 11.3 | — |

QA's `warrior-baseline.md` agrees (careful as the better of two: 12.7 % / 3.9 %).

## (a) The core alone: carve as it lands

| Cell (`TOWER_SWEEP_CARVER=`) | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| `on` (the bot's own rerolls) | 13.7 % | 3.0 % | 11.7 |
| `on,fish` (reroll a striking face while one more cannot reach 5) | 19.9 % | 6.1 % | 13.2 |
| `on,fishall` (reroll anything under 5) | 13.7 % | 3.3 % | 11.9 |

Fishing for Fury is the careful line: the heavy blow comes about 1.4 to 2 times as
often (QA's Monte Carlo agrees). Fishing everything throws good faces away.

## (b) The core and the starters

| Cell (all `on,fish,`…) | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| `starters` | 20.2 % | 5.8 % | 14.1 |
| `nostop` (lever 1: no Fury for a blow the meter stops whole) | 16.0 % | 4.6 % | 12.8 |
| `attack` (lever 2: only Attack faces carve; against the user's answer 1, not used) | 14.3 % | 3.8 % | 12.2 |
| `starters,nostop` (**the approved base**) | 17.7 % | 4.4 % | 13.7 |
| `starters,attack` | 15.8 % | 4.5 % | 13.0 |
| `starters,only=feet+price` (no True Edge) | 18.9 % | 5.0 % | 13.8 |
| `starters,only=feet+edge` (no Blood Price) | 21.4 % | 7.2 % | 14.1 |
| `starters,only=price+edge` (no Set Your Feet) | 18.7 % | 5.1 % | 13.4 |

Set Your Feet ≈ +1.5 and True Edge ≈ +1.3; **Blood Price is a net loss for the bot**
(it pays 8 % of max health whenever above half). Its cost may fall to 4 % when the
player's own use is seen.

## (c) The Bastion trial kit by floor

On the approved base (`on,fish,starters,nostop,bastion`).

**Sweep 1** (the proposal's numbers): kit 29.7 % / 11.2 %, fresh 17.0; without the
arts 34.1 % / 13.1 %; the whole kit from floor 1 28.8 % / 10.9 %, fresh 17.8. Each
skill alone from floor 1 (`kit=<skill>`), against the base's 17.7 %:

| Skill | Careful H0 | Δ |
|---|---|---|
| Tower Face (a Guard of 2, Steady) | 21.9 % | +4.2 |
| Bastion Slam (in a Slash's place) | 21.7 % | +4.0 |
| Overbuilt (with the "stopped whole" notch back) | 20.2 % | +2.5 |
| Unbroken (once a fight, a blow takes nothing) | 20.1 % | +2.4 |
| Bedrock | 17.7 % | 0 |
| Ram | 17.8 % | 0 |
| Shoulder In (bot spent 2 Fury for a bonus of 3+) | 15.6 % | −2.1 |
| Brace (bot braced a thin wall) | 11.1 % | −6.6 |

**Sweep 2**, trimmed: Tower Face is the Guard made Steady (worth 2); Bastion Slam
takes the Heavy Blow's place; Overbuilt does not give the stop notch back; Unbroken
halves the blow; the bot uses Shoulder In only at exactly 2 Fury for a bonus of 4+,
and Brace only on a round with no strike and a meter under 3.

| Cell | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| kit | 20.7 % | 6.1 % | 14.3 |
| kit, `noarts` | 20.7 % | 6.1 % | 14.1 |
| kit, `nothru` (no Fury for a blow through) | 9.8 % | 2.7 % | 12.5 |

**Sweep 3**, one more core lever: `thruonce`, a blow that gets through feeds Fury
**once a foes' turn**, not once a blow.

| Cell | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| base (core and starters), `thruonce` | 15.2 % | 4.5 % | 13.6 |
| **kit, `thruonce`** (recommended) | **17.3 %** | **4.9 %** | **14.1** |
| kit, `drop=unbroken` (the approved base kept) | 17.2 % | 6.1 % | 14.2 |

**Confirmed at 4,000 seeds** (fresh 2,500), v2.10.356's settings: the core with
lever 1 (no Fury for a blow stopped whole) and the once-a-turn notch, the three
starters, the bot fishing:

| | Careful H0 (greedy / spell) | H3 | Fresh floor |
|---|---|---|---|
| Today's warrior | 11.1 % / 10.2 % | 2.8 % / 2.5 % | 11.3 |
| The Carver: core and starters | 14.6 % / 13.1 % | 4.5 % / 4.5 % | 13.6 |
| **The Carver with the Bastion kit by floor** | **16.2 % / 15.2 %** | **4.8 % / 3.9 %** | **14.0** |

All three targets hold for Bastion, the trial kit, and the base sits on 15 %, which
leaves each later orientation room for its payoff.

The settings in the code (`carver_core.dart`, `carver_bastion.dart`):
`carverStopFuryLive = false`, `carverThroughOnceLive = true`; Tower Face the Guard
made Steady; Bastion Slam in the Heavy Blow's place; Overbuilt 1 Fury per 3 block
past the cap; Unbroken halves the blow. Since v2.10.356 the sweep's plain `on` plays
these levers (the cells above passed `nostop,thruonce` by hand).

