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
| human (written, the user's idea) | written or drawn marks | Humans write their power onto what they carry. | Les humains écrivent leur pouvoir sur ce qu’ils portent. |
| elf | painted sigil | Elves paint their power on skin and bark. | Les elfes peignent leur pouvoir sur la peau et l’écorce. |
| dwarf | stone-mark | Dwarves cut their power into stone and steel. | Les nains taillent leur pouvoir dans la pierre et l’acier. |
| orc | ash-ink | Orcs ink their power under the scar. | Les orcs encrent leur pouvoir sous la cicatrice. |
| voidkin | void-mark | Voidkin made no mark: it was left on them. | Les enfants du Néant n’ont fait aucune marque\u00a0: elle leur a été laissée. |

### What each human version would change

- **Sewn banner (today).** Nothing changes. `powerMedium` "banner" is read by the narration tokens (`{sigil}` in `narration_tokens.dart`, so across the story's text), by the race card (`race_profession_cards.dart`) and matches the Banner equipment slot and the clans' banners in the Tower. The dwarf, elf and orc lines above already match their descriptions.
- **Written or drawn on objects.** Narrative would change `powerMedium` (EN "mark", FR « marque », say) and the human description in `races.json`, and re-read every use of the `{sigil}` token in the story (so « bannière » does not appear where a human's power is meant). The Banner slot and the clans' banners are gear and heraldry, not a race's power, so they stay; but a human would no longer "carry a banner" as the source of strength, so lines like "a human without one is a pair of empty hands" are rewritten. It also sits close to the Drawer and the Inker, whose ink and lines are about writing: the human would feel like a Drawer by birth. I recommend keeping the sewn banner and giving the user's "written objects" idea to the Inker/Drawer flavour instead; the user decides.

## 2. The 25 names (EN / FR), for a die face and a card

Rules I followed: two words at most; plain words (no "sigil" on a card, just
"Painted"); nothing that sounds like a Titan or the tear; one name per
pair; no word the game already uses for something else (Fury, Edge, Aim, Ink,
Momentum). For each name, "feeds" is the calling's own core; "behaves" is the
race: Core fills the effect.

| race \\ calling | Carver (Fury) | Drawer (Ink) | Inker (double strike) | Kindler (Watchfire) | Tracker (the next face) |
|---|---|---|---|---|---|
| **human, sewn** | Banner Blow / Coup d’étendard | Stitched Spell / Sort cousu | Needle Strike / Frappe d’aiguille | Banner Light / Lumière d’étendard | Banner Shot / Tir sous bannière |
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
