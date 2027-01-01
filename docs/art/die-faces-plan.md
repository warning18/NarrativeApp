# Die-face pictures for the peoples' 25 faces (plan only, nothing bought)
Source: Core's `assets/gamedata/skills.json` on claude/ux-3-565 (40 ids: {warrior,ranger,rogue,cleric,mage}_{goblin,human,naga,troll,voidkin}_*). The 40 ids = 25 pictures to draw + 10 goblin versions (v2, v3 for 5 callings) + 5 troll day versions, by hand. Narrative's `docs/proposals/heritage-ranger-rogue-figures.md` is not on main, claude/narrative or claude/ux-3-565 yet: I used the names and descriptions of skills.json.
## Method and price
create_image_pixen 64x64, transparent, outline "single color black outline", medium detail, fixed seed, one call per picture; receipt from the signs today: a 24x24 pixen call = 1 generation (pixen is 1 generation under 192x192 of area; 64x64 is also under it, I read the first receipt before the second call). 25 first tries = 25; a second try for the ones that fail, at most 25 more: **cap 50**. Then free: remap to Apollo (+ the two core brights) by `tool/apollo_remap.py`, show raw if the remap adds noise; the 32 px and 16 px die versions by hand (block reduction then hand fixes, never a plain shrink of a busy drawing).
By hand, free: goblin version 2 = the same machine patched up and bigger (brass plates riveted on, a second pipe, scale 1.3x, more sparks), version 3 = glowing and cracked (hot orange seams, cracks, big spark burst); 10 pictures (5 callings x v2, v3). Troll day version = the night picture recoloured warm: cold moon-blue to sun-lit gold and pale cream, the moon crescent turned into a sun disc; 5 pictures.
People accents (colour and thing): Troll = moon (cold blue-white) by night, sun (warm gold) by day; Goblin = riveted brass machine and orange sparks; Naga = teal swell and water; Human = pale gold gesture, clean; Voidkin = violet marks of debt (tally strokes). Callings by their act: warrior = strike/guard, ranger = shot/mark, rogue = blade/trick, cleric = heal/guard, mage = ink/spell.
## Common prompt start
"Pixel art skill picture, 64x64, the EFFECT only: no character, no person, no hand, no symbol, no diamond, no frame, no text, no background, centred on transparency, thick dark outline, flat colours in a few tones with one shadow tone, worn medieval ink look, reads in one second at a small size, no glow halo. "
## The 25 (id, picture, the prompt adds)
| id | picture | prompt after the common start |
|---|---|---|
| `warrior_troll_rite` | Warrior, Troll: Elder's Rite (night) | a heavy stone blade cut, a wide cold blue-white arc of moonlight, a pale crescent moon edge in the arc. |
| `warrior_goblin_hammer` | Warrior, Goblin: Boom Hammer (v1, small) | a small riveted brass hammer head in mid-swing with a burst of orange sparks. |
| `warrior_naga_wave` | Warrior, Naga: Rising Wave | a teal wave rising and curling over a slash arc, foam at the crest. |
| `warrior_human_vow` | Warrior, Human: I Will Strike | one clean pale gold slash line with a small gold spark at its end. |
| `warrior_voidkin_blow` | Warrior, Voidkin: Unfinished Blow | a violet slash broken in the middle, tally strokes of debt glowing around the gap. |
| `ranger_troll_volley` | Ranger, Troll: Sun-Moon Bow (night) | three arrows flying up-right leaving cold moon-blue trails, a thin crescent of light behind them. |
| `ranger_goblin_arrows` | Ranger, Goblin: Auto-Crossbow (v1) | one brass crossbow bolt flying with a short trail of orange sparks, rivets on its shaft. |
| `ranger_naga_roots` | Ranger, Naga: Root Burst | pale roots bursting out of the ground in a ring around a small teal swell. |
| `ranger_human_mark` | Ranger, Human: It will be you | one pale gold arrow flying toward a thin gold ring (the mark). |
| `ranger_voidkin_shot` | Ranger, Voidkin: Memory Arrow | a violet arrow with a faded violet copy of itself behind it, tally marks along the trail. |
| `rogue_troll_faces` | Rogue, Troll: Two Faces (night) | two thrown blades crossing in a cold moon-blue arc, a half moon of light behind. |
| `rogue_goblin_stink` | Rogue, Goblin: Stink Bomb (v1) | a small brass bomb with a sizzling fuse and a green poison puff. |
| `rogue_naga_quicksand` | Rogue, Naga: Quicksand | a swirling pit of teal sand and water pulling inward. |
| `rogue_human_untouched` | Rogue, Human: No one will touch me | a pale gold speed blur of a slipping dagger with three fading afterimages. |
| `rogue_voidkin_memory` | Rogue, Voidkin: Stolen Memory | a violet blade returning along a curved trail of tally marks. |
| `cleric_troll_song` | Cleric, Troll: Ancestor's Song (night) | rings of cold moon-blue sound rising from a stone, a small flame in the centre. |
| `cleric_goblin_machine` | Cleric, Goblin: Healing Machine (v1) | a small brass machine of pipes and gears puffing a pale green-white healing steam, a few sparks. |
| `cleric_naga_balm` | Cleric, Naga: Swell Balm | a teal swell of water breaking in a soft pale healing light, drops rising. |
| `cleric_human_protect` | Cleric, Human: I will protect | a pale gold arc of light like a guard, soft rays. |
| `cleric_voidkin_wound` | Cleric, Voidkin: Shared Wound | two violet wounds joined by a thin thread of light. |
| `mage_troll_rite` | Mage, Troll: Moon Ink (night) | a moon-blue ink drop splashing, a crescent moon in the splash. |
| `mage_goblin_spark` | Mage, Goblin: Ink Pump (v1) | a small brass pump spraying a fiery ink flame with orange sparks. |
| `mage_naga_tide` | Mage, Naga: Deep Spring | teal ink swirling up out of a spring, a small swell ring. |
| `mage_human_speak` | Mage, Human: I will speak | a pale gold ink stroke curling up like a spoken word, a gold spark. |
| `mage_voidkin_ink` | Mage, Voidkin: Borrowed Word | violet ink dripping from a stroke, debt tally marks in the drops. |

## Notes
The model tends to add a frame or a hand (I have said no in the common part; a retry is the second try). Versions 2 and 3 of the goblin and the troll day versions are not drawn by PixelLab on purpose: same machine, recoloured and patched by code keeps the family.
