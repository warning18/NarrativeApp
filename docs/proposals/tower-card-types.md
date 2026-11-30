# Tower: choose a type of card, then the card

Core's proposal, design only. Nothing here is built yet; UX draws the screen first.

The user's idea: "choose not directly a card but a type of card (clan card, item
card, ...) and then have the choice between three cards dedicated to that type".

## Recommendation

**Variant B, Rules 6, new climbs only.** A floor won deals two choices:

1. **Pick a pouch.** Three pouches are drawn from the types below, weighted by
   the band. Each pouch shows its type, its tier or rarity, and a hint of what
   is inside.
2. **Pick a card.** The chosen pouch opens three cards of that type. Take one,
   or take none.

The Level Up table works the same way, with its own types. The Rules 5 numbers
stay unless the simulator shows a drift. The bot measures it before anything
ships.

Climbs keep their rules, so this is a Rules 6. The table changes what a climb is
dealt, and Rules 1–5 climbs in progress keep today's tables.

## 1. The two-step choice

### The types

| Type (pouch) | Where | Its three cards | Today |
|---|---|---|---|
| **Gear** | loot | 3 pieces for different slots where possible, at the floor's chest tier | the gear cards of the loot table |
| **Supplies** | loot | 3 bundles: potions, antidotes, a mix | the bundle cards |
| **Purse** | loot | 3 purses: small, middle, large, the large one with a catch (e.g. −10% health) | the purse card |
| **Clan** | Level Up | 3 gifts from 3 clans of the pool (a skill, a die or a spell), each with its standing | one clan gift card |
| **Skill** | Level Up | 3 skills or rank-ups, each with its stat nudge | the skill or rank-up card |
| **Arsenal** | Level Up | 3 dice or spells | the die-or-spell card |
| **Gamble** | both | 3 face-down cards from the gamble's outcome table; Perception reads them as today | the face-down card on 15% of tables |
| **Training** | Level Up, rare | 3 stats to raise by +1 (the stat-pick card) | the stat-pick card on 15% of tables |

### How many pouches, and which

- Three pouches a table, drawn without repeats.
- The weights shift by band:
  - floors 1–10 lean to Gear and Supplies (survival);
  - floors 11–20 are even;
  - floors 21–29 lean to Skill, Arsenal and Clan (build).
- Gamble and Training are each drawn about 15% of the time, as the gamble and
  stat-pick cards are today. When drawn, they replace one of the three pouches.

### Odds, tiers and band scaling

- **Loot pouches:** every pouch on a floor shares the floor's chest tier. The
  tier is rolled once, as today, and shifted by band. A gear pouch's three
  pieces all come from that tier. They avoid owned pieces and each other.
- **Level Up pouches:** they keep today's rarity draw per card. The Clan pouch
  draws three different clans of the pool. A pool with fewer than three clans
  fills the rest with the next-best gifts of those clans.
- **The two picks:** Rules 6 still deals one loot table and one Level Up table
  per level, so a floor with a level asks for two choices of two steps each.
  The XP curve doesn't change.

### What happens to the rest

- **Reroll:** it redraws the step you are on, the pouches or the cards, at
  today's price. Free hand stays free once per table.
- **Banish:** it works on cards only, never on pouches.
- **Not now (+1 Ash Mark):** it stays on the card step, so the player can open a
  pouch, look, and refuse. Refusing at the pouch step isn't offered; it would
  be the same as refusing everything.
- **Gamble:** it becomes a type of its own. Its pouch shows three face-down
  cards. The Perception hint reads each card, as it reads the one card today,
  and the pick stays final. A good Perception now matters three times over.
- **Oath:** it stays its own Yes/No step (v2.10.33), outside the pouches, after
  the loot.
- **Pending gear (Equip / Keep mine):** unchanged. It fires after a Gear card is
  taken, before the next table.
- **Perks:**
  - Fourth card becomes a 4th card in the opened pouch on floors 1–20.
  - Keen eye becomes the first Gear pouch one tier up.
  - The others are unchanged.
- **Bot:** it picks the pouch by its current card logic, gear first when an
  upgrade is likely, else supplies when low, else skills. It then picks the
  card as today. The sim says whether the curve moves.

### What the screen needs from Core

These are API sketches, written once UX's picture is chosen:

- `towerPouchesOf(run)`: three pouches, each with its type, tier or rarity, a
  short hint, and `isGamble`.
- `towerOpenPouch(run, i)`: deals the pouch's three cards to `run.offer`, with
  `run.table` as today and `run.pouch` saved.
- `towerPick` and `towerReroll` keep working on the opened pouch.
- Saves and resumes keep the pouch step and the card step.

## 2. Variants

| Variant | How | For | Against |
|---|---|---|---|
| **A. All types, always** | Every type that applies is offered (loot: 3–4 pouches, Level Up: 3–5) | Full control, easy to read, no luck at step 1 | No surprise; the player always takes the same type (gear early, skills late), so the climb flattens; weakest roguelike feel |
| **B. Three pouches drawn, weighted by band** (recommended) | 3 pouches per table from band weights; Gamble and Training sometimes | A real choice and a little luck at each step; the band weights steer early survival and late build; keeps today's rates for gamble and stat-pick | One more step; needs a sim pass to keep the curve |
| **C. Two pouches, one card type per floor** | Only 2 pouches, and the loot table and Level Up table merge into one two-pouch choice per floor | Fastest, tightest | Fewer cards a climb (one table per floor), a big balance shift; reads as a cut |

I recommend **B**. It keeps the decision the user asked for, the length of a
climb and today's reward rates. The band weights also give the climb a shape:
survive early, build late.

## 3. Other Tower improvements

| # | Improvement | Why | Cost |
|---|---|---|---|
| 1 | **Calling pass on Rules 5 with no unlocks** | The callings spread wide when the climb has no unlocks; one scale per calling and per unlock state | S: knobs and a sim pass |
| 2 | **Perks felt at Heat 3+** | The perks were tuned at Heat 0; at Heat 3 a few vanish under the foe scale | S: sim per perk at Heat 3, then knobs |
| 3 | **Warden and boss rewards** | Warden and boss floors deal the same tables as other floors; a guaranteed rare pouch, or a choice of two pouches opened, would mark them | S–M: rules and tests; UX reuses the pouch screen |
| 4 | **Event variety on floors 21–29** | Late floors repeat the same events; a late-only event (e.g. a cursed altar: a strong card for max health) would add tension where the climb is longest | M: rules, sim, UX card, Narrative text |
| 5 | **Daily climb** | A shared seed a day, with the marks banked as usual; the user raised it earlier | M: seed of the day, a small history; UX entry point |

## Open questions for the user

1. Variant B (three pouches drawn), or A (all types always)?
2. Should the Gamble pouch hold three face-down cards (stronger Perception), or
   one face-down card among two face-up ones?
3. Should Training (stat pick) be its own pouch, or stay a rare card inside the
   Skill pouch?
