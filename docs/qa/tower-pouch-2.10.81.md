# The Tower's pouches, final sweep on rules 9 (v2.10.81)

QA, for the pouches' go-live. No `lib/` edit. Method of `tower-pouch-2.10.72.md` (pouches forced on by the sweep; greedy bot, every unlock, Heat 0, **2,000 seeds** a variant, noise about 0.8 points of top; the matrix is 600 seeds x Heat 0 to 5 x no unlocks / every unlock, pouches off (the app) and on). Core's #1281: Heat ruleset 9 (an even ladder), the calling pass, gear in every loot pouch. **No problem found in ~33,000 climbs.** (The speed sweep of #1282 was measured on rules 8, v2.10.79.)

## Top won, and what a pouch is worth (2,000 seeds, Heat 0, every unlock)

| variant | rules 9 | (rules 8, 2.10.72) |
|---|---|---|
| pouches off (the app today) | 11.40% | 11.40% |
| pouches on (clans and loot) | **14.95%** (reach 20: 60.8%) | 14.25% |
| clans' pouches only | 13.85% | 13.80% |
| on, without the Gear pouch | **9.85%** | 0.65% |
| on, always opens Gear | 13.25% | 12.85% |
| on, always opens Gamble | 14.30% | 13.25% |
| on, always opens Supplies | 12.45% | 0.55% |
| on, always opens **Purse** | **7.40%** | 0.25% |
| on, never opens Gear | 8.70% | 0.45% |

The one-answer pouch step is gone: **gear is now in every loot pouch**, so opening Supplies (12.45%) or Gamble (14.30%) is as good as Gear (13.25%), and a climb without the Gear pouch is playable (9.85%, was 0.65%). **Purse is the one costly choice** (always opening it: 7.40%, 7.5 points under Gear): a real trade-off the player can read (coins for power), not a trap that ends the climb. The pouches are worth **+3.55 points** over off (14.95 against 11.40).

## The clans' pouches

Forced: compact 14.80, vigil 14.25, crows 13.90, penitents 13.90, dominion 13.80, mire 13.20, against the bot's mix 14.95: **none dead or dominant** (spread 1.6 points, inside the noise). Opened of those dealt: dominion 49% (25% of all opened, 17% dealt), mire 35%, crows 32%, vigil 30%, penitents 27%, compact 27%. Loot pouches opened of those dealt: Gamble 60%, Purse 43%, Gear 38%, Supplies 15%.

## The Heat ladder on rules 9 (600 seeds, every unlock)

| top won (points) at Heat 0 / 1 / 2 / 3 / 4 / 5 | steps |
|---|---|
| pouches off, the sweep's hero mix | 12.2 / 8.3 / 8.8 / 5.8 / 4.0 / **0.0** | 3.8, -0.5, 3.0, 1.8, 4.0 |
| pouches on | 13.0 / 12.2 / 9.5 / 5.8 / 5.7 / **0.2** | 0.8, 2.7, 3.7, 0.2, 5.5 |
| reach 20, off / on | 50.5 46.8 43.7 34.0 27.7 **9.5** / 60.0 58.3 55.3 44.0 41.3 **13.8** | |

Core's ladder is even on 4,000 pooled seeds (2.2 to 2.6 points a step; Heat 5 at 1 climb in 600 for the bot's own hero), so the guard's steps are right; **but Ash (Heat 5) is a cliff in this sweep: 0 of 600 climbs won with pouches off, 1 of 600 with them on, and the climbs reaching floor 20 fall from 27.7% to 9.5% (off) and from 41.3% to 13.8% (on) in the one step.** Every calling at Heat 5: no win in 600 (cleric reaches 20 in 17.5 to 20.8%, rogue 4.2 to 13.3%). It is winnable in name only; if Ash is meant to be a rare win for a strong hero that is the design, if it is meant to be a hard Heat that people win, it is one step too far. (The pouches on soften Heat 1 to 3: 12.2 / 9.5 against 8.3 / 8.8 off.)

## The calling and people spread after the calling pass (every unlock, all Heats, top / reach 20)

| | off (2.10.72 -> now) | on (2.10.72 -> now) |
|---|---|---|
| cleric | 9.3 / 43.1 -> 10.3 / 46.9 | 10.4 / 49.4 -> 11.1 / 52.4 |
| warrior | 5.0 / 33.8 -> 6.2 / 34.9 | 6.5 / 47.1 -> 6.4 / 50.6 |
| mage | 6.4 / 29.4 -> 6.9 / 33.5 | 6.2 / 35.3 -> 7.2 / 38.3 |
| rogue | 6.1 / 27.8 -> 5.6 / 28.2 | 5.7 / 43.8 -> **9.2 / 46.5** |
| ranger | 3.8 / 29.0 -> **3.6 / 33.3** | 3.2 / 39.2 -> **4.7 / 39.6** |

With the pouches on the pass narrowed the spread (cleric 11.1 to ranger 4.7: 2.4x, was 3.3x; the rogue has caught up). With them off, the **ranger still trails** (3.6 against the cleric's 10.3: 2.9x) and the rogue is flat. People (top, on): orc 10.3, voidkin 7.7, human 7.0, dwarf 6.9, elf 6.2 (off: dwarf 7.9, voidkin 7.7, human 6.1, elf 6.0, orc 5.3). A new player (no unlocks, Heat 0): top 0.2% / 0.7% (off / on), reach 20 3.8% / 12.0%, dies before floor 5 in 8.7% / 9.7%, before floor 10 in 59.7% / 47.8%.

## Verdict for the go-live

The pouches, as built in rules 9: **sound** (no problem in the 33,000 climbs and in the CI slice with pouches on), **balanced** (+3.55 points over off, no dead clan, no one-answer pouch, Purse a real trade-off), and the calling spread is narrower on. Two things for Core, neither a bug: **Ash (Heat 5) is a cliff** (top 0.0 to 0.2%, the reach of floor 20 falls by 18 to 27 points in the one step), and **with the pouches off the ranger still trails** (so the pouches' go-live also helps the callings: rogue 5.6 to 9.2, ranger 3.6 to 4.7).
