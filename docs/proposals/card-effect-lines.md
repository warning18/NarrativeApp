# Cards that say poetry and no effect (QA finding 5, #1744): the lines to add

A note, no PR. EN and FR, « vous », one short line of effect **before** the
poetry, as on the die's sheet. No number is typed by hand: each slot comes from
a field the game already holds; where it comes from is in the table. The story
lines stay on hold.

## Which cards lack an effect line

| Card (`TowerRewardKind`) | Shows today | Effect line? |
|---|---|---|
| `skill` | the skill's own poetry (`description`) | **missing**: no damage, heal, block or duration, on the table, the Confirm step and the placing step |
| `fuse` | `tower_fuse_text`: "{a} and {b} become one skill. Their ranks are lost." | **missing**: says what is lost, never what is gained |
| `clanOath` | `tower_oath_text`: "Swear to them: their standing and their die." | **missing**: gain and cost (the lines in `clan-gains-and-costs.md`) |
| `spell` | a composed line ("Weakened for 2 turns, strikes 15% softer") | present |
| `rankUp` | "Damage {from} to {to}" etc. | present |
| `statPick` | "+1 to a stat" | present |
| `rare` (rule card) | the rule itself | present |
| `gear`, `die` | the pieces' own numbers | present |
| `gamble` | face down on purpose | by design |
| `bundle`, `purse` | not checked; coins and gear counted on the card | to check (UX-3) |

## The skill card: a one-line effect, built from the skill's own fields

The words already exist (the spells' own, `spell_effect_*`): Damage / Dégâts,
Heals / Soigne, Block / Blocage, Afflicts / Afflige, Cleanses / Purifie. One
line, parts joined with " · ", only the parts the skill has. Suggested keys
`tower_card_effect_*`.

| Part | EN | FR | Slot, from which field |
|---|---|---|---|
| damage | Damage {n} | Dégâts {n} | the number the rank-up card shows (`tower_rank_die_damage`): the skill's `damageMultiplier` and `damageMod` on the hero's base damage |
| element | {element} | {element} | `element` (not shown when "None") |
| heal | Heals {n} | Soigne {n} | `healAmount` |
| block | Block {n} | Blocage {n} | `blockAmount` |
| status | {status} {n}% for {t} turns | {status} {n}\u00a0% pendant {t} tours | `inflictsStatus`, `statusMagnitude`, `statusDuration` (the spells' composed line already does this) |
| mana | +{n} {mana} | +{n} {mana} | `manaGain`; `{mana}` is Mana, or Ink for a Drawer |
| strikes | {n} strikes | {n} frappes | `strikes` |
| pierce | Pierces armour | Perce l’armure | `pierces` |
| splash | Spreads {n}% to the others | Se propage à {n}\u00a0% aux autres | `splashShare` |

Example: "Damage 9 · Fire · Pierces armour" / « Dégâts 9 · Feu · Perce l’armure ».
One short extra line on each skill card, on three screens: the loot and Level
Up tables, the Confirm step, the placing step. At 360 px one line of about 30
to 40 characters fits; a skill with four parts wraps to two lines: the
card's height changes (UX-3).

## The fuse card

Add what is gained, first; keep today's loss line.

| Key (suggested) | EN | FR | Slots, from |
|---|---|---|---|
| `tower_fuse_gain` | You get {skill}: {effect} | Vous obtenez {skill}\u00a0: {effect} | the recipe's result skill (`skill_merges.json`); the same effect line as above, built from the result's fields |
| `tower_fuse_text` (today, kept) | {a} and {b} become one skill. Their ranks are lost. | {a} et {b} ne font plus qu’une compétence. Leurs rangs sont perdus. | |

## The oath card

Today: "Swear to them: their standing and their die." Add the two lines from
`docs/proposals/clan-gains-and-costs.md` (final, Core's facts):

| Key | EN | FR |
|---|---|---|
| `tower_oath_card_gain` | Gain: its die, a free parley, half-price stalls. | Gain\u00a0: son dé, un pourparler offert, des étals à moitié prix. |
| `tower_oath_card_cost` | Cost: only one oath a climb. | Coût\u00a0: un seul serment par ascension. |

(The longer five-line version, one line per gain, stays on the oath page; the
card has room for these two.)

## Things the QA note raised that are not cards

- "One face, three names" (Strike / Slash / Arcane Jab / Attack): not a card text; the same face's name differs by screen. To settle with UX-3: one name for the plain Attack face, "Strike" / « Frappe », everywhere.
- "Last roll: these faces resolve when you confirm" showing after rolls 1 and 2: a timing issue, not a wording one.
- The free potion "is never explained": a line for the fight page, "A free potion each fight" / « Une potion offerte à chaque combat »: UX-3 to place, if the user wants it.
