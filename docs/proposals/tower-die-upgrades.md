# Tower die faces through Story's DieUpgrades (unification 1, a proposal)

Core, 5 December 2026. This is the first of the three unifications the user
picked from QA's audit (`docs/qa/audit-2.10.165/unify-story-tower.md`). The
user's condition: no change to how either mode plays. No code yet.

## Today
The Tower changes a die's faces in two places. Both run in `towerHeroOf` and
write `hero.ownedDice`:

| Where | What it does to a face |
|---|---|
| The Deaf Smith's Bargain (`tower_bargains.dart`) | the weakest face −1 (`towerSmithDealLoss`, never below 0) and the best face +2 (`towerSmithDealGain`), on any face type |
| The coin-sink smith (`tower_coin_sink.dart`, off) | +1 a Hone on an Attack, Defend or Heal face, capped by `maxHonesFor(value − hones)` |

Since v2.10.168 (#1406), the played fight reads those faces through a scoped
dice table (`towerFightDiceOf`).

Story keeps the Hammersmith's work as `DieUpgrades` (`face_smithing.dart`), a
`FaceUpgrade` per face:
- `hones`, saved clamped to 0..3, each worth +1 and capped by
  `maxHonesFor(the face's dice.json number)`, on Attack, Defend and Heal only;
- `element`, `keyword` and `recastType`.

The fight applies them with `smithedFaces`.

## Why the Tower can't use it as it is
- **A loss can't be written.** Hones only add, and the Deaf Smith takes one
  off a face.
- **The numbers would change.** The deal's +2 on a face that has already
  taken its Hones would be capped by `maxHonesFor`. A best face that is a
  Skill or Mana face would get nothing, since Hones work on the three basic
  types only. The coin-sink cap counts differently too: `value − hones`
  against Story's dice.json number.

So `FaceUpgrade.hones` alone would change how the Tower plays, which the
user's condition rules out.

## The proposal: one new field, written by the Tower only
- Add `FaceUpgrade.shift`: a signed number added to the face's value after
  the Story work, on any face type, the result never below 0. It has no cap.
  - Saved as `'shift'` only when it isn't 0, so a Story save never holds it.
  - `smithedFaces` applies it last.
- The Tower builds a `Map<String, DieUpgrades>` from the run, its Smith
  deals and its coin-sink hones, as shifts.
  - `towerSessionOf` passes it as the session's `diceUpgrades`.
  - The fight then reads it through `smithedFaces`, as Story does.
  - `towerFightDiceOf` and the scoped dice table go back to `data.dice`.
- `towerHeroOf` keeps applying the same changes to `hero.ownedDice`, now
  through `smithedFaces` with the same `DieUpgrades`, so the bot, the Dice
  tab and the fight share one path.

### What could differ, and why it doesn't
- **Story's saves:** the Story never writes `shift`. An absent field is 0, so
  every Story save reads and plays as before. Only Story code that sets a
  shift could change Story, and none does.
- **Story's fight:** `smithedFaces` with no shift returns the same maps, and
  Story's fight tests are unchanged.
- **Tower numbers:**
  - The Smith deals don't depend on order: the weak and best faces are never
    the same face, and two losses on one face floor at 0 the same way summed
    or one by one.
  - Coin-sink hones become shifts of the same size. Their cap stays
    `towerSmithFacesOf`'s, at offer time.
  - So the faces are the same. The pins and the sweep must come out
    identical before and after; the PR shows both.
- **Tower saves:** the run keeps its records (`bargainDeals`, `smithed`).
  `DieUpgrades` are built from them on load and never saved, so old climbs
  play the same.

## Cost
About 120 lines, in these files:
- `face_smithing.dart`: the field, its JSON, one line in `_smithedFace`;
- a new `tower_die_upgrades.dart`;
- `tower_session.dart` and `tower_fight_session.dart`;
- `towerApplyFreshBargains` and `towerApplySmithing`, which read through the
  new map.

There would be tests on the Story side (`shift` absent means the same faces)
and on the Tower side (each upgrade's faces equal today's). One PR, no
version change to Story's save format beyond the optional field.

## The question for the user
May Story's die upgrade record gain this optional field, which only the
Tower writes?
- **If yes:** I'll build it as above.
- **If no:** the Tower keeps its own path (#1406's scoped table). That path
  is correct, but it is a second way to change a face.
