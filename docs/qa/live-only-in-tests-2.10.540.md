# What is live only in the simulator or the tests (2.10.540, 28 December 2026)

Report only: nothing here was changed.

**Heat à la carte**: a climb and a descent begun by the app at two and at three
picks equal the simulator's in every saved field, whether the Heat step's number
or the picks are passed. Added to `test/qa_app_start_is_sim_start_test.dart`.

**Every rule of `lib/`** (`docs/qa/reach.py`: names followed from the screens).
On 2.10.539 the method finds `descentStart`; on 2.10.540, 32 names only the
simulator reaches and 52 only the tests, each list read:

- No approved rule of a fight, of the Tower or of the story is among them. They
  are the simulated player's own choices, its records, checks for the tests, and
  helpers replaced by another name.
- **One text of the story is never shown**: why the Dominion hunts the hero from
  the start (`nemesisReasonLine`, lib/data/nemesis.dart, "for its panel", in both
  languages, since v1.409.0). No screen calls it.
- Unused, for Cleanup: `towerOathDue`, `installedSail` (`installedSails` is the
  one used), `isShockStunned`, `towerChoiceOutcomesOf` and its two companions.

**Story fights, on purpose without the Tower's**: the armour meter and the
Carver's Fury (`armourMeterStoryLive`, `carverStoryLive`: off until the story is
tuned for them). A foe's critical hit is off everywhere (`foeCritLive`).

**The other way round**: the story's simulator (`sim_engine.dart`) passes its
fights no battlefield condition, Elite, affix or weather, which the app's fights
can have. Its win rates are for comparing versions, not a player's exact odds.

**Not proven**: the method follows names. It does not play the story: a rule
reached by a screen, but with the wrong value, would not show here.
