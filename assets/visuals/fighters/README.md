# Fighters: enemies that stand in the fight

`<sprite>_idle_west.png`: one 48 x 48 standing frame of an enemy facing west (toward the hero, who faces east), cropped from the user's PixelLab exports (`art/pixellab/dominion/<sprite>/rotations/west.png`, low top-down view; the feet are two pixels above the bottom edge).

Used by `lib/widgets/fight_sprites.dart` (`enemyFightSprite`: which enemy gets which sprite is a data table there) and drawn by `lib/widgets/fight_figure.dart`. To add one: put `<name>_idle_west.png` here, add a `FightSpriteSet` for it and the enemy ids that wear it to the table; an enemy with no sprite keeps its portrait card alone.

| Sprite | PixelLab name | Worn by |
|---|---|---|
| `aurel_vane` | Inquisitor-General Aurel Vane | `aurel_vane` |
| `inquisition_warden` | Inquisition Warden | `inquisition_warden` |
| `white_soldier` | White Soldier | `white_soldier` |
| `inquisition_soldier_02` | Inquisition Soldier_02 | `inquisition_soldier` |
| `inquisition_soldier_03` | Inquisition Soldier_03 | `inquisition_auxiliary` |
| `rat` | Big rat monster, Idle (`art/pixellab/sewer/rat`) | `harbor_rat` |
| `rat_matriarch` | Rat matriarch (`art/pixellab/sewer/rat_matriarch`) | `rat_matriarch` (her pups are cut at the art's own edge) |
| `plague_hound` | Plague Hound (`art/pixellab/sewer/plague_hound`) | `plague_hound` |

The sewer ones are 60 x 60 side views: `lib/widgets/fight_sprites.dart` keeps a frame size, foot inset and draw scale for them (`_enemyFrames`).
| `wreck_scavenger` | Wreck Scavenger, Idle | `wreck_scavenger` |
| `den_bouncer` | Noble Bouncer, Idle | `den_bouncer` |
| `den_looter` | Noble Bouncer, Thiner man no beard | `den_looter` |
| `sedge_returned` | Sedge of the Returned, Idle | `mire_returned_sedge` |
| `low_demon` | Low demon | `demon_imp` |
| `low_angel` | Low angel | `angel_sentinel` |
| `street_bandit` | Bandit from the desert, Pit wretch no hood | `street_bandit` |
| `iron_golem` | Iron Golem (60 x 60, Art pilots) | `iron_golem` |
| `void_sovereign` | Void Sovereign (60 x 60, Art pilots) | `void_sovereign` |
| `hunter` | Male - Peasant, Hunter style (#18; 64 x 64, drawn at 0.92) | `compact_anvil_deaf_tove` |
| `knight_cape` | Male - Peasant, sword, shield and red cape (#23) | `claimant_morrow` |
| `pole_arm` | Male - Peasant, helmet, cape and a pole-arm (#25) | `inquisition_high_warden`, `dock_overseer` |
| `axe_soldier` | Male - Peasant, gambison and an axe (#30) | `champion_compact`, `compact_quarryman_brodin`, `slum_thug` |
| `watchman` | Male - Peasant, helmet and a staff (#31) | `inquisition_legate` |
| `hooded_merc` | Male - Peasant, heavy hooded mercenary (#32) | `purifier_vell`, `champion_mire`, `hollow_court_zealot` |
| `spear_merc` | Male - Peasant, mercenary with a spear (#33) | `brine_jack` |

## The Tower's own figures (v2.10.51, Art's hand-off `art/pixellab-boss-rotations/handoff`)

West frames, PNG8, one file per sprite: `smuggler_captain`, `kroll_the_branded`, `hollow_court_inquisitor`, `knell_keeper`, `horn_taker`, `strand_colossus`, `glass_shepherd`, `void_manifestation`, `inquisition_penitent`, `void_wisp`, `inquisition_legate`, `dock_overseer`, `hollow_court_zealot` and `purifier_vell` (48 x 48); `white_admiral`, `tear_spawn`, `cultist_acolyte` and `claimant_morrow` (60 x 60, drawn at 0.8 to 0.85 in `_enemyFrames`). Each is worn by the enemy of the same id. `brine_jack`, `slum_thug` and `champion_mire` keep their Male-Peasant stand-ins (Art made no figure for them).
| `catacomb_ghoul` | Tier A (Art, img2img from sedge_returned) | `catacomb_ghoul` |
| `bone_sexton` | Tier A (from inquisition_warden) | `bone_sexton` |
| `drowned_pilgrim` | Tier A (from inquisition_penitent) | `drowned_pilgrim` |
| `hollow_reflection` | Tier A (from sedge_returned) | `hollow_reflection` |
| `void_hound` | Tier A (60 x 60, from plague_hound) | `void_hound` |
