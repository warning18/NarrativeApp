# Painted skill effects: the lore check

Narrative's read of `docs/art/skill-effects-plan.md` (branch `claude/art`, 160 skills and spells and
4 showpieces) against the game's data (`races.json`, `factions.json`, `subclans.json`,
`geography.json`, `enemies.json`, `skills.json`, the story graph). Words only, no code or art.

**Verdict.** Most concepts fit. Eight need a change (one line each below), and two of the four
showpieces rest on things the game does not have: a living **Titan**, and a **god**.

## 1. The two showpiece problems

- **A Titan's foot** (showpiece 1). In the game's lore a Titan is a continent that sleeps in the
  stone: it never walks, and the word "Titan" is nowhere in the story yet (it comes only as a
  rumour in the Green Descent). A foot that *stamps* is a **giant**'s: the last giants of
  Highhearth are alive, few, and "cut a sign once, and for good". **Hook:** the foot belongs to a
  Highhearth giant (as `bastion_of_stone`'s hand already does), and its sole is a cut sign.
  If Art wants a Titan, it is a **stone foot in ruin** (a Descent relic, moss on the toes) that
  *does not move*: the foe is struck by its shadow, not by a step. Best home for the foot:
  `warrior_unbroken_stance` or `warrior_bastion_charge` (Earth), not `mage_meteor` (that is "a
  fragment of burning sky" and stays sky).
- **A god's hand** (showpiece 3). The game has **no gods**. Its powers are clans, the Choir
  (angels, who "accept vows and hold you to them"), the First Lantern (a flame), the Pit
  (demons) and the Open Hand (a school of drawing, burned by the Dominion). **Hook:** make it
  **the Choir's hand**, or the **Open Hand's drawn hand**: not gold (that is the Dominion's
  colour) but a hand **drawn in old blood-ink** on the air, because "what is drawn, holds". That
  suits `cleric_absolution` and `cleric_second_dawn`.

## 2. Concepts to change (one line each)

| Skill | Problem | Better hook |
|---|---|---|
| `cleric_absolution` | The skill is "burn the guilt out"; the concept *wipes* it like a cloth, with a gold hand | The guilt rises off the wound as ash into an emptied lantern: the **Ashen Penitents** (they burnt the flame out of their lanterns, as a confession) |
| `cleric_absolved_penance` | "Maren's small white lantern" is invented; Maren is a *sister who prayed over your wounded*, turned by the legate's pact | Sister Maren's silhouette kneels at the hero's side, her old litany written in pale script across the floor, heavy as a weight |
| `mage_tear_sight` | The Tear "opens as an eye": that gives the Tear a will the lore keeps open | A rent of black with no stars; the mage's **reflection** looks back (the skill says "it looks back through you") |
| `warrior_last_watch_stand` | The Vigil is spears and **open eyes** ("the Last Watch holds the line … with open eyes, and calls each blow before it falls"), not lanterns | A line of spears, an open eye painted on each shield, a hawk-pale lamp at the end of the line |
| `orc_berserk_rage` | "Red war-paint": orcs are **inked**, in ash-ink *under the scar tissue* | The ash-ink under the scars glows red through the skin, then the roar |
| `dwarf_stoneskin` | Plates "hammered by unseen Compact smiths" | A **cut** mark (the dwarf's power "does not wash off") glows on the skin and the stone plates grow out from it |
| `elf_moonlight_step` | Generic silver after-image | The **painted sigil** on the elf's skin flares (elves renew it "by hand", "as strong as its last coat") and the after-image is that sigil's colour |
| `cleric_sanctuary` | "An Open Hand chapel" is not in the lore, and the arches are gold (Dominion) | Arches **drawn in chalk or blood-ink** closing round the hero: the Open Hand draws what holds |

## 3. Concepts that fit well (no change)

`cleric_lantern_ward`, `cleric_kept_lantern`, `cleric_sentinel_verdict` (the Dominion and its
Inquisition: lantern, gold, gavel), `warrior_writ_banner` (the Writ is the Dominion's; add its
seal on the cloth), `rogue_heron_step` (the Heron's Wake guides wait at the fen with a lantern:
give the heron one), `rogue_tar_snare` (the Salt Crows' Tar-Hands, shipwrights who "forget the
ship by morning"), `warrior_quarry_break` (the Compact's Quarrymen), `mage_emberwife_coal` and
`dwarf_hammer_blow` (the Charbonnières' forge, the Compact), `voidkin_umbral_veil` (the Shroud is
cloth), `voidkin_starless_gaze` and `void_blast` (the Void's "starless" light, with **no face and
no speaker**: leave it unexplained), `bastion_of_stone` (a Highhearth giant's hand),
`ranger_moss_dirge` and `rogue_*` Mire concepts, `warrior_matriarch_reckoning` (the Rat Matriarch),
and the Green Descent showpiece 4 (roots from the floor; keep the Gardener's roots, never a Titan).

## 4. One thing to confirm with Art

`rogue_borrowed_face` ("Lysa's mask slides over the hero's face") and `cleric_second_dawn`
("sunrise through the Tower ceiling") rest on a mask and a dawn I could not find in the data; if
they come from the story graph, keep them, and tell me which node so I can check the wording.

## 5. Four rules for the rest of the 160

1. **Clan colours.** Dominion = gold and white; Vigil = grey, open eyes and spears; Compact =
   cinder-orange and iron; Mire = green-brown, reeds, the heron; Crows = salt-white and black pitch;
   Penitents = ash-grey and dead lanterns; Open Hand = blood-ink on air, **never gold**.
2. **Peoples carry their power on a support:** human = a banner; elf = a painted sigil; dwarf = a cut
   mark; orc = ash-ink under scars; voidkin = none (the tear left it). A sigil drawn on the hero
   should be of the hero's own people.
3. **No gods, no living Titans.** Use the Choir, the First Lantern, the Pit, giants, ruins.
4. **The Void and the Tear stay unexplained:** shapes, light, absence; never a face, an eye that
   speaks, or a throne.
