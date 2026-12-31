# The old peoples in the Tower and the Descent: texts to replace (doc only)

565 renames the dwarf, the orc and the elf to Goblin, Troll and Naga in the
Tower and the Descent only. The story (`races.json` story fields, narration,
`{sigil}`) is untouched. Bonuses do not change. French: NBSP before `: ; ! ?`;
no gendered participle depending on the hero.

## 1. Where the old peoples are named or described

A search of `lib/l10n/app_strings.dart`, the gamedata and the Tower/Descent screens found:

| where | text | owner |
|---|---|---|
| `races.json` `raceName` / `raceName_fr` (shown on the people card, the chips, the compare page, the door, the mastery view, the character sheet) | Dwarf/Nain, Orc/Orc, Elf/Elfe | Core's file; the Tower layer reads a new key (below) |
| `races.json` `tag` / `tag_fr` (the chip on the people card) | Sturdy/Solide, Brutal/Brutal, Quick/Vif | same |
| `races.json` `playstyle` / `playstyle_fr` (the card's one line: "Hard to kill: extra life, armour and a stone-skin heal") | see §3 | same |
| `races.json` `description` / `description_fr` (the card's text; the story's book stays) | the "stone-marked", "inked", "painted folk" | same |
| the people's standard skills `dwarf_stoneskin`, `orc_berserk_rage`, `elf_arcane_focus` (name and description, shown on the card and in the fight) | "Harden your skin like quarried stone", "Let rage carry…", "Channel the currents…" | skills.json (Core), words are mine |
| `signs.json` line 1280, a sign's flavour "Dwarf-cut and giant-swung" | a sign, not the Tower's | story/Core: leave unless the sign is in the Tower |
| `app_strings.dart` `forge_mod_dwarf` ("Dwarf"/"Nain") | the forge, story | untouched |

Nothing else names them: no Vica line, level-up text, title or tip in the Tower
and the Descent mentions a dwarf, an orc or an elf (the strings use "your people"
or the `raceName` token). If UX-3 or Core know a screen I missed, tell me.

**Proposed way:** a Tower layer, `tower_people_<id>_name | _tag | _playstyle |
_desc` (and `descent_…` only where they differ: none), read in place of
`raceName`, `tag`, `playstyle`, `description` for the five ids when the screen is
the Tower's or the Descent's. The race ids (`dwarf`, `orc`, `elf`) stay in the
data. Humans and voidkin keep their own texts.

## 2. Names, tags, one-line playstyles, descriptions

| id | EN name | FR name | tag EN / FR | playstyle EN / FR | description EN / FR |
|---|---|---|---|---|---|
| goblin (dwarf) | Goblin | Gobelin | Tinkerer / Bricoleur | Tough little tinkerer: extra health and armour / Petit bricoleur coriace : plus de santé et d’armure | Tireless inventors, curious about everything. They take the knocks and keep tinkering. / Inventeurs infatigables, curieux de tout. Ils encaissent les coups et continuent de bricoler. |
| troll (orc) | Troll | Troll | Mighty / Puissant | Strong and enduring, wise by nature / Fort et endurant, sage par nature | Tattooed seers, strong and enduring, wise by nature. / Devins tatoués, forts et endurants, sages par nature. |
| naga (elf) | Naga | Naga | Quick / Vif | Quick and lucky, reads the water; frail if caught / Vif et chanceux, lit l’eau ; fragile si on l’attrape | Calm sea folk who draw on water, ground and trees. Quick and sharp-eyed, but frail. / Peuple calme de la mer, qui puise dans l’eau, la terre et les arbres. Vif et perspicace, mais frêle. |

(The tag for the goblin changes from "Sturdy" because the lore calls the
goblin's body fragile: "Tinkerer" names what the people is, and the line
"extra health and armour" stays true to the bonuses.)

## 3. The three standard skills

| skill | EN name | FR name | EN description | FR description |
|---|---|---|---|---|
| `dwarf_stoneskin` (goblin) | Patch-Up | Rafistolage | A quick fix from the workshop. | Une réparation rapide, tout droit de l’atelier. |
| `orc_berserk_rage` (troll) | Night’s Strength | Force de la nuit | Let the night carry your weapon further than skill could. | Laissez la nuit porter votre arme plus loin que ne le pourrait l’habileté. |
| `elf_arcane_focus` (naga) | Nature’s Focus | Focalisation de la nature | Draw on the water to sharpen your next strike. | Puisez dans l’eau pour affûter votre prochain coup. |

Core: `dwarf_stoneskin` is a heal and an armour piece on the card ("extra life,
armour and a stone-skin heal"): is "Patch-Up" true to its effect (a heal)? If it
also armours, say, and I reword. The three names are the people's standard
skill; the 25 sixth-face skills are separate.

## 4. Where a bonus contradicts the lore (for the manager)

| people | bonuses (unchanged) | the lore | verdict |
|---|---|---|---|
| goblin | +4 health, +4 constitution, +2 strength, +1 armour | fragile bodies; seek inventions, not power | **contradicts**: the bonuses are a dwarf's. The text says "tough little tinkerer" and keeps the bonuses true; a later rebalance toward intelligence, luck or dexterity would fit the lore (not now). |
| troll | +2 health, +1 damage, +4 strength, +2 constitution, −2 charisma, −1 intelligence | strong constitution and **intellect**; wise, respected, fortune tellers | **contradicts in part**: strength, constitution and health fit; −1 intelligence and −2 charisma do not (a respected seer). A later rebalance to charisma 0 and intelligence +1 would fit. |
| naga | −2 health, +1 damage, +3 luck, +4 dexterity, +2 intelligence, +4 perception | calm, distant, dignified; draw on nature; rule the sea | fits (quick, sharp-eyed, frail) |
| human, voidkin | unchanged | unchanged | fine |

## 5. An icon for each people (words only)

- **Human:** a banner on a short staff (kept).
- **Troll:** a disc half sun and half moon, with three tattoo strokes across it.
- **Goblin:** a small cogwheel with a spark flying off one tooth.
- **Naga:** a wave curling around a leaf.
- **Voidkin:** a dark, unfinished circle (kept).
The anvil on the old dwarf card goes.

## 6. For others

- **UX-3:** the new keys (`tower_people_<id>_*`) and the five icons (words above); the anvil on the dwarf card.
- **Core:** the Tower layer for `raceName`/`tag`/`playstyle`/`description`; the three skill texts in `skills.json`; the answer on `dwarf_stoneskin` above.
- Three ranger log lines come later (the manager said not now).

Update (manager): the troll's line no longer mentions day and night, which is true only for the Carver until the other callings' own sky skills exist; day and night stay in the Carver's own text.
