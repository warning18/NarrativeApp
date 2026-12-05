# Tower: a new skill goes on a face the player chooses (proposal)

Core, 5 December 2026. The user's feedback: "when you discover a new skill you
should put it on a face instead of an existing one, no?" No code yet. The rule
ships as v2.10.167, off; UX's screen follows.

## Decided (5 December 2026, built in v2.10.169)

The user's answers changed the proposal below:
- **Numbered faces may take a skill**, as in Story; the die's signature face
  is locked (shown with a padlock, never offered).
- **A replaced skill is lost** with its tiers; so is a new skill declined
  ("Keep my die as it is"). Neither is offered again.
- The "half its tiers back" lever is dropped.
- A skill card stays a skill while any face can take it.
- Sweep (Heat 0, bot): wins no unlocks 2.24% → 1.67%, all unlocks 23.46% →
  23.11%, inside the ±1 point bound.

## Today

- A skill card (Level Up, pouch, clan gift) is placed **automatically**
  (`towerApplyReward` → `simSkillAssignments`), on the die in play.
- It only goes on an **open Skill face**: a Skill face with no skill of its
  own, or the generic Heavy Blow (`isOpenSkillFace`). The best-scoring skills
  take the open faces first.
- When no open face is left, the card **becomes a rank-up** of the best skill
  already on the die (`towerRankUpsFor`). So past the first two or three
  skills, a player never meets a new skill: only tiers of the same ones.
- The player never chooses where anything goes.

## The rule

When a **skill card is taken**, the player places it on a face of the die in
play. Nothing changes for the other cards.

### Which faces can take it

Story's loadout rules (`isAssignableFace`, `maxFacesForSkill`), so the Tower
and the story agree:

| Face | Can take the new skill? |
|---|---|
| An open Skill face (no skill, or Heavy Blow) | yes (the default pick: nothing is lost) |
| A Skill face holding a learned skill | yes, replacing it |
| A signature face (the die's own skill) | **no** in the Tower: the die's identity, and the dice offered as rewards are chosen for it |
| A numbered face (Attack, Defend, Heal, Mana) | **no** in the Tower: it would turn the dice's numbers into skills and change the whole curve. Story allows it; the Tower keeps its dice as drawn |
| A blank or `fixed` face | no (as in Story) |

The copy limits hold:
- A face is offered only if the new skill would still be within
  `maxFacesForSkill` (its rarity, and one copy per four faces, two on a d6).
- Replacing a face that already holds the same skill isn't offered.

### What happens to the replaced skill

- **It stays known** (`unlockedSkillIds`), off the die.
  - The player can put it back later the same way, when a later skill card
    is placed, or when another die comes into play (its faces are filled by
    the automatic placement, as today).
  - Its tiers are kept (`skillTiers`): if it returns to a face, it returns
    ranked.
- **Nothing is lost for good.** That makes the choice light and reversible,
  which fits one decision a screen.

### Rank-ups

- **A skill card stays a skill card while any face can take it** (an open
  Skill face, or a Skill face holding another learned skill).
  - So the "turn into a rank-up when the die is full" rule only applies when
    every candidate face is a signature, numbered or fixed face. That's rare
    on dice with several Skill faces, common on the starter die, which has
    only Heavy Blow plus two technique faces.
- **Rank-up cards are still offered** for the skills on the die, as today
  (`towerRankUpsFor` reads the die in play).
- **A replaced skill's tiers wait** with it (above).

### The choice is saved

- `TowerRun.skillFaces`: `Map<int, int>` (the card's floor → the face index
  chosen), saved with the climb.
- `towerHeroOf` replays it: after the card is learned, the skill is set on
  that face of the die then in play. An index that no longer fits (another
  die) falls back to the automatic placement.
- A climb saved before keeps the automatic placement (no entries).

## The API for UX's step

The step is **"Place your new skill"**, right after a skill card is taken,
before the next card or the fight.

```dart
/// The faces [run]'s new skill [skillId] may go on (the die in play), each
/// with what is on it now; empty when there is no choice to make (the card
/// became a rank-up, or the trial is off).
List<TowerSkillFace> towerSkillFacesOf(TowerRun run, TowerData data,
    String skillId);

class TowerSkillFace {
  final int index;            // face index on the die in play
  final String type;          // 'Skill' today; kept general for later
  final String? skillId;      // what it casts now (null: open face)
  final int tier;             // that skill's tier (0 none)
  final bool open;            // nothing to lose: the default
  final bool recommended;     // the bot's pick (highlighted)
}

/// [run] with the waiting skill set on face [faceIndex] (one of
/// towerSkillFacesOf), the replaced skill kept known. [run] as it is for an
/// index not offered.
TowerRun towerPlaceSkill(TowerRun run, TowerData data, int faceIndex);

/// The landing's step: a skill waiting for its face.
TowerLandingStep.placeSkill  // and TowerRun.pendingSkill (saved) until placed
```

- `TowerController.placeSkill(faceIndex)` saves it.
- **"Let the die decide"**, a skip, calls `towerPlaceSkill` with the
  recommended face, which is today's placement.
- UX shows the die turned to each candidate face (Story's turnable die). Each
  face shows its current skill, its tier and the copy limit, and the open
  faces are marked "free".

## The bot and the simulator

- The bot picks with today's scoring. It chooses the face whose change most
  raises the die's value (`simSkillScore`, tiers applied):
  - an open face if there is one;
  - otherwise the face holding the weakest learned skill, if the new one
    scores higher;
  - otherwise it keeps the die as it is: the new skill stays known, off the
    die.
- That pick is `recommended` in the UI, so a player who lets the die decide
  plays exactly like the bot.

## Switch and sweep

- **Switch:**
  - `towerSkillFaceLive = false`, with an override;
  - `TowerRun.skillFace`, saved with the climb;
  - Settings row *Choose a new skill's face (trial)*;
  - sweep knob `TOWER_SWEEP_SKILLFACE=on`.
- **Sweep:** on against off, no unlocks and all unlocks, Heat 0 and Heat 3, the
  usual 7,500 / 12,500 climbs. What to read:
  - wins and deaths by floor 10;
  - **skills met per climb** (distinct skills that reached a face) and
    **rank-ups taken per climb**. The aim is more variety (more skills met,
    fewer automatic rank-ups) with wins about even. Bound: within ±1 point of
    wins at Heat 0;
  - the bot's choice split: open face, replace, keep.
- If variety rises but wins drop, the first lever is to let a replaced skill
  give back half its tiers as a rank-up of the new one. I'd measure that
  only if needed.

## Open questions for the user

1. **Replacing:** may a new skill replace a learned skill (proposed), or only
   go on an open face (the "rank-up when full" rule stays)?
2. **Numbered faces:** keep them out of the Tower (proposed), or allow them
   as in Story (a bigger change: the curve and the pins would move)?
3. **A replaced skill:** kept known (proposed), or lost?
