# Callings as crafts: names and lore (a proposal, words only)

The user wants the professions reworked so the **calling is the core mechanic and the race
complements it**, with names that stick to the story: power is drawn through **crafts**, "painting,
carver…", and the Mage becomes a **Drawer**. Core designs the mechanics
(`docs/proposals/professions-v2.md` on `claude/core-2`); this is Narrative's part: a craft-based name
for each of the five callings, the craft it draws through, a line of lore, the three branch names,
and how each people relates to the crafts. Checked against the DAG, `races.json`, `factions.json`
and the titles.

## 1. Where the idea already lives

The story already says it: **"power is not held; it is worn"** (node `0`), and `races.json` gives each
people a *craft*: humans **sew** (a banner), elves **paint** (a sigil on skin or bark), dwarves
**cut** (a mark in steel or stone), orcs **ink** (ash-ink under scar tissue), and the **voidkin**
have none ("the tear left it"). The Open Hand's craft is a fifth, **drawing** (they "drew with the
old blood"; the title *Drawer* / « Main qui trace » exists); the Quarrymen cut stone at the giants'
invitation; the Heron's Wake paints a heron on the eyelids; the banner loft sews and paints
companions' sigils; the Inquisition wears white masks. So **five crafts, five callings** is not
invented: it sorts what the data already holds.

## 2. The five callings

| Calling | Craft | Name EN / FR | What it draws power through | One line of lore |
|---|---|---|---|---|
| Mage | **Drawing** | **Drawer** / **Dessinateur** (« Main qui trace ») | lines drawn in blood-ink on air, skin or stone: a spell is a sigil finished fast | The Open Hand's craft: "what is drawn, holds". The Dominion burned the Open Hand and struck their name from every record, so a Drawer is self-taught and a little hunted: "No clan offers this; your own hand does." |
| Warrior | **Carving** | **Carver** / **Graveur** | a mark cut into the blade, shield or buckle, "that does not wash off" | The dwarves' craft, and the Quarrymen's, who cut stone "once and for good", as the giants do: a Carver's strength is what was cut deep, not what was sworn. |
| Rogue | **Inking** | **Inker** / **Encreur** | ash-ink under the skin, under scar tissue, "where no one can confiscate it" | The orcs' craft, and the smuggler's: the power you carry where the Inquisition's masks and searches cannot reach. |
| Cleric | **Stitching** | **Stitcher** / **Brodeur** | vows and prayers sewn into cloth: a stole, a banner, a lantern's hood | The humans' craft (the banner loft): a vow is *sewn*, not spoken, which is why the Choir "accepts vows and holds you to them". The Dominion's lantern-cloth and the Shroud are cloth too. |
| Ranger | **Painting** | **Painter** / **Peintre** | sigils painted on bark, stone, skin and waymarks, renewed by hand | The elves' craft: "only as strong as its last coat". The Heron's Wake paints on eyelids; a ranger paints the trail so it can be followed back. |

(« Encreur » is the printer's *inker*; « Tatoueur » is the plainer alternative, but it sounds like a
modern parlour. The French names are nouns with no gender agreement.)

## 3. The three branches of each (named in the craft)

The current branches stay as the meaning; the names take the craft's words.

| Calling | Branch 1 | Branch 2 | Branch 3 |
|---|---|---|---|
| Drawer (Mage) | **The Burning Line** / La Ligne ardente (fire and force; today Evocation) | **The Storm Line** / La Ligne d’orage (frost, lightning, the step through air; Tempest, Storm, Frost) | **The Ward Line** / La Ligne de garde (shields and mending; Aegis) |
| Carver (Warrior) | **The Bastion Cut** / La Taille du rempart (hold the line; Bulwark) | **The Breach Cut** / La Taille de brèche (heavier blows, wider swings; Vanguard) | **The Command Cut** / La Taille de commandement (shouts, standards, one last push; Warlord) |
| Inker (Rogue) | **Shade-ink** / Encre d’ombre (strike unseen; Shadow, Gale) | **Gall-ink** / Encre de fiel (dirty fighting, poison; Venom) | **Sleight-ink** / Encre d’escamoteur (pockets, smoke, a second wind; Trickster) |
| Stitcher (Cleric) | **The Red Thread** / Le Fil rouge (light as a weapon; Judgment, Dawn) | **The Prayer Seam** / La Couture de prière (prayer that fills the well, mending; Devotion, Tides) | **The Watch Stitch** / Le Point de veille (guard the wounded, refuse to fall; Vigil) |
| Painter (Ranger) | **Eye-paint** / Peinture d’œil (the patient shot, marks, volleys; Marksman, Skyhunter) | **Ground-paint** / Peinture de sol (snares, cover; Trapper) | **Leaf-paint** / Peinture de feuille (what the wild teaches: mending, endurance; Wilds) |

## 4. How each people relates to the crafts (one line each)

- **Human, who sews.** Carries any craft in a banner: the generalist, and a human with no banner is a
  pair of empty hands.
- **Elf, who paints.** At home with the brush, and any craft they learn comes out as paint: quick, fine,
  fading unless renewed by hand.
- **Dwarf, who cuts.** At home with the chisel: whatever they learn is cut deep and does not wash off,
  and it is slow to change.
- **Orc, who inks.** At home with ash-ink, and any craft sits under the scar tissue where it cannot be taken.
- **Voidkin, who have none.** No craft of their own: every craft is *borrowed*, and the borrowed line frays
  (the tear left it). It must not explain the Void.

A people **at home** in a calling's craft is native to it (the Elf Painter, the Dwarf Carver, the Orc
Inker, the Human Stitcher); in another's craft it is *borrowed*: this is a rule for Core to set,
in numbers.

## 5. Where the lore is thin, and what it needs

1. **Crafts as schools anyone can learn.** Today a craft belongs to a *people*. One line is
   needed, in the codex or a chapter: the peoples' ways are the oldest teachers, but any hand can
   learn any craft, "badly at first". **Small.**
2. **Drawing as a living craft** (Mage). The Open Hand is burned and unrecorded, so the Mage's schooling
   is secret or self-taught; a line in the Mage's start text and at the Open Hand's scenes (node
   `7590`) would tie them. **Small, words only.**
3. **Stitching as prayer** (Cleric). Not stated yet. One line about the Choir's vows and the Dominion's
   lantern-cloth ("a vow is sewn") is enough. **Small.**
4. **Inking among non-orcs** (Rogue). The smuggler's tattoo (Tar-Hands, Crows) is not in the data.
   One line. **Small.**
5. **The Descent and the Tower** need nothing: the Gardener tends the stillness; a Carver, Drawer or
   Painter meets the same roots.

**Do not** let a craft explain the Void, the tear or the Titans: no line says what the line drawn on
the air is *to*.

## 6. For the user

1. The five names (my pick: Drawer, Carver, Inker, Stitcher, Painter), and « Encreur » or « Tatoueur » for the Inker.
2. Whether the branch names follow the craft (my pick: yes, as in section 3) or keep today's plain names.
3. That a people is "at home" in its own craft and "borrowed" in the others (Core sets the numbers).
