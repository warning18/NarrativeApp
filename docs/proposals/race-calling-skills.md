# The sixth face: a skill for each race and calling (proposal)

Narrative's half of the user's idea (29 Dec): the starting die keeps five faces
from the calling, and the sixth is a skill that depends on race AND calling
(5 races x 5 callings = 25 pairs). Proposal only: nothing in the game changes.
Core drafts the effects from the same table (race = how the power behaves,
calling = what it feeds).

The five races in `races.json`: human, elf, dwarf, orc, voidkin. The five
callings: Carver (warrior), Drawer (mage), Inker (rogue), Kindler (cleric),
Tracker (ranger). Rule kept: the Titans and the tear are never explained, so
the lines say "power" and nothing else about where it comes from.

## 1. How each race draws its power (one line each)

Built on `powerMedium` and the race's description in `races.json`.

| race | medium (today) | EN line | FR line |
|---|---|---|---|
| human (sewn, as today) | banner | Humans sew their power into a banner. | Les humains cousent leur pouvoir dans une bannière. |
| human (written on the banner, third version) | banner (unchanged) | Humans write their vows on the banner they carry. | Les humains écrivent leurs vœux sur la bannière qu’ils portent. |
| human (written, the user's idea) | written or drawn marks | Humans write their power onto what they carry. | Les humains écrivent leur pouvoir sur ce qu’ils portent. |
| elf | painted sigil | Elves paint their power on skin and bark. | Les elfes peignent leur pouvoir sur la peau et l’écorce. |
| dwarf | stone-mark | Dwarves cut their power into stone and steel. | Les nains taillent leur pouvoir dans la pierre et l’acier. |
| orc | ash-ink | Orcs ink their power under the scar. | Les orcs encrent leur pouvoir sous la cicatrice. |
| voidkin | void-mark | Voidkin made no mark: it was left on them. | Les enfants du Néant n’ont fait aucune marque\u00a0: elle leur a été laissée. |

### What each human version would change

- **Written on the banner (third version).** Keeps the user's writing idea, `powerMedium` "banner" and the `{sigil}` token, so the narration, the race card, the Banner slot and the clans' banners stay as they are. Only the human description in `races.json` gains a clause (EN "...sewn and written: a human’s vows are stitched or inked on the banner they carry", FR « ...cousu et écrit : les vœux d’un humain sont cousus ou encrés sur la bannière qu’il porte »); that is Narrative's own text. Care: « vœu »/"vow" must not be mixed up with the clans' « serment »/"oath" (a different thing in the Tower), so the card says "vow" and the clan side keeps "oath". It is the version that changes least while keeping the user's idea.

- **Sewn banner (today).** Nothing changes. `powerMedium` "banner" is read by the narration tokens (`{sigil}` in `narration_tokens.dart`, so across the story's text), by the race card (`race_profession_cards.dart`) and matches the Banner equipment slot and the clans' banners in the Tower. The dwarf, elf and orc lines above already match their descriptions.
- **Written or drawn on objects.** Narrative would change `powerMedium` (EN "mark", FR « marque », say) and the human description in `races.json`, and re-read every use of the `{sigil}` token in the story (so « bannière » does not appear where a human's power is meant). The Banner slot and the clans' banners are gear and heraldry, not a race's power, so they stay; but a human would no longer "carry a banner" as the source of strength, so lines like "a human without one is a pair of empty hands" are rewritten. It also sits close to the Drawer and the Inker, whose ink and lines are about writing: the human would feel like a Drawer by birth. I recommend keeping the sewn banner and giving the user's "written objects" idea to the Inker/Drawer flavour instead; the user decides.

## 2. The 25 names (EN / FR), for a die face and a card

Rules I followed: two words at most; plain words (no "sigil" on a card, just
"Painted"); nothing that sounds like a Titan or the tear; one name per
pair; no word the game already uses for something else (Fury, Edge, Aim, Ink,
Momentum). For each name, "feeds" is the calling's own core; "behaves" is the
race: Core fills the effect.

| race \\ calling | Carver (Fury) | Drawer (Ink) | Inker (Edge; the double strike is everywhere) | Kindler (Watchfire) | Tracker (Aim; the next face in the Descent) |
|---|---|---|---|---|---|
| **human, sewn** | Banner Blow / Coup d’étendard | Stitched Spell / Sort cousu | Needle Strike / Frappe d’aiguille | Banner Light / Lumière d’étendard | Banner Shot / Tir sous bannière |
| **human, written on the banner** (third) | Vowed Blow / Coup voué | Penned Spell / Sort griffonné | Quick Verse / Vers vif | Vow of Light / Vœu de lumière | Promise Shot / Tir promis |
| **human, written** (alternative) | Marked Blow / Coup marqué | Written Spell / Sort écrit | Quick Sketch / Croquis vif | Penned Prayer / Prière écrite | Drawn Shot / Tir tracé |
| **elf** (painted, fades, renewed by hand) | Painted Blow / Coup peint | Wet Paint / Peinture fraîche | Fresh Coat / Couche fraîche | Glowing Paint / Peinture rougeoyante | Painted Arrow / Flèche peinte |
| **dwarf** (cut, does not wash off) | Stoneblow / Coup de pierre | Cut Rune / Rune taillée | Chisel Stab / Estoc au ciseau | Forge Mark / Marque de forge | Stone Bolt / Carreau de pierre |
| **orc** (ash-ink under the scar) | Scar Strike / Frappe-cicatrice | Ash Spell / Sort de cendre | Ash Cut / Entaille de cendre | Ember Scar / Cicatrice de braise | Ash Arrow / Flèche de cendre |
| **voidkin** (left on them) | Dark Blow / Coup sombre | Dark Spell / Sort sombre | Black Cut / Entaille noire | Cold Flame / Flamme froide | Dark Shot / Tir sombre |

French uses « d’ » with a curly apostrophe; no gendered participle depending
on the hero (« cousu », « écrit », « peint » agree with the skill, not with
the hero). Same hero lines in the Descent: nothing differs.

## 3. What I need from Core (the shared table)

1. Which pairs the Tower and the Descent can use (the Drawer's and the Kindler's names assume the skill is a spell or a prayer; the others a blow or a shot).
2. The effect of each, one line, so I can check the name says what it does (e.g. elf: "the bonus is bigger on the first use and fades"; dwarf: "steady, a little less at first"; orc: "stronger when you are hurt"; voidkin: "big but costs health"). The names above are placeholders until the effects exist.
3. Whether the human version is chosen (sewn or written) before I finalise the five human names.

Correction (manager): in the Tower the Inker feeds Edge and the Tracker Aim; the double strike and the next face are the Descent's (Edge and Aim are asleep there). Names are to be revisited with Core's effects (fewer "Dark X" for the voidkin).

## 4. The names, second version (after Core's effects, `docs/proposals/heritage-faces.md`)

Each name now says the race's rule (one word) and the calling's own thing (one
word), so a newcomer can read both: the race word tells how the power
behaves, the noun tells what it feeds. The same 25 in the Tower and the
Descent, whichever human version is kept (the human's culture is in the race
line, not in the name).

| race (rule) | word | Carver (Fury) | Drawer (ink) | Inker (Edge) | Kindler (fire) | Tracker (Aim) |
|---|---|---|---|---|---|---|
| human (steady: now and next round) | Steady / Constant | Steady Blow / Coup constant | Steady Ink / Encre constante | Steady Cut / Entaille constante | Steady Flame / Flamme constante | Steady Shot / Tir constant |
| elf (bright, then fading) | Bright / Éclatant | Bright Blow / Coup éclatant | Bright Ink / Encre éclatante | Bright Cut / Entaille éclatante | Bright Flame / Flamme éclatante | Bright Shot / Tir éclatant |
| dwarf (lasting: every round after) | Lasting / Durable | Lasting Blow / Coup durable | Lasting Ink / Encre durable | Lasting Cut / Entaille durable | Lasting Flame / Flamme durable | Lasting Shot / Tir durable |
| orc (angry: more when hurt) | Savage / Sauvage | Savage Blow / Coup sauvage | Savage Ink / Encre sauvage | Savage Cut / Entaille sauvage | Savage Flame / Flamme sauvage | Savage Shot / Tir sauvage |
| voidkin (at a price: 3 for 3 health) | Costly / Coûteux | Costly Blow / Coup coûteux | Costly Ink / Encre coûteuse | Costly Cut / Entaille coûteuse | Costly Flame / Flamme coûteuse | Costly Shot / Tir coûteux |

- The Drawer's face is a ward that also fills ink, and the Kindler's a heal that feeds the fire: "Ink" and "Flame" say what the race word adds to, not the visible 2.
- "Prayer" is the Kindler's own start-die face, so "Flame" avoids it.
- "Dark X" is gone. "Costly" says the price in the hero's own health; the line on the card can say "costs 3 health" (figure from Core).
- One word per race, one per calling: the 25 are learned as 5 + 5. If the user prefers names with more flavour, section 2's names stay as the alternative (a culture word + a thing).

## 5. The names, third set: the race's culture first (manager's preference)

The first word is the way the race carries its power; the second is the
calling's thing (Blow / Ink / Cut / Flame / Shot). The card's text says the
rule (steady, fading, lasting, angry, at a price).

| race (culture) | EN word | FR word | Carver | Drawer | Inker | Kindler | Tracker |
|---|---|---|---|---|---|---|---|
| human (vows on the banner) | Vowed | Voué | Vowed Blow / Coup voué | Vowed Ink / Encre vouée | Vowed Cut / Entaille vouée | Vowed Flame / Flamme vouée | Vowed Shot / Tir voué |
| elf (paint) | Painted | Peint | Painted Blow / Coup peint | Painted Ink / Encre peinte | Painted Cut / Entaille peinte | Painted Flame / Flamme peinte | Painted Shot / Tir peint |
| dwarf (cut in stone) | Chiselled | Taillé | Chiselled Blow / Coup taillé | Chiselled Ink / Encre taillée | Chiselled Cut / Entaille taillée | Chiselled Flame / Flamme taillée | Chiselled Shot / Tir taillé |
| orc (under the scar) | Scarred | Balafré | Scarred Blow / Coup balafré | Scarred Ink / Encre balafrée | Scarred Cut / Entaille balafrée | Scarred Flame / Flamme balafrée | Scarred Shot / Tir balafré |
| voidkin (left on them) | Marked | Marqué | Marked Blow / Coup marqué | Marked Ink / Encre marquée | Marked Cut / Entaille marquée | Marked Flame / Flamme marquée | Marked Shot / Tir marqué |

Clashes checked:
- **"Carved" (dwarf) and the Carver.** "Carved Blow" reads as the Carver's own name, so I use **Chiselled** (FR « Taillé », no clash with « Graveur »). If the user wants "Carved", only the Carver column is a problem.
- **"Chiselled Cut" / « Entaille taillée »** repeats itself: if it bothers, call the Inker's noun "Stab" / « Estoc » for every race.
- **"Void" (voidkin).** The game has a Void element and a Light + Void reaction (Eclipse), so "Void Blow" would read as a Void-element blow. **Marked** avoids that and keeps « marque du Néant » in the race line.
- **"Painted", "Vowed", "Marked", "Scarred"** match no existing skill, face or status name (« Marqué » is not a status; « Marque » in the Tower is the Ash Mark, a currency: « Marque de cendre », a different word).
- **Orc "Tattooed"** (the user's own word): « Tatoué » reads oddly on a blow; **Scarred** / « Balafré » keeps the "under the scar" line.
- **The Carver's own face names** (Shield Bash, Heavy Blow) don't clash with any of the 25.
