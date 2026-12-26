# Tower pre-fight screen with PixelLab art (mock only, nothing wired) (6 Dec 2026)

User: "Review before combat screen with pixel lab elements". Read from `lib/screens/fight/fight_view.dart` (the setup part) on main; layout stays UX's. Board: `docs/art/boards/prefight-mock.png` (412 wide, today on the left, with art on the right; floor 11, angel_sentinel, dust sky).

Today: the floor's plate dimmed behind (veil 0.55) with the weather over it; two rule chips (doctrine with a gavel icon, ground with a terrain icon); the foe card (name, HP, damage, affix chips); the equipment line; a mana line with an icon; the equipped die as a ListTile card; a full-width 'Enter battle' button; 'Quick resolve'; the heroes' and foes' heads at the bottom. There is no odds readout in the Tower's setup.

## By code, no gens (reused)
- Card, chip and die-card frames: the 9-slice `art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png` (6 px corners); the 'Enter battle' button: `button_normal.png` (the gold primary), 4 px corners.
- The foe portrait: its icon in `assets/visuals/cards/plate_rare.png` (the rarity plate) at ×2; the nameplate: `assets/visuals/levelup/ribbon.png`.
- HP and damage chips: `art/pixellab-sheets/handoff/sheet_chip_{hp,damage}_16.png` (from the Stats sheet).
- The die card: the Ember die plate with its material frame (`art/pixellab-dice/handoff_mix_framed/flame_die_face48_mix_framed.png`).
- The ground icon: **drawn by code** (3 stones on dust), because PixelLab drew a hooded figure twice.

## PixelLab, 6 gens (cap 10, 4 unspent): `art/pixellab-prefight/gen.py`
- `mana` (a blue faceted gem, 16 px): first try.
- `versus` (a round medallion with two crossed swords and a gold rim, 28 px): first try; used on the button and between the hero and the foe at the bottom.
- `doctrine` (a red war banner on a pole, 16 px): the second try (the first had a pile of boots under the flag).
- `ground`: 2 tries, both a figure; replaced by the code icon.

## Notes
- Files: raw in `art/pixellab-prefight/raw/`; mock script `mock.py`; nothing is in a handoff folder yet.
- The mock's text, stats and affixes are stand-ins; the rule chips are shortened to fit.
- The 'Enter battle' button reads in the existing gold-primary style; the old purple Material button is replaced.
Approved by the user (6 Dec 2026), versus badge included; handed to UX in `docs/art/handoff-ux-prefight.md` (files `art/pixellab-prefight/handoff/`). Set closed at 6 of 10 gens.
