# Tower long-term goals: three shapes to pick from (Core, 3 December 2026)

The user chose the long-term goals from the deep review (`docs/proposals/core-deep-review.md`, 1.3): calling mastery with a second perk slot at Heat 3, Heat à la carte, and a Tower clan rank that the story's standing can raise. Daily climb and Level Up gear were not chosen. This note gives each one a shape with its numbers, so the user can pick. No code yet.

**Today's numbers** (the greedy bot, every unlock, rules 15, 20,000 climbs a Heat):

| Heat | marks a climb | floors cleared | wins |
|---|---|---|---|
| 0 | 43.2 | 20.6 | 19.6% |
| 1 | 51.6 | 20.0 | 16.0% |
| 2 | 59.2 | 19.4 | 13.4% |
| 3 | 63.8 | 18.1 | 10.3% |
| 4 | 69.0 | 17.3 | 7.3% |
| 5 | 62.9 | 14.5 | 1.4% |

The marks shop holds 665 (unlocks 210, perks 405, trims 50), so it is empty after about 12–16 climbs. After that only the Heat ladder is left. A real player clears fewer floors than the bot, so read every "climbs" figure below as a lower bound.

---

## 1. Calling mastery

Each calling gets its own track, fed by the floors that calling clears. It's kept in `TowerProgress.mastery` (calling to floors cleared, all climbs).

| Tier | Floors with this calling | About climbs (Heat 0) | Reward (proposal) |
|---|---|---|---|
| 1 | 40 | 2 | the calling's trim (cosmetic, Art) |
| 2 | 100 | 5 | start with one more potion as this calling |
| 3 | 180 | 9 | the start card: choose 1 of 2 starting skills (the calling's own pool) |
| 4 | 280 | 14 | the calling's die: one face honed +1 for good (reuses face smithing) |
| 5 | 400 | 20 | the calling's title and a mastery mark on its door card |

- **Total:** 5 callings × about 20 climbs = **about 100 climbs** to master every calling, against today's 16 to empty the shop.
- **Power added:** tiers 2–4 are small, together about +1 to 2 points of wins for that calling (to measure when built). Tiers 1 and 5 are cosmetic.
- **Second perk slot at Heat 3:** opens with the first win at Heat 3 by any calling. At 10.3% wins that is about 10 Heat-3 climbs on average. It makes perks (405 marks, the shop's largest part) worth owning in pairs. Expected: about +2 points of wins when worn (to measure).
- **Variant M2 (cheaper to build):** tiers 1, 3 and 5 only, 15 climbs each, so 75 climbs.

## 2. Heat à la carte

The ladder stays as it is. A second door lets the player pick 2 or 3 rules from a list. Marks scale by what's picked.

| Rule | Today in | Marks weight (proposal) | Cost in wins (measured as a ladder step today) |
|---|---|---|---|
| Embers: every foe ×1.022 | Heat 1 | +0.20 | −3.6 pts |
| Smoke: wardens and bosses +2 affixes (floor 10 +1) | Heat 2 | +0.20 | −2.6 pts |
| Flame: more Elites upstairs, less health back | Heat 3 | +0.25 | −3.1 pts |
| Pyre: the upper Tower ×1.03, two boon floors empty | Heat 4 | +0.25 | −3.1 pts |
| Ash: the upper Tower ×1.18, floors 1–10 ×1.05, rivals cost more | Heat 5 | +0.40 | −5.9 pts |
| New: no rerolls | — | +0.15 | to measure |
| New: potions cost double at stores | — | +0.15 | to measure |
| New: no Rest door | — | +0.20 | to measure |

- Marks are multiplied by (1 + the sum of the picked weights). Today's ladder pays 1 + 0.25 per Heat level.
- **Replay:** 8 rules taken 2 or 3 at a time give 28 + 56 = **84 combinations**. Each one keeps its own best floor and first win, as `TowerProgress.heatWonBy` does today.
- **Picking:** two places, ladder or à la carte. A climb saves its set (`TowerRun.heatRules`). The ladder's Heat n is the set {1..n}, so today's saves read as before.
- **Variant H2:** only the five existing rules, so 10 + 10 = 20 combinations. No new rules to balance; it's the cheapest.

## 3. Tower clan rank

Each of the eight clans gets a rank from 0 to 5 in the Tower, kept in `TowerProgress.clanRank`.

| Rank | Raised by | Reward (proposal) |
|---|---|---|
| 1 | swear the clan's oath in a climb | the clan's pouch offered one floor earlier |
| 2 | 3 climbs sworn to it that reach floor 10 | its pouch shows 4 cards, not 3 |
| 3 | 6 such climbs | its oath offered from floor 5 |
| 4 | 10 such climbs | its gifts one rarity step up, once a climb |
| 5 | 15 such climbs, or a win sworn to it | its banner on the door; its stall's boon at half price |

- **The story's standing raises it:** when a climb begins, a clan's rank is at least 1 if the story's standing with it is at least +20 (`approval.dart`), and at least 2 at +50. It is read, never written: the Tower never moves the story.
- **Total:** 8 clans × about 15 climbs = **about 120 climbs** to rank every clan to 5. The story shortcut saves about 3–6 climbs a clan.
- **Variant C2:** ranks 0–3 only (6 climbs a clan, so 48 climbs), with no rarity step, so less balance risk.

---

## What each adds, side by side

| Shape | Climbs it adds (bot, lower bound) | Power added | Build size | Other sessions |
|---|---|---|---|---|
| 1. Calling mastery (+ 2nd perk slot) | about 100 (M2: 75) | small (+1–2 pts per calling, +2 with two perks) | M | UX (track screen), Narrative (titles), Art (trims) |
| 2. Heat à la carte | 84 combinations (H2: 20) | none; marks only | M (H2: S) | UX (picker), Narrative (rule lines) |
| 3. Tower clan rank | about 120 (C2: 48) | small to medium (rank 4–5 gifts) | M | UX (rank strip), Narrative (rank lines) |

Core's recommendation, if one is built first: **2 as H2** (no new balance, lots of replay, small build), then **1**, then **3**. The numbers above are proposals; each gets a sweep when built.
