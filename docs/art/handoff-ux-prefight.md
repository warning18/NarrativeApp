# Tower pre-fight screen art (approved, for UX; no wiring from Art)

Approved picture: `docs/art/boards/prefight-mock.png` (412 wide; today on the left, the approved art on the right; the versus badge included). Layout stays UX's (`lib/screens/fight/fight_view.dart`, the setup part).

New files, `art/pixellab-prefight/handoff/` (Apollo palette, hard alpha):
| File | Size | Where |
|---|---|---|
| `prefight_doctrine_16.png` | 16×16 | the doctrine rule chip, in place of the gavel icon (draw ×2) |
| `prefight_ground_16.png` | 16×16 (drawn by code: three stones on dust) | the ground rule chip, in place of the terrain icon (×2) |
| `prefight_mana_16.png` | 16×16 | the mana line, in place of the mana icon (×1.5) |
| `prefight_versus_28.png` | 28×28 | the 'Enter battle' button's icon (×1.5) and the badge between the hero and the foe at the bottom (×2) |

Reused, nothing new to make (as in the mock):
- Frames: the 9-slice `art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png` (6 px corners) for the rule chips, the foe card and the die card; the button `.../button_normal.png` (the gold primary, 4 px corners) for 'Enter battle', with dark ink text.
- The foe portrait: its enemy icon in `assets/visuals/cards/plate_rare.png` at ×2; the nameplate `assets/visuals/levelup/ribbon.png`.
- HP and damage icons: `art/pixellab-sheets/handoff/sheet_chip_{hp,damage}_16.png`.
- The die card: the die's plate with its material frame, `art/pixellab-dice/handoff_mix_framed/<die_id>_face48_mix_framed.png`.

Cost: 6 gens of 10 (4 first tries, 2 retries); set closed. Notes `docs/art/prefight-screen.md`.
