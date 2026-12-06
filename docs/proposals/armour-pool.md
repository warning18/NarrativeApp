# Armour as a draining pool (the user's choice, 6 December 2026)

Design note only: no code, no version. The manager puts the options to the
user.

## Today

Hero armour is a flat cut on every foe blow. It is never used up:

`taken = max(0, blow − parry − block − armour)`

Here "armour" means base + gear + Iron Skin + the gear's resist to the
blow's element. Block (a Defend face) counts against one blow only, then is
gone.

The same rule lives in two places, both changed by this work:
- the fight screen (`fight_enemy_turn.dart`);
- the bot's headless fight (`sim_combat/sim_fight_enemy_turn.dart`).

**Today's numbers**, from bot climbs with all unlocks:

| Floors | Hero armour, median (max) | Fight length, mean | HP lost a fight, mean |
|---|---|---|---|
| 1 | 1–2 | | |
| 1–10 | | 3.5 rounds | 8 |
| 11–20 | 5–6 | 5.2 rounds | 11 |
| 21–30 | 8–9 (up to 18) | 6.4 rounds | 14 |

Armour 8 stops up to 8 on each of a late fight's ~6–10 blows. As a pool of
8 it would stop 8 per fight at most, a large nerf. So the pool is
**armour × K**, and K is the number the sweep tunes.

## The options (pick one)

| | When the pool refills | What it plays like | Cost |
|---|---|---|---|
| **A. Per fight** | full (armour × K) at each fight's start, no refill inside the fight | Armour soaks the first blows, then HP takes everything. Long fights (wardens, bosses) get harder; short ones easier. | Smallest. 2 PRs: (1) the pool, the switch, both engines, a fight-state field, tests; (2) the sweep and K. UX: the shield chip with its draining number. |
| **B. Per fight + regen** | full at the start, and armour × R back at each round's start, capped at the pool | Closest to today's feel, but the player sees it drain under a big hit and partly come back. Two knobs (K, R) to tune. | Same 2 PRs as A, plus one knob and a slightly longer sweep. |
| **C. Across the climb** | carries from fight to fight like HP; a share back on each landing, all of it at a rest or with a shop's mend | A second health bar: gear choices and rests matter more. | Largest. 3–4 PRs: a saved field on the climb (save and load, old saves read full), hooks at rest, shop and landing, a new shop item, both engines, a long retune. |

**My recommendation: A**, or B if the user wants it closer to today.

## What stays and what changes (all options)

- **Order on each foe blow:**
  1. dodge (all or nothing);
  2. parry;
  3. block (one blow, as today);
  4. the Perception block chance (halves the rest);
  5. **the armour pool soaks what is left and drains by that much;**
  6. Embers fire, Warding, Phoenix, then HP.
- **The foe's guard:** unchanged. It is already a pool that your hits drain
  and that ends on its turn.
- **Elemental resist:** stays a flat cut per hit of that element, shown apart
  from the chip. Pooling it would make a resist worth almost nothing on
  short fights.
- **Iron Skin:** adds its armour to the pool (× K) for the fight it is armed
  in.
- **Gear, Defend faces, Warding:** no number changes at first. K is set so a
  fight's average damage stopped matches today. Only armour-heavy pieces
  that stand out after the sweep are retuned.
- **Skills that read the armour stat** (e.g. Bastion Slam's damage from
  armour): they keep reading the armour total, not the pool left.
- **Scope:** Tower fights only (`modifiers.tower`). The story's fights keep
  the flat cut unless the user asks.

## Switch and Settings

- `armourPoolLive = false`, with a test override, like the Descent.
- The climb saves the switch as it began (`TowerRun.armourPool`), so a
  climb never changes rules halfway.
- UX adds a Settings row so the user can try it before it goes live.

## Sweep plan

1. Bot, greedy, Heat 0 and 3, 4,000 seeds a calling, with no unlocks and
   with all unlocks: switch off vs on.
2. Tune K (and R for option B) until:
   - wins with no unlocks stay **under 2%**;
   - every calling with all unlocks is within **±2 of #1476's**: cleric
     21.85, mage 22.07, ranger 23.82, rogue 23.00, warrior 25.68;
   - dead by floor 10 stays near today's (28.8% with no unlocks, 4.9% with
     all).
3. Check the warden and boss floors separately: option A moves them most.
4. QA's pins (`qa_tower_live_pin_test`) are re-pinned only in the PR that
   turns the switch on.
