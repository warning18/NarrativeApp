# The Drawer's words in the data files: what it meets, and what can change (a note, no code)

For the manager and Core, after the 388 hook (56 string keys with a `_mage` copy). The question:
which item, relic and other **data-file** texts say "mana" or "spell" and does a Drawer meet them in the
Tower? Checked on main (v2.10.386) over every `assets/gamedata/*.json` text field.

## 1. Answer in one line

**Almost nothing needs a per-calling field.** The texts a Drawer meets that say mana or spell are
either the Drawer's own (reworded outright, no hook) or one shared basic skill (`basic_focus`).

## 2. The texts, by what the Drawer meets

### A. In the Tower (and the story)

| File / id | Today | Drawer wording | Needs |
|---|---|---|---|
| `skills.json` `basic_focus` (a basic skill every calling can hold) | Gather yourself: the face's number in mana, one more for each rank. / Recueillez-vous : le chiffre de la face en mana, un de plus par rang. | …the face's number in **ink**… / …le chiffre de la face en **encre**… | **A per-calling text**, because a Cleric, Ranger or Warrior holding it must keep "mana". Core's call: for example an optional `description_mage` / `description_mage_fr` read when the viewer's calling is the mage. One skill only. |
| `items.json` Spellbook items | the two Mage books are already Folios (v2.10.384); the other callings' books are not a Drawer's | none | nothing |
| `items.json` `scroll_fireball` ("Scroll of Fireball", "good for one casting") | a shop good sold to anyone in the story | none | nothing: it is an item, not the Drawer's skill; the Tower never offers scrolls (checked in `lib/data/tower/`) |
| `dice.json` face names "Mana Shield", "Mana Well" (the arcane die) | internal keys the Tower tables match on (`towerDieFaces` 'from') | none | nothing: they are lookup keys, not read by the player (the face shows its kind label, already `_mage`) |
| every other item, sign, set, title, achievement, relic | no "mana" or "spell" wording (checked) | none | nothing |

So the Tower's sign texts, perks and tips (`sign_fx_*`, `perk_deepWell_desc`, `unique_mana_on_hit_desc`)
are **string keys**, all in Core's 388 list. The data files add only `basic_focus`.

### B. In the story only (clan gifts, `specialisations.json` and `spec_variants.json`)

The three Drawer specialisations are the Drawer's alone, so their text can use ink and lines **without any
hook** (the other specialisations, Ashen Hand and Relicbreaker, belong to other callings and keep "mana").
v2.10.384 also left one stale name: Tempest Toll's gift still says "Teleport Strike" (now Stroke Through).
I fix both in 2.10.389.

| Id | Field | Proposed EN | Proposed FR |
|---|---|---|---|
| `censer_mage` | gift | Ink past full does not spill: it burns the enemy, in proportion to your strike. | L’encre au-delà du plein ne se perd pas : elle brûle l’ennemi, en proportion de votre frappe. |
| `burden_bearer` | gift | A line drawn from a full well hits harder. | Un trait tiré d’un encrier plein frappe plus fort. |
| `tempest_toll` | gift | Your lines take a share of their damage back as health, and Stroke Through joins your offers. | Vos traits reprennent une part de leurs dégâts en vie, et le Trait traversé rejoint vos offres. |
| `inquisition_censer_mage` | text | The burn from overflowing ink also weakens the foe. | La brûlure de l’encre qui déborde affaiblit aussi l’ennemi. |
| `tribunal_censer_mage` | text | Once per fight, from round {round}, an empty well refills by a third. | Une fois par combat, dès le tour {round}, un encrier vide se remplit d’un tiers. |
| `scorched_choir_burden_bearer` | text | A line drawn from a full well hits much harder. | Un trait tiré d’un encrier plein frappe beaucoup plus fort. |
| `spire_fallen_burden_bearer` | text | A line drawn from a full well also heals you. | Un trait tiré d’un encrier plein vous soigne aussi. |
| `keyholders_tempest_toll` | text | Your lines cost {mana} less again. | Vos traits coûtent encore {mana} de moins. |
| `whisper_ledger_tempest_toll` | text | Your lines also steal a few coins from the foe. | Vos traits volent aussi quelques pièces à l’ennemi. |
| `censer_mage_ii` | text | Rank II: the smoke carries farther. The burn of overflowing ink grows by half again. | Rang II : la fumée porte plus loin. La brûlure de l’encre qui déborde croît encore de moitié. |
| `burden_bearer_ii` | text | Rank II: you carry it all the way, and set it down harder. A line from a full well hits by half again as hard. | Rang II : vous le portez jusqu’au bout, et le posez plus fort. Un trait tiré d’un encrier plein frappe de moitié plus fort. |
| `tempest_toll_ii` | text | Rank II: the toll is raised. The life your lines collect grows by half again. | Rang II : le péage est relevé. La vie que collectent vos traits croît encore de moitié. |

## 3. What I need

- **Core:** one decision, `basic_focus` (the only shared data text): a `description_mage` field, or leave
  "mana" for it. Nothing else in the data needs a per-calling field.
- **Nothing from the manager**; section B goes into 2.10.389 with the 47 string keys.
