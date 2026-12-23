# Six Tower foes, every view, hand-off to UX-2 (2.10.458)
All six approved by the user. `<id>_<direction>.png` for west, south, east, north, south-east, north-east, north-west, south-west: PNG8 with transparency, hard alpha, 1 px dark outline. **west** = the fight today (faces left, toward the hero), **south** = the vertical fight page (faces the player).

| enemy id | size | feet row (west / south) | colours | notes |
|---|---|---|---|---|
| `bone_sexton` | 48x48 | 45 / 45 | Apollo snapped | hooded skull in a black cassock; styled like the live foes |
| `catacomb_ghoul` | 48x48 | 46 / 45 | Apollo snapped | hunched, arms to the knees, orange-brown hood, dark blue-grey skin |
| `drowned_pilgrim` | 48x48 | 45 / 45 | Apollo snapped | pale grey-blue skin, empty eyes, weed, lantern staff |
| `hollow_reflection` | 48x48 | 46 / 45 | own palette (the first pass, approved as it is; not Apollo snapped) | white hooded figure with a dark face |
| `void_hound` | **60x60** | 55 / 57 | Apollo snapped | four-legged, near-black, burning orange eyes; a quadruped, drawn on a 60 px canvas like the plague hound (give it the plague hound's frame size, foot inset and scale) |
| `unmade_knight` | 48x48 | 47 / 47 | Apollo snapped | dark plate, a sword held low, a violet cape; it fills the whole 48 px canvas, so draw it at the usual 48 px scale |

Old versions (12 Dec) are in art/pixellab-foes-six/ and art/proposals/foes-six/ (not for use). Board: docs/art/boards/foe-redo-three-hound-views.png (the redraws and the hound's 8 views), foe-redo-sexton.png, foes-six.png (the reflection's first pass). Enemy ids are the game's (enemies.json). Art changes no code, number or id.

Update 23 Dec: `catacomb_ghoul` is REMOVED from this folder: the user approved a new ghoul, now in art/handoff/foes-pro/ (see its BRIEF). Use that one.

Update 23 Dec: `unmade_knight` is REMOVED from this folder as well: the user approved the new knight, in art/handoff/foes-pro/ (see its BRIEF). Use that one. Only bone_sexton, drowned_pilgrim, hollow_reflection and void_hound remain here (the pilgrim stays: the user approved it in its second redraw).
