## What changed
A new fight page for ordinary Tower and Descent fights, and a page for the giants (floors 10, 15, 20, 25 wardens). Story fights and today's page are unchanged and stay the fallback.

- **Ordinary fights** (`lib/screens/fight/fight_simple.dart`): the hero seen from behind, foes facing us (Art's front plates); one plate per foe with name, health, next blow, elite tag, affixes, HEAVY next/this turn, weakness/resistance marks, Flees!/Fled/FROZEN. One die strip: gauge, die, written Reroll/Confirm/Roll, the calling's arts, spells.
- **What the page says**: a word under the die for the face and its effects (tap = the sum, with where each part comes from); what struck us in a line above the hero ("Blow: 5", "You dodged X", "Heavy blow 14", ground and burn ticks, guard and wind-up events); the hero's plate shows the foretold health, the guard held and, with Ram, the armour meter (12/16, then what it will be after the blows).
- **Giants** (`fight_colossus.dart`, UX-3's version B): Blank Judge, Caged Flame and Empty Hood centred in their vaults; one armour chip shared with the ordinary page.
- Potion = two taps; Victory word; one-time hints ("Tap a foe to aim", "Hurry" hint); flyers hover; the slanted line is off.
- A guard test (`ux_fight_page_glyphs_test.dart`) keeps characters the pixel font lacks (like the arrow) off the page.

## The switch
`simpleFightPage` (`--dart-define=SIMPLE_FIGHT`) is OFF by default in the file; this PR flips it ON for Tower and Descent.

## To test
- Tower and Descent fights with 1, 2 and 3 foes at 360x640 and 360x800, English and French, 1.3x text.
- A flyer, an elite, a wind-up, guard held, the potion (two taps), a fled foe, the three giants.
- Carver with Ram: the page says 29 and 29 lands; with no armour, tapping the dimmed Ram says why.
- Spell list: names whole. Story fights look as before.

## Touches another session's area
- **Core**: `fight_enemy_turn.dart`, `fight_ground.dart`, `fight_foe_dice.dart`, `fight_rounds.dart` (events, held health, pace; display only), `lib/providers/combat_settings_provider.dart` (two one-time hint flags), `lib/combat/` (strike parts, burn events, Ram preview and forecast, Ram dud, merged from Core and Core-2), `tower_floor_effects.dart`.
- **UX-3**: `fight_page_parts.dart`, `fight_foe_places.dart`, `fight_colossus.dart` merged with their changes.
- **Core-2**: Ram preview (`claude/core-preview-ram`) and strike parts.
- **Narrative**: new `simple_*` strings, `bastion_dud_ram` (English and French reviewed by them), `fury_tip*`.
- **Art**: `foes_front/` (18 fronts), `tower_plates/gen_*`, `descent/gen_*`, `colossus/` layers.
- Shared: `spells_panel.dart` (name gets the room first), `fury_meter.dart` (compact), `combat_vfx.dart`.

## Changelog entry (no version yet)
New fight page for the Tower and the Descent: the hero from behind, one plate per enemy with its health and next blow, one die strip, a word under the die that says what the face does, and a line that tells what hit you. The three giants get their own page. Ram shows the strike and the armour it will really leave.
