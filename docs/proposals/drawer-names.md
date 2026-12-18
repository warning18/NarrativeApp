# The Drawer in ink: old name → new name (a proposal, words only)

> **Approved by the user (18 December 2026, relayed by the manager), every recommendation:**
> Mana → Ink / Encre; pool → Ink well / Encrier; OVER → BLOT / PÂTÉ; Starters → First strokes /
> Premiers traits. The Drawer's spells are **Lines / Traits**; the other callings keep Spells.
> **One name per thing:** the starter *Open Vein* becomes **Open Nib / Plume ouverte** (not Red
> Ink), and the Blood orientation keeps **Red Ink**. §1 to §6 approved as written; §8 waits for
> Core's confirmation of the list. Ships as v2.10.384, after Core's two code hooks (v2.10.383).

The user chose the **pure ink voice** for the Drawer (through the manager, 18 December 2026):
rename its starters, kit and skills (EN + FR) to fit drawing in ink, the pool as **Ink**, even
familiar names like Fireball. Text only: keys, ids and numbers stay. This table is for the user
to read **before any string changes**; a version comes once it is approved.

Path: `drawer-names.md`, not `drawer-skills.md`: Core's design doc of that name
(`origin/claude/core-professions`) already holds the rules and the placeholder names.

**Status (Core, 18 December).** Built and live: the pour, the 3 starters and Rime's first build (4 spells in code, 4 passives). Everything else (second build, Tempest, Blood, Confluence, Echo, bridges) is unbuilt and may change; nothing is scheduled. §1 to §7 name what is **in the game today** (checked on main, v2.10.380). §8 names the
rest of Core's list (`drawer-skills.md` rev 3: 81 skills + 3 starters) **provisionally**; I asked
Core whether that list is final (see §9) and will not freeze §8 until they answer.

---

## 0. The voice

The Drawer **draws**. Power is a line drawn fast in old blood-ink on air, skin or stone: "what is
drawn, holds" (the Open Hand's craft; the Dominion burned them). So:

- **Mana is ink**; the pool is the well you dip a nib in. A spell is **a line** (a stroke, a hatch,
  a rule, a flourish); a Mana face is an **Ink face**; going over the top is a **blot**.
- **Words we use:** line, stroke, hatch, crosshatch, stipple, rule, nib, quill, blot, smudge,
  flourish, margin, folio, vellum, soot, gall, cinnabar, indigo, ash-ink, hairline, ligature.
- **Words we avoid:** the painter's (palette, prism, pigment, canvas: painting is the elves'
  craft and the Ranger's former name) and the modern ones in Core's placeholders (Absolute Zero,
  Supercell, Litmus, Catalyst, Static Field, Alchemist, Philosopher's Stone, Symphony as a
  concert word is fine, Overcharge). No tunable figure in a tip where a word does (the
  strings take `{n}` only where Core's code already fills it).
- **Never explained:** the Void and the Tear (« Registre murmuré », « Vue de la déchirure »
  keep their strange wording and are not glossed).
- **French:** the Drawer is « Dessinateur » (the old Open Hand title « Main qui trace »); lines
  are « traits »; ink is « encre ». Nouns and impersonal forms only (no gendered participle that
  depends on the hero); « vous »; NBSP before `: ; ! ? %`.

## 1. Labels (the keys keep their names)

| Key | Today EN / FR | New EN / FR | Note |
|---|---|---|---|
| `mana_label` | Mana / Mana | **Ink** / **Encre** | the pool's name on the bar |
| `mana_pool_label` | Mana pool / Réserve de mana | **Ink well** / **Encrier** | the pool's size line of the stat sheet |
| `mana_pool_desc` | 4 plus half of your Intelligence or Wisdom… | A well of four drops, and half of your Intelligence or Wisdom, whichever is higher. / Un encrier de quatre gouttes, plus la moitié de votre Intelligence ou de votre Sagesse, la plus haute des deux. | keeps the figure Core's code fills today; if Core gives a `{n}` slot, the figure leaves the text |
| `face_kind_mana` / `face_mana_label` / `filter_mana` | Mana | **Ink** / **Encre** | **shared** with other casters' dice: needs a per-calling lookup, a request to Core/UX (§9) |
| `tower_basic_unit_mana` | mana / mana | **ink** / **encre** | the Drawer's rank text; the other callings do not use it |
| `spells_button_label`, `spells_label` | Spells / Sorts | **Lines** / **Traits** | Drawer only; the cleric, ranger and rogue keep their own word, so a per-calling key (§9) |
| `pool_full` | FULL / PLEIN | **FULL** / **PLEIN** | kept: a well is full |
| `pool_over` | OVER / TROP | **BLOT** / **PÂTÉ** | the overflow is a blot of ink (« un pâté d’encre ») |
| `pool_dry` | DRY / À SEC | **DRY** / **À SEC** | kept: it already fits |
| `pool_empty` | EMPTY / VIDE | **BLANK** / **BLANC** | an empty nib, a blank page |
| `drawer_starters_title` / `_label` | Starters / Départs (STARTERS / DÉPARTS) | **First strokes** / **Premiers traits** (FIRST STROKES / PREMIERS TRAITS) | |
| `drawer_starter_kind` | Starter, once a round / Départ, une fois par tour | **First stroke, once a round** / **Premier trait, une fois par tour** | |
| `drawer_starter_ready` / `_used` | ready / used this round | **ready** / **spent this round** · **prêt** / **épuisé ce tour** | |
| `tower_mage_mana_setting_title` / `_desc` | Tower: Mage starts with mana (trial) | **Tower: the Drawer starts with ink (trial)** / **Tour : le Dessinateur débute avec de l’encre (essai)**; desc: "…the Drawer opens each fight with ink for one line instead of none." / « …le Dessinateur ouvre chaque combat avec de quoi tirer un trait, au lieu de rien. » | |
| `practice_mage_*` | the mage practice bubbles | reworded the same way (ink, lines, first strokes): `practice_mage_meter`, `_spell`, `_starters`, `practice_offer_body_mage` | after this table is approved |
| `frost_label` / `frost_melted` | FROST / GIVRE | kept | Chill is a game-wide system, not the Drawer's |

## 2. The three first strokes (the starters)

| Today (EN / FR) | New (EN / FR) | New tip |
|---|---|---|
| Brimming Hand / Main débordante | **Full Nib** / **Plume pleine** | EN: Once a round, a pour that leaves the well a drop or two short of full tops it up. FR : Une fois par tour, un versement qui laisse l’encrier à une goutte ou deux du plein l’emplit. |
| Open Vein / Veine ouverte | **Open Nib** / **Plume ouverte** | EN: Once a round, a line one drop short is paid in blood instead: the old ink, never your last health. FR : Une fois par tour, un trait auquel il manque une goutte se paie en sang, l’encre d’autrefois, jamais votre dernière santé. |
| Two Hands / Deux mains | **Both Strokes** / **Deux traits** | EN: Once a round, a line of another element than your last one costs a drop less (never under one). FR : Une fois par tour, un trait d’un autre élément que le précédent coûte une goutte de moins (jamais sous une). |

(« Red Ink » is also the Blood orientation's name in §6, so the starter takes **Open Vein**'s
meaning and the orientation takes the name; if you prefer one name per thing, the starter becomes
**Open Nib** / **Plume ouverte**. Core's code pays 6 health today, so the tip keeps no figure.)

## 3. The three lines of the first kit and Rime's four

The live spells (`spells.json`) and Rime's four (`lib/combat/drawer_rime.dart`, never in `spells.json`).
Names go to the spell, its Spellbook item (`items.json`: « Spellbook: X » → « Folio: X » / « Folio : X ») and the French name.

| Today (EN / FR) | Element | New (EN / FR) | New description (EN / FR) |
|---|---|---|---|
| Arcane Bolt / Trait arcanique | Electricity | **Sharp Stroke** / **Trait vif** | A hard, quick stroke at one foe: your own hit plus a flick of the nib. Grows with Intelligence. / Un trait sec et rapide sur un ennemi : votre coup plus un coup de plume. Croît avec l’Intelligence. |
| Frost Bind / Entrave de givre | Ice | **Frozen Hatch** / **Hachure gelée** | Cold hatching pins one foe to the page: a full hit and a turn lost. / Une hachure glacée cloue un ennemi à la page : un coup complet et un tour perdu. |
| Ember Wave / Vague de braises | Fire | **Cinder Sweep** / **Balayage de cendre** | One wide sweep of burning ink across every foe, a little more than a hit each. / Un grand balayage d’encre brûlante sur tous les ennemis, un peu plus qu’un coup chacun. |
| Mana Ward / Garde de mana | None | **Ink Ward** / **Garde d’encre** | A ring of ink round the whole party: block against the next hits. Grows with your level. / Un cercle d’encre autour de tout le groupe : blocage contre les prochains coups. Croît avec votre niveau. |
| Cold Snap / Coup de froid | Ice (Rime) | **Frost Flick** / **Chiquenaude de givre** | A flick of frosted ink on every foe: a little Chill each. / Une pichenette d’encre givrée sur chaque ennemi : un peu de Froid chacun. |
| Still Air / Air immobile | Ice (Rime) | **Held Breath** / **Souffle retenu** | The page stops breathing around one foe: a deep Chill. / La page retient son souffle autour d’un ennemi : un Froid profond. |
| Ice Lance / Lance de glace | Ice (Rime) | **Ruled Line** / **Trait à la règle** | One straight, hard line of ice at a foe: an Ice hit and a touch of Chill. / Un trait droit et dur de glace sur un ennemi : un coup de glace et un peu de Froid. |
| Glacier / Glacier | Ice (Rime) | **Margin** / **Marge** | A ruled margin of ice round you, as wide as the well is full: block equal to your ink. / Une marge de glace tirée à la règle autour de vous, aussi large que l’encrier est plein : blocage égal à votre encre. |

## 4. The Drawer's skills in the game today (`skills.json`, `restrictedProfessionID: mage`, 21)

The ids keep (`mage_…`); the display names and descriptions are the text fields. Element and cost stay.

| Id | Today (EN / FR) | New (EN / FR) | New description (EN / FR) |
|---|---|---|---|
| `mage_arcane_missile` | Arcane Missile / Projectile arcanique | **Flicked Line** / **Trait lancé** | A line of raw force, flicked from the nib. / Un trait de force brute, lancé d’un coup de plume. |
| `fireball` | Fireball / Boule de feu | **Cinnabar Blot** / **Pâté de cinabre** | A blot of red ink that bursts into flame on the foe. / Un pâté d’encre rouge qui prend feu sur l’ennemi. |
| `mage_meteor` | Meteor / Météore | **Falling Ink** / **Pluie d’encre** | A black drop falls from the sky and the page burns where it lands. / Une goutte noire tombe du ciel et la page brûle où elle touche. |
| `mage_frost_nova` | Frost Nova / Nova de givre | **Hoar Circle** / **Cercle de givre** | A circle drawn in freezing ink, then burst outward. / Un cercle tracé à l’encre glacée, puis éclaté vers l’extérieur. |
| `mage_teleport_strike` | Teleport Strike / Frappe téléportée | **Stroke Through** / **Trait traversé** | A line drawn through the air and the hand follows it: behind your foe, striking. / Un trait tiré à travers l’air, et la main le suit : derrière votre ennemi, déjà frappant. |
| `mage_channel` | Channel / Canalisation | **Dip the Nib** / **Tremper la plume** | Draw the ink of the air into your well: gain ink, more with Wisdom. / Puisez l’encre de l’air dans votre encrier : gagnez de l’encre, davantage avec la Sagesse. |
| `mage_mana_shield` | Mana Shield / Bouclier de mana | **Ink Shell** / **Coque d’encre** | Wrap yourself in a skin of wet ink. / Enveloppez-vous d’une peau d’encre fraîche. |
| `mage_scalding_tempest` | Scalding Tempest / Tempête brûlante | **Scalding Crosshatch** / **Hachures brûlantes** | Fire and frost hatched over one another until the storm breaks. / Le feu et le givre hachurés l’un sur l’autre jusqu’à ce que l’orage éclate. |
| `mage_ember_aegis` | Ember Aegis / Égide de braise | **Cinder Ward** / **Garde de cendre** | A ward drawn in embers that burns what touches it. / Une garde tracée en braises qui brûle ce qui la touche. |
| `mage_pyre_heart` | Pyre Heart / Cœur de bûcher | **Soot Heart** / **Cœur de suie** | Feed the fire in your own ink until it burns outward. / Nourrissez le feu de votre propre encre jusqu’à ce qu’il brûle au-dehors. |
| `mage_mending_tide` | Mending Tide / Marée apaisante | **Settling Ink** / **Encre qui se pose** | A touch that spreads like ink in water and closes what it touches. / Un contact qui s’étend comme l’encre dans l’eau et referme ce qu’il touche. |
| `mage_emberwife_coal` | Emberwife’s Coal / Braise de forge | **Forge Soot** / **Suie de forge** | Soot from the Charbonnières’ forge, thrown while still hot. / De la suie de la forge des Charbonnières, jetée encore chaude. |
| `mage_whispered_ledger` | Whispered Ledger / Registre murmuré | **Whispered Ledger** / **Registre murmuré** | kept (a ledger is written; no change) |
| `mage_tear_sight` | Tear Sight / Vue de la déchirure | **Tear Sight** / **Vue de la déchirure** | kept (the Tear is never explained, nor reworded) |
| `mage_ash_ledger` | Ash Ledger / Registre de cendre | **Ash Ledger** / **Registre de cendre** | kept (already ink-and-ash) |
| `mage_rime_lance` | Rime Lance / Lance de givre | **Hoar Rule** / **Règle de givre** | A ruled line of ice that hits hard and leaves the foe weakened. / Une ligne à la règle, de glace, qui frappe fort et laisse l’ennemi affaibli. |
| `mage_glacial_ward` | Glacial Ward / Garde glaciale | **Frost Margin** / **Marge de givre** | A margin of ice that takes a blow and chills whoever struck it. / Une marge de glace qui encaisse un coup et refroidit celui qui l’a porté. |
| `mage_chain_lightning` | Chain Lightning / Foudre en chaîne | **Linked Stroke** / **Trait enchaîné** | A stroke that jumps to a second foe for half. / Un trait qui bondit sur un second ennemi, pour moitié. |
| `mage_static_charge` | Static Charge / Charge statique | **Dry Scratch** / **Gratté à sec** | A small spark off the dry nib, and some ink back. / Une petite étincelle de la plume sèche, et un peu d’encre qui revient. |
| `mage_thunderclap` | Thunderclap / Coup de tonnerre | **Slammed Seal** / **Sceau claqué** | The seal comes down on the page like thunder: damage and a stun. / Le sceau retombe sur la page comme le tonnerre : des dégâts et un étourdissement. |
| `mage_stormcaller` | Stormcaller / Appel de la tempête | **Three Strokes** / **Trois traits** | Three strokes in a row, and the rest of the pack is caught in the spatter. / Trois traits d’affilée, et le reste de la meute est pris dans l’éclaboussure. |

The five trees (`skill_trees.json`), in the same voice:

| Today (EN / FR) | New (EN / FR) | Line |
|---|---|---|
| Evocation / Évocation | **The Burning Line** / **La Ligne ardente** | Fire and raw force, from a first line to a falling drop. / Le feu et la force brute, d’un premier trait à la goutte qui tombe. |
| Tempest / Tempête | **The Hoar Line** / **La Ligne de givre** | Cold that slows, quick hatching that speeds, and a line through the air. / Un froid qui ralentit, des hachures vives qui accélèrent, et un trait à travers l’air. |
| Aegis / Égide | **The Ward Line** / **La Ligne de garde** | Ink drawn in and turned into shells and mending. / L’encre puisée et changée en coques et en soins. |
| Storm / Orage | **The Leaping Line** / **La Ligne bondissante** | Quick strokes that leap, stun and bring the sky down. / Des traits vifs qui bondissent, étourdissent et font tomber le ciel. |
| Frost / Givre | **The Cold Line** / **La Ligne froide** | Ice drawn straight, and a margin of rime. / La glace tirée droit, et une marge de givre. |

*Collisions Core flagged, avoided:* the Storm branch is no longer "Spatter" (the Tempest orientation's new name), and the Frost branch is no longer "Ruled Line" (Rime's Ice Lance). Core confirmed the five trees and the 21 skills stay the mage's, ids unchanged.

(Core's `professions-crafts-names.md` already proposed three branch names; the user's list of five
trees is what the game has, so this is five.)

## 5. Rime's four passives (`rime_*` keys)

| Today (EN / FR) | New (EN / FR) | New tip |
|---|---|---|
| Brittle / Fragile | **Brittle Page** / **Page cassante** | A Frozen foe takes more from every hit of yours. / Un ennemi gelé subit davantage de chacun de vos coups. |
| Rime Bite / Morsure de givre | **Hoar Nib** / **Plume de givre** | Your lines hit harder for each Chill on their target. / Vos traits frappent plus fort pour chaque Froid sur leur cible. |
| Glass Shards / Éclats de verre | **Splintered Rule** / **Règle brisée** | When your hit shatters a Frozen foe, the others take half of it. / Quand votre coup brise un ennemi gelé, les autres en subissent la moitié. |
| Absolute Zero / Zéro absolu | **The Last Line** / **Le dernier trait** | Once a fight, when enough Chill has been laid: every foe that can freeze is Frozen (not bosses). / Une fois par combat, quand assez de Froid est posé : tout ennemi qui peut geler est gelé (pas les boss). |
| `rime_passives_label` PASSIVES / PASSIFS | kept | |
| `rime_passive_unlocked` Rime passive · from Tower floor | **Hairline passive · from Tower floor** / **Passif du trait fin · à partir de l’étage** | follows the orientation's name (§6) |

## 6. The five orientations and their meters

| Today (EN / FR) | Idea | New (EN / FR) | Meter: today → new |
|---|---|---|---|
| Rime / Givre | measure your pour | **Hairline** / **Trait fin** | Chill (the game's system, kept) |
| Tempest / Tempête | over the top | **Spatter** / **Éclaboussure** | sparks → **flecks** / **mouchetures** |
| Blood / Sang | living empty | **Red Ink** / **Encre rouge** | Spilt → **Spilt** / **Versé** (kept; it is already an ink word) |
| Confluence / Confluence | mixing | **Crosshatch** / **Hachures croisées** | Heat (kept: it is the Burn system's) |
| Echo / Écho | chaining | **Cursive** / **Cursive** | the chain → **the run** / **la ligature** |

## 7. How the five peoples read it (the Human, Elf, Dwarf, Orc and Voidkin cells of Core §5)

No rename: their cells are effects, not names. The text of each stays Core's until their strings
exist; I will word them in the craft's voice then (human sewn, elf painted over, dwarf cut deep,
orc under the scar, voidkin none).

## 8. The rest of Core's list (PROVISIONAL, not built; Core: "a proposal, may still change"; names only, not in this PR)

Core's placeholder → proposed name. Descriptions come with the final effects. ★ = the first build.

**Shared and bridges:** Arc → **Quick Arc** / **Arc vif** · Ice Lance → **Ruled Line** (§3) · Measure → **Rule the Pour** / **Régler le versement** · Red Lightning → **Red Spatter** / **Éclaboussure rouge** · Hail Cell → **Frost Speck** / **Moucheture de givre** · Storm Chorus → **Spattering Run** / **Ligature d’éclaboussures** · Cold Blood → **Cold Ink** / **Encre froide** · Blood Rhythm → **Red Ligature** / **Ligature rouge** · Blood Alchemy → **Red Crosshatch** / **Hachures rouges** · Thaw Burst → **Thaw Blot** / **Pâté de dégel** · Ice Cadence → **Hoar Cadence** / **Cadence de givre** · Chain Reaction → **Linked Hatch** / **Hachure liée**.

**Spatter (Tempest):** Static Face → **Dry Face** / **Face sèche** · Downpour → **Downpour** · Conductor → **Long Stroke** / **Long trait** · Insulate → **Blotter** / **Buvard** · Bolt → **Hard Stroke** / **Trait dur** · Grounding → **Anchor Stroke** / **Trait d’ancrage** · Spill Over → **Spill Over** / **Débordement** · Lightning Ward → **Spatter Ward** / **Garde d’éclaboussure** · Thunderhead → **Thunderhead** · Fork → **Forked Nib** / **Plume fourchue** · Lightning Rod → **Aimed Nib** / **Plume visée** · Eye of the Storm → **Eye of the Blot** / **Œil du pâté** · Ball Lightning → **Held Drop** / **Goutte tenue** · Supercell → **The Great Spatter** / **La grande éclaboussure**.

**Red Ink (Blood):** Vein Face → **Vein Face** / **Face de veine** · Bloodletting → **Letting** / **Saignée** · Leech Line → **Leech Line** / **Trait sangsue** · Haemorrhage → **Seeping Line** / **Trait qui suinte** · Thin Blood → **Thin Ink** / **Encre fine** · Scab → **Scab** / **Croûte** · Clot → **Clot** / **Caillot** · Quickening → **Quickening** / **Emballement** · Bloodhound → **Scent of Red** / **Flair du rouge** · Bleed Out → **Bleed Out** / **Saigner à blanc** · Frenzy → **Frenzy** / **Frénésie** · Open Wounds → **Open Page** / **Page ouverte** · Exsanguinate → **Run Dry** / **Tarir** · Undying Vein → **Last Vein** / **Dernière veine** · Crimson Sea → **Crimson Sea** / **Mer cramoisie**.

**Hairline (Rime):** Hoarfrost Face → **Hoar Face** / **Face givrée** · Still Air → **Held Breath** (§3) · Glacier → **Margin** (§3) · Brittle → **Brittle Page** (§5) · Cold Snap → **Frost Flick** (§3) · Icicle → **Icicle** / **Stalactite** · Frozen Ward → **Frozen Ward** / **Garde gelée** · Brim Guard → **Brim Guard** / **Garde du bord** · Glass Shards → **Splintered Rule** (§5) · Rime Bite → **Hoar Nib** (§5) · Absolute Zero → **The Last Line** (§5) · Shatterpoint → **Breaking Point** / **Point de rupture** · Winter’s Heart → **Winter’s Heart** / **Cœur d’hiver**.

**Crosshatch (Confluence):** Prism Face → **Cross Face** / **Face croisée** · Kindle → **Kindle** / **Attiser** · Bellows → **Bellows** / **Soufflet** · Catalyst → **Second Hatch** / **Seconde hachure** · Reagent → **First Hatch** / **Première hachure** · Fuse Ward → **Joined Ward** / **Garde jointe** · Mixed Palette → **Mixed Inks** / **Encres mêlées** · Smoulder → **Smoulder** / **Couver** · Wildfire Heart → **Wildfire Heart** / **Cœur d’incendie** · Grand Fusion → **Grand Crosshatch** / **Grandes hachures** · Prismatic → **Two Inks** / **Deux encres** · Philosopher’s Stone → **The Fair Copy** / **La mise au net** · Inferno → **Inferno** / **Brasier** · Elemental Crown → **The Master Hand** / **La main de maître**. Fusions: Steam → **Fog** / **Brume** · Plasma → **Glow** / **Lueur** · Hail → **Sleet** / **Grésil** · Conduct → **Wet Line** / **Trait mouillé** · Firestorm → **Cinder Gale** / **Bourrasque de cendre** · Mire → **Mire** / **Fondrière**.

**Cursive (Echo):** Step Face → **Step Face** / **Face d’échelon** · Ladder → **Ladder** / **Échelle** · Refrain → **Refrain** / **Refrain** · Grace Note → **Flourish** / **Fioriture** · Tempo → **Tempo** / **Cadence** · Rising Bolt → **Rising Stroke** / **Trait montant** · Rest → **Pen Lift** / **Plume levée** · Counterpoint → **Counterline** / **Contre-trait** · Canon → **Canon** / **Canon** · Crescendo → **Crescendo** · Steady Hand → **Steady Hand** / **Main sûre** · Symphony → **The Long Script** / **Le long manuscrit** · Endless Refrain → **Endless Refrain** / **Refrain sans fin** · Perfect Pitch → **Perfect Hand** / **Main parfaite** · Thaw / bridges as above.

*(Names that stay the same are those already in the ink voice, or plain words with no spell-flavour.)*

## 9. Questions

- **Core:** is the list in `drawer-skills.md` rev 3 final? Which orientations are built, and
  in which PR? Do the 21 mage skills of `skills.json` stay as the Drawer's, or do the
  orientations replace them? May I rename the orientations and labels of §1 and §6 (do tests pin them)?
- **Core / UX (the one real code ask):** **a per-calling label** for the shared keys:
  `face_kind_mana`, `face_mana_label`, `filter_mana`, `spells_button_label`, `spells_label`.
  Today the cleric's "Spells" and the Drawer's would read the same word.
- **Core (a second code ask):** an English skill's name is **built from its id** today (`skillDisplayName`: `mage_frost_nova` → "Frost Nova"), so only the French names (`skills.json` `name_fr`, `skill_names_fr.dart`) can change as text. To rename the English ones, `skillDisplayName` must read an optional `name` field of `skills.json` first (a three-line change); spells, items and the `rime_*` / `drawer_starter_*` keys already carry their own text.
- **The user:** the whole §3 to §6 table is a taste decision. The three that most change how the game reads: **Mana → Ink**,
  **Spells → Lines** and **the five orientations' names**.
- **Not mine:** the calling's own name (Mage → Drawer) is the manager's call and a code-wide
  rename (`profession names`); this table assumes it.
